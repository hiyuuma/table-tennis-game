extends RefCounted
const Rng = preload("res://src/domain/seeded_rng.gd")
const Training = preload("res://src/domain/training_resolver.gd")
const Rules = preload("res://src/domain/match_rules.gd")
const Cheer = preload("res://src/domain/cheer_resolver.gd")
const Skill = preload("res://src/domain/skill_service.gd")

static func create(state: Dictionary, master) -> Dictionary:
	return {"id": "practice:" + str(state.day), "home_id": master.rules.practice_home_id,
		"away_id": master.rules.practice_away_id, "official": false, "kind": "singles",
		"phase": "between_points", "points": [0, 0], "games": [0, 0], "completed_games": [],
		"first_server": 0, "point_index": 0, "winner": -1,
		"cp": int(master.balance.cheer.starting_cp), "next_cheer_point": 0, "active_cheer": {},
		"timeouts_left": int(master.balance.cheer.timeout_per_match), "cheer_history": [], "log": [],
		"home_pair": [master.rules.practice_home_id], "away_pair": [master.rules.practice_away_id],
		"coordination": [50.0, 50.0], "agreed": [true, true], "away_cp": 3,
		"skill_used": {}, "active_skills": [], "skill_history": [], "support_used": false}

static func create_pairs(state: Dictionary, master, home: Array, away: Array) -> Dictionary:
	var m := create(state, master)
	m.home_id = home[0]
	m.away_id = away[0]
	m.home_pair = home.duplicate()
	m.away_pair = away.duplicate()
	m.kind = "doubles" if home.size() == 2 else "singles"
	for side in range(2):
		var pair: Array = home if side == 0 else away
		var school: String = master.person(pair[0]).get("school_id", "")
		var days: int = state.year.training_days.get("TR_DOUBLES", 0) * 2 if school == "SCH_SHIOKAZE" else state.year.schools.get(school, {}).get("days", 10)
		m.coordination[side] = minf(100, 40 + days)
	return m

static func pair_attributes(state: Dictionary, pair: Array, effects: Dictionary, master) -> Dictionary:
	var attributes: Dictionary = Training.effective(master.competitor(state, pair[0]), master, effects)
	if pair.size() == 2:
		var second: Dictionary = Training.effective(master.competitor(state, pair[1]), master, effects)
		for key in attributes: attributes[key] = (attributes[key] + second[key]) / 2.0
		# The weaker handover skill limits both players, even with strong averages.
		attributes.adapt = minf(attributes.adapt, minf(master.competitor(state, pair[0]).attributes.adapt, master.competitor(state, pair[1]).attributes.adapt))
	return attributes

static func weighted(attributes: Dictionary, weights: Dictionary) -> float:
	var value := 0.0
	for key in weights:
		value += float(attributes[key]) * float(weights[key])
	return value

static func point(state: Dictionary, master) -> String:
	var m: Dictionary = state.match
	if m.is_empty() or m.phase != "between_points":
		return "得点を計算できる場面ではありません。"
	for side in range(2):
		var pair: Array = m.home_pair if side == 0 else m.away_pair
		for owner in pair:
			if master.person(owner).get("group") == "rival_player" and Skill.unavailable(state, owner, master, true, side) == "": Skill.apply(state, owner, master, true, side)
	var home: Dictionary = master.competitor(state, m.home_id)
	var away: Dictionary = master.competitor(state, m.away_id)
	var attributes: Array = [pair_attributes(state, m.home_pair, Skill.bonuses(m, 0), master), pair_attributes(state, m.away_pair, Skill.bonuses(m, 1), master)]
	if m.kind == "doubles":
		for side in range(2):
			attributes[side].adapt *= 0.9 + float(m.coordination[side]) / 1000.0
	var serve_side := Rules.server(m, master.rules.match_rules)
	var scores: Array = []
	var competitors: Array = [home, away]
	for side in range(2):
		var phase_weights: Dictionary = master.rules.serve_weights if side == serve_side else master.rules.receive_weights
		var rally_weights: Dictionary = master.balance.match.style_weights[competitors[side].style_profile]
		scores.append(weighted(attributes[side], phase_weights) * float(master.balance.match.serve_phase_weight) + weighted(attributes[side], rally_weights) * float(master.balance.match.rally_phase_weight))
	var scaled := clampf((float(scores[0]) - float(scores[1])) / float(master.balance.match.logistic_scale), -60.0, 60.0)
	var probability := clampf(1.0 / (1.0 + exp(-scaled)), float(master.balance.match.point_probability_min), float(master.balance.match.point_probability_max))
	var rng_before: Dictionary = state.rng.duplicate(true)
	var roll := Rng.draw(state.rng)
	var winner := 0 if roll < probability else 1
	var point_before: Array = m.points.duplicate()
	var fatigue_before := [float(home.fatigue), float(away.fatigue)]
	var game_finished := Rules.award(m, winner, master.rules.match_rules)
	var extra := float(m.active_cheer.get("extra_fatigue", 0.0))
	home.fatigue = minf(100.0, home.fatigue + float(master.rules.point_fatigue) + extra)
	away.fatigue = minf(100.0, away.fatigue + float(master.rules.point_fatigue))
	if m.kind == "doubles":
		for id in [m.home_pair[1], m.away_pair[1]]:
			var partner: Dictionary = master.competitor(state, id)
			partner.fatigue = minf(100.0, partner.fatigue + float(master.rules.point_fatigue))
	m.point_index = int(m.point_index) + 1
	var reason := "サーブからの攻撃と戦型評価" if winner == serve_side else "レシーブからの展開と戦型評価"
	m.log.append({"point_index": m.point_index, "game_number": m.completed_games.size() if game_finished else m.completed_games.size() + 1,
		"server": serve_side, "winner": winner, "points_before": point_before,
		"points_after": m.completed_games.back().duplicate() if game_finished else m.points.duplicate(),
		"games_after": m.games.duplicate(), "game_finished": game_finished, "reason": reason,
		"scores": scores, "home_probability": probability, "roll": roll, "rng_before": rng_before,
		"rng_after": state.rng.duplicate(true), "fatigue_before": fatigue_before,
		"skill_ids": m.active_skills.map(func(e): return e.id),
		"hitting_order": [m.home_pair[0], m.away_pair[0], m.home_pair.back(), m.away_pair.back()] if m.kind == "doubles" else [m.home_id, m.away_id],
		"fatigue_after": [home.fatigue, away.fatigue], "cheer_id": m.active_cheer.get("id", "")})
	Cheer.finish_point(m, game_finished, master)
	Skill.finish_point(m, game_finished, master)
	return ""
