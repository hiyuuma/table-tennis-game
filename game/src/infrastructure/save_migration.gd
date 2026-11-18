extends RefCounted
const Youth = preload("res://src/domain/youth_service.gd")
const RC1 := "9e74526013d080230ec523673fe95e8c8c2f9e572052bcc27886f67d688ab8d5"

static func convert(data: Dictionary, sha: String, master) -> Dictionary:
	var youth := Youth.create(master.annual.owners)
	var owner = data.get("focus_character_id")
	var day = data.get("day")
	if not owner is String or not (day is int or day is float) or day < 0 or day > 365:
		return {}
	if not data.get("relationships") is Dictionary or not data.get("story") is Dictionary or not data.story.get("completed") is Dictionary:
		return {}
	var relation = data.relationships.get(owner, {})
	if not relation is Dictionary: return {}
	for period in ["lover", "buddy"]:
		var romance: bool = period == "lover"
		var status: String = "romance_status" if romance else "friendship_status"
		if owner != "" and relation.get(status) == ("accepted" if romance else "promised"):
			var id := "EV_%s_%s_03" % [owner, "R" if romance else "F"]
			var completed = data.story.completed.get(id, {})
			if not completed is Dictionary: return {}
			youth[period].owner_id = owner
			youth[period]["accepted_day" if romance else "promised_day"] = completed.get("day", -1)
	var today: String = master.tables.calendar[mini(int(day), 364)].id
	for entry in master.tables.youth_calendar:
		if entry.kind == "seasonal" and (day == 365 or entry.start < today):
			youth.seasonal.skipped_by_migration.append(entry.id)
	youth.migration = {"from_schema": 3, "original_sha256": sha, "migrated": true}
	data.youth = youth
	data.save_schema_version = 4
	data.game_version = "0.4.0"
	data.content_version = master.manifest.content_version
	return data

static func backup(path: String, bytes: PackedByteArray) -> String:
	var target := path + ".v3.bak"
	var candidate := target
	var index := 0
	while FileAccess.file_exists(candidate):
		index += 1
		candidate = target + "." + str(index)
	var dst := FileAccess.open(candidate, FileAccess.WRITE)
	if dst == null: return ""
	dst.store_buffer(bytes)
	dst.flush()
	var error := dst.get_error()
	dst.close()
	if error != OK or FileAccess.get_file_as_bytes(candidate) != bytes: return ""
	return candidate
