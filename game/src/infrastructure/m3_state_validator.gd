extends RefCounted
const Tournament = preload("res://src/domain/tournament_service.gd")
const Rng = preload("res://src/domain/seeded_rng.gd")

static func integer(value, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high and float(value) == floor(float(value))

static func validate(s: Dictionary, master) -> String:
	var y: Dictionary = s.year
	for field in ["schools","students","owner_training_days","final_results","registrations","practice_lineup","goal_series"]:
		if not y.get(field) is Dictionary: return "年間状態の辞書が不正です: " + field
	for field in ["operations","skill_learning_log","regional_results","seasonal_school_results","registration_log"]:
		if not y.get(field) is Array: return "年間状態の一覧が不正です: " + field
	if not integer(y.get("operation_stage"),0,8) or y.operation_stage != y.operations.size() or y.get("support_owner") not in ["C24","C25"]: return "運営・支援の状態が不正です。"
	if y.schools.size() != 6 or y.students.size() != 4: return "学校・卒業対象者の数が不正です。"
	for spec in master.annual.schools:
		var school = y.schools.get(spec.id)
		if not school is Dictionary or not integer(school.get("days"),0,365) or not school.get("training_days") is Dictionary or not school.get("log") is Array or not school.get("result_ids") is Array or not school.get("rng") is Dictionary: return "学校の年間状態が不正です。"
		var rng: Dictionary = school.rng
		if rng.get("algorithm") != "park_miller_48271_v1" or not integer(rng.get("state"),1,2147483646) or not integer(rng.get("seed"),1,2147483646) or not integer(rng.get("position"),0,10000000): return "学校の乱数状態が不正です。"
		for menu in school.training_days:
			if master.menu(menu).is_empty() or not integer(school.training_days[menu],0,365): return "学校の練習記録が不正です。"
	for owner in y.owner_training_days:
		if owner not in master.home_ids() or not y.owner_training_days[owner] is Dictionary: return "本人の練習記録が不正です。"
		for menu in y.owner_training_days[owner]:
			if master.menu(menu).is_empty() or not integer(y.owner_training_days[owner][menu],0,365): return "本人の練習日数が不正です。"
	for owner in master.annual.seniors:
		var student = y.students.get(owner)
		if not student is Dictionary or student.get("status") not in ["active","retired","graduated"] or student.get("career") not in ["undecided","study","competition","work"] or student.get("career_stage") not in ["not_started","considering","planned","confirmed"] or student.get("interaction") not in ["club","consultation","remote"] or not student.get("history") is Array: return "引退・進路・卒業の状態が不正です。"
		if student.status in ["retired","graduated"] and s.players[owner].activity != student.status: return "卒業状態と活動状態が一致しません。"
	for entry in y.operations:
		if not entry is Dictionary or entry.get("owner_id") != "C25" or entry.get("kind") != "activity" or not integer(entry.get("day"),0,mini(364,int(s.day))) or not s.day_transactions.has(entry.get("transaction_id","")) or entry.get("step") not in ["equipment","schedule","contacts","delegated","handover","project","feedback","improvement"] or not entry.get("cancelled") is bool or entry.has("actual_wins") or entry.has("opponent_ids"): return "ほのかの職務成果が不正です。"
	if y.goal_series.size() != 24: return "本人の対象種目が不足しています。"
	for spec in master.tables.objective_runtime:
		if y.goal_series.get(spec.owner_id) != spec.get("series_id", ""): return "本人の対象種目が一致しません。"
	var seen := {}
	for entry in y.operations:
		if seen.has(entry.step): return "職務成果が重複しています。"
		seen[entry.step] = true
	if not y.registrations.get("team") is Dictionary or not y.registrations.team.get("manual") is bool: return "団体登録がありません。"
	var error := Tournament.validate_order(y.registrations.team,master)
	if error != "": return error
	for kind in ["singles","open","doubles"]:
		if not y.registrations.get(kind) is Array: return "個人種目の登録が不正です。"
		seen = {}
		for entry in y.registrations[kind]:
			if kind == "doubles" and (not entry is Array or entry.size() != 2): return "ダブルスの登録が不正です。"
			var pair: Array = entry if entry is Array else [entry]
			if kind != "doubles" and entry is Array: return "個人登録の形式が不正です。"
			for id in pair:
				if id not in master.home_ids() or seen.has(id): return "個人登録に重複・他校があります。"
				seen[id] = true
	if (s.phase == "tournament_ready") != (not s.tournament.is_empty()): return "団体大会の処理段階が不整合です。"
	if not s.tournament.is_empty():
		var t: Dictionary = s.tournament
		if not t.get("entrants") is Array or t.entrants.size() not in [2,4,8,16,32] or not t.get("matches") is Array or not t.get("ranks") is Dictionary or not t.get("national") is bool or not t.get("autumn") is bool or t.get("champion") != "": return "進行中の団体大会が不正です。"
		seen = {}
		for id in t.entrants:
			if not id is String or not t.ranks.has(id) or seen.has(id) or (master.find("schools",id).is_empty() and Tournament.roster(id,s,master).any(func(p): return master.competitor(s,p).is_empty())): return "団体大会の出場校が不正です。"
			seen[id] = true
	for results in [y.regional_results,y.seasonal_school_results]:
		for result in results:
			if not result is Dictionary or not result.get("ranks") is Dictionary or not result.get("matches") is Array or result.ranks.get(result.get("champion","")) != 1: return "地域・秋冬の団体成績が不正です。"
	if not y.final_results.is_empty():
		if y.final_results.get("date") != "Y2-03-31" or s.day < 364 or y.final_results.get("T") != s.summer.T or not y.final_results.get("personal") is Dictionary or y.final_results.personal.size() != 24: return "年度末の評価が不正です。"
		for owner in master.annual.evaluation_owners:
			var result = y.final_results.personal.get(owner)
			if not result is Dictionary or result.get("P") not in ["P0","P1","P2"] or result.get("profile_id") != "RP" + owner.substr(1) or result.get("summer_P") != s.summer.personal[owner].P or not result.get("evidence") is Array: return "年度末の本人評価が不正です。"
	return ""
