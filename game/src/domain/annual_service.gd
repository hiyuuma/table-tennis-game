extends RefCounted
const Training = preload("res://src/domain/training_resolver.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const Progression = preload("res://src/domain/progression_service.gd")
const Objectives = preload("res://src/domain/objective_service.gd")
const Tournament = preload("res://src/domain/tournament_service.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Story = preload("res://src/domain/story_resolver.gd")

static func after_training(state: Dictionary, master) -> String:
	var today := Story.date(state, master)
	var training: Dictionary = state.plan.training
	for menu in [training.primary, training.secondary]:
		if menu != "" and state.daily_history.back().growth.any(func(g): return g.character_id == "C05" and not g.resting):
			state.year.training_days[menu] = state.year.training_days.get(menu, 0) + 1
	Progression.daily(state, master)
	if "analysis_work" in state.plan.actions: analysis_work(state)
	for action in state.plan.actions:
		if action.begins_with("visit_"): Story.reserve_visit(state, action.trim_prefix("visit_"), master)
		elif action.begins_with("outing_"):
			var owner: String = action.trim_prefix("outing_").get_slice(":", 0)
			for event in Story.candidates(state, owner, master):
				if event.type in ["lover", "buddy"] and event.event_id not in state.pending_events:
					state.pending_events.append(event.event_id)
					break
	var dates: Dictionary = master.annual.dates
	for kind in ["singles", "team_prefecture", "individual_national", "team_national", "autumn_singles", "autumn_team"]:
		if today != dates[kind] or state.year.processed.has(kind): continue
		state.year.processed[kind] = true
		if kind in ["singles", "autumn_singles"]: singles(state, master, kind == "autumn_singles")
		elif kind == "individual_national": Tournament.individuals(state, master, false, true)
		else: Tournament.start_teams(state, master, kind == "team_national", kind == "autumn_team")
		for id in state.pending_events:
			state.story.deferrals.append({"event_id": id, "day": state.day, "reason": "固定大会の終了後に読む"})
	if today == dates.freeze:
		for owner in master.annual.evaluation_owners:
			var error := Ledger.record_personal_evaluation(state, owner, evaluation(state, owner, master), master)
			if error != "": return error
		var error := Ledger.freeze_summer(state, today, master.annual.evaluation_owners)
		if error != "": return error
	if today == master.annual.dates.end: Objectives.finalize(state, master)
	if today == master.annual.route_deadline: state.story.selection_closed = true
	if today in [dates.doubles_exchange, dates.singles_exchange]: state.phase = "match_ready"
	Story.queue_fixed(state, master)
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
			state.activity_records = state.year.analysis_reports.duplicate(true) + state.year.explanations.duplicate(true) + state.year.operations.duplicate(true)
			return
		return
	state.year.analysis_stage += 1
	state.year.support_prepared = state.year.analysis_stage >= 4
	state.activity_records = state.year.analysis_reports.duplicate(true) + state.year.explanations.duplicate(true) + state.year.operations.duplicate(true)

static func evaluation(state: Dictionary, owner: String, master, period: String = "summer") -> Dictionary:
	return Objectives.evaluation(state, owner, master, period)

static func simulate(state: Dictionary, master, home: Array, away: Array) -> Dictionary:
	return Tournament.simulate(state, master, home, away)

static func singles(state: Dictionary, master, autumn: bool) -> void:
	Tournament.individuals(state, master, autumn)

static func roster(school: String, state: Dictionary, master) -> Array:
	return Tournament.roster(school, state, master)

static func team_encounter(state: Dictionary, master, home: String, away: String) -> Dictionary:
	return Tournament.team_encounter(state, master, home, away)

static func teams(state: Dictionary, master, national: bool) -> void:
	Tournament.start_teams(state, master, national)
