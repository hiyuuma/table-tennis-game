extends RefCounted
## Storage contract only. Full 24-person achievement evaluation belongs to M2.
## No M1 practice record is ever submitted to summer T/P.
const ENTRY_STATES := ["bench", "absent", "not_entered", "played", "withdrawn", "walkover"]

static func validate_competition(record: Dictionary, master) -> String:
	for field in ["id", "event_id", "owner_id", "school_id", "discipline", "entry_status", "outcome", "opponent_ids", "actual_wins", "official", "season"]:
		if not record.has(field):
			return "競技記録の項目不足: " + field
	for field in ["id", "event_id", "owner_id", "school_id", "discipline", "entry_status", "outcome", "season"]:
		if not record[field] is String or record[field] == "": return "競技記録のID・区分が不正です。"
	if not record.official is bool: return "公式戦の区分が不正です。"
	if record.discipline not in ["singles", "doubles"]:
		return "種目が不正です。"
	var person: Dictionary = master.person(record.owner_id)
	if person.is_empty() or person.group not in ["home_player", "rival_player"]:
		return "選手以外の競技成績は記録できません。"
	if person.school_id != record.school_id:
		return "所属校が一致しません。"
	if record.entry_status not in ENTRY_STATES or record.season not in ["summer", "autumn_winter", "practice"]:
		return "出場状態・期間が不正です。"
	if not record.opponent_ids is Array or not record.actual_wins is int and not record.actual_wins is float:
		return "対戦履歴が不正です。"
	if record.actual_wins < 0 or record.actual_wins > record.opponent_ids.size() or float(record.actual_wins) != floor(float(record.actual_wins)):
		return "実戦勝利数が対戦履歴と一致しません。"
	if record.entry_status in ["bench", "absent", "not_entered"]:
		if record.actual_wins != 0 or not record.opponent_ids.is_empty() or record.outcome != "not_played":
			return "出場していない試合の勝敗は記録できません。"
	if record.entry_status == "walkover" and (record.actual_wins != 0 or not record.opponent_ids.is_empty() or record.outcome not in ["walkover_win", "walkover_loss"]):
		return "不戦を実戦の勝敗にできません。"
	if record.entry_status == "played" and (record.opponent_ids.is_empty() or record.outcome not in ["win", "loss", "eliminated"]):
		return "実戦の対戦相手と結果が必要です。"
	if record.entry_status == "withdrawn" and record.outcome != "withdrawn":
		return "棄権を通常の敗戦にできません。"
	for id in record.opponent_ids:
		if not id is String or id == record.owner_id or (master.person(id).get("group", "") not in ["home_player", "rival_player"] and master.find("support_players", id).is_empty()):
			return "対戦相手が不正です。"
	if record.season == "practice" and record.official:
		return "練習試合は公式戦に加算できません。"
	return ""

static func add_competition(state: Dictionary, record: Dictionary, master) -> String:
	var error := validate_competition(record, master)
	if error != "":
		return error
	var target: Array = state.practice_records if record.season == "practice" else state.competition_records
	if record.season == "autumn_winter":
		target = state.autumn_winter_records
	for existing in target:
		if existing.id == record.id:
			return "記録済みです。"
	if record.season == "summer" and state.summer.frozen:
		return "夏の記録は確定済みです。"
	target.append(record.duplicate(true))
	return ""

static func record_team_summary(state: Dictionary, summary: Dictionary) -> String:
	if state.summer.frozen:
		return "夏の結果は固定済みです。"
	if summary.get("school_id") != "SCH_SHIOKAZE" or summary.get("discipline") != "team":
		return "Tは汐風の団体成績です。"
	if summary.get("entry_status") not in ENTRY_STATES:
		return "出場状態が不正です。"
	if not summary.get("evidence_ids") is Array:
		return "結果の根拠が必要です。"
	var t := "T0"
	if summary.get("national_champion", false):
		if not summary.get("national_qualified", false) or summary.evidence_ids.is_empty() or summary.entry_status != "played":
			return "全国優勝の根拠が不整合です。"
		t = "T3"
	elif summary.get("national_qualified", false):
		if summary.evidence_ids.is_empty():
			return "全国出場の根拠が必要です。"
		t = "T2"
	elif int(summary.get("prefecture_rank", 0)) in range(1, 9):
		if summary.evidence_ids.is_empty():
			return "県順位の根拠が必要です。"
		t = "T1"
	if summary.entry_status in ["bench", "absent", "not_entered"] and t != "T0":
		return "未出場の大会成績は作れません。"
	state.summer.team = summary.duplicate(true)
	state.summer.T = t
	return ""

static func record_personal_evaluation(state: Dictionary, owner: String, evaluation: Dictionary, master) -> String:
	# Receives a future objective evaluator's evidence. Never infers P from T.
	if state.summer.frozen or not state.summer.personal.has(owner):
		return "夏の結果は固定済み、または対象が不正です。"
	var profile: Dictionary = master.find("result_profiles", "RP" + owner.substr(1))
	if evaluation.get("kind") != profile.result_kind:
		return "競技成果と活動成果を置き換えることはできません。"
	if not evaluation.get("p1_met") is bool or not evaluation.get("p2_met") is bool or not evaluation.get("evidence") is Array:
		return "成果判定の形式が不正です。"
	if evaluation.p2_met and not evaluation.p1_met:
		return "P2はP1の達成が必要です。"
	if evaluation.p1_met and evaluation.evidence.is_empty():
		return "成果の根拠が必要です。"
	for entry in evaluation.evidence:
		if not entry is Dictionary:
			return "成果の根拠が不正です。"
		if profile.result_kind == "player_competition":
			var error := validate_competition(entry, master)
			if error != "" or entry.get("owner_id") != owner or not entry.get("official", false) or entry.get("season") != "summer":
				return "本人の夏季公式記録が必要です。"
		else:
			if entry.get("owner_id") != owner or entry.has("actual_wins") or entry.has("opponent_ids") or entry.get("kind") != "activity":
				return "マネージャー本人の活動記録が必要です。"
	var p := "P2" if evaluation.p2_met else ("P1" if evaluation.p1_met else "P0")
	state.summer.personal[owner] = {"P": p, "profile_id": profile.id, "evidence": evaluation.evidence.duplicate(true)}
	return ""

static func freeze_summer(state: Dictionary, date_id: String, owners: Array = []) -> String:
	if date_id != "Y1-08-31" or state.summer.frozen:
		return "夏の結果は8月31日に一度だけ固定します。"
	if state.summer.T == null:
		return "団体結果が未判定です。"
	var scope: Array = state.summer.personal.keys() if owners.is_empty() else owners
	for owner in scope:
		if state.summer.personal[owner].P == null:
			return "本人の成果が未判定です: " + str(owner)
	state.summer.frozen = true
	state.summer.frozen_date = date_id
	state.summer.evaluated_owners = scope.duplicate()
	return ""

