extends RefCounted
const State = preload("res://src/domain/game_state.gd")
const Daily = preload("res://src/domain/daily_resolver.gd")
const Match = preload("res://src/domain/match_simulator.gd")
const Cheer = preload("res://src/domain/cheer_resolver.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
var master
var state: Dictionary

func _init(master_data, seed_value: int = 20261111) -> void:
	master = master_data
	state = State.create(master, seed_value)

func command(kind: String, payload: Dictionary = {}) -> Dictionary:
	return {"id": "%d:%d:%s" % [state.day, state.revision, kind], "day": state.day,
		"revision": state.revision, "kind": kind, "payload": payload.duplicate(true)}

func dispatch(cmd: Dictionary) -> Dictionary:
	if not cmd.get("id") is String or cmd.id == "" or not cmd.get("payload", {}) is Dictionary:
		return {"ok": false, "error": "コマンド形式が不正です。"}
	if state.processed_commands.has(cmd.id):
		return {"ok": true, "duplicate": true}
	if cmd.get("day", -1) != state.day or cmd.get("revision", -1) != state.revision:
		return {"ok": false, "error": "画面の状態が更新されています。選び直してください。"}
	# Atomic transaction: rejected commands never touch the accepted state or RNG.
	var original := state
	state = state.duplicate(true)
	var error := _apply(str(cmd.get("kind", "")), cmd.get("payload", {}))
	if error != "":
		state = original
		return {"ok": false, "error": error}
	state.processed_commands[cmd.id] = true
	state.revision = int(state.revision) + 1
	return {"ok": true, "duplicate": false}

func _apply(kind: String, payload: Dictionary) -> String:
	var planning_commands := ["plan_actions", "plan_training", "copy_plan", "reserve_week"]
	if kind in planning_commands and state.phase != "planning":
		return "計画を選べるのは朝です。"
	match kind:
		"plan_actions":
			if not payload.get("actions") is Array or not payload.get("night") is String:
				return "行動の形式が不正です。"
			var error := Daily.validate_actions(payload.actions, payload.night, master.tables.calendar[int(state.day)], master)
			if error != "": return error
			state.plan.actions = payload.actions.duplicate()
			state.plan.night = payload.night
		"plan_training":
			var error := Daily.validate_training(payload, master)
			if error != "": return error
			state.plan.training = payload.duplicate(true)
		"copy_plan":
			if state.last_plan.is_empty(): return "前日の計画はありません。"
			state.plan.training = state.last_plan.training.duplicate(true)
		"reserve_week":
			var error := Daily.validate_training(payload, master)
			if error != "": return error
			for index in range(int(state.day), mini(int(state.day) + 7, master.tables.calendar.size())):
				state.weekly_plans[str(index)] = payload.duplicate(true)
			state.plan.training = payload.duplicate(true)
		"resolve_day":
			if state.phase != "planning": return "この日は実行済みです。"
			return Daily.resolve(state, master)
		"next_day":
			if state.phase not in ["daily_result", "match_result"]: return "今日の記録を確認してから進めてください。"
			state.day = int(state.day) + 1
			state.plan = State.empty_plan()
			state.match = {}
			state.phase = "week_complete" if int(state.day) >= int(master.rules.playable_days) else "planning"
			if state.weekly_plans.has(str(state.day)):
				state.plan.training = state.weekly_plans[str(state.day)].duplicate(true)
		"start_match":
			if state.phase != "match_ready": return "練習試合の日ではありません。"
			for id in [master.rules.practice_home_id, master.rules.practice_away_id]:
				if state.players[id].activity != "active" or state.players[id].fatigue >= master.balance.recovery.activity_restriction_threshold:
					return "活動制限のため試合に出られません。欠場として記録できます。"
			state.match = Match.create(state, master)
			state.phase = "match"
		"absent_match":
			if state.phase != "match_ready": return "試合開始前のみ欠場できます。"
			var entry := practice_entry(master.rules.practice_home_id, "absent", "not_played", [])
			var error := Ledger.add_competition(state, entry, master)
			if error != "": return error
			state.phase = "daily_result"
		"point":
			if state.phase != "match": return "試合中ではありません。"
			var error := Match.point(state, master)
			if error != "": return error
			if state.match.phase == "finished":
				for side in range(2):
					var ids := [str(state.match.home_id), str(state.match.away_id)]
					var result := "win" if side == int(state.match.winner) else "loss"
					var entry := practice_entry(ids[side], "played", result, [ids[1 - side]])
					entry["games"] = state.match.games.duplicate()
					entry["completed_games"] = state.match.completed_games.duplicate(true)
					entry["cheer_history"] = state.match.cheer_history.duplicate(true)
					error = Ledger.add_competition(state, entry, master)
					if error != "": return error
				state.match.cp = 0
				state.phase = "match_result"
		"cheer":
			if state.phase != "match": return "試合中ではありません。"
			return Cheer.apply(state.match, str(payload.get("cheer_id", "")), str(payload.get("target", "")), master)
		"timeout":
			if state.phase != "match" or state.match.timeouts_left <= 0: return "タイムアウトは1対戦に1回です。"
			state.match.timeouts_left -= 1
		"replay_week":
			if state.phase != "week_complete": return "この操作は1週間終了後に使えます。"
			return "新規周回は保存画面から開始します。"
		_:
			return "未対応の操作です。"
	return ""

func practice_entry(owner: String, entry_status: String, outcome: String, opponents: Array) -> Dictionary:
	return {"id": "practice:%d:%s" % [state.day, owner], "event_id": "M1_EXCHANGE_0407", "owner_id": owner,
		"school_id": master.person(owner).school_id, "discipline": "singles", "entry_status": entry_status,
		"outcome": outcome, "opponent_ids": opponents, "actual_wins": 1 if outcome == "win" else 0,
		"official": false, "season": "practice"}
