extends RefCounted
const Story = preload("res://src/domain/story_resolver.gd")

static func integer(value, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= low and value <= high and float(value) == floor(float(value))

static func validate(s: Dictionary, master) -> String:
	var yearly_error := validate_school_results(s.year)
	if yearly_error != "": return yearly_error
	var story: Dictionary = s.story
	for key in ["completed", "flags", "active", "ending"]:
		if not story.get(key) is Dictionary: return "物語の辞書が不正です: " + key
	for key in ["deferrals", "route_history"]:
		if not story.get(key) is Array: return "物語の履歴が不正です: " + key
	if not story.get("selection_closed") is bool or not story.get("ending_read") is bool: return "物語の確定状態が不正です。"
	if story.get("resume_phase") not in ["daily_result", "match_result"]: return "会話の復帰先が不正です。"
	if (s.phase == "event") != (not story.active.is_empty()): return "会話の処理段階が不整合です。"
	if (s.focus_character_id == "") != (s.route_mode == "unselected"): return "主対象と系統の組合せが不正です。"
	if s.focus_character_id != "" and s.focus_character_id not in master.annual.owners: return "この版で未制作の主対象です。"
	for key in story.flags:
		if not key is String or not story.flags[key] is bool: return "物語フラグが不正です。"
	for id in story.completed:
		if not master.events.has(id): return "既読イベントIDが不正です。"
		var record = story.completed[id]
		if not record is Dictionary or not integer(record.get("day"), 0, mini(int(s.day), 364)): return "既読の日付が不正です。"
		if record.get("date") != master.tables.calendar[int(record.day)].id or not record.get("choice_id") is String: return "既読記録が不正です。"
		if record.choice_id != "" and not master.events[id].choices.any(func(c): return c.choice_id == record.choice_id): return "既読の選択肢が不正です。"
	var pending := {}
	for id in s.pending_events:
		if not id is String or not master.events.has(id) or pending.has(id) or story.completed.has(id): return "保留イベントIDが不正です。"
		pending[id] = true
	if not story.active.is_empty():
		var active: Dictionary = story.active
		if not master.events.has(active.get("event_id", "")) or story.completed.has(active.event_id): return "会話のイベントIDが不正です。"
		var event: Dictionary = master.events[active.event_id]
		if active.get("stage") not in ["lines", "choices", "response"] or not active.get("lines") is Array or not active.get("choice_id") is String: return "会話段階が不正です。"
		var expected: Array = Story.rendered_lines(s, event, master)
		if active.stage == "response":
			var choices: Array = event.choices.filter(func(c): return c.choice_id == active.choice_id)
			if choices.size() != 1: return "会話の選択肢が不正です。"
			expected = choices[0].response_lines
		elif active.choice_id != "": return "選択前の会話に返答が記録されています。"
		if active.lines != expected or not integer(active.get("index"), 0, maxi(0, expected.size() - 1)): return "会話本文・位置が原稿と一致しません。"
	for entry in story.route_history:
		if not entry is Dictionary or entry.get("owner") != s.focus_character_id or entry.get("mode") not in ["romance", "friendship"] or not integer(entry.get("day"), 30, 274): return "ルート選択履歴が不正です。"
	if not story.ending.is_empty():
		var ending: Dictionary = story.ending
		if not master.events.has(ending.get("event_id", "")): return "結末IDが不正です。"
		var event: Dictionary = master.events[ending.event_id]
		if event.type != "ending" or not story.completed.has(event.event_id) or not story.ending_read: return "結末の読了が不整合です。"
		var p: String = str(s.summer.personal[event.owner_id].P) if event.owner_id != "" else "none"
		if ending.get("id") != "%s_%s_%s" % [event.ending_id, s.summer.T, p] or ending.get("owner_id") != event.owner_id or ending.get("mode") != s.route_mode or ending.get("T") != s.summer.T or ending.get("P") != p or ending.get("success") != event.success: return "結末の判定値が不整合です。"
	elif story.ending_read: return "結末本文がありません。"
	var year: Dictionary = s.year
	for key in ["processed", "training_days"]:
		if not year.get(key) is Dictionary: return "年間記録の形式が不正です。"
	for key in ["school_results", "tournaments", "rival_log", "analysis_reports", "explanations"]:
		if not year.get(key) is Array: return "年間の一覧が不正です。"
	for key in ["support_prepared", "support_attending", "personal_entry"]:
		if not year.get(key) is bool: return "年間の設定が不正です。"
	if not integer(year.get("analysis_stage"), 0, 6) or not integer(year.get("rival_training_days"), 0, 365): return "年間進捗が範囲外です。"
	for key in year.training_days:
		if master.menu(key).is_empty() or not integer(year.training_days[key], 0, 365): return "練習履歴が不正です。"
	for report in year.analysis_reports:
		if not report is Dictionary or report.get("owner_id") != "C24" or report.get("kind") != "activity" or not integer(report.get("submitted_day"), 0, 364) or not report.get("verified") is bool or not report.get("verification") is Array: return "分析報告が不正です。"
		if report.has("actual_wins") or report.has("opponent_ids"): return "分析成果に競技成績は入れられません。"
		if report.verified and report.verification.is_empty(): return "報告の事後検証がありません。"
		for verification in report.verification:
			if not verification is Dictionary or not integer(verification.get("day"), int(report.submitted_day) + 1, mini(364, int(s.day))) or not s.day_transactions.has(verification.get("transaction_id", "")): return "事後検証の根拠が不正です。"
	for entry in year.explanations:
		if not entry is Dictionary or entry.get("owner_id") != "C24" or entry.get("kind") != "activity" or entry.get("player_id") not in master.home_ids() or entry.get("explained") != true or entry.get("trial") != true or entry.get("confirmed") != true or not s.day_transactions.has(entry.get("transaction_id", "")): return "選手への説明・試行・結果確認が不正です。"
	if year.school_results.size() > 1:
		var prefecture = year.school_results[0]
		var national = year.school_results[1]
		if not prefecture is Dictionary or not national is Dictionary or not national.get("ranks") is Dictionary: return "学校別大会が不正です。"
		if national.ranks.has("SCH_SHIOKAZE") and national.ranks.has("SCH_A"): return "同じ県代表1枠から両校は進めません。"
		if not national.ranks.has(prefecture.get("champion", "")): return "県代表が全国の記録にありません。"
	return ""

static func validate_school_results(year: Dictionary) -> String:
	if not year.get("school_results") is Array or year.school_results.size() > 2: return "学校別大会の一覧が不正です。"
	for result in year.school_results:
		if not result is Dictionary or not result.get("champion") is String or not result.get("ranks") is Dictionary or not result.get("matches") is Array: return "学校別大会の形式が不正です。"
		if not result.ranks.has(result.champion) or result.ranks[result.champion] != 1: return "学校別大会の優勝記録が不整合です。"
		if result.ranks.values().filter(func(rank): return rank == 1).size() != 1: return "同じ団体大会に複数の優勝校は記録できません。"
		for school in result.ranks:
			if not school is String or not integer(result.ranks[school], 1, 32): return "学校別順位が不正です。"
		for encounter in result.matches:
			if not encounter is Dictionary or not encounter.get("wins") is Array or encounter.wins.size() != 2 or not encounter.get("matches") is Array or not integer(encounter.get("unplayed"), 0, 2): return "団体対戦の記録が不正です。"
			for wins in encounter.wins:
				if not integer(wins, 0, 3): return "団体勝利数が不正です。"
			if encounter.wins.max() != 3 or encounter.matches.size() != encounter.wins[0] + encounter.wins[1] or encounter.matches.size() + encounter.unplayed != 5: return "団体3勝後の未実施記録が不整合です。"
	return ""

static func validate_match(m: Dictionary, master) -> String:
	for key in ["home_pair", "away_pair", "coordination", "agreed", "active_skills", "skill_history"]:
		if not m.get(key) is Array: return "奥義・ペアの形式が不正です。"
	if not m.get("skill_used") is Dictionary or not m.get("support_used") is bool or not integer(m.get("away_cp"), 0, 5): return "奥義の資源が不正です。"
	for side in range(2):
		var pair: Array = m.home_pair if side == 0 else m.away_pair
		if pair.size() != (2 if m.kind == "doubles" else 1): return "交流ペアの人数が不正です。"
		if pair.size() == 2 and pair[0] == pair[1]: return "交流ペアが重複しています。"
		for owner in pair:
			if master.person(str(owner)).get("group") != ("home_player" if side == 0 else "rival_player"): return "交流ペアの所属が不正です。"
	if m.home_id != m.home_pair[0] or m.away_id != m.away_pair[0]: return "交流ペアの先頭が不正です。"
	if m.coordination.size() != 2 or m.agreed.size() != 2: return "連携の形式が不正です。"
	for value in m.coordination:
		if not (value is int or value is float) or not is_finite(float(value)) or value < 0 or value > 100: return "連携が範囲外です。"
	for value in m.agreed:
		if not value is bool: return "事前合意が不正です。"
	for owner in m.skill_used:
		if owner not in m.home_pair + m.away_pair + ["C24", "C25"] or m.skill_used[owner] != true: return "奥義所有者が不正です。"
	for effect in m.active_skills:
		if not effect is Dictionary: return "奥義効果が不正です。"
		var spec: Dictionary = master.find("skill_runtime", str(effect.get("id", "")))
		if spec.is_empty() or effect.get("owner_id") != spec.owner_id or effect.get("bonuses") != spec.bonuses or not integer(effect.get("remaining"), 1, int(spec.duration)) or effect.get("side") != (1 if spec.owner_id in m.away_pair else 0): return "奥義の定義が不正です。"
	for entry in m.skill_history:
		if not entry is Dictionary or entry.get("owner_id") not in m.skill_used or not integer(entry.get("point"), 0, int(m.point_index)) or entry.get("id") != "SK" + str(entry.owner_id).substr(1) or entry.get("cost") != 2: return "奥義の使用履歴が不正です。"
	return ""
