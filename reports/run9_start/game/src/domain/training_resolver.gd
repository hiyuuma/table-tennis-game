extends RefCounted

static func resolve(player: Dictionary, plan: Dictionary, learning_bonus: float, master) -> Dictionary:
	var before: Dictionary = player.attributes.duplicate(true)
	var old_fatigue := float(player.fatigue)
	var restricted: bool = old_fatigue >= float(master.balance.recovery.activity_restriction_threshold) or player.activity != "active"
	var resting: bool = restricted or player.character_id in plan.rest_ids or plan.primary == "TR_REST"
	var base: Dictionary = master.balance.growth
	var intensity: Dictionary = master.balance.intensity[plan.intensity]
	var fatigue_delta := 0.0
	var entries: Array = [["TR_REST", 1.0]] if resting else [[plan.primary, 1.0], [plan.secondary, float(base.secondary_menu_multiplier)]]
	for pair in entries:
		if pair[0] == "":
			continue
		var menu: Dictionary = master.menu(pair[0])
		var multiplier := float(pair[1])
		var weights: Dictionary = menu.attribute_weights.duplicate(true)
		var focus: String = str(plan.focus.get(player.character_id, ""))
		# Focus redistributes the menu's finite weight; it never adds growth budget.
		if weights.has(focus):
			weights[focus] = float(weights[focus]) + 0.25
			for key in weights:
				weights[key] = float(weights[key]) / 1.25
		for key in weights:
			var freshness := maxf(float(base.freshness_floor), 1.0 - old_fatigue / float(base.freshness_fatigue_divisor))
			var learning := 1.0 + minf(float(base.learning_bonus_cap), learning_bonus)
			var gain := float(base.base_gain) * float(weights[key]) * float(intensity.growth) * freshness * learning * (1.0 - float(before[key]) / float(base.diminishing_divisor)) * multiplier
			player.attributes[key] = clampf(float(player.attributes[key]) + gain, 0.0, 100.0)
		# Rest recovery is independent of selected training intensity.
		fatigue_delta += float(menu.base_fatigue) * multiplier * (1.0 if menu.base_fatigue < 0 else float(intensity.fatigue))
	player.fatigue = clampf(old_fatigue + fatigue_delta - float(master.balance.recovery.overnight_fatigue_reduction), 0.0, 100.0)
	var gains := {}
	for key in before:
		gains[key] = float(player.attributes[key]) - float(before[key])
	return {"character_id": player.character_id, "gains": gains, "before_fatigue": old_fatigue,
		"after_fatigue": player.fatigue, "resting": resting, "restricted": restricted}

static func effective(player: Dictionary, master, bonuses: Dictionary = {}) -> Dictionary:
	var result := {}
	var fatigue_factor := maxf(float(master.balance.recovery.effective_attribute_floor_factor), 1.0 - float(player.fatigue) * float(master.balance.recovery.effective_attribute_fatigue_coefficient))
	var condition := float(master.rules.condition_factors[player.condition])
	for key in player.attributes:
		var bonus := minf(float(master.balance.cheer.same_attribute_bonus_cap_fraction), maxf(0.0, condition - 1.0) + float(bonuses.get(key, 0.0)))
		result[key] = clampf(float(player.attributes[key]) * fatigue_factor * (minf(1.0, condition) + bonus), 0.0, 120.0)
	return result

static func stability(attributes: Dictionary) -> float:
	return attributes.receive * 0.35 + attributes.adapt * 0.25 + attributes.focus * 0.20 + attributes.calm * 0.20
