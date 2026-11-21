extends RefCounted
const Codec = preload("res://src/domain/deterministic_json.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const State = preload("res://src/domain/game_state.gd")
const Daily = preload("res://src/domain/daily_resolver.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const M3 = preload("res://src/infrastructure/m3_state_validator.gd")
const M2 = preload("res://src/infrastructure/m2_state_validator.gd")

static func number(value, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= low and value <= high

static func integer(value, low: int, high: int) -> bool:
	return number(value, low, high) and float(value) == floor(float(value))

static func same_keys(a: Dictionary, b: Dictionary) -> bool:
	return a.size() == b.size() and a.keys().all(func(key): return b.has(key))

static func validate(data, master) -> String:
	if not data is Dictionary: return "保存データはオブジェクトである必要があります。"
	var s: Dictionary = data
	var template: Dictionary = State.create(master)
	if not same_keys(s, template): return "保存データの必須項目が不足、または未知の項目があります。"
	if s.save_schema_version != 4 or s.content_version != master.manifest.content_version or s.game_version != "0.4.0":
		return "保存版・コンテンツ版が異なります。元データは保持されます。"
	for key in template:
		if template[key] is Dictionary and not s[key] is Dictionary: return "辞書形式が不正です: " + key
		if template[key] is Array and not s[key] is Array: return "一覧形式が不正です: " + key
		if template[key] is String and not s[key] is String: return "文字列形式が不正です: " + key
	if not integer(s.day, 0, int(master.rules.playable_days)) or not integer(s.revision, 0, 1000000): return "日付・更新番号が範囲外です。"
	if s.phase not in ["planning", "daily_result", "match_ready", "match", "match_result", "event", "tournament_ready", "year_complete"]: return "処理段階が不正です。"
	if (s.phase == "year_complete") != (s.day == master.rules.playable_days): return "年度の終了状態が不整合です。"
	if s.game_year != ("Y2" if s.day >= 275 else "Y1"): return "ゲーム年度が不正です。"
	if not s.prepared_support is bool: return "準備状態が不正です。"
	if s.focus_character_id != "" and not template.relationships.has(s.focus_character_id): return "主対象IDが不正です。"
	if s.route_mode not in ["unselected", "romance", "friendship"]: return "系統が不正です。"
	if not same_keys(s.coach, template.coach): return "主人公の能力が不正です。"
	for value in s.coach.values():
		if not number(value, 0, 100): return "主人公の能力が範囲外です。"
	if not same_keys(s.players, template.players): return "選手IDが不正です。"
	for id in s.players:
		var p = s.players[id]
		if not p is Dictionary or not same_keys(p, template.players[id]): return "選手の形式が不正です。"
		if p.character_id != id or not p.attributes is Dictionary or not same_keys(p.attributes, template.players[id].attributes): return "選手・能力IDが不正です。"
		for value in p.attributes.values():
			if not number(value, 0, 100): return "能力が範囲外です。"
		if not number(p.fatigue, 0, 100) or p.condition not in master.rules.condition_factors or p.activity not in ["active", "restricted", "absent", "retired", "graduated"]: return "選手の状態が不正です。"
		if p.style_profile not in master.balance.match.style_weights: return "戦型が不正です。"
	if not same_keys(s.relationships, template.relationships) or not same_keys(s.skills, template.skills): return "対象・奥義所有者が不正です。"
	for id in s.relationships:
		var r = s.relationships[id]
		var skill = s.skills[id]
		if not r is Dictionary or not same_keys(r, template.relationships[id]): return "関係の形式が不正です。"
		for key in ["bond", "trust", "affection"]:
			if not number(r[key], 0, 100): return "関係値が範囲外です。"
		if r.growth_status not in ["not_started", "in_progress", "reached"] or r.romance_status not in ["not_confessed", "accepted", "declined", "reconsidering"] or r.friendship_status not in ["not_promised", "promised"]: return "人物課題・関係状態が不正です。"
		if not skill is Dictionary or not same_keys(skill, template.skills[id]) or skill.skill_id != "SK" + id.substr(1) or not skill.learned is bool or skill.skill_task not in ["not_started", "in_progress", "completed"]: return "本人固有奥義の状態が不正です。"
	for stream in [s.rng, s.visual_rng]:
		if stream.get("algorithm") != "park_miller_48271_v1" or not integer(stream.get("state"), 1, 2147483646) or not integer(stream.get("seed"), 1, 2147483646) or not integer(stream.get("position"), 0, 10000000): return "乱数状態が不正です。"
	if not same_keys(s.plan, template.plan) or not s.plan.actions is Array or not s.plan.night is String or not s.plan.training is Dictionary: return "朝の計画が不正です。"
	if not s.plan.actions.is_empty():
		var day: Dictionary = master.tables.calendar[mini(int(s.day), 364)]
		var error := Daily.validate_actions(s.plan.actions, s.plan.night, day, master)
		if error != "": return error
	if not s.plan.training.is_empty():
		var error := Daily.validate_training(s.plan.training, master)
		if error != "": return error
	if not s.last_plan.is_empty():
		if not same_keys(s.last_plan, template.plan) or not s.last_plan.actions is Array or not s.last_plan.night is String or not s.last_plan.training is Dictionary: return "前日の計画が不正です。"
		var error := Daily.validate_training(s.last_plan.training, master)
		if error != "": return error
	for value in s.processed_commands.values():
		if not value is bool or not value: return "処理済みコマンドが不正です。"
	for value in s.day_transactions.values():
		if not value is bool or not value: return "日次処理済みフラグが不正です。"
	for key in s.weekly_plans:
		if not str(key).is_valid_int() or int(key) not in range(365) or not s.weekly_plans[key] is Dictionary: return "週間予約が不正です。"
		var error := Daily.validate_training(s.weekly_plans[key], master)
		if error != "": return error
	if s.daily_history.size() != s.day_transactions.size() or s.daily_history.size() > int(master.rules.playable_days): return "日次履歴が不整合です。"
	for entry in s.daily_history:
		if not entry is Dictionary or not entry.get("growth") is Array or not s.day_transactions.has(entry.get("transaction_id", "")): return "日次履歴の形式が不正です。"
		if not integer(entry.get("day"), 0, 364) or not entry.get("actions") is Array or not entry.get("night") is String: return "日次の行動記録が不正です。"
		var calendar: Dictionary = master.tables.calendar[int(entry.day)]
		if entry.get("date") != calendar.id or entry.transaction_id != "daily:" + str(calendar.id): return "日次の日付が不整合です。"
		var action_error := Daily.validate_actions(entry.actions, entry.night, calendar, master)
		if action_error != "": return action_error
		if entry.growth.size() != 12: return "12人の成長記録が必要です。"
		for growth in entry.growth:
			if not growth is Dictionary or not growth.get("gains") is Dictionary or growth.get("character_id") not in master.home_ids(): return "成長履歴が不正です。"
			if not number(growth.get("before_fatigue"), 0, 100) or not number(growth.get("after_fatigue"), 0, 100) or not growth.get("resting") is bool: return "疲労履歴が不正です。"
			for value in growth.gains.values():
				if not number(value, 0, 100): return "能力成長の履歴が不正です。"
	for records in [s.practice_records, s.competition_records, s.autumn_winter_records]:
		for record in records:
			if not record is Dictionary: return "競技記録の形式が不正です。"
			var error := Ledger.validate_competition(record, master)
			if error != "": return error
	if not same_keys(s.summer, template.summer) or not s.summer.frozen is bool or not s.summer.team is Dictionary or not s.summer.frozen_date is String or not s.summer.personal is Dictionary or not same_keys(s.summer.personal, template.summer.personal): return "夏の記録が不正です。"
	if s.summer.T != null and s.summer.T not in ["T0", "T1", "T2", "T3"]: return "Tが範囲外です。"
	for id in s.summer.personal:
		var p = s.summer.personal[id]
		if not p is Dictionary or not p.get("evidence") is Array or p.get("profile_id") != "RP" + id.substr(1): return "本人の成果基準が不正です。"
		if p.get("P") != null and p.P not in ["P0", "P1", "P2"]: return "Pが範囲外です。"
		for entry in p.evidence:
			if not entry is Dictionary or entry.get("owner_id") != id: return "成果の所有者が不正です。"
			if master.person(id).group == "manager":
				if entry.get("kind") != "activity" or entry.has("actual_wins") or entry.has("opponent_ids"): return "マネージャーの競技成績は保存できません。"
			else:
				var error := Ledger.validate_competition(entry, master)
				if error != "": return error
	if s.summer.frozen:
		if s.summer.frozen_date != "Y1-08-31" or s.summer.T == null: return "夏の確定記録が不正です。"
		if not s.summer.evaluated_owners is Array or s.summer.evaluated_owners.is_empty(): return "成果判定の範囲がありません。"
		for owner in s.summer.evaluated_owners:
			if not s.summer.personal.has(owner) or s.summer.personal[owner].P == null: return "夏の本人結果が未判定です。"
	if not s.match.is_empty():
		var error := validate_match(s.match, master)
		if error != "": return error
	elif s.phase in ["match", "match_result"]: return "試合状態がありません。"
	var error := M2.validate(s, master)
	if error != "": return error
	error = validate_youth(s, template.youth, master)
	return error if error != "" else M3.validate(s, master)

static func validate_match(m: Dictionary, master) -> String:
	var required := ["id", "home_id", "away_id", "official", "kind", "phase", "points", "games", "completed_games", "first_server", "point_index", "winner", "cp", "next_cheer_point", "active_cheer", "timeouts_left", "cheer_history", "log"]
	if not required.all(func(key): return m.has(key)): return "試合の必須項目が不足しています。"
	if not m.id is String or not m.official is bool: return "試合ID・公式区分が不正です。"
	if master.person(m.home_id).get("group") != "home_player" or master.person(m.away_id).get("group") != "rival_player" or m.kind not in ["singles", "doubles"] or m.official != false: return "交流試合の参加者・種目が不正です。"
	if m.phase not in ["between_points", "finished"]: return "試合段階が不正です。"
	if not integer(m.first_server, 0, 1) or not integer(m.winner, -1, 1): return "サーバー・勝者が不正です。"
	for pair in [m.points, m.games]:
		if not pair is Array or pair.size() != 2 or not pair.all(func(v): return integer(v, 0, 10000)): return "得点の形式が不正です。"
	if not m.log is Array or not m.completed_games is Array or not m.cheer_history is Array or not m.active_cheer is Dictionary: return "試合履歴が不正です。"
	if not integer(m.point_index, 0, 10000) or m.log.size() != int(m.point_index) or not integer(m.cp, 0, int(master.balance.cheer.max_cp)) or not integer(m.timeouts_left, 0, 1) or not integer(m.next_cheer_point, 0, 10002): return "試合の資源・得点数が不正です。"
	if m.games.max() > 3 or m.completed_games.size() != int(m.games[0]) + int(m.games[1]): return "取得ゲーム数が不整合です。"
	if m.phase == "finished" and (m.games.max() != 3 or m.winner == -1 or int(m.games[int(m.winner)]) != 3): return "試合決着が不整合です。"
	if m.phase == "between_points" and (m.games.max() >= 3 or m.winner != -1): return "継続中の試合結果が不正です。"
	for pair in m.completed_games:
		if not pair is Array or pair.size() != 2 or not pair.all(func(v): return integer(v, 0, 10000)): return "ゲーム結果の形式が不正です。"
		if pair.max() < 11 or absi(int(pair[0]) - int(pair[1])) < 2: return "ゲーム決着が不正です。"
	for entry in m.log:
		if not entry is Dictionary or not entry.get("reason") is String or not entry.get("points_after") is Array or not integer(entry.get("winner"), 0, 1): return "得点ログが不正です。"
	if not m.active_cheer.is_empty():
		var effect: Dictionary = master.option("cheers", str(m.active_cheer.get("id", "")))
		if effect.is_empty() or not integer(m.active_cheer.get("remaining"), 1, int(effect.duration)) or m.active_cheer.get("bonuses") != effect.bonuses: return "声援効果が不正です。"
		for key in effect:
			if m.active_cheer.get(key) != effect[key]: return "声援の定義が不正です。"
	for cheer in m.cheer_history:
		if not cheer is Dictionary or not cheer.get("id") is String or master.option("cheers", cheer.id).is_empty() or cheer.get("target") != m.home_id or not integer(cheer.get("point"), 0, 10000): return "声援履歴が不正です。"
	return M2.validate_match(m, master)


static func validate_youth(s: Dictionary, template: Dictionary, master) -> String:
	var youth: Dictionary = s.youth
	var error := "青春記録が不整合です。"
	if not same_keys(youth, template): return error
	for key in template:
		if not youth[key] is Dictionary or not same_keys(youth[key], template[key]): return error
	for period in ["lover", "buddy"]:
		var romance: bool = period == "lover"
		var entry: Dictionary = youth[period]
		var owner = entry.owner_id
		var date_key := "accepted_day" if romance else "promised_day"
		if not owner is String or not entry.events_read is Array or not integer(entry[date_key], -1, int(s.day)): return error
		if owner != "":
			if owner != s.focus_character_id or not s.relationships.has(owner): return error
			if s.relationships[owner]["romance_status" if romance else "friendship_status"] != ("accepted" if romance else "promised"): return error
		elif entry[date_key] != -1 or not entry.events_read.is_empty(): return error
	if not youth.seasonal.read is Dictionary or not youth.seasonal.skipped_by_migration is Array: return error
	var migration: Dictionary = youth.migration
	if not migration.migrated is bool or not migration.original_sha256 is String: return error
	if migration.migrated:
		if migration.from_schema != 3 or migration.original_sha256.length() != 64 or not migration.original_sha256.is_valid_hex_number(false): return error
	elif migration.from_schema != 0 or migration.original_sha256 != "": return error
	var actual: Dictionary = youth.outing
	var rebuilt: Dictionary = template.outing
	if not actual.log is Array: return error
	var prior := -1
	var daily_outings := {}
	for record in s.daily_history:
		for action in record.actions:
			if action.begins_with("outing_"): daily_outings[int(record.day)] = action
	var rules: Dictionary = master.tables.youth_rules[0]
	var counts := {}
	for entry in actual.log:
		if not entry is Dictionary or not integer(entry.get("day"), 0, mini(int(s.day), 364)) or entry.day <= prior: return error
		var owner = entry.get("owner_id")
		var destination = entry.get("destination_id")
		if not owner is String or not destination is String or not rebuilt.count_by_owner.has(owner): return error
		var place: Dictionary = master.find("outing_destinations", destination)
		var day: Dictionary = master.tables.calendar[int(entry.day)]
		if not place.get("asset_ready", false) or entry.get("slots") != place.slots or day.major_slots != 2: return error
		if entry.get("mode") not in ["romance", "friendship"] or entry.get("pref") not in ["unknown", "match", "mismatch"]: return error
		if not entry.get("gain") is Dictionary or not entry.get("event_id") is String: return error
		for stat in Youth.STATS:
			if not number(entry.gain.get(stat), 0, rules.caps[stat]): return error
		if entry.mode == "friendship" and entry.gain.affection != 0: return error
		if daily_outings.get(int(entry.day)) != "outing_%s:%s" % [owner, destination]: return error
		if entry.event_id != "":
			var event: Dictionary = master.events.get(entry.event_id, {})
			if event.get("mode_scope") != entry.mode: return error
			match event.get("type"):
				"date":
					if event.owner_id != owner: return error
				"outing_scene":
					if event.destination_id != destination or master.find("outing_profiles", owner).get("group") not in place.groups: return error
				_: return error
		var key: String = owner + "|" + destination
		var previous: int = rebuilt.last_day_by_destination[key]
		if previous >= 0 and entry.day - previous < rules.limits.cooldown: return error
		for bucket in ["month:%s:%s" % [owner, day.month], "week:%s:%s" % [owner, entry.day - day.weekday]]:
			counts[bucket] = counts.get(bucket, 0) + 1
			if counts[bucket] > rules.limits[bucket.get_slice(":", 0)]: return error
		Youth.record(rebuilt, entry)
		prior = int(entry.day)
		if rebuilt.count_by_owner[owner] > rules.limits.year or rebuilt.count_by_destination[key] > Youth.destination_limit(place, rules): return error
		for stat in Youth.STATS:
			if rebuilt.gain_by_owner[owner][stat] > rules.caps[stat]: return error
	if daily_outings.size() != actual.log.size() or Codec.encode(actual) != Codec.encode(rebuilt): return error
	for id in youth.seasonal.read:
		if master.events.get(id, {}).get("type") != "seasonal" or s.story.completed.get(id, {}).get("day") != youth.seasonal.read[id]: return error
	for id in youth.seasonal.skipped_by_migration:
		if not migration.migrated or master.events.get(id, {}).get("type") != "seasonal" or s.story.completed.has(id): return error
	for period in ["lover", "buddy"]:
		var seen := {}
		for id in youth[period].events_read:
			var event: Dictionary = master.events.get(id, {})
			if seen.has(id) or event.get("type") != period or event.get("owner_id") != youth[period].owner_id or not s.story.completed.has(id): return error
			seen[id] = true
	return ""
