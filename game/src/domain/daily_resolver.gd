extends RefCounted
const Youth = preload("res://src/domain/youth_service.gd")
const Training = preload("res://src/domain/training_resolver.gd")
const Annual = preload("res://src/domain/annual_service.gd")

static func validate_actions(actions: Array, night: String, day: Dictionary, master, state: Dictionary = {}) -> String:
	var total := 0
	var outings := 0
	for id in actions:
		if not id is String: return "主人公行動が不正です。"
		if id.begins_with("outing_"):
			var parts: PackedStringArray = id.trim_prefix("outing_").split(":")
			if parts.size() != 2 or master.find("outing_profiles", parts[0]).is_empty(): return "おでかけの相手が不正です。"
			var place: Dictionary = master.find("outing_destinations", parts[1])
			if not place.get("asset_ready", false): return "行き先が不正です。"
			outings += 1
			if outings > int(master.tables.youth_rules[0].limits.day): return "おでかけは1日%d回までです。" % int(master.tables.youth_rules[0].limits.day)
			if not state.is_empty():
				var reason := Youth.unavailable(state, parts[0], parts[1], master)
				if reason != "": return reason
			total += int(place.slots)
		else:
			if master.option("actions", id).is_empty(): return "主人公行動が不正です。"
			total += 1
	var available := Youth.slots(day, master)
	if total != available and (not state.is_empty() or outings > 0 or total != int(day.major_slots)):
		return "この日の主要行動は%d枠です。" % available
	if master.option("night_actions", night).is_empty():
		return "夜の行動を選んでください。"
	return ""

static func validate_training(plan: Dictionary, master) -> String:
	if not plan.get("primary") is String or master.menu(plan.get("primary", "")).is_empty():
		return "主メニューを選んでください。"
	if not plan.get("secondary") is String or (plan.secondary != "" and master.menu(plan.secondary).is_empty()):
		return "補助メニューが不正です。"
	if plan.primary == plan.secondary or (plan.primary == "TR_REST" and plan.secondary != ""):
		return "休養日は補助なし、それ以外は主・補助を分けてください。"
	if not master.balance.intensity.has(plan.get("intensity", "")):
		return "負荷を選んでください。"
	if not plan.get("rest_ids") is Array or not plan.get("focus") is Dictionary:
		return "個別調整の形式が不正です。"
	for id in plan.rest_ids:
		if id not in master.home_ids():
			return "他校の練習計画は変更できません。"
	for id in plan.focus:
		if id not in master.home_ids() or plan.focus[id] not in master.balance.attribute_keys:
			return "個別重点の人物・能力が不正です。"
	return ""

static func resolve(state: Dictionary, master) -> String:
	var day: Dictionary = master.tables.calendar[int(state.day)]
	var transaction := "daily:" + str(day.id)
	if state.day_transactions.has(transaction):
		return "この日は実行済みです。"
	var error := validate_actions(state.plan.actions, state.plan.night, day, master, state)
	if error == "":
		error = validate_training(state.plan.training, master)
	if error != "":
		return error
	var bonus := float(master.rules.prepared_support_bonus) if state.prepared_support else 0.0
	var manager_bonus := 0.0
	if state.skills.C24.learned and state.year.support_prepared and "TR_REVIEW" in [state.plan.training.primary, state.plan.training.secondary]:
		manager_bonus = float(master.annual.manager_training_bonus)
		bonus += manager_bonus
	if "coach" in state.plan.actions:
		bonus += float(master.rules.coaching_bonus)
	var action_log: Array = []
	var outing_result := {}
	# Capture the offered gain before another action can change the day's relationship values.
	for id in state.plan.actions:
		if id.begins_with("outing_"):
			var parts: PackedStringArray = id.trim_prefix("outing_").split(":")
			outing_result = Youth.resolve(state, parts[0], parts[1], master)
			break
	for id in state.plan.actions:
		if id.begins_with("outing_"):
			state.coach.fatigue = minf(100.0, state.coach.fatigue + outing_result.fatigue)
			action_log.append(id)
			continue
		var action: Dictionary = master.option("actions", id)
		apply_action(state.coach, action)
		action_log.append(action.id)
		if id == "talk":
			# Same-day repeat cannot farm this one M1 interaction.
			var effect_id := transaction + ":C05:reflection"
			if effect_id not in state.event_history:
				state.relationships.C05.bond = minf(100.0, state.relationships.C05.bond + 2.0)
				state.relationships.C05.trust = minf(100.0, state.relationships.C05.trust + 1.0)
				state.event_history.append(effect_id)
	if day.id >= "Y1-09-01":
		for owner in master.annual.seniors:
			if state.players[owner].activity == "active": state.players[owner].activity = "retired"
	var growth: Array = []
	for id in master.home_ids():
		growth.append(Training.resolve(state.players[id], state.plan.training, bonus, master))
	apply_action(state.coach, master.option("night_actions", state.plan.night))
	state.prepared_support = state.plan.night == "prepare"
	state.coach.fatigue = maxf(0.0, state.coach.fatigue - float(master.balance.recovery.overnight_fatigue_reduction))
	state.daily_history.append({"transaction_id": transaction, "day": state.day, "date": day.id,
		"actions": action_log, "night": state.plan.night, "training": state.plan.training.duplicate(true), "growth": growth, "manager_bonus": manager_bonus})
	state.day_transactions[transaction] = true
	state.last_plan = state.plan.duplicate(true)
	state.phase = "match_ready" if day.practice else "daily_result"
	return Annual.after_training(state, master)

static func apply_action(coach: Dictionary, action: Dictionary) -> void:
	coach[action.stat] = minf(100.0, float(coach[action.stat]) + float(action.gain))
	coach.fatigue = clampf(float(coach.fatigue) + float(action.fatigue), 0.0, 100.0)

