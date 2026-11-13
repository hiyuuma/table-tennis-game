extends RefCounted
## Annual school activity, work evidence and school-leaving state. No story prose.
const Training = preload("res://src/domain/training_resolver.gd")
const Rng = preload("res://src/domain/seeded_rng.gd")

static func create(master, seed_value: int) -> Dictionary:
	var schools := {}
	for spec in master.annual.schools:
		schools[spec.id] = {"days":0, "training_days":{}, "team_bond":0.0, "team_trust":0.0, "log":[], "result_ids":[], "rng":Rng.create(seed_value + schools.size() * 7919 + 101)}
	var students := {}
	for id in master.annual.seniors:
		students[id] = {"status":"active", "career":"undecided", "career_stage":"not_started", "interaction":"club", "history":[]}
	var goals := {}
	for profile in master.tables.objective_runtime: goals[profile.owner_id] = profile.get("series_id", "")
	return {"goal_series":goals, "schools":schools, "students":students, "owner_training_days":{}, "operations":[], "operation_stage":0, "support_owner":"C24", "final_results":{}, "skill_learning_log":[]}

static func daily(state: Dictionary, master) -> void:
	var year: Dictionary = state.year
	var date: String = master.tables.calendar[int(state.day)].id
	for growth in state.daily_history.back().growth:
		if growth.resting: continue
		if not year.owner_training_days.has(growth.character_id): year.owner_training_days[growth.character_id] = {}
		for menu in [state.plan.training.primary, state.plan.training.secondary]:
			if menu != "": year.owner_training_days[growth.character_id][menu] = year.owner_training_days[growth.character_id].get(menu, 0) + 1
	for spec in master.annual.schools:
		var school: Dictionary = year.schools[spec.id]
		school.days += 1
		if spec.id == "SCH_SHIOKAZE":
			for menu in [state.plan.training.primary, state.plan.training.secondary]:
				if menu != "": school.training_days[menu] = school.training_days.get(menu, 0) + 1
			continue
		var plan := {"primary":spec.menus[int(state.day) % spec.menus.size()], "secondary":"", "intensity":"light", "rest_ids":[], "focus":{}}
		var ids: Array = master.find("schools", spec.id).named_player_ids
		if ids.any(func(id): return state.players[id].fatigue >= 60): plan.primary = "TR_REST"
		school.training_days[plan.primary] = school.training_days.get(plan.primary, 0) + 1
		for id in ids:
			Training.resolve(state.players[id], plan, 0.05, master)
			school.team_bond = minf(100, school.days * 0.6)
			school.team_trust = minf(100, school.days * 0.5)
			if state.day >= spec.skill_day and state.players[id].activity == "active" and not state.skills[id].learned and school.team_bond >= 60 and school.team_trust >= 50:
				state.skills[id].skill_task = "completed"
				state.skills[id].learned = true
				year.skill_learning_log.append({"day":state.day,"owner_id":id,"source":"school_practice","school_id":spec.id,"bond":school.team_bond,"trust":school.team_trust})
		if int(state.day) % 30 == 0:
			var entry := {"day":state.day,"school_id":spec.id,"training_days":school.days,"menu":plan.primary,"skill_day":spec.skill_day}
			school.log.append(entry)
			year.rival_log.append(entry.duplicate(true))
	year.rival_training_days = year.schools.SCH_A.days
	if "organization_work" in state.plan.actions: operations_work(state)
	for id in year.students:
		var student: Dictionary = year.students[id]
		if date >= "Y1-09-01" and student.status == "active":
			student.status = "retired"
			student.interaction = "consultation"
			student.history.append({"day":state.day,"event":"retired"})
			state.players[id].activity = "retired"
		if date >= master.annual.dates.career_open and student.career_stage == "not_started":
			student.career_stage = "considering"
			student.history.append({"day":state.day,"event":"career_open"})
		if date >= master.annual.dates.career_confirm and student.career_stage == "planned":
			student.career_stage = "confirmed"
			student.history.append({"day":state.day,"event":"career_confirmed","career":student.career})
		if date >= master.annual.dates.graduation and student.status != "graduated":
			student.status = "graduated"
			student.interaction = "remote"
			student.history.append({"day":state.day,"event":"graduated"})
			state.players[id].activity = "graduated"

static func operations_work(state: Dictionary) -> void:
	var stage := int(state.year.operation_stage)
	if stage >= 8: return
	var steps := ["equipment", "schedule", "contacts", "delegated", "handover", "project", "feedback", "improvement"]
	state.year.operations.append({"id":"OPS_%d" % stage,"owner_id":"C25","kind":"activity","day":state.day,"event_id":"LOCAL_EXCHANGE","step":steps[stage],"transaction_id":state.daily_history.back().transaction_id,"participants":["C05","C06"],"cancelled":false})
	state.year.operation_stage += 1
	state.activity_records = state.year.analysis_reports.duplicate(true) + state.year.explanations.duplicate(true) + state.year.operations.duplicate(true)

static func operations_prepared(state: Dictionary, cutoff: int = 364) -> bool:
	var steps := {}
	for entry in state.year.operations:
		if entry.day <= cutoff and not entry.cancelled: steps[entry.step] = true
	return ["equipment","schedule","contacts","delegated","handover"].all(func(step): return steps.has(step))

static func career(state: Dictionary, owner: String, choice: String, master) -> String:
	if state.phase != "planning" or not state.year.students.has(owner): return "進路は3年生の朝の相談で選べます。"
	var date: String = master.tables.calendar[int(state.day)].id
	if date < master.annual.dates.career_open or date >= master.annual.dates.graduation: return "進路の相談は10月から卒業前までです。"
	if choice not in ["study", "competition", "work", "undecided"]: return "進路の選択が不正です。"
	var student: Dictionary = state.year.students[owner]
	student.career = choice
	student.career_stage = "considering" if choice == "undecided" else ("confirmed" if date >= master.annual.dates.career_confirm else "planned")
	student.history.append({"day":state.day,"event":"career_choice","career":choice})
	return ""
