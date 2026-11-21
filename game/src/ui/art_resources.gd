extends RefCounted
## Presentation-only resources. Never part of game state or content_version.
const PORTRAITS := "res://assets/portraits/"
const V2 := "res://assets/v2/"
const GYM := "res://assets/backgrounds/gym.png"
const PAPER := Color("f6f3eb")
static var textures: Dictionary = {}

static func portrait_path(character_id: String, outfit := "") -> String:
	var v2_id := portrait_id(character_id, outfit)
	if v2_id != "": return V2 + "portraits/" + v2_id + ".png"
	return legacy_portrait_path(character_id)

static func legacy_portrait_path(character_id: String) -> String:
	if character_id.length() != 3 or not character_id.begins_with("C"): return ""
	var number := character_id.substr(1).to_int()
	if number < 1 or number > 30 or character_id != "C%02d" % number: return ""
	return PORTRAITS + character_id + ".png"

static func texture(path: String) -> Texture2D:
	if textures.has(path): return textures[path]
	if path.is_empty() or not ResourceLoader.exists(path, "Texture2D"): return null
	var loaded := ResourceLoader.load(path, "Texture2D") as Texture2D
	if loaded == null or loaded.get_width() <= 0 or loaded.get_height() <= 0: return null
	# Bound memory across conversations. Failed loads are not cached.
	if textures.size() >= 4: textures.erase(textures.keys()[0])
	textures[path] = loaded
	return loaded

static func portrait(character_id: String) -> Texture2D:
	var image := texture(portrait_path(character_id))
	return image if image != null else texture(legacy_portrait_path(character_id))

static func upper_body(image_size: Vector2) -> Rect2:
	# Keep the original top edge/headroom, cropping only below the waist.
	return Rect2(Vector2.ZERO, Vector2(image_size.x, image_size.y * 0.45))

static func contain(source_size: Vector2, area: Rect2) -> Rect2:
	if source_size.x <= 0 or source_size.y <= 0 or not area.has_area(): return Rect2()
	var scale_value := minf(area.size.x / source_size.x, area.size.y / source_size.y)
	var fitted := source_size * scale_value
	return Rect2(area.position + (area.size - fitted) / 2.0, fitted)

static func cover_source(image_size: Vector2, target_size: Vector2) -> Rect2:
	if image_size.x <= 0 or image_size.y <= 0 or target_size.x <= 0 or target_size.y <= 0: return Rect2()
	var scale_value := maxf(target_size.x / image_size.x, target_size.y / image_size.y)
	var visible := target_size / scale_value
	return Rect2((image_size - visible) / 2.0, visible)

static var manifest: Dictionary = {}
static var composite: Dictionary = {}

static func asset_manifest() -> Dictionary:
	if manifest.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://assets/ASSET_MANIFEST.json"))
		if parsed is Dictionary: manifest = parsed
	return manifest

static var v2_catalog: Dictionary = {}

static func using_v2() -> bool:
	return ProjectSettings.get_setting("presentation/use_v2_art", true)

static func v2_manifest() -> Dictionary:
	if v2_catalog.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://assets/ASSET_MANIFEST_V2.json"))
		if parsed is Dictionary: v2_catalog = parsed
	return v2_catalog

static func portrait_id(owner: String, outfit: String) -> String:
	if not using_v2() or legacy_portrait_path(owner) == "": return ""
	var ids: Array = v2_manifest().get("portraits", [])
	var fallback := outfit.trim_suffix("_FRONT")
	for suffix in [outfit, fallback, "UNIFORM", "DEFAULT"]:
		var id: String = owner + "_" + suffix
		if id in ids: return id
	return ""

static func outfit_for(event: Dictionary, month: int) -> String:
	var specified: String = v2_manifest().get("outfit_by_event", {}).get(event.event_id, "")
	if specified != "": return specified
	if event.type in ["date", "outing_scene"]:
		var season: String = ["WIN", "SPR", "SUM", "AUT"][int(month % 12 / 3.0)]
		return "CASUAL_" + season + str(1 + posmod(event.event_id.hash(), 3))
	return "UNIFORM"

static func scene_background(event_id: String, background_id: String) -> String:
	if using_v2() and background_id == "BG_CODE_GYM":
		return v2_manifest().get("background_by_event", {}).get(event_id, background_id)
	return background_id

static func context_backdrop(context: String) -> TextureRect:
	if not using_v2(): return null
	var id: String = v2_manifest().get("background_by_context", {}).get(context, "")
	if id == "": return null
	var backdrop := TextureRect.new()
	backdrop.name = "VenueBackdrop"
	backdrop.texture = background(id)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.custom_minimum_size.y = 132
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return backdrop

static func background(id: String) -> Texture2D:
	if id == "BG_CODE_GYM": id = "BG_SHIOKAZE_GYM"
	if using_v2() and id in v2_manifest().get("backgrounds", []):
		var image := texture(V2 + "backgrounds/" + id + ".png")
		if image != null: return image
	for item in asset_manifest().get("items", []):
		if item.id == id and item.get("kind", "background") == "background":
			var loaded := texture("res://" + str(item.path).trim_prefix("game/"))
			if loaded != null: return loaded
	if using_v2() and id != "BG_SHIOKAZE_GYM": return background("BG_SHIOKAZE_GYM")
	return texture(GYM)

static func cg_for_line(event_id: String, line: Dictionary, index: int, team_result: Variant = null) -> String:
	var authored: String = line.get("cg_id", "")
	if authored != "" or not using_v2(): return authored
	var catalog := v2_manifest()
	var id: String = catalog.get("cg_by_line", {}).get(event_id, {}).get(str(index), "")
	var allowed: Array = catalog.get("cg_requires_team_result", {}).get(id, [])
	return id if allowed.is_empty() or team_result in allowed else ""

static func cg_ids() -> Array:
	if using_v2():
		var catalog := v2_manifest()
		var assigned: Array = catalog.get("cg_by_event", {}).values()
		for cues in catalog.get("cg_by_line", {}).values():
			for id in cues.values():
				if id not in assigned: assigned.append(id)
		assigned.sort()
		return assigned
	return ["CG01", "CG02", "CG03", "CG04", "CG05", "CG06"]

static func cg(id: String, event_id: String) -> Texture2D:
	if id == "": return null
	if using_v2():
		var catalog := v2_manifest()
		var marked: String = catalog.get("cg_by_event", {}).get(event_id, "")
		var inserted: Array = catalog.get("cg_by_line", {}).get(event_id, {}).values()
		if id in catalog.get("cgs", []) and (id == marked or id in inserted):
			return texture(V2 + "cg/" + id + ".png")
	for item in asset_manifest().get("items", []):
		if item.id == id and item.get("kind") == "cg" and event_id in item.get("allowed_events", []):
			return texture("res://" + str(item.path).trim_prefix("game/"))
	return null

static func expression_file(owner: String, id: String, outfit: String) -> String:
	if not id.begins_with(owner + "_"): return ""
	var worn := portrait_id(owner, outfit).trim_prefix(owner + "_")
	if worn not in ["UNIFORM", "UNIFORM_FRONT"]: return ""
	var ids: Array = v2_manifest().get("expressions", [])
	var front := id + "_FRONT"
	if worn == "UNIFORM_FRONT": return front if front in ids else ""
	return id if id in ids else ""

static func expression(owner: String, id: String, outfit := "") -> Texture2D:
	if using_v2():
		var expression_id := expression_file(owner, id, outfit)
		if expression_id != "":
			var image := texture(V2 + "portraits/expr_full/" + expression_id + ".png")
			if image != null: return image
		var v2_image := texture(portrait_path(owner, outfit))
		return v2_image if v2_image != null else texture(legacy_portrait_path(owner))
	return legacy_expression(owner, id)

static func legacy_expression(owner: String, id: String) -> Texture2D:
	if not id.begins_with(owner + "_"): return portrait(owner)
	var catalog := asset_manifest()
	var method: String = catalog.get("preferred_expression_method", "head_full_replacement")
	for item in catalog.get("items", []):
		if item.get("logical_id") != id or item.get("method_detail") != method: continue
		var overlay := texture("res://" + str(item.path).trim_prefix("game/"))
		if overlay == null: break
		if method == "face_patch":
			var result := patch(owner, overlay, item)
			return result if result != null else portrait(owner)
		return overlay
	return portrait(owner)

static func patch(owner: String, overlay: Texture2D, item: Dictionary) -> Texture2D:
	if composite.has(item.id): return composite[item.id]
	var base := portrait(owner)
	if base == null: return null
	var image := base.get_image()
	var face := overlay.get_image()
	if image == null or face == null: return null
	var rect: Array = item.patch_rect
	var origin := Vector2i(rect[0], rect[1])
	if origin.x < 0 or origin.y < 0 or origin.x + face.get_width() > image.get_width() or origin.y + face.get_height() > image.get_height(): return null
	for y in face.get_height():
		for x in face.get_width():
			var edge := mini(mini(x, y), mini(face.get_width() - 1 - x, face.get_height() - 1 - y))
			var alpha := clampf(float(edge) / maxf(1.0, item.feather_px), 0, 1)
			var pixel := face.get_pixel(x, y)
			pixel.a *= alpha
			var point := origin + Vector2i(x, y)
			image.set_pixelv(point, image.get_pixelv(point).blend(pixel))
	if composite.size() >= 4: composite.erase(composite.keys()[0])
	composite[item.id] = ImageTexture.create_from_image(image)
	return composite[item.id]

static func cutout(owner: String, expression_id: String, outfit := "") -> Texture2D:
	if using_v2():
		var base_id := portrait_id(owner, outfit)
		var variant := expression_file(owner, expression_id, outfit)
		if variant != "":
			return texture(V2 + "portraits/cutout/expr_full/" + variant + ".png")
		if base_id != "":
			return texture(V2 + "portraits/cutout/" + base_id + ".png")
		return null
	if portrait_path(owner) == "": return null
	var folder := PORTRAITS + "cutout/"
	if expression_id.begins_with(owner + "_") and expression_id.is_valid_identifier():
		var face := texture(folder + expression_id + ".png")
		if face != null: return face
	return texture(folder + owner + ".png")
