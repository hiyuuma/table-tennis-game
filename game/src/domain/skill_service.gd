extends RefCounted
const Rules = preload("res://src/domain/match_rules.gd")

static func unavailable(state: Dictionary, owner: String, master, ai: bool = false, ai_side: int = 1) -> String:
	var m: Dictionary = state.match
	var spec: Dictionary = master.find("skill_runtime", "SK" + owner.substr(1))
	if spec.is_empty() or not state.skills.get(owner, {}).get("learned", false): return "本人の奥義をまだ習得していません。"
	if m.is_empty() or m.phase != "between_points": return "奥義は得点間に使えます。"
	var side := ai_side if ai else 0
	var pair: Array = m.away_pair if side == 1 else m.home_pair
	if spec.kind == "support":
		if ai or owner != "C24" or not state.year.support_attending: return "同行している支援役を選んでください。"
		if not state.year.support_prepared: return "事前の分析・検証が必要です。"
		if m.point_index < spec.conditions.observed_points: return "4得点を観測すると使えます。"
	else:
		if not ai and master.person(owner).school_id != "SCH_SHIOKAZE": return "他校の選手は所属校の判断で発動します。"
		if owner not in pair: return "操作できるのは汐風側の出場者です。"
		if master.competitor(state, owner).activity != "active": return "本人は活動できません。"
		if spec.kind != m.kind: return "この奥義は%s用です。" % ("ダブルス" if spec.kind == "doubles" else "シングルス")
	if m.skill_used.has(owner): return "本人の奥義は1対戦に1回です。"
	if spec.kind == "support" and m.support_used: return "この対戦の支援奥義は使用済みです。"
	if int(m.away_cp if side == 1 else m.cp) < spec.cost: return "奥義にはCP2が必要です。"
	if spec.conditions.get("server_only", false) and Rules.server(m, master.rules.match_rules) != side: return "自分のサーブから先手を取る場面で使えます。"
	if spec.kind == "doubles":
		if m.coordination[side] < spec.conditions.minimum_coordination or not m.agreed[side]: return "現在の相棒との連携50と事前合意が必要です。"
	return ""

static func apply(state: Dictionary, owner: String, master, ai: bool = false, ai_side: int = 1) -> String:
	var error := unavailable(state, owner, master, ai, ai_side)
	if error != "": return error
	var m: Dictionary = state.match
	var spec: Dictionary = master.find("skill_runtime", "SK" + owner.substr(1))
	var side := ai_side if ai else 0
	var observation := ""
	if spec.kind == "support":
		var away_serves := 0
		for line in m.log.slice(maxi(0, m.log.size() - 4)):
			if line.server == 1: away_serves += 1
		observation = "直近4得点では相手サーブが%d回。見た範囲を伝え、次の構えを確認する。" % away_serves
		m.support_used = true
	m.skill_used[owner] = true
	if side == 1: m.away_cp -= int(spec.cost)
	else: m.cp -= int(spec.cost)
	m.active_skills.append({"owner_id": owner, "id": spec.id, "side": side, "remaining": int(spec.duration), "bonuses": spec.bonuses.duplicate(true)})
	m.skill_history.append({"owner_id": owner, "id": spec.id, "side": side, "point": m.point_index, "cost": spec.cost,
		"observation": observation, "observed_through": m.point_index, "pair": (m.away_pair if side == 1 else m.home_pair).duplicate()})
	return ""

static func bonuses(m: Dictionary, side: int) -> Dictionary:
	var result: Dictionary = m.active_cheer.get("bonuses", {}).duplicate() if side == 0 else {}
	for effect in m.active_skills:
		if effect.side != side: continue
		for key in effect.bonuses: result[key] = result.get(key, 0.0) + effect.bonuses[key]
	return result

static func finish_point(m: Dictionary, game_finished: bool, master) -> void:
	for effect in m.active_skills: effect.remaining -= 1
	m.active_skills = m.active_skills.filter(func(e): return e.remaining > 0)
	if game_finished: m.away_cp = mini(int(master.balance.cheer.max_cp), int(m.away_cp) + 1)
