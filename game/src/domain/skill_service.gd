extends RefCounted
const Progression = preload("res://src/domain/progression_service.gd")
const Rules = preload("res://src/domain/match_rules.gd")

static func unavailable(state: Dictionary, owner: String, master, ai: bool = false, ai_side: int = 1) -> String:
	var m: Dictionary = state.match
	var spec: Dictionary = master.find("skill_runtime", "SK" + owner.substr(1))
	if spec.is_empty() or not state.skills.get(owner, {}).get("learned", false): return "本人の奥義をまだ習得していません。"
	if m.is_empty() or m.phase != "between_points": return "奥義は得点間に使えます。"
	var side := ai_side if ai else 0
	var pair: Array = m.away_pair if side == 1 else m.home_pair
	if spec.kind == "support":
		if ai or owner != state.year.support_owner or not state.year.support_attending: return "同行している支援役を選んでください。"
		if owner == "C24" and not state.year.support_prepared: return "事前の分析・検証が必要です。"
		if owner == "C25" and not Progression.operations_prepared(state): return "事前の準備・分担・引継ぎが必要です。"

	else:
		if not ai and master.person(owner).school_id != "SCH_SHIOKAZE": return "他校の選手は所属校の判断で発動します。"
		if owner not in pair: return "操作できるのは汐風側の出場者です。"
		if master.competitor(state, owner).activity != "active": return "本人は活動できません。"
		if spec.kind != m.kind: return "この奥義は%s用です。" % ("ダブルス" if spec.kind == "doubles" else "シングルス")
	if m.skill_used.has(owner): return "本人の奥義は1対戦に1回です。"
	if spec.kind == "support" and m.support_used: return "この対戦の支援奥義は使用済みです。"
	if int(m.away_cp if side == 1 else m.cp) < spec.cost: return "奥義にはCP2が必要です。"
	var conditions: Dictionary = spec.conditions
	if m.point_index < conditions.get("observed_points", 0): return "観測した得点が足りません。"
	if conditions.get("receiver_only", false) and Rules.server(m, master.rules.match_rules) == side: return "相手のサーブを受ける場面で使えます。"
	if conditions.has("fatigue_max") and master.competitor(state, owner).fatigue > conditions.fatigue_max: return "疲労を抑えて準備を整えてください。"
	if conditions.get("after_lost_point", false) and (m.log.is_empty() or m.log.back().winner == side): return "失点後の立て直しで使えます。"
	if conditions.has("opponent_attack_min"):
		var opponent: String = m.away_id if side == 0 else m.home_id
		if master.competitor(state, opponent).attributes.drive < conditions.opponent_attack_min: return "強打する相手への対応に使う奥義です。"
	if conditions.get("game_interval", false) and (m.completed_games.is_empty() or m.points != [0,0]): return "ゲーム間の休息で使えます。"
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
	if spec.kind == "support" and owner == "C24":
		var away_serves := 0
		for line in m.log.slice(maxi(0, m.log.size() - 4)):
			if line.server == 1: away_serves += 1
		observation = "直近4得点では相手サーブが%d回。見た範囲を伝え、次の構えを確認する。" % away_serves
	if spec.kind == "support": m.support_used = true
	var recovery := {}
	if spec.has("recovery"):
		for id in pair_for_side(m, side):
			var player: Dictionary = master.competitor(state, id)
			var before: float = player.fatigue
			player.fatigue = maxf(0, before - spec.recovery.base_rest * (1.0 + spec.recovery.bonus_rate))
			recovery[id] = {"before":before,"after":player.fatigue,"base":spec.recovery.base_rest,"bonus":spec.recovery.base_rest * spec.recovery.bonus_rate}
	m.skill_used[owner] = true
	if side == 1: m.away_cp -= int(spec.cost)
	else: m.cp -= int(spec.cost)
	m.active_skills.append({"owner_id": owner, "id": spec.id, "side": side, "remaining": int(spec.duration), "bonuses": spec.bonuses.duplicate(true)})
	m.skill_history.append({"owner_id": owner, "id": spec.id, "side": side, "point": m.point_index, "cost": spec.cost,
		"observation": observation, "recovery": recovery, "observed_through": m.point_index, "pair": (m.away_pair if side == 1 else m.home_pair).duplicate()})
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

static func pair_for_side(m: Dictionary, side: int) -> Array:
	return m.home_pair if side == 0 else m.away_pair

static func ready(state: Dictionary, owner: String, master) -> bool:
	var spec: Dictionary = master.find("skill_runtime", "SK" + owner.substr(1))
	if spec.is_empty() or not state.relationships.has(owner): return false
	var relation: Dictionary = state.relationships[owner]
	if relation.bond < spec.bond or relation.trust < spec.trust or state.skills[owner].skill_task == "not_started": return false
	if state.players.has(owner) and state.players[owner].activity != "active": return false
	var task: Dictionary = spec.task
	if task.has("training_menu"):
		var counts: Dictionary = state.year.training_days if owner == "C05" else state.year.owner_training_days.get(owner, {})
		return counts.get(task.training_menu, 0) >= task.minimum_days
	if task.has("rival_training_days"): return state.year.rival_training_days >= task.rival_training_days
	if task.has("school_training_days"): return state.year.schools[master.person(owner).school_id].days >= task.school_training_days
	if task.has("verified_reports"): return state.year.analysis_reports.filter(func(r): return r.get("verified",false)).size() >= task.verified_reports
	if task.has("prepared_operations"): return Progression.operations_prepared(state)
	return false

static func learn(state: Dictionary, owner: String, master) -> String:
	if state.phase != "planning" or not ready(state, owner, master): return "絆60・信頼50と本人の奥義課題を満たし、朝に習得を確認してください。"
	if state.skills[owner].learned: return "この奥義は習得済みです。"
	state.skills[owner].learned = true
	state.skills[owner].skill_task = "completed"
	state.year.skill_learning_log.append({"day":state.day,"owner_id":owner,"source":"shared_task","school_id":master.person(owner).school_id})
	return ""
