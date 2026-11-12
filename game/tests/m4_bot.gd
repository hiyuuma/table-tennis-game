extends "res://tests/calendar_bot.gd"
## M4 route play uses the same public commands as M2. No injected conditions.
var career_choice := "undecided"

func step() -> bool:
	var s: Dictionary = session.state
	if s.phase == "planning":
		if s.year.practice_lineup.is_empty(): return send("practice_lineup", {"home":[owner],"away":["C14"]})
		if master.annual.seniors.has(owner) and s.players[owner].activity != "active" and s.year.practice_lineup.home == [owner]:
			return send("practice_lineup", {"home":["C05"],"away":["C14"]})
		if s.day == 200 and master.annual.seniors.has(owner) and s.year.students[owner].career != career_choice:
			return send("career", {"owner_id":owner,"choice":career_choice})
		if s.plan.training.is_empty():
			var plan := State.training_plan()
			plan.primary = master.find("skill_runtime", "SK" + owner.substr(1)).task.training_menu
			plan.secondary = "TR_REVIEW" if plan.primary != "TR_REVIEW" else "TR_BASIC"
			plan.intensity = "light"
			if s.players.C05.fatigue >= 60 or s.day in [5,104,227]:
				plan.primary = "TR_REST"
				plan.secondary = ""
			return send("plan_training", plan)
	if s.phase == "match" and Skill.unavailable(s, owner, master) == "": return send("skill", {"owner_id":owner})
	return super.step()
