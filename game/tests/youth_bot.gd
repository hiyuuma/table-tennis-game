extends "res://tests/m4_bot.gd"

const Youth = preload("res://src/domain/youth_service.gd")
var use_outings := true
var visits := ["D01", "D03", "D05", "D02", "D04"]
var preview_mismatch := false
var swap_policy := ""
var swapped := false

func step() -> bool:
	var s: Dictionary = session.state
	if swap_policy != "":
		if s.phase == "match": return send("point")
		if s.phase == "planning" and s.plan.night.is_empty():
			var day: Dictionary = master.tables.calendar[int(s.day)]
			var actions: Array = []
			var available_slots := Youth.slots(day, master)
			if available_slots > 0: actions.append("visit_C05")
			if available_slots > 1: actions.append("rest")
			if not swapped and available_slots == 2 and day.id >= "Y1-05-16":
				var preview := Youth.preview(s, "C05", "D01", master)
				if preview.error == "":
					swapped = true
					if swap_policy != "visit": actions[0] = "outing_C05:D01"
			return send("plan_actions", {"actions": actions, "night": "prepare"})
		return super.step()
	if use_outings and s.phase == "planning" and s.plan.night.is_empty() and s.focus_character_id == "C05":
		var count: int = s.youth.outing.count_by_owner.C05
		var today := Story.date(s, master)
		if count == 0 and today >= "Y1-05-16" or (count >= 1 and today >= "Y1-09-19" and today <= "Y1-10-16"):
			if count < visits.size():
				var destination: String = visits[count]
				var result := Youth.preview(s, "C05", destination, master)
				if result.error == "":
					return send("plan_actions", {"actions": ["outing_C05", "visit_C05"], "outing_destination_id": destination, "night": "prepare"})
	if s.phase == "planning" and s.plan.training.size() > 0 and not s.plan.night.is_empty():
		for action in s.plan.actions:
			if not action.begins_with("outing_"): continue
			var result := Youth.preview(s, "C05", action.get_slice(":", 1), master)
			var sent := super.step()
			var log: Array = session.state.youth.outing.log
			if log.is_empty() or log.back().gain != result.get("gain", {}): preview_mismatch = true
			return sent
	return super.step()
