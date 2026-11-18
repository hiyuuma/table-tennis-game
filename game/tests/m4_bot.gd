extends "res://tests/calendar_bot.gd"
## M4 route play uses the same public commands as M2. No injected conditions.
var career_choice := "undecided"
var policy := "normal"

func step() -> bool:
	var s: Dictionary = session.state
	if s.phase == "planning":
		if owner == "C25" and s.year.support_owner != owner:
			return send("support_owner", {"owner_id":owner})
		if policy == "both_absent" and s.day == 0 and not s.year.registrations.team.manual:
			var registration: Dictionary = s.year.registrations.team.duplicate(true)
			registration.order = [["C11"], ["C09"], ["C11", "C09"], ["C07"], ["C08"]]
			return send("register_team", registration)
		if s.year.practice_lineup.is_empty():
			var rival: bool = master.person(owner).group == "rival_player"
			var home: Array = [owner] if master.person(owner).group == "home_player" else ["C05"]
			var away: Array = [owner] if rival else ["C14"]
			if policy == "both_absent": away = ["C14"]
			if master.find("skill_runtime", "SK" + owner.substr(1)).kind == "doubles":
				home.append("C06")
				away.append("C15")
			return send("practice_lineup", {"home":home,"away":away})
		if master.annual.seniors.has(owner) and s.players[owner].activity != "active" and (owner in s.year.practice_lineup.home or owner in s.year.practice_lineup.away):
			return send("practice_lineup", {"home":["C05"],"away":["C14"]})
		if s.day == 200 and master.annual.seniors.has(owner) and s.year.students[owner].career != career_choice:
			return send("career", {"owner_id":owner,"choice":career_choice})
		if owner == "C25" and s.plan.night.is_empty():
			var actions: Array = []
			for slot in preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(s.day)], master):
				if slot == 0 and not Story.candidates(s, owner, master).is_empty(): actions.append("visit_"+owner)
				elif s.year.operation_stage < 8: actions.append("organization_work")
				elif s.year.analysis_stage < 6: actions.append("analysis_work")
				else: actions.append("coach" if slot == 0 else "rest")
			return send("plan_actions", {"actions":actions,"night":"prepare"})
		if s.plan.training.is_empty():
			var plan := State.training_plan()
			plan.primary = master.find("skill_runtime", "SK" + owner.substr(1)).task.get("training_menu", "TR_TACTICS")
			plan.secondary = "TR_REVIEW" if plan.primary != "TR_REVIEW" else "TR_BASIC"
			plan.intensity = "light"
			if policy == "both_absent" or s.players.C05.fatigue >= 60 or s.day in [5,104,227]:
				plan.primary = "TR_REST"
				plan.secondary = ""
			return send("plan_training", plan)
		if policy == "both_absent" and s.plan.night.is_empty():
			var actions: Array = []
			for slot in preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(s.day)], master):
				if slot == 0 and not Story.candidates(s, owner, master).is_empty(): actions.append("visit_" + owner)
				elif s.year.analysis_stage < 6: actions.append("analysis_work")
				else: actions.append("rest")
			return send("plan_actions", {"actions":actions, "night":"prepare"})
	if s.phase == "match" and master.person(owner).group != "rival_player" and Skill.unavailable(s, owner, master) == "": return send("skill", {"owner_id":owner})
	return super.step()
