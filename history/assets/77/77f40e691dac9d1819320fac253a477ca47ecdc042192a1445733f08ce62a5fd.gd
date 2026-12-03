extends Node2D
## Static art review on the measured playable grid from the first twilight concept.

const FoodLibrary = preload("res://presentation/food_library.gd")
const DirectionalReview = preload("res://presentation/directional_review.gd")
const ART_ROOT := "res://art/exports/arena-review-v1/"
const TERRAIN_ROOT := "res://art/exports/reference-terrain-v1/"
const VIEWPORT_SIZE := Vector2i(1200, 900)
const TILE := 48
const GRID := Vector2i(14, 12)
const ORIGIN := Vector2(264, 162)
const ART_RECT := Rect2i(228, 68, 744, 764)
const BRICK_SOURCE_FACE_HEIGHT := 16
const FACE_HEIGHT := 25
const WALL_DIRECTIONS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const WALL_NORTH := 1
const WALL_EAST := 2
const WALL_SOUTH := 4
const WALL_WEST := 8
const WORLD_SHADOW_OFFSET := Vector2i(4, 6)
const INK := Color("251528")
const CREAM := Color("f1d8b6")

const ARENA_WALLS := [
	Vector2i(9, 0), Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(13, 0),
	Vector2i(1, 4), Vector2i(1, 5),
	Vector2i(12, 9), Vector2i(12, 10), Vector2i(11, 10), Vector2i(10, 10),
	Vector2i(0, 11), Vector2i(1, 11), Vector2i(2, 11), Vector2i(3, 11),
]
const FOOD_CELLS := {
	"blueberry": Vector2i(3, 2),
	"rosehip": Vector2i(10, 6),
	"slug_amber": Vector2i(11, 9),
}
const HEAD_CELLS := {
	"e": Vector2i(9, 6),
	"n": Vector2i(8, 6),
	"s": Vector2i(8, 6),
	"w": Vector2i(5, 6),
}
const WALL_SAMPLES := {
	"Single block": [Vector2i(0, 0)],
	"Run 2 × 1": [Vector2i(0, 0), Vector2i(1, 0)],
	"Run 3 × 1": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	"Run 1 × 2": [Vector2i(0, 0), Vector2i(0, 1)],
	"Run 1 × 3": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	"Elbow": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	"Inside corner": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(0, 2)],
	"Passage · 1 cell": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)],
}
const WALL_SAMPLE_FILES := ["block", "horizontal-2", "horizontal-3", "vertical-2", "vertical-3", "corner-outer", "corner-inner", "one-cell-passage"]

var show_grid := false
var show_walls := false
var show_shadows := true
var direction := "e"
var issues := PackedStringArray()
var floor_textures: Array[Texture2D] = []
var environment_textures: Dictionary = {}
var wall_tiles: Dictionary = {}
var food_assets: Dictionary = {}
var charlie_assets: Dictionary = {}

var _ui: CanvasLayer
var _grid_button: CheckButton
var _shadows_button: CheckButton
var _mode_button: OptionButton
var _direction_button: OptionButton
var _corner_title: SystemFont


func _ready() -> void:
	get_window().content_scale_size = VIEWPORT_SIZE
	_corner_title = SystemFont.new()
	_corner_title.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
	_load_assets()
	_build_ui()
	queue_redraw()


static func center_of(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE / 2.0)


static func rect_of(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell * TILE), Vector2(TILE, TILE))


static func wall_mask(cells: Array, cell: Vector2i) -> int:
	var mask := 0
	for index in WALL_DIRECTIONS.size():
		if cells.has(cell + WALL_DIRECTIONS[index]):
			mask |= 1 << index
	return mask


func _load_assets() -> void:
	_load_terrain()
	_load_wall_tiles()
	_load_food()
	_load_charlie()


func _load_terrain() -> void:
	for index in 4:
		var texture := _load_texture(TERRAIN_ROOT + "floor_%d.png" % index)
		if texture != null:
			floor_textures.append(_retint_floor(texture.get_image()))
	for key in ["foliage", "rock_flowers", "lantern"]:
		var texture := _load_texture(TERRAIN_ROOT + key + ".png")
		if texture != null:
			environment_textures[key] = texture
	if environment_textures.has("foliage"):
		var reversed: Image = environment_textures["foliage"].get_image()
		reversed.flip_x()
		environment_textures["foliage_west"] = ImageTexture.create_from_image(reversed)


func _load_texture(path: String) -> Texture2D:
	var texture := FoodLibrary.read_texture(path)
	if texture == null:
		issues.append("Missing or unreadable PNG · " + path.get_file())
	return texture


static func _retint_floor(image: Image) -> Texture2D:
	var target := Color("8c6384")
	for y in image.get_height():
		for x in image.get_width():
			image.set_pixel(x, y, image.get_pixel(x, y).lerp(target, 0.29))
	return ImageTexture.create_from_image(image)


func _load_wall_tiles() -> void:
	_load_wall_materials(ART_ROOT)


func _load_wall_materials(directory: String, fit_cap := false) -> void:
	var top_texture := _load_texture(directory + "brick-top.png")
	var face_texture := _load_texture(directory + "brick-face.png")
	if top_texture == null or face_texture == null:
		return
	var top := top_texture.get_image()
	var face := face_texture.get_image()
	if top.get_size() != Vector2i(TILE, TILE - BRICK_SOURCE_FACE_HEIGHT) or face.get_size() != Vector2i(TILE, BRICK_SOURCE_FACE_HEIGHT):
		issues.append("Expected brick sizes · 48 × 32 and 48 × 16 px")
		return
	var continuous_top := top.duplicate()
	continuous_top.resize(TILE, TILE, Image.INTERPOLATE_NEAREST)
	if fit_cap:
		top.resize(TILE, TILE - FACE_HEIGHT, Image.INTERPOLATE_NEAREST)
	face.resize(TILE, FACE_HEIGHT, Image.INTERPOLATE_NEAREST)
	for mask in range(16):
		wall_tiles[mask] = ImageTexture.create_from_image(_compose_wall_tile(top, continuous_top, face, mask))


static func _compose_wall_tile(top: Image, continuous_top: Image, face: Image, mask: int) -> Image:
	var tile := Image.create_empty(TILE, TILE, false, Image.FORMAT_RGBA8)
	var cap_height := TILE - FACE_HEIGHT
	var south_open := mask & WALL_SOUTH == 0
	for y in TILE:
		for x in TILE:
			var pixel := continuous_top.get_pixel(x, y)
			if south_open:
				pixel = top.get_pixel(x, y) if y < cap_height else face.get_pixel(x, y - cap_height).darkened(0.12)
			if x == 0:
				pixel = pixel.lightened(0.13) if mask & WALL_WEST == 0 else pixel.darkened(0.37)
			if x >= TILE - 2 and mask & WALL_EAST == 0:
				pixel = pixel.darkened(0.3)
			if y == 0:
				pixel = pixel.lightened(0.16) if mask & WALL_NORTH == 0 else pixel.darkened(0.16)
			if y == TILE - 1:
				pixel = pixel.darkened(0.33 if south_open else 0.18)
			tile.set_pixel(x, y, pixel)
	return tile


func assembled_wall_image(cells: Array) -> Image:
	var size := Vector2i.ZERO
	for cell: Vector2i in cells:
		size = size.max(cell + Vector2i.ONE)
	var composition := Image.create_empty(size.x * TILE, size.y * TILE, false, Image.FORMAT_RGBA8)
	for cell: Vector2i in cells:
		var texture: Texture2D = wall_tiles[wall_mask(cells, cell)]
		composition.blit_rect(texture.get_image(), Rect2i(0, 0, TILE, TILE), cell * TILE)
	return composition


func _load_food() -> void:
	var library := FoodLibrary.new()
	var data := {}
	for index in library.biomes.size():
		if library.biomes[index].get("id") == "twilight_forest":
			data = library.load_biome(index)
			break
	if data.is_empty():
		issues.append("Twilight Forest food atlas unavailable.")
		return
	var atlas: Image = data["texture"].get_image()
	for id in FOOD_CELLS:
		if not data["frames"].has(id):
			issues.append("Missing food · " + id)
			continue
		var coords: Array = data["frames"][id]["rect"]
		var source := atlas.get_region(Rect2i(int(coords[0]), int(coords[1]), int(coords[2]), int(coords[3])))
		var sprite := _prepare_food_sprite(source)
		food_assets[id] = {
			"texture": ImageTexture.create_from_image(sprite),
			"outline": ImageTexture.create_from_image(_make_food_outline(sprite)),
			"bounds": sprite.get_used_rect(),
			"body_bounds": _food_body_bounds(id, source, sprite),
		}


func _prepare_food_sprite(sprite: Image) -> Image:
	return sprite


func _food_body_bounds(_id: String, _source: Image, _sprite: Image) -> Rect2:
	return Rect2()


func _make_food_outline(sprite: Image) -> Image:
	return food_outline(sprite)


static func food_outline(sprite: Image) -> Image:
	var outline := Image.create_empty(sprite.get_width(), sprite.get_height(), false, Image.FORMAT_RGBA8)
	var bounds := Rect2i(Vector2i.ZERO, sprite.get_size())
	for y in sprite.get_height():
		for x in sprite.get_width():
			if sprite.get_pixel(x, y).a >= 0.55:
				continue
			var opacity := 0.0
			for delta in WALL_DIRECTIONS:
				var neighbor: Vector2i = Vector2i(x, y) + delta
				if bounds.has_point(neighbor) and sprite.get_pixelv(neighbor).a >= 0.55:
					opacity = 0.94
			if opacity > 0:
				outline.set_pixel(x, y, Color(INK, opacity))
	return outline


func _load_charlie() -> void:
	var east_path := ART_ROOT + "charlie-east.json"
	var east: Variant = JSON.parse_string(FileAccess.get_file_as_string(east_path)) if FileAccess.file_exists(east_path) else null
	if east is Dictionary:
		_load_charlie_direction("e", ART_ROOT + "charlie-east.png", east)
	else:
		issues.append("East master anchors unavailable.")
	var prior_path := DirectionalReview.DIRECTORY + "manifest.json"
	var prior: Variant = JSON.parse_string(FileAccess.get_file_as_string(prior_path))
	if not prior is Dictionary:
		issues.append("Round 13 directional anchors unavailable.")
		return
	for key in ["n", "s", "w"]:
		var metadata: Dictionary = prior.get("directions", {}).get(key, {})
		_load_charlie_direction(key, DirectionalReview.DIRECTORY + str(metadata.get("image", "")), metadata)


func _load_charlie_direction(key: String, path: String, metadata: Dictionary) -> void:
	var texture := _load_texture(path)
	if texture == null:
		return
	var anchor := DirectionalReview.point(metadata.get("anchor", []))
	if not anchor.is_finite() or not Rect2(Vector2.ZERO, texture.get_size()).has_point(anchor):
		issues.append("Invalid ground anchor for Charlie · " + key)
		return
	charlie_assets[key] = {"texture": texture, "anchor": anchor}


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var controls := VBoxContainer.new()
	controls.position = Vector2(24, 164)
	controls.custom_minimum_size.x = 180
	controls.add_theme_constant_override("separation", 10)
	_ui.add_child(controls)
	_mode_button = OptionButton.new()
	_mode_button.add_item(tr("Arena"))
	_mode_button.add_item(tr("Brick kit"))
	_mode_button.item_selected.connect(_select_review_mode)
	controls.add_child(_mode_button)
	_direction_button = OptionButton.new()
	for label in [tr("East · bandana"), tr("North · round 13"), tr("South · round 13"), tr("West · round 13")]:
		_direction_button.add_item(label)
	_direction_button.item_selected.connect(func(index: int) -> void: set_direction(DirectionalReview.ORDER[index]))
	controls.add_child(_direction_button)
	_grid_button = CheckButton.new()
	_grid_button.text = tr("Grid · G")
	_grid_button.toggled.connect(set_grid)
	controls.add_child(_grid_button)
	_shadows_button = CheckButton.new()
	_shadows_button.text = tr("Shadows · O")
	_shadows_button.button_pressed = true
	_shadows_button.toggled.connect(set_shadows)
	controls.add_child(_shadows_button)
	var title := Label.new()
	title.position = Vector2(24, 78)
	title.text = "SINAPS\n" + tr("Twilight Forest")
	title.add_theme_color_override("font_color", CREAM)
	_ui.add_child(title)


func set_grid(enabled: bool) -> void:
	show_grid = enabled
	_grid_button.set_pressed_no_signal(enabled)
	queue_redraw()


func set_shadows(enabled: bool) -> void:
	show_shadows = enabled
	_shadows_button.set_pressed_no_signal(enabled)
	queue_redraw()


func _select_review_mode(index: int) -> void:
	set_wall_gallery(index == 1)


func set_wall_gallery(enabled: bool) -> void:
	show_walls = enabled
	_mode_button.select(1 if enabled else 0)
	_direction_button.disabled = enabled
	_shadows_button.disabled = enabled
	queue_redraw()


func set_direction(key: String) -> void:
	if DirectionalReview.ORDER.has(key):
		direction = key
		_direction_button.select(DirectionalReview.ORDER.find(key))
		queue_redraw()


func set_clean_capture() -> void:
	_ui.hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_G: set_grid(not show_grid)
		KEY_O: set_shadows(not show_shadows)
		KEY_RIGHT: set_direction("e")
		KEY_UP: set_direction("n")
		KEY_DOWN: set_direction("s")
		KEY_LEFT: set_direction("w")


func _draw() -> void:
	draw_rect(get_viewport_rect(), Color("221822"))
	if show_walls:
		_draw_wall_gallery()
	else:
		_draw_arena()
	if not issues.is_empty():
		var position := Vector2(24, 854)
		draw_string(ThemeDB.fallback_font, position, " · ".join(issues), HORIZONTAL_ALIGNMENT_LEFT, 1152, 14, Color("ffbea9"))


func _draw_arena() -> void:
	draw_rect(Rect2(ART_RECT.grow(2)), Color("967052"), false, 1)
	draw_rect(Rect2(ART_RECT), Color("352234"))
	draw_set_transform(ORIGIN)
	var local_art := Rect2(ART_RECT)
	local_art.position -= ORIGIN
	for y in range(-2, GRID.y + 2):
		for x in range(-1, GRID.x + 1):
			var cell := Vector2i(x, y)
			var playable := Rect2i(Vector2i.ZERO, GRID).has_point(cell)
			var tone := Color.WHITE if playable else Color("645160")
			_draw_floor(cell, local_art, tone)
	_draw_decoration()
	_draw_arena_walls()
	_draw_food()
	_draw_charlie()
	_draw_foreground()
	if show_grid:
		_draw_guides()
	draw_set_transform(Vector2.ZERO)


func _draw_foreground() -> void:
	pass


func arena_wall_cells() -> Array:
	return ARENA_WALLS


func _draw_arena_walls() -> void:
	_draw_walls(arena_wall_cells(), Vector2.ZERO, show_shadows)


func _draw_floor(cell: Vector2i, bounds: Rect2, tone: Color) -> void:
	var rect := rect_of(cell)
	var visible_rect := rect.intersection(bounds)
	if not visible_rect.has_area():
		return
	if floor_textures.size() == 4:
		var variant := posmod(cell.x * 17 + cell.y * 7 + cell.x * cell.y, 4)
		var region := Rect2(visible_rect.position - rect.position, visible_rect.size)
		draw_texture_rect_region(floor_textures[variant], visible_rect, region, tone)
	if visible_rect != rect:
		return
	var rim := Color(0.82, 0.52, 0.68, 0.16)
	var grout := Color(0.12, 0.06, 0.14, 0.52)
	draw_rect(Rect2(rect.position + Vector2(1, 0), Vector2(TILE - 2, 1)), rim)
	draw_rect(Rect2(rect.position + Vector2(0, 1), Vector2(1, TILE - 2)), rim)
	draw_rect(Rect2(rect.position + Vector2(1, TILE - 1), Vector2(TILE - 1, 1)), grout)
	draw_rect(Rect2(rect.position + Vector2(TILE - 1, 1), Vector2(1, TILE - 1)), grout)


func _draw_decoration() -> void:
	var foliage := [
		[Vector2(-37, -88), 1.24, Color("987f98")], [Vector2(20, -90), 0.93, Color("b48c91")],
		[Vector2(64, -118), 1.11, Color("857c99")], [Vector2(120, -130), 1.08, Color("826e94")],
		[Vector2(290, -145), 1.15, Color("836d90")], [Vector2(438, -135), 1.02, Color("866d87")],
		[Vector2(494, -111), 1.12, Color("9a746e")], [Vector2(555, -96), 1.0, Color("b08a8f")],
		[Vector2(614, -76), 1.0, Color("8a78a2")],
		[Vector2(-48, 504), 1.18, Color("916f9c")], [Vector2(-1, 537), 0.96, Color("b488a3")],
		[Vector2(63, 549), 1.16, Color("b995aa")], [Vector2(128, 598), 0.87, Color("9b789d")],
		[Vector2(253, 579), 1.0, Color("a77d9d")], [Vector2(393, 585), 0.91, Color("947797")],
		[Vector2(490, 576), 0.91, Color("a88bab")], [Vector2(535, 556), 1.14, Color("977496")],
		[Vector2(597, 509), 1.18, Color("a87695")], [Vector2(639, 477), 0.9, Color("7e6191")],
	]
	for index in foliage.size():
		var cluster: Array = foliage[index]
		_draw_decor("foliage" if index % 2 == 0 else "foliage_west", cluster[0], cluster[2], cluster[1])
	_draw_decor("rock_flowers", Vector2(-24, 542), Color("a388aa"))
	_draw_decor("rock_flowers", Vector2(612, 528), Color("b590b3"))
	_draw_decor("lantern", Vector2(625, -113), Color("b796a5"))


func _draw_decor(key: String, position: Vector2, color: Color, scale_factor := 1.0) -> void:
	if not environment_textures.has(key):
		return
	var texture: Texture2D = environment_textures[key]
	var art_bounds := Rect2(ART_RECT)
	art_bounds.position -= ORIGIN
	var rect := Rect2(position, texture.get_size() * scale_factor)
	var visible_rect := rect.intersection(art_bounds)
	if visible_rect.has_area():
		draw_texture_rect_region(texture, visible_rect, Rect2((visible_rect.position - position) / scale_factor, visible_rect.size / scale_factor), color)


func _draw_walls(cells: Array, offset: Vector2, shadows := true) -> void:
	if wall_tiles.is_empty():
		return
	if shadows:
		for cell: Vector2i in cells:
			var mask := wall_mask(cells, cell)
			var pos := rect_of(cell).position + offset
			if mask & WALL_SOUTH == 0:
				draw_rect(Rect2(pos + Vector2(4, TILE), Vector2(TILE - 4, 4)), Color(INK, 0.55))
				draw_rect(Rect2(pos + Vector2(6, TILE + 4), Vector2(TILE - 5, 2)), Color(INK, 0.24))
			if mask & WALL_EAST == 0:
				draw_rect(Rect2(pos + Vector2(TILE, 4), Vector2(3, TILE - 1)), Color(INK, 0.42))
	for cell: Vector2i in cells:
		var mask := wall_mask(cells, cell)
		draw_texture(wall_tiles[mask], rect_of(cell).position + offset)


static func food_top_left(cell: Vector2i, texture: Texture2D) -> Vector2:
	return center_of(cell) - texture.get_size() * 0.5


func food_center(id: String) -> Vector2:
	return center_of(FOOD_CELLS[id])


func food_position(id: String) -> Vector2:
	var asset: Dictionary = food_assets[id]
	var body: Rect2 = asset["body_bounds"]
	if body.has_area():
		return food_center(id) - body.get_center()
	var texture: Texture2D = asset["texture"]
	return food_center(id) - texture.get_size() * 0.5


func _draw_food() -> void:
	for id: String in FOOD_CELLS:
		if not food_assets.has(id):
			continue
		var asset: Dictionary = food_assets[id]
		var position := food_position(id)
		if show_shadows:
			_draw_food_shadow(asset, position)
		var outline: Texture2D = asset["outline"]
		if outline != null:
			draw_texture(outline, position)
		draw_texture(asset["texture"], position)


func _draw_food_shadow(asset: Dictionary, position: Vector2) -> void:
	var bounds: Rect2 = asset["body_bounds"]
	var shadow_x := bounds.get_center().x
	if not bounds.has_area():
		var painted: Rect2i = asset["bounds"]
		bounds = Rect2(painted)
		shadow_x = painted.get_center().x
	var shadow_center := position + Vector2(shadow_x, bounds.end.y - 2) + Vector2(3, 3)
	_draw_contact_shadow(shadow_center, Vector2(maxf(bounds.size.x * 0.52, 8), 5), 0.52)


func charlie_center() -> Vector2:
	return center_of(HEAD_CELLS[direction])


func charlie_shadow_center() -> Vector2:
	return charlie_center() + Vector2(WORLD_SHADOW_OFFSET)


func charlie_top_left() -> Vector2:
	return (charlie_center() - Vector2(charlie_assets[direction]["anchor"])).round()


func _draw_charlie() -> void:
	if not charlie_assets.has(direction):
		return
	var texture: Texture2D = charlie_assets[direction]["texture"]
	var position := charlie_top_left()
	if show_shadows:
		# World-aligned offsets remain fixed when the heading changes.
		draw_texture(texture, position + Vector2(3, 4), Color(INK, 0.28))
		draw_texture(texture, position + Vector2(WORLD_SHADOW_OFFSET), Color(INK, 0.18))
		_draw_contact_shadow(charlie_shadow_center(), Vector2(22, 7), 0.45)
	draw_texture(texture, position)


func _draw_contact_shadow(center: Vector2, radius: Vector2, opacity: float) -> void:
	# Integer scan lines keep the soft edge one to two pixels wide at native scale.
	for layer in [1.0, 0.79, 0.56]:
		var adjusted := radius * float(layer)
		for y in range(-floori(adjusted.y), floori(adjusted.y) + 1):
			var half_width := floorf(adjusted.x * sqrt(maxf(0.0, 1.0 - pow(float(y) / adjusted.y, 2))))
			var pos := center.round() + Vector2(-half_width, y)
			draw_rect(Rect2(pos, Vector2(2 * half_width + 1, 1)), Color(INK, opacity * 0.44))


func _draw_guides() -> void:
	var color := Color(0.94, 0.82, 0.61, 0.56)
	_draw_guide_lines(Vector2.ZERO, GRID, color)
	for cell: Vector2i in arena_wall_cells():
		draw_rect(rect_of(cell).grow(-3), Color(0.99, 0.58, 0.47, 0.7), false, 1)
	for id: String in FOOD_CELLS:
		draw_circle(food_center(id), 2.0, Color("f2d48a"))
	if charlie_assets.has(direction):
		draw_circle(charlie_center(), 3.0, Color("7de0c8"))
		draw_line(charlie_center(), charlie_shadow_center(), Color("7de0c8"), 1.0)
		draw_circle(charlie_shadow_center(), 2.0, Color("403168"))


func _draw_guide_lines(offset: Vector2, size: Vector2i, color: Color) -> void:
	for x in range(size.x + 1):
		var start := offset + Vector2(x * TILE, 0)
		draw_line(start, start + Vector2(0, size.y * TILE), color, 1.0)
	for y in range(size.y + 1):
		var start := offset + Vector2(0, y * TILE)
		draw_line(start, start + Vector2(size.x * TILE, 0), color, 1.0)


func _draw_wall_gallery() -> void:
	draw_string(_corner_title, Vector2(230, 109), "Brick kit · Twilight Forest", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, CREAM)
	var bounds := Rect2(Vector2(-1, -1) * TILE, Vector2(4, 4) * TILE)
	for index in WALL_SAMPLES.size():
		var label: String = WALL_SAMPLES.keys()[index]
		var offset := Vector2(236 + (index % 4) * 232, 166 + floori(index / 4.0) * 222)
		draw_set_transform(offset)
		for y in 3:
			for x in 3:
				_draw_floor(Vector2i(x, y), bounds, Color.WHITE)
		_draw_walls(WALL_SAMPLES[label], Vector2.ZERO)
		if show_grid:
			_draw_guide_lines(Vector2.ZERO, Vector2i(3, 3), Color(0.94, 0.82, 0.61, 0.56))
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, offset + Vector2(0, 167), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CREAM)
	if wall_tiles.is_empty():
		return
	draw_string(ThemeDB.fallback_font, Vector2(236, 638), "16 wall connections at 48 × 48 px", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CREAM)
	for mask in range(16):
		var position := Vector2(236 + mask * 54, 662)
		draw_texture(wall_tiles[mask], position)
		var edges := ""
		for index in WALL_DIRECTIONS.size():
			if mask & (1 << index):
				edges += "NESW"[index]
		draw_string(ThemeDB.fallback_font, position + Vector2(1, 65), edges if not edges.is_empty() else "Standalone", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, CREAM)
