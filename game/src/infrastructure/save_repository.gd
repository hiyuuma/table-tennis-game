extends RefCounted
const Migration = preload("res://src/infrastructure/save_migration.gd")
const Codec = preload("res://src/domain/deterministic_json.gd")
const Validator = preload("res://src/infrastructure/state_validator.gd")
const MAX_BYTES := 8 * 1024 * 1024
var master
var directory: String
var codec_error := false

func _init(master_data, save_directory: String = "user://saves") -> void:
	master = master_data
	directory = save_directory

static func encode(state: Dictionary) -> String:
	return JSON.stringify(pack_numbers(state), "", true, true)

static func pack_numbers(value):
	return Codec.pack(value)

func unpack_numbers(value):
	if value is Dictionary:
		if value.has("$f64"):
			if value.size() != 1 or not value["$f64"] is String or value["$f64"].length() != 16 or not value["$f64"].is_valid_hex_number(false):
				codec_error = true
				return null
			var bytes: PackedByteArray = value["$f64"].hex_decode()
			var number := bytes.decode_double(0)
			if not is_finite(number): codec_error = true
			return number
		var result := {}
		for key in value: result[key] = unpack_numbers(value[key])
		return result
	if value is Array: return value.map(unpack_numbers)
	return value

func decode(raw: String, migration_sha: String = "") -> Dictionary:
	if raw.to_utf8_buffer().size() > MAX_BYTES: return {"ok": false, "error": "保存データが8MBを超えています。"}
	var json := JSON.new()
	if json.parse(raw) != OK: return {"ok": false, "error": "保存データが破損しています。前世代を選んでください。"}
	codec_error = false
	var decoded = unpack_numbers(json.data)
	if codec_error: return {"ok":false, "error":"保存数値の表現が不正です。"}
	if decoded is Dictionary:
		var schema = decoded.get("save_schema_version")
		if not Validator.integer(schema, 0, 1000000000): return {"ok": false, "error": "保存形式が古いか破損しています。前世代を選んでください。"}
		if Validator.integer(schema, 5, 1000000): return {"ok": false, "error": "新しい版で保存されたデータです。"}
		if schema == 3 and migration_sha != "":
			if raw.sha256_text() != migration_sha:
				return {"ok": false, "error": "旧形式の保存のSHA-256が一致しません。"}
			if decoded.get("content_version") != Migration.RC1 or decoded.get("game_version") != "0.3.0":
				return {"ok": false, "error": "移行対象外のコンテンツ版です。元データは保持されます。"}
			decoded = Migration.convert(decoded, migration_sha, master)
		elif schema != 4:
			return {"ok": false, "error": "保存形式が古いか破損しています。前世代を選んでください。"}
	var error := Validator.validate(decoded, master)
	if error != "": return {"ok": false, "error": error}
	return {"ok": true, "state": decoded}

func slot_path(slot: String) -> String:
	var allowed: Array = ["auto0", "auto1", "auto2", "quick"]
	for i in range(1, 21): allowed.append("manual%d" % i)
	return directory.path_join(slot + ".json") if slot in allowed else ""

func save(slot: String, state: Dictionary, migrating: bool = false) -> Dictionary:
	var path := slot_path(slot)
	if path == "": return {"ok": false, "error": "保存枠が不正です。"}
	var payload := encode(state)
	var checked := decode(payload)
	if not checked.ok: return checked
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		return {"ok": false, "error": "保存先を作成できません。"}
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return {"ok": false, "error": "保存先に書き込めません。空き容量と権限を確認してください。"}
	file.store_string(payload)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or FileAccess.get_file_as_string(temp) != payload:
		return {"ok": false, "error": "書込みの検証に失敗しました。元の保存は保持されています。"}
	var previous := path + ".bak"
	var moved := false
	if FileAccess.file_exists(path):
		# Never replace the last good backup with a corrupt current file.
		if not migrating:
			var current := read(slot, false, false)
			if not current.ok and not current.get("legacy", false): previous = path + ".corrupt"
		var code := DirAccess.rename_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(previous))
		if code != OK: return {"ok": false, "error": "前世代を保持できませんでした。保存を中止しました。"}
		moved = true
	var code := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if code != OK:
		if moved: DirAccess.rename_absolute(ProjectSettings.globalize_path(previous), ProjectSettings.globalize_path(path))
		return {"ok": false, "error": "保存の切替に失敗しました。元の保存へ戻しました。"}
	return {"ok": true, "path": path}

func read(slot: String, backup: bool = false, migrate: bool = true) -> Dictionary:
	var path := slot_path(slot)
	if path == "": return {"ok": false, "error": "保存枠が不正です。"}
	if backup: path += ".bak"
	if not FileAccess.file_exists(path): return {"ok": false, "error": "この枠には保存がありません。"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {"ok": false, "error": "保存を読み込めません。"}
	if file.get_length() > MAX_BYTES: return {"ok": false, "error": "保存データが8MBを超えています。"}
	var raw := file.get_buffer(file.get_length())
	file.close()
	var payload := raw.get_string_from_utf8()
	var metadata = JSON.parse_string(payload)
	if not metadata is Dictionary or not Validator.integer(metadata.get("save_schema_version"), 3, 3): return decode(payload)
	if metadata.get("content_version") != Migration.RC1 or metadata.get("game_version") != "0.3.0": return decode(payload, "legacy")
	if not migrate: return {"ok": false, "legacy": true}
	var source_sha := payload.sha256_text()
	if raw != payload.to_utf8_buffer():
		return {"ok": false, "error": "旧形式の保存の文字コードが不正です。"}
	var checked := decode(payload, source_sha)
	if not checked.ok: return checked
	var copy := Migration.backup(path, raw)
	if copy == "" or FileAccess.get_sha256(copy) != source_sha or FileAccess.get_sha256(path) != source_sha:
		return {"ok": false, "error": "旧形式の保存の退避時にSHA-256が一致しませんでした。"}
	if not backup:
		var saved := save(slot, checked.state, true)
		if not saved.ok: return saved
	checked["message"] = "旧形式のセーブを新形式に変換しました。元のデータは %s に残してあります。" % copy.get_file()
	return checked
