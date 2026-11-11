extends RefCounted
## All joins use persistent IDs, never display names.
var tables: Dictionary = {}
var balance: Dictionary
var rules: Dictionary
var manifest: Dictionary

func load_all() -> String:
	var base := "res://content/master/"
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(base + "manifest.json"))
	if not parsed is Dictionary:
		return "マスターデータがありません。tools/sync_data.py を実行してください。"
	manifest = parsed
	for filename in manifest.output_hashes:
		var file := FileAccess.open(base + filename, FileAccess.READ)
		if file == null:
			return "データを読み込めません: " + filename
		var raw := file.get_as_text()
		if raw.sha256_text() != manifest.output_hashes[filename]:
			return "データのハッシュが一致しません: " + filename
		var doc = JSON.parse_string(raw)
		if not doc is Dictionary or not doc.get("items") is Array:
			return "データ形式が不正です: " + filename
		tables[filename.get_basename()] = doc.items
	balance = tables.balance_defaults[0]
	rules = tables.runtime_rules[0]
	return ""

func find(table: String, id: String) -> Dictionary:
	for item in tables.get(table, []):
		if str(item.get("id", "")) == id:
			return item
	return {}

func person(id: String) -> Dictionary:
	return find("characters", id)

func display_name(id: String) -> String:
	return str(person(id).get("name", id))

func home_ids() -> Array:
	return find("schools", "SCH_SHIOKAZE").named_player_ids

func menu(id: String) -> Dictionary:
	for item in balance.menus:
		if item.id == id:
			return item
	return {}

func option(collection: String, id: String) -> Dictionary:
	for item in rules.get(collection, []):
		if item.id == id:
			return item
	return {}

