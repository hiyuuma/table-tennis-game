extends RefCounted
const Training = preload("res://src/domain/training_resolver.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const State = preload("res://src/domain/game_state.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Story = preload("res://src/domain/story_resolver.gd")

static func after_training(state: Dictionary, master) -> String:
	var today := Story.date(state, master)
	var training: Dictionary = state.plan.training
	for menu in [training.primary, training.secondary]:
		if menu != "" and state.daily_history.back().growth.any(func(g): return g.character_id == "C05" and not g.resting):
			state.year.training_days[menu] = state.year.training_days.get(menu, 0) + 1
	# SCH_A chooses its own plan. The player's route and team training are not inputs.
	var away_plan := State.training_plan()
	away_plan.primary = "TR_DOUBLES" if int(state.day) % 2 == 0 else "TR_TACTICS"
	away_plan.secondary = "TR_REVIEW"
	for id in ["C14", "C15"]: Training.resolve(state.players[id], away_plan, 0.05, master)
	state.year.rival_training_days += 1
	if int(state.day) % 30 == 0:
		state.year.rival_log.append({"day": state.day, "school_id": "SCH_A", "training_days": state.year.rival_training_days, "public_notice": "夕凪は相棒の返答を待つ展開を練習中。夏には号令の実演を予定。"})
	if state.day == master.annual.autonomous_skill_day and not state.skills.C14.learned:
		state.skills.C14.skill_task = "completed"
		state.skills.C14.learned = true
		state.year.rival_log.append({"day": state.day, "school_id": "SCH_A", "skill_id": "SK14", "source": "school_practice", "training_days": state.year.rival_training_days})
	if "analysis_work" in state.plan.actions: analysis_work(state)
	for action in state.plan.actions:
		if action.begins_with("visit_"): Story.reserve_visit(state, action.trim_prefix("visit_"), master)
	var dates: Dictionary = master.annual.dates
	for kind in ["singles", "team_prefecture", "team_national", "autumn_singles"]:
		if today != dates[kind] or state.year.processed.has(kind): continue
		state.year.processed[kind] = true
		if kind in ["singles", "autumn_singles"]: singles(state, master, kind == "autumn_singles")
		else: teams(state, master, kind == "team_national")
		for id in state.pending_events:
			state.story.deferrals.append({"event_id": id, "day": state.day, "reason": "固定大会の終了後に読む"})
	if today == dates.freeze:
		for owner in master.annual.owners:
			var error := Ledger.record_personal_evaluation(state, owner, evaluation(state, owner, master), master)
			if error != "": return error
		var error := Ledger.freeze_summer(state, today, master.annual.owners)
		if error != "": return error
	if today >= "Y1-09-01":
		for id in ["C02", "C03", "C04", "C16"]: state.players[id].activity = "retired"
	if today == master.annual.route_deadline: state.story.selection_closed = true
	if today in [dates.doubles_exchange, dates.singles_exchange]: state.phase = "match_ready"
	Story.queue_endings(state, master)
	Story.begin_pending(state, master)
	return ""

static func analysis_work(state: Dictionary) -> void:
	var stage := int(state.year.analysis_stage)
	if stage >= 6: return
	var last: Dictionary = state.daily_history.back()
	if last.training.primary == "TR_REST" or "TR_REVIEW" not in [last.training.primary, last.training.secondary]: return
	if stage in [0, 2]:
		state.year.analysis_reports.append({"id": "REPORT_%d" % (stage / 2 + 1), "owner_id": "C24", "kind": "activity", "submitted_day": state.day,
			"source_transaction": last.transaction_id, "hypothesis": "準備位置と返球後の構えを映像で比べる", "verified": false, "verification": []})
	elif stage in [1, 3]:
		var report: Dictionary = state.year.analysis_reports.back()
		if report.submitted_day >= state.day: return
		report.verified = true
		report.verification.append({"day": state.day, "transaction_id": last.transaction_id, "observed_training": last.growth[3].duplicate(true), "conclusion": "前回の練習と今回の変化を記録。勝敗は仮説の検証と分ける。"})
	else:
		var owner := "C05" if stage == 4 else "C06"
		for growth in last.growth:
			if growth.character_id != owner or growth.resting: continue
			state.year.explanations.append({"id": "EXPLAIN_" + owner, "owner_id": "C24", "kind": "activity", "player_id": owner,
				"day": state.day, "explained": true, "trial": true, "confirmed": true, "transaction_id": last.transaction_id, "result": growth.duplicate(true)})
			state.year.analysis_stage += 1
			state.year.support_prepared = true
			state.activity_records = state.year.analysis_reports.duplicate(true) + state.year.explanations.duplicate(true)
			return
		return
	state.year.analysis_stage += 1
	state.year.support_prepared = state.year.analysis_stage >= 4
	state.activity_records = state.year.analysis_reports.duplicate(true) + state.year.explanations.duplicate(true)

static func evaluation(state: Dictionary, owner: String, master) -> Dictionary:
	var spec: Dictionary = master.find("objective_runtime", "RP" + owner.substr(1))
	var evidence: Array = []
	var p1 := false
	var p2 := false
	if spec.kind == "rank":
		for entry in state.competition_records:
			if entry.owner_id != owner or entry.get("series_id") != spec.series_id or not entry.official or entry.season != "summer": continue
			evidence.append(entry.duplicate(true))
			if entry.entry_status in ["played", "walkover"] and int(entry.get("prefecture_rank", 0)) > 0:
				p1 = p1 or entry.prefecture_rank <= spec.p1_rank
				p2 = p2 or entry.prefecture_rank <= spec.p2_rank
	else:
		var verified := 0
		for report in state.year.analysis_reports:
			if report.owner_id == owner and report.submitted_day <= 152 and report.verified and not report.verification.is_empty() and report.verification[0].day <= 152:
				verified += 1
				evidence.append(report.duplicate(true))
		var players := {}
		for entry in state.year.explanations:
			if entry.owner_id == owner and entry.day <= 152 and entry.explained and entry.trial and entry.confirmed:
				players[entry.player_id] = true
				evidence.append(entry.duplicate(true))
		p1 = verified >= spec.verified_reports
		p2 = p1 and players.size() >= spec.explained_players
	return {"kind": master.find("result_profiles", spec.id).result_kind, "p1_met": p1, "p2_met": p1 and p2, "evidence": evidence}

static func simulate(state: Dictionary, master, home: Array, away: Array) -> Dictionary:
	# Isolated competitors rest between encounters; the shared match RNG advances.
	var local := {"players": {}, "rng": state.rng, "skills": state.skills, "year": state.year}
	for id in home + away: local.players[id] = master.competitor(state, id).duplicate(true)
	local["match"] = MatchSim.create_pairs(state, master, home, away)
	var count := 0
	while local.match.phase != "finished" and count < 10000:
		MatchSim.point(local, master)
		count += 1
	var m: Dictionary = local.match
	return {"home": home, "away": away, "winner": m.winner, "games": m.games.duplicate(), "completed_games": m.completed_games.duplicate(true),
		"point_count": count, "point_digest": JSON.stringify(m.log).sha256_text(), "skill_history": m.skill_history.duplicate(true), "rng_position": state.rng.position}

static func singles(state: Dictionary, master, autumn: bool) -> void:
	var participants: Array = ["C05"]
	for i in range(1, 16): participants.append("SUP_%02d_1" % i)
	participants.append("C14")
	for i in range(16, 31): participants.append("SUP_%02d_1" % i)
	var entries := {}
	for owner in ["C05", "C14"]:
		entries[owner] = {"id": ("autumn:" if autumn else "summer:") + owner, "event_id": "AUTUMN_SINGLES" if autumn else "SUMMER_SINGLES",
			"series_id": "AUTUMN_SINGLES" if autumn else "SUMMER_SINGLES", "owner_id": owner, "school_id": master.person(owner).school_id,
			"discipline": "singles", "entry_status": "played", "outcome": "eliminated", "opponent_ids": [], "actual_wins": 0,
			"official": true, "season": "autumn_winter" if autumn else "summer", "prefecture_rank": 32, "matches": []}
	if not state.year.personal_entry:
		participants[0] = "SUP_31_1"
		entries.C05.entry_status = "not_entered"
		entries.C05.outcome = "not_played"
		entries.C05.prefecture_rank = 0
	for owner in ["C05", "C14"]:
		if owner not in participants: continue
		if state.players[owner].activity != "active" or state.players[owner].fatigue >= master.balance.recovery.activity_restriction_threshold:
			participants[participants.find(owner)] = "SUP_31_1" if owner == "C05" else "SUP_32_1"
			entries[owner].entry_status = "absent"
			entries[owner].outcome = "not_played"
			entries[owner].prefecture_rank = 0
	var matches: Array = []
	while participants.size() > 1:
		var next: Array = []
		for i in range(0, participants.size(), 2):
			var pair := [participants[i], participants[i + 1]]
			var result := simulate(state, master, [pair[0]], [pair[1]])
			matches.append(result)
			next.append(pair[int(result.winner)])
			for side in range(2):
				if not entries.has(pair[side]): continue
				var entry: Dictionary = entries[pair[side]]
				entry.opponent_ids.append(pair[1 - side])
				entry.matches.append(result)
				if side == result.winner:
					entry.actual_wins += 1
					entry.prefecture_rank = participants.size() / 2
					if participants.size() == 2: entry.outcome = "win"
		participants = next
	for entry in entries.values():
		var error := Ledger.add_competition(state, entry, master)
		assert(error == "", error)
	state.year.tournaments.append({"id": "AUTUMN_SINGLES" if autumn else "SUMMER_SINGLES", "date": Story.date(state, master), "champion": participants[0], "matches": matches})

static func roster(school: String, state: Dictionary, master) -> Array:
	if school == "SCH_SHIOKAZE":
		var ids: Array = master.home_ids().filter(func(id): return state.players[id].activity == "active")
		ids.sort_custom(func(a, b): return Training.stability(state.players[a].attributes) > Training.stability(state.players[b].attributes))
		return ids.slice(0, 5)
	if school == "SCH_A": return ["C14", "C15", "SUP_A_3", "SUP_A_4", "SUP_A_5"]
	var ids: Array = []
	for i in range(1, 6): ids.append("SUP_%s_%d" % [school.trim_prefix("NPCSCH_"), i])
	return ids

static func team_encounter(state: Dictionary, master, home: String, away: String) -> Dictionary:
	var a := roster(home, state, master)
	var b := roster(away, state, master)
	var order := [[0], [1], [0, 2], [3], [4]]
	var wins := [0, 0]
	var games: Array = []
	for positions in order:
		if wins.max() == 3: break
		var result := simulate(state, master, positions.map(func(i): return a[i]), positions.map(func(i): return b[i]))
		wins[int(result.winner)] += 1
		games.append(result)
	return {"home": home, "away": away, "wins": wins, "winner": 0 if wins[0] == 3 else 1, "matches": games, "unplayed": 5 - games.size()}

static func teams(state: Dictionary, master, national: bool) -> void:
	var entrants: Array = []
	if national:
		var prefecture: Dictionary = state.year.school_results[0]
		entrants = [prefecture.champion]
		for i in range(1, 33):
			var id := "NPCSCH_%02d" % i
			if id not in entrants: entrants.append(id)
			if entrants.size() == 32: break
	else:
		entrants = ["SCH_SHIOKAZE"]
		for i in range(1, 16): entrants.append("NPCSCH_%02d" % i)
		entrants.append("SCH_A")
		for i in range(16, 31): entrants.append("NPCSCH_%02d" % i)
	var ranks := {}
	for id in entrants: ranks[id] = 32
	var results: Array = []
	while entrants.size() > 1:
		var next: Array = []
		for i in range(0, entrants.size(), 2):
			var result := team_encounter(state, master, entrants[i], entrants[i + 1])
			results.append(result)
			var winner: String = result.home if result.winner == 0 else result.away
			ranks[winner] = entrants.size() / 2
			next.append(winner)
		entrants = next
	var id := "SUMMER_TEAM_NATIONAL" if national else "SUMMER_TEAM_PREFECTURE"
	state.year.school_results.append({"id": id, "discipline": "team", "date": Story.date(state, master), "champion": entrants[0], "ranks": ranks, "matches": results})
	var prefecture: Dictionary = state.year.school_results[0]
	var summary := {"school_id": "SCH_SHIOKAZE", "discipline": "team", "entry_status": "played", "national_champion": national and entrants[0] == "SCH_SHIOKAZE",
		"national_qualified": prefecture.champion == "SCH_SHIOKAZE", "prefecture_rank": prefecture.ranks.SCH_SHIOKAZE, "evidence_ids": [prefecture.id]}
	if national: summary.evidence_ids.append(id)
	var error := Ledger.record_team_summary(state, summary)
	assert(error == "", error)
