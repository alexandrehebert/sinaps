extends Node2D
## Independent art review. Does not change the approved arena or snake study.

const Loader := preload("res://presentation/assets/texture_loader.gd")
const Library := preload("res://presentation/food_library.gd")
const SIZE := Vector2i(1200, 930)
const FOOD_ROOT := "res://art/exports/food-production-v1/"
const MECHANISM_ROOT := "res://art/exports/mechanisms-v1/"
const WARP_ROOT := "res://art/exports/portal-warp-v1/"
var page := 0
var guides := false
var issues := PackedStringArray()
var food_sets: Array[Dictionary] = []
var mechanisms: Dictionary = {}
var portal_warps: Dictionary = {}
var textures: Dictionary = {}
var font := ThemeDB.fallback_font


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/design/food-catalogue.json"))
	for biome: Dictionary in catalogue["biomes"]:
		var path := FOOD_ROOT + str(biome["id"]) + "/food-atlas.json"
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not data is Dictionary:
			issues.append("Missing food set: " + path)
			continue
		food_sets.append({"biome": biome, "atlas": data})
		_texture(path.get_base_dir().path_join(data["image"]))
		for frame: Dictionary in data["frames"].values():
			if frame.has("shadow_image"):
				_texture(path.get_base_dir().path_join(frame["shadow_image"]))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MECHANISM_ROOT + "manifest.json"))
	if parsed is Dictionary:
		mechanisms = parsed
		for frame: Dictionary in mechanisms.get("frames", {}).values():
			_texture(MECHANISM_ROOT + str(frame["image"]))
	else:
		issues.append("Missing mechanisms manifest")
	var warp_data: Variant = JSON.parse_string(FileAccess.get_file_as_string(WARP_ROOT + "manifest.json"))
	if warp_data is Dictionary:
		portal_warps = warp_data
		for entry: Dictionary in portal_warps.get("entries", {}).values():
			_texture(WARP_ROOT + str(entry["review_composite"]))
	else:
		issues.append("Missing portal warp manifest")
	queue_redraw()


func _texture(path: String) -> Texture2D:
	if not textures.has(path):
		textures[path] = Loader.read_texture(path)
		if textures[path] == null:
			issues.append("Unreadable texture: " + path)
	return textures[path]


func mechanism_texture(id: String, frame: Dictionary) -> Texture2D:
	var energy: Dictionary = portal_warps.get("entries", {}).get(id, {})
	if not energy.is_empty():
		return _texture(WARP_ROOT + str(energy["review_composite"]))
	return _texture(MECHANISM_ROOT + str(frame["image"]))


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB or event.keycode == KEY_RIGHT or event.keycode == KEY_LEFT:
			page = 1 - page
		elif event.keycode == KEY_G:
			guides = not guides
		queue_redraw()


func _text(message: String, point: Vector2, size := 16, color := Color("ddd7cc")) -> void:
	draw_string(font, point, message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), Color("151c29"))
	_text("SINAPS / " + ("BIOME FOOD · PRODUCTION FINISH V1" if page == 0 else "MECHANISMS · STATIC KEY POSES V1"), Vector2(24, 35), 25)
	_text("Art review pending · 48 px logical cells · nearest-neighbor · separate review scene", Vector2(24, 64))
	_text("Tab / arrows: switch page     G: body pivots / footprints     Swatches are diagnostic, biome floors pending", Vector2(24, 91), 14)
	if page == 0:
		_draw_food()
	else:
		_draw_mechanisms()
	_text("Static artwork only. Gameplay, idle loops, full-body portal transit and phone review remain pending.", Vector2(24, 910), 15)


func _draw_food() -> void:
	for row in food_sets.size():
		var data: Dictionary = food_sets[row]
		var biome: Dictionary = data["biome"]
		var atlas: Dictionary = data["atlas"]
		var y := 126.0 + row * 83.0
		_text(str(biome["id"]).replace("_", " "), Vector2(24, y + 22), 17)
		_text("8 stationary foods", Vector2(24, y + 44), 13, Color("949eae"))
		var colors: Array = Library.PALETTES[biome["id"]]
		for column in 8:
			var food: Dictionary = biome["foods"][column]
			var frame: Dictionary = atlas["frames"][food["id"]]
			var center := Vector2(286 + column * 111, y + 24)
			var cell := Rect2(center - Vector2(24, 24), Vector2(48, 48))
			draw_rect(cell, colors[column % 2])
			var anchor := Vector2(frame["anchor"][0], frame["anchor"][1])
			var origin := center - anchor
			var directory := FOOD_ROOT + str(biome["id"]) + "/"
			if frame.has("shadow_image"):
				var shadow := _texture(directory + str(frame["shadow_image"]))
				draw_texture(shadow, origin - Vector2(6, 6))
			var r: Array = frame["rect"]
			var texture := _texture(FOOD_ROOT + str(biome["id"]) + "/" + str(atlas["image"]))
			if texture != null:
				draw_texture_rect_region(texture, Rect2(origin, Vector2(56, 56)), Rect2(r[0], r[1], r[2], r[3]))
			_text(str(food["id"]).left(17), Vector2(center.x - 40, y + 65), 10)
			if guides:
				var b: Array = frame["body_rect"]
				draw_rect(cell, Color("6eb8bf"), false)
				draw_rect(Rect2(origin + Vector2(b[0], b[1]), Vector2(b[2], b[3])), Color("efb369"), false)
				draw_line(center - Vector2(4, 0), center + Vector2(4, 0), Color.WHITE)
				draw_line(center - Vector2(0, 4), center + Vector2(0, 4), Color.WHITE)


func _draw_mechanisms() -> void:
	var frames: Dictionary = mechanisms.get("frames", {})
	var keys: Array = frames.keys()
	keys.sort()
	for i in keys.size():
		var frame: Dictionary = frames[keys[i]]
		var column := i % 5
		var row := i / 5
		var origin := Vector2(24 + column * 234, 118 + row * 185)
		draw_rect(Rect2(origin, Vector2(224, 175)), Color("253441"))
		_text(str(keys[i]), origin + Vector2(8, 23), 13)
		var texture := mechanism_texture(str(keys[i]), frame)
		if texture == null:
			continue
		var anchor: Array = frame.get("anchor", [28, 28])
		var center := origin + Vector2(52, 94)
		if texture.get_width() > 112:
			center.x = origin.x + 112
			center.y = origin.y + 136
		draw_texture(texture, center - Vector2(anchor[0], anchor[1]))
		# 2x close-up for single cells; multi-cell pieces retain the exact 1x size.
		var zoom := 2.0 if texture.get_width() <= 56 and texture.get_height() <= 56 else 1.0
		if texture.get_width() <= 112:
			draw_texture_rect(texture, Rect2(origin + Vector2(112, 37), texture.get_size() * zoom), false)
		_text(str(frame.get("state", "")), origin + Vector2(8, 171), 12)
		if guides:
			var footprint: Array = frame.get("footprint", [1, 1])
			var offset: Array = frame.get("draw_offset", [-4, -4])
			var cell_origin := center - Vector2(anchor[0], anchor[1]) - Vector2(offset[0], offset[1])
			draw_rect(Rect2(cell_origin, Vector2(footprint[0], footprint[1]) * 48), Color("efb369"), false)
			draw_circle(center, 2, Color.WHITE)
