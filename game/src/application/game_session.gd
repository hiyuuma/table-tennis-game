extends RefCounted
const State = preload("res://src/domain/game_state.gd")
const Daily = preload("res://src/domain/daily_resolver.gd")
const Match = preload("res://src/domain/match_simulator.gd")
const Cheer = preload("res://src/domain/cheer_resolver.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const Tournament = preload("res://src/domain/tournament_service.gd")
const Progression = preload("res://src/domain/progression_service.gd")
const Profile = preload("res://src/domain/profile_service.gd")
var profile: Dictionary
var master
var state: Dictionary

func _init(master_data, seed_value: int = 20261111, viewing_profile: Dictionary = {}) -> void:
	master = master_data
	state = State.create(master, seed_value)
	profile = Profile.create(master) if viewing_profile.is_empty() else viewing_profile.duplicate(true)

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
	if cmd.kind in ["resolve_day", "advance_event", "skip_read", "learn_skill"]: Profile.collect(profile, state, master)
	return {"ok": true, "duplicate": false}

func _apply(kind: String, payload: Dictionary) -> String:
	var planning_commands := ["plan_actions", "plan_training", "copy_plan", "reserve_week"]
	if kind in planning_commands and state.phase != "planning":
		return "計画を選べるのは朝です。"
	match kind:
		"register_team": return Tournament.configure(state, "team", payload, master)
		"register_individual": return Tournament.configure(state, str(payload.get("kind", "")), payload, master)
		"substitute": return Tournament.substitute(state, str(payload.get("outgoing", "")), str(payload.get("incoming", "")), master)
		"advance_tournament": return Tournament.advance_teams(state, master)
		"career": return Progression.career(state, str(payload.get("owner_id", "")), str(payload.get("choice", "")), master)
		"start_skill_task":
			var owner: String = str(payload.get("owner_id", ""))
			if state.phase != "planning" or not state.skills.has(owner) or state.skills[owner].skill_task != "not_started": return "未着手の奥義課題を朝に選んでください。"
			state.skills[owner].skill_task = "in_progress"
		"learn_skill": return Skill.learn(state, str(payload.get("owner_id", "")), master)
		"skip_read":
			if state.phase != "event" or not Profile.can_skip(profile, state.story.active): return "未読の本文や選択肢はスキップできません。"
			var active: Dictionary = state.story.active.duplicate(true)
			while state.phase == "event" and state.story.active.event_id == active.event_id and state.story.active.stage == active.stage:
				var error := Story.advance(state, master)
				if error != "": return error
		"support_owner":
			if state.phase not in ["planning", "tournament_ready"] or payload.get("owner_id") not in ["C24", "C25"]: return "支援役は試合前に1名選んでください。"
			state.year.support_owner = payload.owner_id
		"practice_lineup":
			if state.phase not in ["planning", "match_ready"]: return "交流試合の出場者は開始前に選んでください。"
			if not payload.get("home") is Array or not payload.get("away") is Array or payload.home.size() not in [1,2] or payload.home.size() != payload.away.size(): return "交流試合は双方同じ人数で指定してください。"
			for side in ["home", "away"]:
				var used := {}
				for owner in payload[side]:
					if master.person(str(owner)).get("group") != ("home_player" if side == "home" else "rival_player") or used.has(owner): return "交流試合の出場者が不正です。"
					used[owner] = true
			state.year.practice_lineup = payload.duplicate(true)
		"select_route":
			return Story.select_route(state, str(payload.get("owner_id", "")), str(payload.get("mode", "")), master)
		"advance_event": return Story.advance(state, master)
		"choose_event": return Story.choose(state, str(payload.get("choice_id", "")), master)
		"defer_event":
			if state.phase != "event" or state.story.active.stage != "lines" or state.story.active.index != 0: return "会話の開始時に保留できます。"
			var id: String = state.story.active.event_id
			if master.events[id].type in ["ending", "date", "outing_scene", "seasonal", "lover", "buddy"]: return "年度の結末を読んでから進んでください。"
			state.pending_events.append(id)
			state.story.deferrals.append({"event_id": id, "day": state.day, "reason": "本人との会話を翌日へ保留"})
			state.story.active = {}
			state.phase = state.story.resume_phase
		"request_friendship":
			if state.phase != "planning" or state.route_mode != "romance" or Story.date(state, master) > master.annual.reconsider_deadline: return "友情の見直しは恋愛ルートの12月31日までです。"
			if state.relationships[state.focus_character_id].romance_status == "accepted": return "交際が成立した後は、友情への見直しは選べません。"
			if state.relationships[state.focus_character_id].trust < 50: return "見直しには信頼50と本人の同意が必要です。"
			state.story.flags[state.focus_character_id + "_reconsider_requested"] = true
		"personal_entry":
			if state.phase != "planning" or Story.date(state, master) >= master.annual.dates.singles or not payload.get("enter") is bool: return "個人戦の参加希望は5月19日までに選べます。"
			state.year.personal_entry = payload.enter
			if payload.enter and "C05" not in state.year.registrations.singles: state.year.registrations.singles.append("C05")
			if not payload.enter: state.year.registrations.singles.erase("C05")
		"support_attendance":
			if state.phase != "planning" or not payload.get("attend") is bool: return "同行は朝に決めます。"
			state.year.support_attending = payload.attend
		"skill":
			if state.phase != "match": return "試合中ではありません。"
			return Skill.apply(state, str(payload.get("owner_id", "")), master)
		"plan_actions":
			if not payload.get("actions") is Array or not payload.get("night") is String:
				return "行動の形式が不正です。"
			var actions: Array = payload.actions.duplicate()
			for index in actions.size():
				var action = actions[index]
				if action is String and action.begins_with("outing_") and not action.contains(":"):
					var destination = payload.get("outing_destination_id")
					if not destination is String: return "おでかけの行き先を選んでください。"
					actions[index] = action + ":" + destination
			var error := Daily.validate_actions(actions, payload.night, master.tables.calendar[int(state.day)], master, state)
			if error != "": return error
			state.plan.actions = actions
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
			state.phase = "year_complete" if int(state.day) >= int(master.rules.playable_days) else "planning"
			state.game_year = "Y2" if state.day >= 275 else "Y1"
			if state.weekly_plans.has(str(state.day)):
				state.plan.training = state.weekly_plans[str(state.day)].duplicate(true)
		"start_match":
			if state.phase != "match_ready": return "練習試合の日ではありません。"
			var lineup: Dictionary = state.year.practice_lineup
			if lineup.is_empty(): lineup = {"home":["C05","C10"],"away":["C14","C15"]} if Story.date(state, master) == master.annual.dates.doubles_exchange else {"home":[master.rules.practice_home_id],"away":[master.rules.practice_away_id]}
			for id in lineup.home + lineup.away:
				if state.players[id].activity != "active" or state.players[id].fatigue >= master.balance.recovery.activity_restriction_threshold:
					return "活動制限のため試合に出られません。欠場として記録できます。"
			state.match = Match.create_pairs(state, master, lineup.home, lineup.away)
			state.phase = "match"
		"absent_match":
			if state.phase != "match_ready": return "試合開始前のみ欠場できます。"
			var lineup: Dictionary = state.year.practice_lineup
			if lineup.is_empty(): lineup = {"home":["C05","C10"],"away":["C14","C15"]} if Story.date(state, master) == master.annual.dates.doubles_exchange else {"home":[master.rules.practice_home_id],"away":[master.rules.practice_away_id]}
			for owner in lineup.home + lineup.away:
				var unavailable: bool = state.players[owner].activity != "active" or state.players[owner].fatigue >= master.balance.recovery.activity_restriction_threshold
				var entry := practice_entry(owner, "absent" if unavailable or owner in lineup.home else "bench", "not_played", [])
				entry.discipline = "doubles" if lineup.home.size() == 2 else "singles"
				var error := Ledger.add_competition(state, entry, master)
				if error != "": return error
			state.phase = "daily_result"
			Story.begin_pending(state, master)
		"point":
			if state.phase != "match": return "試合中ではありません。"
			var error := Match.point(state, master)
			if error != "": return error
			if state.match.phase == "finished":
				for side in range(2):
					var pairs := [state.match.home_pair, state.match.away_pair]
					for owner in pairs[side]:
						var result := "win" if side == int(state.match.winner) else "loss"
						var entry := practice_entry(owner, "played", result, pairs[1 - side])
						entry.discipline = state.match.kind
						entry["games"] = state.match.games.duplicate()
						entry["completed_games"] = state.match.completed_games.duplicate(true)
						entry["cheer_history"] = state.match.cheer_history.duplicate(true)
						entry["skill_history"] = state.match.skill_history.duplicate(true)
						error = Ledger.add_competition(state, entry, master)
						if error != "": return error
				state.match.cp = 0
				state.phase = "match_result"
				Story.begin_pending(state, master)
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
	return {"id": "practice:%d:%s" % [state.day, owner], "event_id": "M1_EXCHANGE_0407" if state.day == 6 else "M2_EXCHANGE_" + Story.date(state, master).substr(3).replace("-", ""), "owner_id": owner,
		"school_id": master.person(owner).school_id, "discipline": "singles", "entry_status": entry_status,
		"outcome": outcome, "opponent_ids": opponents, "actual_wins": 1 if outcome == "win" else 0,
		"official": false, "season": "practice"}
