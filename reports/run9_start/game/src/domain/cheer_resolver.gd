extends RefCounted

static func unavailable(match_state: Dictionary, cheer_id: String, target: String, master) -> String:
	if match_state.is_empty() or match_state.phase != "between_points":
		return "声援は得点間に送れます。"
	if target != match_state.home_id:
		return "声援を送れるのは汐風の選手だけです。"
	if master.option("cheers", cheer_id).is_empty():
		return "この声援は未実装です。"
	if int(match_state.cp) < int(master.balance.cheer.normal_cost):
		return "CPが足りません。ゲーム終了で1回復します。"
	if int(match_state.point_index) < int(match_state.next_cheer_point):
		return "次の声援まであと%d得点です。" % (int(match_state.next_cheer_point) - int(match_state.point_index))
	if not match_state.active_cheer.is_empty():
		return "前の声援が有効です。"
	return ""

static func apply(match_state: Dictionary, cheer_id: String, target: String, master) -> String:
	var error := unavailable(match_state, cheer_id, target, master)
	if error != "":
		return error
	var effect: Dictionary = master.option("cheers", cheer_id).duplicate(true)
	effect["remaining"] = int(effect.duration)
	match_state.active_cheer = effect
	match_state.cp = int(match_state.cp) - int(master.balance.cheer.normal_cost)
	match_state.next_cheer_point = int(match_state.point_index) + int(master.balance.cheer.normal_cooldown_points)
	match_state.cheer_history.append({"id": cheer_id, "target": target, "point": match_state.point_index, "cp_after": match_state.cp})
	return ""

static func finish_point(match_state: Dictionary, game_finished: bool, master) -> void:
	if not match_state.active_cheer.is_empty():
		match_state.active_cheer.remaining = int(match_state.active_cheer.remaining) - 1
		if match_state.active_cheer.remaining <= 0:
			match_state.active_cheer = {}
	if game_finished:
		match_state.cp = mini(int(master.balance.cheer.max_cp), int(match_state.cp) + int(master.balance.cheer.cp_per_finished_game))

