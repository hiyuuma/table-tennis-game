extends RefCounted
const Profile = preload("res://src/domain/profile_service.gd")
const MAX_BYTES := 4 * 1024 * 1024
var master
var path: String

func _init(data, filename: String = "user://profile-m3.json") -> void:
	master = data
	path = filename

func decode(raw: String) -> Dictionary:
	if raw.to_utf8_buffer().size() > MAX_BYTES: return {"ok":false,"error":"周回プロフィールが4MBを超えています。"}
	var json := JSON.new()
	if json.parse(raw) != OK: return {"ok":false,"error":"周回プロフィールが破損しています。前世代を選んでください。"}
	var parsed = json.data
	var error := Profile.validate(parsed,master)
	return {"ok":true,"profile":parsed} if error == "" else {"ok":false,"error":error}

func read(backup: bool = false) -> Dictionary:
	var filename := path + (".bak" if backup else "")
	if not FileAccess.file_exists(filename): return {"ok":true,"profile":Profile.create(master),"missing":true}
	var file := FileAccess.open(filename,FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES: return {"ok":false,"error":"周回プロフィールを読み込めません。元のファイルは保持されます。"}
	return decode(file.get_as_text())

func save(profile: Dictionary) -> Dictionary:
	var raw := JSON.stringify(profile,"",true,true)
	var checked := decode(raw)
	if not checked.ok: return checked
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var temp := path + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null: return {"ok":false,"error":"周回プロフィールを保存できません。"}
	file.store_string(raw)
	file.flush()
	file.close()
	if FileAccess.get_file_as_string(temp) != raw: return {"ok":false,"error":"周回プロフィールの書込みを確認できません。"}
	var previous := path + (".bak" if read().ok else ".corrupt")
	var exists := FileAccess.file_exists(path)
	if exists and DirAccess.rename_absolute(path,previous) != OK: return {"ok":false,"error":"前の周回プロフィールを保持できません。"}
	if DirAccess.rename_absolute(temp,path) != OK:
		if exists: DirAccess.rename_absolute(previous,path)
		return {"ok":false,"error":"周回プロフィールを切り替えられません。"}
	return {"ok":true}
