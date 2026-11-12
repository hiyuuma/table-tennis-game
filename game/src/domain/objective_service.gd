extends RefCounted
## Evaluate evidence only. Team standings and relationship values are never P inputs.
const Progression = preload("res://src/domain/progression_service.gd")

static func metric_met(records: Array, rule: Dictionary) -> bool:
	var metric: String = rule.metric
	for entry in records:
		if entry.entry_status not in ["played","walkover"]: continue
		match metric:
			"wins":
				if entry.actual_wins >= rule.threshold: return true
			"games":
				if entry.entry_status == "played" and entry.get("games_won", 0) >= rule.threshold: return true
			"national_entry":
				if entry.get("stage") == "national" and entry.entry_status == "played": return true
			_:
				var rank := int(entry.get(metric, 0))
				if rank > 0 and rank <= rule.threshold: return true
	return false

static func evaluation(state: Dictionary, owner: String, master, period: String = "summer") -> Dictionary:
	var spec: Dictionary = master.find("objective_runtime", "RP" + owner.substr(1))
	var evidence: Array = []
	var p1 := false
	var p2 := false
	var cutoff := 152 if period == "summer" else 364
	if spec.kind == "competition":
		var records: Array = state.competition_records.duplicate()
		if period == "year": records.append_array(state.autumn_winter_records)
		for entry in records:
			if entry.owner_id != owner or entry.school_id != master.person(owner).school_id or entry.get("goal_series", entry.get("series_id")) != spec.series_id or not entry.official or entry.discipline != spec.discipline: continue
			evidence.append(entry.duplicate(true))
		p1 = metric_met(evidence, spec.p1)
		p2 = p1 and metric_met(evidence, spec.p2)
	elif spec.kind == "analysis":
		var verified := 0
		for report in state.year.analysis_reports:
			if report.owner_id == owner and report.submitted_day <= cutoff and report.verified and not report.verification.is_empty() and report.verification[0].day <= cutoff:
				verified += 1
				evidence.append(report.duplicate(true))
		var players := {}
		for entry in state.year.explanations:
			if entry.owner_id == owner and entry.day <= cutoff and entry.explained and entry.trial and entry.confirmed:
				players[entry.player_id] = true
				evidence.append(entry.duplicate(true))
		p1 = verified >= spec.verified_reports
		p2 = p1 and players.size() >= spec.explained_players
	else:
		var steps := {}
		for entry in state.year.operations:
			if entry.owner_id == owner and entry.day <= cutoff and not entry.cancelled:
				steps[entry.step] = true
				evidence.append(entry.duplicate(true))
		p1 = (spec.required_checks + ["delegated","handover"]).all(func(step): return steps.has(step))
		p2 = p1 and ["project","feedback","improvement"].all(func(step): return steps.has(step))
	return {"kind":master.find("result_profiles", spec.id).result_kind,"p1_met":p1,"p2_met":p1 and p2,"evidence":evidence}

static func finalize(state: Dictionary, master) -> void:
	if not state.year.final_results.is_empty(): return
	var personal := {}
	for owner in master.annual.evaluation_owners:
		var result := evaluation(state, owner, master, "year")
		personal[owner] = {"P":"P2" if result.p2_met else ("P1" if result.p1_met else "P0"),"profile_id":"RP" + owner.substr(1),"evidence":result.evidence,"summer_P":state.summer.personal[owner].P}
	state.year.final_results = {"date":"Y2-03-31","T":state.summer.T,"personal":personal,"school_results":state.year.school_results.duplicate(true),"autumn_school_results":state.year.seasonal_school_results.duplicate(true)}
