extends "res://tests/m4_bot.gd"

const Youth = preload("res://src/domain/youth_service.gd")
var use_outings := true
var visits := ["D01", "D03", "D05", "D02", "D04"]
var preview_mismatch := false
var date_previews := {}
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
	if use_outings and s.phase == "planning" and s.plan.night.is_empty() and s.focus_character_id == owner:
		var count: int = s.youth.outing.count_by_owner[owner]
		var today := Story.date(s, master)
		var action := "outing_" + owner
		if count == 0 and today >= "Y1-05-16":
			var route := "R" if mode == "romance" else "F"
			var event: Dictionary = master.events.get("EV_%s_DATE_%s_01" % [owner, route], {})
			var destination: String = event.get("destination_id", "")
			if Youth.preview(s, owner, destination, master).error == "":
				return send("plan_actions", {"actions": [action, "visit_" + owner], "outing_destination_id": destination, "night": "prepare"})
		elif count >= 1 and count < visits.size() and today >= "Y1-09-19" and today <= "Y1-10-16":
			var group: String = master.find("outing_profiles", owner).group
			var destinations := [visits[count]] if owner == "C05" else (["D09"] if group == "distant" else ["D01", "D04"])
			for destination in destinations:
				if Youth.preview(s, owner, destination, master).error == "":
					return send("plan_actions", {"actions": [action, "visit_" + owner], "outing_destination_id": destination, "night": "prepare"})
	if s.phase == "planning" and s.plan.training.size() > 0 and not s.plan.night.is_empty():
		for action in s.plan.actions:
			if not action.begins_with("outing_"): continue
			var result := Youth.preview(s, owner, action.get_slice(":", 1), master)
			var event_id: String = result.get("event_id", "")
			if event_id != "":
				var relation: Dictionary = s.relationships[owner]
				date_previews[event_id] = {"preview": result.gain.duplicate(),
					"before": {"bond": relation.bond, "trust": relation.trust, "affection": relation.affection},
					"outing_total": s.youth.outing.gain_by_owner[owner].duplicate()}
			var sent := super.step()
			var log: Array = session.state.youth.outing.log
			if log.is_empty() or log.back().gain != result.get("gain", {}): preview_mismatch = true
			return sent
	return super.step()
