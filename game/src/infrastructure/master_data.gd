extends RefCounted
## All joins use persistent IDs, never display names.
var indexes: Dictionary = {}
var tables: Dictionary = {}
var balance: Dictionary
var rules: Dictionary
var manifest: Dictionary
var events: Dictionary = {}
var outing_scenes: Dictionary = {}
var annual: Dictionary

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
		indexes[filename.get_basename()] = {}
		for item in doc.items:
			if item.has("id"): indexes[filename.get_basename()][str(item.id)] = item
	balance = tables.balance_defaults[0]
	rules = tables.runtime_rules[0]
	annual = tables.annual_rules[0]
	for path in manifest.get("story_hashes", {}):
		var raw := FileAccess.get_file_as_string("res://" + path)
		if raw.sha256_text() != manifest.story_hashes[path]: return "原稿の版が一致しません: " + path
		var doc = JSON.parse_string(raw)
		if not doc is Dictionary or not doc.get("events") is Array: return "原稿形式が不正です。"
		for event in doc.events:
			if events.has(event.event_id): return "イベントIDが重複しています。"
			events[event.event_id] = event
	for scene in tables.outing_dialogue:
		var place := find("outing_destinations", scene.destination_id)
		var lines: Array = scene.lines.duplicate(true)
		for line in lines: line.background_id = place.background_id
		var variants: Array = []
		if scene.has("legacy_c05_lines"):
			var legacy: Array = scene.legacy_c05_lines.duplicate(true)
			for line in legacy: line.background_id = place.background_id
			variants.append({"variants": [
				{"requires": {"fact": "route.owner", "op": "eq", "value": "C05"}, "lines": legacy},
				{"requires": {"all": []}, "lines": lines}]})
			lines = []
		events[scene.id] = {"event_id": scene.id, "type": "outing_scene", "owner_id": "", "title": place.label,
			"window": {"start": "Y1-04-01", "end": "Y2-03-31", "on_expire": "defer_with_reason"},
			"requires": {"all": []}, "slot": "outing", "mode_scope": scene.mode, "priority": 40,
			"destination_id": scene.destination_id, "lines": lines, "result_variants": variants, "choices": [], "effects": []}
		var key := "%s|%s" % [scene.destination_id, scene.mode]
		if not outing_scenes.has(key): outing_scenes[key] = []
		outing_scenes[key].append(scene.id)
	return ""

func find(table: String, id: String) -> Dictionary:
	return indexes.get(table, {}).get(id, {})

func person(id: String) -> Dictionary:
	return find("characters", id)

func display_name(id: String) -> String:
	if id.begins_with("SUP_"): return str(find("support_players", id).get("name", id))
	return str(person(id).get("name", id))

func competitor(state: Dictionary, id: String) -> Dictionary:
	return state.players[id] if state.players.has(id) else find("support_players", id).get("player", {})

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

