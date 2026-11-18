extends RefCounted
const Youth = preload("res://src/domain/youth_service.gd")
const Progression = preload("res://src/domain/progression_service.gd")
const Tournament = preload("res://src/domain/tournament_service.gd")
const Rng = preload("res://src/domain/seeded_rng.gd")

static func create(master, seed_value: int = 20261111) -> Dictionary:
	var players := {}
	for initial in master.balance.player_initials:
		var entry: Dictionary = initial.duplicate(true)
		entry["activity"] = "active"
		players[initial.character_id] = entry
	var relations := {}
	var skills := {}
	var personal := {}
	for person in master.tables.characters:
		if not person.romance_target:
			continue
		relations[person.id] = {"bond": 0.0, "trust": 0.0, "affection": 0.0,
			"growth_status": "not_started", "romance_status": "not_confessed", "friendship_status": "not_promised"}
		skills[person.id] = {"skill_id": "SK" + person.id.substr(1), "skill_task": "not_started", "learned": false}
		personal[person.id] = {"P": null, "profile_id": "RP" + person.id.substr(1), "evidence": []}
	var year := {"processed": {}, "school_results": [], "tournaments": [], "rival_training_days": 0,
		"rival_log": [], "training_days": {}, "analysis_stage": 0, "analysis_reports": [], "explanations": [],
		"support_prepared": false, "support_attending": true, "personal_entry": true, "regional_results":[], "seasonal_school_results":[], "registrations":Tournament.default_registration(master), "registration_log":[], "practice_lineup":{}}
	year.merge(Progression.create(master, seed_value))
	return {"save_schema_version": 4, "content_version": master.manifest.content_version,
		"youth": Youth.create(master.annual.owners), "game_version": "0.4.0", "game_year": "Y1", "day": 0, "phase": "planning", "revision": 0,
		"coach": {"fatigue": 0.0, "coaching": 0.0, "observation": 0.0, "communication": 0.0, "organization": 0.0, "reflection": 0.0},
		"players": players, "relationships": relations, "skills": skills,
		"focus_character_id": "", "route_mode": "unselected", "prepared_support": false,
		"plan": empty_plan(), "last_plan": {}, "weekly_plans": {}, "daily_history": [], "day_transactions": {},
		"processed_commands": {}, "match": {}, "practice_records": [], "pending_events": [], "event_history": [],
		"summer": {"frozen": false, "frozen_date": "", "T": null, "team": {}, "personal": personal, "evaluated_owners": []},
		"competition_records": [], "activity_records": [], "autumn_winter_records": [],
		"story": {"completed": {}, "flags": {}, "active": {}, "resume_phase": "daily_result", "deferrals": [],
			"route_history": [], "selection_closed": false, "ending": {}, "ending_read": false},
		"year": year, "tournament": {},
		"rng": Rng.create(seed_value), "visual_rng": Rng.create(seed_value + 17)}

static func empty_plan() -> Dictionary:
	return {"actions": [], "night": "", "training": {}}

static func training_plan() -> Dictionary:
	return {"primary": "TR_BASIC", "secondary": "TR_REVIEW", "intensity": "normal", "rest_ids": [], "focus": {}}

