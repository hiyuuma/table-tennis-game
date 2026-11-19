extends RefCounted
## Presentation-only resources. Never part of game state or content_version.
const PORTRAITS := "res://assets/portraits/"
const GYM := "res://assets/backgrounds/gym.png"
const PAPER := Color("f6f3eb")
static var textures: Dictionary = {}

static func portrait_path(character_id: String) -> String:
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
	return texture(portrait_path(character_id))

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

static func background(id: String) -> Texture2D:
	if id == "BG_CODE_GYM": id = "BG_SHIOKAZE_GYM"
	for item in asset_manifest().get("items", []):
		if item.id == id and item.get("kind", "background") == "background":
			var loaded := texture("res://" + str(item.path).trim_prefix("game/"))
			if loaded != null: return loaded
	return texture(GYM)

static func cg(id: String, event_id: String) -> Texture2D:
	if id == "": return null
	for item in asset_manifest().get("items", []):
		if item.id == id and item.get("kind") == "cg" and event_id in item.get("allowed_events", []):
			return texture("res://" + str(item.path).trim_prefix("game/"))
	return null

static func expression(owner: String, id: String) -> Texture2D:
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

static func cutout(owner: String, expression_id: String) -> Texture2D:
	if portrait_path(owner) == "": return null
	var folder := PORTRAITS + "cutout/"
	if expression_id.begins_with(owner + "_") and expression_id.is_valid_identifier():
		var face := texture(folder + expression_id + ".png")
		if face != null: return face
	return texture(folder + owner + ".png")
