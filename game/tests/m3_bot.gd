extends "res://tests/calendar_bot.gd"
## Public commands only. Policies are decisions, never state/result injections.
var policy := "normal"
var target_skill := ""
var visited_after_retirement := {}
var checkpoints := {}

func step() -> bool:
	var s: Dictionary = session.state
	if s.phase == "planning":
		if policy == "both_absent" and s.day == 0 and s.year.registrations.team.manual == false:
			var reg: Dictionary = s.year.registrations.team.duplicate(true)
			reg.order = [["C11"],["C09"],["C11","C09"],["C07"],["C08"]]
			return send("register_team",reg)
		if policy == "manager" and s.year.support_owner != "C25": return send("support_owner",{"owner_id":"C25"})
		if target_skill != "":
			if s.skills[target_skill].skill_task == "not_started": return send("start_skill_task",{"owner_id":target_skill})
			if not s.skills[target_skill].learned and Skill.ready(s,target_skill,master): return send("learn_skill",{"owner_id":target_skill})
			if s.year.practice_lineup.is_empty():
				var kind: String = master.find("skill_runtime","SK" + target_skill.substr(1)).kind
				var home: Array = [target_skill] if master.person(target_skill).group == "home_player" else ["C05"]
				var away: Array = [target_skill] if master.person(target_skill).group == "rival_player" else ["C14"]
				if kind == "doubles":
					home.append("C06" if home[0] != "C06" else "C07")
					away.append("C15" if away[0] != "C15" else "C14")
				return send("practice_lineup",{"home":home,"away":away})
			if target_skill == "C25" and s.year.support_owner != "C25": return send("support_owner",{"owner_id":"C25"})
		if s.day == 200:
			for senior in master.annual.seniors:
				if s.year.students[senior].career == "undecided": return send("career",{"owner_id":senior,"choice":"competition" if senior == "C03" else "study"})
		if s.plan.night.is_empty() and (target_skill != "" or policy in ["manager","both_absent"]):
			var actions: Array = []
			for slot in range(preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(s.day)], master)):
				if s.day >= 160 and s.day < 164: actions.append("visit_" + master.annual.seniors[s.day-160])
				elif s.day >= 340 and s.day < 344: actions.append("visit_" + master.annual.seniors[s.day-340])
				elif target_skill != "" and slot == 0 and s.relationships[target_skill].bond < 60: actions.append("visit_" + target_skill)
				elif policy == "both_absent" and slot == 0 and not Story.candidates(s,owner,master).is_empty(): actions.append("visit_" + owner)
				elif (policy == "manager" or target_skill == "C25") and s.year.operation_stage < 8: actions.append("organization_work")
				elif s.year.analysis_stage < 6: actions.append("analysis_work")
				elif s.day >= 160 and s.day < 164: actions.append("visit_" + master.annual.seniors[s.day-160])
				elif s.day >= 340 and s.day < 344: actions.append("visit_" + master.annual.seniors[s.day-340])
				else: actions.append("rest")
			return send("plan_actions",{"actions":actions,"night":"prepare"})
		if s.plan.training.is_empty() and (target_skill != "" or policy in ["manager","both_absent"]):
			var plan := State.training_plan()
			plan.primary = "TR_TACTICS"
			plan.secondary = "TR_REVIEW"
			plan.intensity = "light"
			if target_skill != "":
				var task: Dictionary = master.find("skill_runtime","SK" + target_skill.substr(1)).task
				plan.primary = task.get("training_menu","TR_DOUBLES")
				if plan.primary == "TR_REVIEW": plan.secondary = "TR_BASIC"
			if policy == "both_absent" or plan.primary == "TR_REST" or s.players.C05.fatigue >= 60 or s.day in [5,104,227]:
				plan.primary = "TR_REST"
				plan.secondary = ""
			return send("plan_training",plan)
	if s.phase == "match":
		if target_skill != "" and master.person(target_skill).group != "rival_player" and Skill.unavailable(s,target_skill,master) == "": return send("skill",{"owner_id":target_skill})
		if policy == "manager" and Skill.unavailable(s,"C25",master) == "": return send("skill",{"owner_id":"C25"})
	if s.phase == "match_ready":
		var lineup: Dictionary = s.year.practice_lineup
		if not lineup.is_empty() and (lineup.home + lineup.away).any(func(id): return s.players[id].activity != "active" or s.players[id].fatigue >= master.balance.recovery.activity_restriction_threshold): return send("absent_match")
	return super.step()
