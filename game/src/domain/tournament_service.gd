extends RefCounted
## Entrants and orders are commands; every point uses the existing deterministic simulator.
const Codec = preload("res://src/domain/deterministic_json.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const Training = preload("res://src/domain/training_resolver.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const Story = preload("res://src/domain/story_resolver.gd")

static func default_registration(master) -> Dictionary:
	return {"team":{"roster":master.home_ids().duplicate(),"order":[["C03"],["C05"],["C05","C10"],["C02"],["C04"]],"withdrawn":false,"manual":false},"singles":master.home_ids().duplicate(),"open":["C11"],"doubles":[["C02","C03"],["C04","C05"],["C06","C07"],["C08","C09"],["C10","C11"],["C12","C13"]]}

static func validate_order(registration: Dictionary, master) -> String:
	if not registration.get("roster") is Array or not registration.get("order") is Array or not registration.get("withdrawn") is bool: return "登録とオーダーの形式が不正です。"
	var roster: Array = registration.roster
	if roster.size() < 5 or roster.size() > 12: return "団体登録は5名から12名です。"
	var used := {}
	for id in roster:
		if id not in master.home_ids() or used.has(id): return "登録する選手は汐風の部員から重複せずに選んでください。"
		used[id] = true
	if registration.order.size() != 5: return "S1・S2・D・S3・S4を指定してください。"
	var singles := {}
	for i in range(5):
		var pair = registration.order[i]
		if not pair is Array or (pair.size() != 0 and pair.size() != (2 if i == 2 else 1)): return "シングルスは1名、ダブルスは2名、欠員は空欄にしてください。"
		if pair.size() == 2 and pair[0] == pair[1]: return "同じ選手同士ではペアを組めません。"
		for id in pair:
			if id not in roster: return "登録外の選手は起用できません。"
			if i != 2:
				if singles.has(id): return "1人のシングルス出場は1対戦までです。"
				singles[id] = true
	return ""

static func configure(state: Dictionary, kind: String, payload: Dictionary, master) -> String:
	if state.phase not in ["planning","tournament_ready"]: return "登録と交代は朝か団体の各回戦前に行ってください。"
	if kind == "team":
		var error := validate_order(payload, master)
		if error != "": return error
		state.year.registrations.team = payload.duplicate(true)
		state.year.registrations.team.manual = true
	else:
		if state.phase != "planning": return "個人種目の登録は朝に行ってください。"
		var date := Story.date(state, master)
		if (date >= master.annual.dates.singles and date <= master.annual.dates.freeze) or date >= master.annual.dates.autumn_singles: return "この期間の個人種目は受付を終了しました。"
		if kind not in ["singles","doubles","open"] or not payload.get("entries") is Array: return "種目と参加希望を確認してください。"
		var used := {}
		for entry in payload.entries:
			var pair: Array = entry if entry is Array else [entry]
			if (kind == "doubles" and pair.size() != 2) or (kind != "doubles" and (pair.size() != 1 or entry is Array)): return "種目と参加人数が一致しません。"
			for id in pair:
				if id not in master.home_ids() or used.has(id): return "参加者は汐風の選手から重複せずに選んでください。"
				used[id] = true
		state.year.registrations[kind] = payload.entries.duplicate(true)
		if kind == "singles": state.year.personal_entry = "C05" in payload.entries
	state.year.registration_log.append({"day":state.day,"kind":kind,"registration":payload.duplicate(true)})
	return ""

static func substitute(state: Dictionary, outgoing: String, incoming: String, master) -> String:
	var reg: Dictionary = state.year.registrations.team.duplicate(true)
	if outgoing not in reg.roster or incoming not in master.home_ids() or incoming == outgoing: return "交代する汐風の選手を選んでください。"
	if state.players[incoming].activity != "active": return "活動できる選手を選んでください。"
	if incoming in reg.order.reduce(func(all, pair): return all + pair, []): return "交代先の選手はすでに起用されています。"
	if incoming not in reg.roster: reg.roster[reg.roster.find(outgoing)] = incoming
	for pair in reg.order:
		if outgoing in pair: pair[pair.find(outgoing)] = incoming
	return configure(state, "team", reg, master)

static func simulate(state: Dictionary, master, home: Array, away: Array, support_available: bool = true) -> Dictionary:
	var local := {"players":{},"rng":state.rng,"skills":state.skills,"year":state.year}
	for id in home + away: local.players[id] = master.competitor(state, id).duplicate(true)
	local["match"] = MatchSim.create_pairs(state, master, home, away)
	var count := 0
	while local.match.phase != "finished" and count < 10000:
		for side in range(2):
			for id in (home if side == 0 else away):
				if Skill.unavailable(local, id, master, true, side) == "": Skill.apply(local, id, master, true, side)
		if support_available and master.person(home[0]).get("school_id") == "SCH_SHIOKAZE":
			var owner: String = state.year.support_owner
			if Skill.unavailable(local, owner, master) == "": Skill.apply(local, owner, master)
		MatchSim.point(local, master)
		count += 1
	var m: Dictionary = local.match
	return {"home":home,"away":away,"winner":m.winner,"games":m.games.duplicate(),"completed_games":m.completed_games.duplicate(true),"point_count":count,"point_digest":Codec.encode(m.log).sha256_text(),"skill_history":m.skill_history.duplicate(true),"rng_position":state.rng.position,"entry_status":"played"}

static func roster(school: String, state: Dictionary, master) -> Array:
	if school == "SCH_SHIOKAZE": return state.year.registrations.team.roster.duplicate()
	var known: Dictionary = master.find("schools", school)
	var ids: Array = []
	if not known.is_empty():
		ids = known.named_player_ids.filter(func(id): return state.players[id].activity == "active")
		for player in master.tables.support_players:
			if player.school_id == school: ids.append(player.id)
	else:
		for i in range(1, 6): ids.append("SUP_%s_%d" % [school.trim_prefix("NPCSCH_"), i])
	return ids

static func school_order(school: String, state: Dictionary, master) -> Array:
	if school == "SCH_SHIOKAZE":
		var reg: Dictionary = state.year.registrations.team
		if reg.withdrawn: return [[],[],[],[],[]]
		if reg.manual: return reg.order.duplicate(true)
	var ids := roster(school, state, master).filter(func(id): return master.competitor(state, id).activity == "active")
	if school == "SCH_SHIOKAZE": ids.sort_custom(func(a,b): return Training.stability(state.players[a].attributes) > Training.stability(state.players[b].attributes))
	while ids.size() < 5: ids.append("")
	return [[ids[0]],[ids[1]],[ids[0],ids[2]],[ids[3]],[ids[4]]]

static func available(pair: Array, state: Dictionary, master) -> bool:
	return not pair.is_empty() and pair.all(func(id): return not master.competitor(state,id).is_empty() and master.competitor(state,id).activity == "active" and master.competitor(state,id).fatigue < master.balance.recovery.activity_restriction_threshold)

static func team_encounter(state: Dictionary, master, home: String, away: String) -> Dictionary:
	# Keep the user side at index 0 for the existing cheer/manager contract.
	if away == "SCH_SHIOKAZE": return team_encounter(state, master, away, home)
	var orders := [school_order(home,state,master), school_order(away,state,master)]
	var wins := [0,0]
	var matches: Array = []
	var support_used := false
	for slot in range(5):
		if wins.max() == 3: break
		var a: Array = orders[0][slot]
		var b: Array = orders[1][slot]
		var result: Dictionary
		if not available(a,state,master) or not available(b,state,master):
			result = {"home":a,"away":b,"winner":0 if available(a,state,master) else 1,"games":[0,0],"point_count":0,"skill_history":[],"entry_status":"walkover","reason":"vacancy_or_unavailable"}
		else: result = simulate(state,master,a,b,not support_used)
		for skill in result.skill_history:
			if skill.owner_id in ["C24","C25"]: support_used = true
		wins[int(result.winner)] += 1
		result["slot"] = ["S1","S2","D","S3","S4"][slot]
		matches.append(result)
	return {"home":home,"away":away,"wins":wins,"winner":0 if wins[0] == 3 else 1,"matches":matches,"unplayed":5-matches.size(),"orders":orders,"support_used":support_used}

static func bracket(entrants: Array, id: String, state: Dictionary, master) -> Dictionary:
	var result := {"id":id,"discipline":"team","date":Story.date(state,master),"champion":"","ranks":{},"matches":[],"entrants":entrants.duplicate(),"home_entry_status":"withdrawn" if state.year.registrations.team.withdrawn else "played"}
	for school in entrants: result.ranks[school] = 32
	return result

static func round_step(result: Dictionary, state: Dictionary, master) -> void:
	var next: Array = []
	for i in range(0,result.entrants.size(),2):
		var encounter := team_encounter(state,master,result.entrants[i],result.entrants[i+1])
		result.matches.append(encounter)
		var winner: String = encounter.home if encounter.winner == 0 else encounter.away
		result.ranks[winner] = result.entrants.size()/2
		next.append(winner)
	result.entrants = next
	if next.size() == 1: result.champion = next[0]

static func region_entrants(region: String, master) -> Array:
	var entrants: Array = []
	for spec in master.annual.schools:
		if spec.region_id == region: entrants.append(spec.id)
	# Preserve opposite halves for the two Hyogo schools.
	if entrants.size() == 2: entrants.insert(1,"NPCSCH_01")
	for i in range(1,33):
		var prefix: String = {"HYOGO":"","KYOTO":"B","AICHI":"C","FUKUOKA":"D","KANAGAWA":"E"}[region]
		var id := "NPCSCH_%s%02d" % [prefix,i]
		if id not in entrants: entrants.append(id)
		if entrants.size() == 32: break
	if region == "HYOGO":
		entrants.erase("SCH_A")
		entrants.insert(16,"SCH_A")
	return entrants

static func start_teams(state: Dictionary, master, national: bool, autumn: bool = false) -> void:
	var date := Story.date(state,master)
	if not national:
		for spec in master.annual.schools:
			if spec.id in ["SCH_SHIOKAZE","SCH_A"]: continue
			var context := {"year":state.year,"players":state.players,"skills":state.skills,"rng":state.year.schools[spec.id].rng,"day":state.day}
			var result := bracket(region_entrants(spec.region_id,master),("AUTUMN_TEAM_" if autumn else "SUMMER_TEAM_") + spec.region_id, state,master)
			while result.champion == "": round_step(result,context,master)
			state.year.regional_results.append(result)
			state.year.schools[spec.id].result_ids.append(result.id)
	var entrants: Array
	if national:
		entrants = [state.year.school_results[0].champion]
		for result in state.year.regional_results:
			if result.id.begins_with("SUMMER_TEAM_") and result.champion not in entrants: entrants.append(result.champion)
		for i in range(1,33):
			var id := "NPCSCH_N%02d" % i
			if id not in entrants: entrants.append(id)
			if entrants.size() == 32: break
	else: entrants = region_entrants("HYOGO",master)
	state.tournament = bracket(entrants,"AUTUMN_TEAM_HYOGO" if autumn else ("SUMMER_TEAM_NATIONAL" if national else "SUMMER_TEAM_PREFECTURE"),state,master)
	state.tournament["national"] = national
	state.tournament["autumn"] = autumn
	state.phase = "tournament_ready"

static func advance_teams(state: Dictionary, master) -> String:
	if state.phase != "tournament_ready" or state.tournament.is_empty(): return "進行中の団体大会がありません。"
	round_step(state.tournament,state,master)
	if state.tournament.champion == "": return ""
	var result: Dictionary = state.tournament.duplicate(true)
	if result.autumn: state.year.seasonal_school_results.append(result)
	else: state.year.school_results.append(result)
	for school in state.year.schools:
		if result.ranks.has(school): state.year.schools[school].result_ids.append(result.id)
	if not result.autumn:
		var prefecture: Dictionary = state.year.school_results[0]
		var summary := {"school_id":"SCH_SHIOKAZE","discipline":"team","entry_status":result.home_entry_status if result.ranks.has("SCH_SHIOKAZE") else prefecture.home_entry_status,"national_champion":result.national and result.champion == "SCH_SHIOKAZE","national_qualified":prefecture.champion == "SCH_SHIOKAZE","prefecture_rank":prefecture.ranks.SCH_SHIOKAZE,"evidence_ids":[prefecture.id]}
		if result.national: summary.evidence_ids.append(result.id)
		var error := Ledger.record_team_summary(state,summary)
		if error != "": return error
	state.tournament = {}
	state.phase = "daily_result"
	Story.begin_pending(state,master)
	return ""

static func individual_record(owner: String, series: String, discipline: String, stage: String, autumn: bool, region: String, master) -> Dictionary:
	return {"id":("autumn:" if autumn else "summer:") + series + ":" + stage + ":" + owner,"event_id":series + "_" + stage + "_" + region,"series_id":"AUTUMN_" + series.trim_prefix("SUMMER_") if autumn else series,"goal_series":series,"owner_id":owner,"school_id":master.person(owner).school_id,"discipline":discipline,"entry_status":"played","outcome":"eliminated","opponent_ids":[],"actual_wins":0,"games_won":0,"official":true,"season":"autumn_winter" if autumn else "summer","prefecture_rank":0,"national_rank":0,"stage":stage,"pair":[],"matches":[]}

static func individual_bracket(state: Dictionary, master, pairs: Array, entries: Dictionary, series: String, stage: String, autumn: bool, region: String) -> void:
	var participants: Array = pairs.duplicate(true)
	var index := 1
	while participants.size() < 32:
		var prefix: String = {"HYOGO":"","KYOTO":"B","AICHI":"C","FUKUOKA":"D","KANAGAWA":"E","NATIONAL":"N"}[region]
		var pair: Array = ["SUP_%s%02d_1" % [prefix,index]]
		if series == "SUMMER_DOUBLES": pair.append("SUP_%s%02d_2" % [prefix,index])
		if pair not in participants: participants.append(pair)
		index += 1
	var results: Array = []
	var rank_field := "national_rank" if stage == "national" else "prefecture_rank"
	for pair in pairs:
		for owner in pair:
			if entries.has(owner): entries[owner][rank_field] = 32
	while participants.size() > 1:
		var next: Array = []
		for i in range(0,participants.size(),2):
			var pair := [participants[i],participants[i+1]]
			var result := simulate(state,master,pair[0],pair[1])
			results.append(result)
			next.append(pair[int(result.winner)])
			for side in range(2):
				for owner in pair[side]:
					if not entries.has(owner): continue
					var entry: Dictionary = entries[owner]
					entry.opponent_ids.append_array(pair[1-side])
					entry.pair = pair[side].duplicate()
					entry.matches.append(result)
					entry.games_won += result.games[side]
					if side == result.winner:
						entry.actual_wins += 1
						entry[rank_field] = participants.size()/2
						if participants.size() == 2: entry.outcome = "win"
		participants = next
	for entry in entries.values():
		var error := Ledger.add_competition(state,entry,master)
		assert(error == "",error)
	state.year.tournaments.append({"id":series + "_" + stage + "_" + region + ("_AUTUMN" if autumn else ""),"date":Story.date(state,master),"champion":participants[0],"matches":results})

static func individuals(state: Dictionary, master, autumn: bool = false, national: bool = false) -> void:
	for series in ["SUMMER_SINGLES","SUMMER_DOUBLES","SUMMER_OPEN"]:
		if national and series == "SUMMER_OPEN": continue
		var kind := "doubles" if series == "SUMMER_DOUBLES" else ("open" if series == "SUMMER_OPEN" else "singles")
		var regions: Array = ["NATIONAL"] if national else ["HYOGO","KYOTO","AICHI","FUKUOKA","KANAGAWA"]
		if series == "SUMMER_OPEN": regions = ["HYOGO"]
		for region in regions:
			var entries := {}
			var pairs: Array = []
			var all_owners: Array = []
			if national:
				for record in state.competition_records:
					if record.get("series_id") == series and record.get("stage") == "prefecture" and record.get("prefecture_rank",0) in range(1,5):
						all_owners.append(record.owner_id)
						if record.pair not in pairs: pairs.append(record.pair.duplicate())
			else:
				for school in master.annual.schools:
					if school.region_id != region: continue
					var ids: Array = master.find("schools",school.id).named_player_ids
					if series == "SUMMER_OPEN": ids = state.year.registrations.open.duplicate() if school.id == "SCH_SHIOKAZE" else []
					if series == "SUMMER_OPEN" and school.id == "SCH_SHIOKAZE" and "C11" not in ids: ids.append("C11")
					all_owners.append_array(ids)
					if school.id == "SCH_SHIOKAZE":
						for entry in state.year.registrations[kind]: pairs.append(entry.duplicate() if entry is Array else [entry])
					elif kind == "doubles": pairs.append(ids.duplicate())
					else:
						for owner in ids: pairs.append([owner])
			for owner in all_owners:
				var entry := individual_record(owner,series,"doubles" if kind == "doubles" else "singles","national" if national else "prefecture",autumn,region,master)
				var selected := pairs.any(func(pair): return owner in pair)
				var pair_ok := pairs.any(func(pair): return owner in pair and available(pair,state,master))
				if not selected or not pair_ok:
					entry.entry_status = "not_entered" if not selected else "absent"
					entry.outcome = "not_played"
				entries[owner] = entry
			pairs = pairs.filter(func(pair): return available(pair,state,master))
			var context := {"year":state.year,"players":state.players,"skills":state.skills,"rng":state.rng,"day":state.day,"competition_records":state.competition_records,"autumn_winter_records":state.autumn_winter_records,"summer":state.summer,"practice_records":state.practice_records}
			if not national and region != "HYOGO":
				for school in master.annual.schools:
					if school.region_id == region: context.rng = state.year.schools[school.id].rng
			individual_bracket(context,master,pairs,entries,series,"national" if national else "prefecture",autumn,region)
