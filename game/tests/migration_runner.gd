extends SceneTree
const Master = preload("res://src/infrastructure/master_data.gd")
const YouthBot = preload("res://tests/youth_bot.gd")
const State = preload("res://src/domain/game_state.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const Migration = preload("res://src/infrastructure/save_migration.gd")
const LEGACY := ["youth", "save_schema_version", "game_version", "content_version"]

var failures: Array = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)
		printerr("MIGRATION FAIL: ", label)

func comparable(state: Dictionary) -> Dictionary:
	var result: Dictionary = state.duplicate()
	for key in LEGACY: result.erase(key)
	return result

func write(path: String, raw: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(raw)
	file.close()

func legacy_fixture_bot(master) -> YouthBot:
	var bot := YouthBot.new(master, "C05", "romance")
	# Exercise current commands with additions unavailable in schema 3 disabled.
	bot.use_outings = false
	var youth: Dictionary = bot.session.state.youth
	youth.migration = {"from_schema": 3, "original_sha256": "0".repeat(64), "migrated": true}
	for entry in master.tables.youth_calendar:
		if entry.kind == "seasonal": youth.seasonal.skipped_by_migration.append(entry.id)
	return bot

func run() -> void:
	var master := Master.new()
	if master.load_all() != "":
		quit(1)
		return
	var repo := Save.new(master, "user://run11-migration-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(repo.directory))
	var path := repo.slot_path("manual1")
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://../reports/run9_start/baseline.json"))
	var records := []
	for relative in source.prior_save_hashes:
		var original := "res://../" + str(relative)
		var raw := FileAccess.get_file_as_bytes(original)
		check(not raw.is_empty() and FileAccess.get_sha256(original) == source.prior_save_hashes[relative], relative + " original hash")
		records.append(run_case(repo, path, raw, relative))
	var bot := legacy_fixture_bot(master)
	for stage in ["event", "daily_result", "match"]:
		if not bot.until(func(state): return state.phase == stage):
			check(false, "fixture " + stage + " " + bot.error)
			continue
		records.append(run_case(repo, path, legacy_bytes(bot.session.state), "C05 synthetic " + stage))
		if stage == "event":
			var deferral_bot := legacy_fixture_bot(master)
			var reached := deferral_bot.until(func(state):
				var active: Dictionary = state.story.active
				return active.get("stage") == "lines" and active.get("index") == 0 and master.events[active.event_id].type == "common")
			check(reached, "fixture reaches a deferrable common scene")
			if reached:
				var deferred := deferral_bot.send("defer_event")
				var deferred_state: Dictionary = deferral_bot.session.state
				check(deferred and not deferred_state.story.deferrals.is_empty() and not deferred_state.pending_events.is_empty(), "fixture pending and deferral")
				if deferred: records.append(run_case(repo, path, legacy_bytes(deferred_state), "C05 synthetic pending and deferral"))
	var early := bot.until(func(state): return state.phase == "planning" and state.day == 199)
	check(early, "C05 October 17 fixture")
	if early:
		var event: Dictionary = master.events.EV_C05_R_03
		var eligible := preload("res://src/domain/story_resolver.gd").eligible(bot.session.state, event, master)
		check(eligible, "C05 October 17 confession condition")
		records.append(run_case(repo, path, legacy_bytes(bot.session.state), "C05 synthetic October 17"))
	var fresh = repo.unpack_numbers(JSON.parse_string(legacy_bytes(State.create(master)).get_string_from_utf8()))
	records.append(run_case(repo, path, Save.encode(fresh).to_utf8_buffer(), "C05 schema 3 synthetic opening"))
	for version in [2, 5, 3, 4, "4"]:
		var invalid: Dictionary = fresh.duplicate(true)
		invalid.save_schema_version = version
		invalid.content_version = "unsupported"
		var raw := Save.encode(invalid).to_utf8_buffer()
		write(path, raw)
		var result := repo.read("manual1")
		check(not result.ok and not result.get("error", "").is_empty() and FileAccess.get_file_as_bytes(path) == raw,
			"refuses version " + str(version) + " and retains bytes")
	var report := FileAccess.open("res://../reports/rc2/migration_runner.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"cases": records, "failures": failures}, "  ") + "\n")
	print("MIGRATION RESULT ", "PASS" if failures.is_empty() else "FAIL", " ", records.size(), " cases")
	quit(0 if failures.is_empty() else 1)

func legacy_bytes(state: Dictionary) -> PackedByteArray:
	var legacy := state.duplicate()
	legacy.erase("youth")
	legacy.save_schema_version = 3
	legacy.game_version = "0.3.0"
	legacy.content_version = Migration.RC1
	return Save.encode(legacy).to_utf8_buffer()

func run_case(repo, path: String, raw: PackedByteArray, label: String) -> Dictionary:
	repo.codec_error = false
	var legacy: Dictionary = repo.unpack_numbers(JSON.parse_string(raw.get_string_from_utf8()))
	write(path, raw)
	var current: Dictionary = repo.read("manual1")
	check(current.ok, label + " " + current.get("error", ""))
	if not current.ok: return {"source": label, "error": current.error}
	var state: Dictionary = current.state
	var sha: String = state.youth.migration.original_sha256
	var has_backup := false
	for name in DirAccess.get_files_at(repo.directory):
		if name.begins_with("manual1.json.v3.bak") and FileAccess.get_sha256(repo.directory.path_join(name)) == sha:
			has_backup = FileAccess.get_file_as_bytes(repo.directory.path_join(name)) == raw
			break
	check(has_backup, label + " backup bytes and SHA")
	check(comparable(legacy) == comparable(state), label + " old state values")
	check(repo.save("manual2", state).ok, label + " resave")
	var restored: Dictionary = repo.read("manual2")
	check(restored.ok and Save.encode(restored.state) == Save.encode(state), label + " full state roundtrip")
	return {"source": label, "sha256": sha, "day": state.day, "phase": state.phase, "owner": state.focus_character_id}
