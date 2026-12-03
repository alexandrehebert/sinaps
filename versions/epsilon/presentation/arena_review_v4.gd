extends "res://presentation/arena_review_v3.gd"
## The arena separates the decorative rim, playable field and foreground foliage.

const ArenaRaster := preload("res://presentation/arena/arena_raster.gd")
const ComparisonPose := preload("res://presentation/arena_comparison_pose.gd")
const ReviewLayout := preload("res://presentation/arena/twilight_forest_review_layout.gd")
const V4_ART_ROOT := ReviewLayout.ART_ROOT
const FLOOR_SHADOW_TINT := ArenaRaster.FLOOR_SHADOW_TINT
const SOUTH_BODY_CAST := ArenaRaster.SOUTH_BODY_CAST
const SOUTH_HEAD_CAST := ArenaRaster.SOUTH_HEAD_CAST
const WALL_SHADOW_MODULATE := Color(1.0, 1.0, 1.0, 0.86)
const SHADOW_PIXEL := ArenaRaster.SHADOW_PIXEL
const SHADOW_LEVELS := ArenaRaster.SHADOW_LEVELS
const MOSS_FRAME := ReviewLayout.MOSS_FRAME
const MOSS_ART := ReviewLayout.MOSS_ART
const MOSS_JOINTS := ReviewLayout.MOSS_JOINTS
const FOOD_BODY_RECTS := ReviewLayout.FOOD_BODY_RECTS
const FINISHED_FOOD_RECTS := ReviewLayout.FINISHED_FOOD_RECTS
const WALL_PIECES := ReviewLayout.WALL_PIECES
const WALL_DEMO := ReviewLayout.WALL_DEMO


var _pixel_style_button: CheckButton
var _motion_study_button: Button

var wall_pieces: Dictionary = {}
var wall_east_contacts: Dictionary = {}
var wall_piece_shadows: Dictionary = {}
var finished_border_shadows: Dictionary = {}
var foreground_canopy: Texture2D
var canopy_shadow: Texture2D
var moss_atlas: Texture2D
var show_canopy := true
var show_small_walls := false
var show_comparison_pose := false
var show_actor_pixel_style := true
var original_food_assets: Dictionary = {}
var finished_food_assets: Dictionary = {}
var comparison_assets: Dictionary = {}


func _food_body_bounds(id: String, source: Image, sprite: Image) -> Rect2:
	var frame := _opaque_food_sprite(source).get_used_rect()
	var painted := sprite.get_used_rect()
	var body: Rect2i = FOOD_BODY_RECTS.get(id, Rect2i())
	body = body.intersection(frame)
	if not body.has_area() or not painted.has_area():
		return Rect2()
	var scale := Vector2(painted.size) / Vector2(frame.size)
	return Rect2(Vector2(painted.position) + Vector2(body.position - frame.position) * scale, Vector2(body.size) * scale)


func _draw_guides() -> void:
	super._draw_guides()
	for id: String in food_assets:
		var body: Rect2 = food_assets[id]["body_bounds"]
		if body.has_area():
			draw_rect(Rect2(food_position(id) + body.position, body.size), Color("7de0c8"), false, 1.0)


func food_center(id: String) -> Vector2:
	if show_comparison_pose:
		return ComparisonPose.from_panel(ComparisonPose.FOOD_CENTERS[id])
	return super.food_center(id)


func charlie_center() -> Vector2:
	if show_comparison_pose and charlie_assets.has("e"):
		var east: Dictionary = charlie_assets["e"]
		var texture: Texture2D = east["texture"]
		return ComparisonPose.head_position(texture.get_width(), east["anchor"])
	return super.charlie_center()


func _draw_charlie() -> void:
	if not show_comparison_pose:
		super._draw_charlie()
		return
	var asset: Dictionary = comparison_assets.get(show_actor_pixel_style, {})
	if not asset.is_empty():
		if show_shadows:
			draw_texture(asset["shadow"], -Vector2(SHADOW_PADDING))
		if show_actor_pixel_style:
			draw_texture(asset["outline"], Vector2.ZERO)
		draw_texture(asset["texture"], Vector2.ZERO)


func _prepare_comparison_pose() -> void:
	if comparison_assets.has(show_actor_pixel_style) or not charlie_assets.has("e"):
		return
	var east: Dictionary = charlie_assets["e"]
	var texture: Texture2D = east["texture"]
	var paint := texture.get_image()
	if not show_actor_pixel_style:
		paint = ComparisonPose.single_belly_outline(paint)
	var pose := ComparisonPose.bend(paint, east["anchor"], GRID * TILE)
	comparison_assets[show_actor_pixel_style] = {
		"texture": ImageTexture.create_from_image(pose),
		"outline": ImageTexture.create_from_image(silhouette_ink(pose, false)),
		"shadow": shadow_texture(charlie_ground_shadow(pose, charlie_center(), "e")),
	}


func _load_terrain() -> void:
	_load_floor_tiles(V4_ART_ROOT)
	_load_forest_rim()
	moss_atlas = _load_texture(MOSS_ART)
	if moss_atlas != null and moss_atlas.get_size() != Vector2(MOSS_FRAME * MOSS_JOINTS.size(), MOSS_FRAME):
		issues.append("Expected moss atlas dimensions · 256 × 32 px")
	foreground_canopy = _load_texture(V4_ART_ROOT + "forest-canopy-leaves-v2.png")
	if foreground_canopy != null:
		if foreground_canopy.get_size() != Vector2(ART_RECT.size):
			issues.append("Expected foreground dimensions · 744 × 764 px")
		canopy_shadow = shadow_texture(canopy_ground_shadow(foreground_canopy.get_image()))


func floor_index(cell: Vector2i) -> int:
	return floor_variant(cell) % MOSS_START


func _load_wall_tiles() -> void:
	super._load_wall_tiles()
	for start: Vector2i in border_textures:
		finished_border_shadows[start] = shadow_texture(wall_ground_shadow(border_textures[start].get_image()))
	for index in WALL_PIECES.size():
		var asset := _load_texture(V4_ART_ROOT + "walls/" + str(WALL_PIECES[index]["file"]))
		if asset != null:
			wall_pieces[index] = asset
			var paint := asset.get_image()
			wall_east_contacts[index] = east_contact_rows(paint, WALL_PIECES[index]["cells"])
			wall_piece_shadows[index] = shadow_texture(wall_ground_shadow(paint))


func _load_assets() -> void:
	super._load_assets()
	original_food_assets = food_assets
	for id: String in original_food_assets:
		var asset: Dictionary = original_food_assets[id]
		var texture: Texture2D = asset["texture"]
		asset["ground_shadow"] = shadow_texture(food_ground_shadow(texture.get_image(), asset["body_bounds"]))
	for id: String in FINISHED_FOOD_RECTS:
		var texture := _load_texture(V4_ART_ROOT + "food/" + id + "-v2.png")
		if texture == null:
			continue
		var sprite := texture.get_image()
		var body: Rect2 = FINISHED_FOOD_RECTS[id]
		finished_food_assets[id] = {
			"texture": ImageTexture.create_from_image(contrast_paint(sprite)),
			"outline": ImageTexture.create_from_image(silhouette_ink(sprite)),
			"bounds": sprite.get_used_rect(),
			"body_bounds": body,
			"ground_shadow": shadow_texture(food_ground_shadow(sprite, body)),
		}
	var east_finish := _load_texture(V4_ART_ROOT + "charlie-east-finish-v1.png")
	for direction_key: String in charlie_assets:
		var asset: Dictionary = charlie_assets[direction_key]
		var texture: Texture2D = asset["texture"]
		asset["original_texture"] = texture
		var paint := east_finish.get_image() if direction_key == "e" and east_finish != null else cluster_actor_pixels(texture.get_image())
		if direction_key == "e":
			paint = ComparisonPose.single_belly_outline(paint)
		asset["finished_texture"] = ImageTexture.create_from_image(contrast_paint(paint, -0.16, 0.038))
		asset["finished_outline"] = ImageTexture.create_from_image(silhouette_ink(paint, false))
		asset["shadow"] = shadow_texture(charlie_ground_shadow(paint, asset["anchor"], direction_key))
	set_actor_pixel_style(show_actor_pixel_style)


static func cluster_actor_pixels(source: Image) -> Image:
	return ArenaRaster.cluster_actor_pixels(source)


static func contrast_paint(source: Image, strength := 0.23, lift := 0.0) -> Image:
	return ArenaRaster.contrast_paint(source, strength, lift)


static func silhouette_ink(source: Image, reinforce_lower_edge := true) -> Image:
	return ArenaRaster.silhouette_ink(source, reinforce_lower_edge)


static func charlie_ground_shadow(source: Image, anchor: Vector2, heading: String) -> Image:
	return ArenaRaster.charlie_ground_shadow(source, anchor, heading)


static func food_ground_shadow(source: Image, bounds: Rect2) -> Image:
	return ArenaRaster.food_ground_shadow(source, bounds)


static func wall_ground_shadow(source: Image) -> Image:
	return ArenaRaster.wall_ground_shadow(source)


static func canopy_ground_shadow(source: Image) -> Image:
	return ArenaRaster.canopy_ground_shadow(source)


static func shadow_texture(mask: Image) -> ImageTexture:
	return ArenaRaster.shadow_texture(mask)


func charlie_shadow_center() -> Vector2:
	return charlie_center() + SOUTH_HEAD_CAST


func _body_cast_guide() -> Vector2:
	return SOUTH_BODY_CAST


func set_actor_pixel_style(enabled: bool) -> void:
	show_actor_pixel_style = enabled
	food_assets = finished_food_assets if enabled else original_food_assets
	var texture_key := "finished_texture" if enabled else "original_texture"
	for direction_key: String in charlie_assets:
		charlie_assets[direction_key]["texture"] = charlie_assets[direction_key][texture_key]
		charlie_assets[direction_key]["outline"] = charlie_assets[direction_key]["finished_outline"] if enabled else null
	if show_comparison_pose:
		_prepare_comparison_pose()
	queue_redraw()


func _draw_food_shadow(asset: Dictionary, position: Vector2) -> void:
	draw_texture(asset["ground_shadow"], position.round() - Vector2(SHADOW_PADDING))


static func east_contact_rows(image: Image, cells: Array) -> Dictionary:
	var contacts := {}
	for cell: Vector2i in cells:
		var east := cell + Vector2i.RIGHT
		if cells.has(east):
			continue
		var rows := PackedInt32Array()
		var edge := east * TILE - Vector2i(WALL_ART_OFFSET)
		for y in TILE:
			# Near the drawn stone, the floor joint would double the painted outline.
			for x in range(edge.x - 4, edge.x):
				if image.get_pixel(x, edge.y + y).a >= 0.5:
					rows.append(y)
					break
		if not rows.is_empty():
			contacts[east] = rows
	return contacts


func _build_ui() -> void:
	super._build_ui()
	_mode_button.set_item_text(1, tr("Wall pieces"))
	_mode_button.add_item(tr("Arena · short walls"))
	_mode_button.add_item(tr("Comparison · original pose"))
	_pixel_style_button = CheckButton.new()
	_pixel_style_button.text = tr("Materials and lighting")
	_pixel_style_button.button_pressed = show_actor_pixel_style
	_pixel_style_button.toggled.connect(set_actor_pixel_style)
	_mode_button.get_parent().add_child(_pixel_style_button)
	_motion_study_button = Button.new()
	_motion_study_button.text = tr("Motion study")
	_motion_study_button.pressed.connect(_open_motion_study)
	_mode_button.get_parent().add_child(_motion_study_button)


func _open_motion_study() -> void:
	get_tree().change_scene_to_file("res://presentation/arena_motion_review.tscn")


func _select_review_mode(index: int) -> void:
	show_small_walls = index == 2
	show_comparison_pose = index == 3
	if show_comparison_pose:
		super.set_direction("e")
		_prepare_comparison_pose()
	set_wall_gallery(index == 1)
	_mode_button.select(index)
	_direction_button.disabled = show_walls or show_comparison_pose


func set_direction(key: String) -> void:
	if not show_comparison_pose:
		super.set_direction(key)


func arena_wall_cells() -> Array:
	if not show_small_walls:
		return super.arena_wall_cells()
	var result: Array[Vector2i] = []
	for index: int in WALL_DEMO:
		var origin: Vector2i = WALL_DEMO[index]
		for cell: Vector2i in WALL_PIECES[index]["cells"]:
			result.append(origin + cell)
	return result


func _draw_arena_walls() -> void:
	if not show_small_walls:
		_draw_bottom_wall_receiver()
		if show_shadows:
			for start: Vector2i in finished_border_shadows:
				_draw_wall_shadow(finished_border_shadows[start], rect_of(start).position)
		for start: Vector2i in border_textures:
			draw_texture(border_textures[start], rect_of(start).position + WALL_ART_OFFSET)
		return
	for index: int in WALL_DEMO:
		if wall_pieces.has(index):
			_blend_east_floor_joint(wall_east_contacts[index], rect_of(WALL_DEMO[index]).position)
	if show_shadows:
		for index: int in WALL_DEMO:
			_draw_wall_piece_shadow(index, rect_of(WALL_DEMO[index]).position)
	for index: int in WALL_DEMO:
		if wall_pieces.has(index):
			draw_texture(wall_pieces[index], rect_of(WALL_DEMO[index]).position + WALL_ART_OFFSET)


func _draw_bottom_wall_receiver() -> void:
	# The illustrated rim still contains the original bottom wall's cast.
	# Continue the clean floor beneath this wall so the runtime cast is applied once,
	# just as it is beneath the top wall. Keep the rest of the painted rim intact.
	var start := Vector2i(0, GRID.y - 1)
	if not border_textures.has(start):
		return
	var receiver := Rect2(0, GRID.y * TILE, 4 * TILE, 18)
	for x in 4:
		_draw_floor(Vector2i(x, GRID.y), receiver, Color.WHITE)


func _draw_wall_piece_shadow(index: int, position: Vector2) -> void:
	if wall_piece_shadows.has(index):
		_draw_wall_shadow(wall_piece_shadows[index], position)


func _draw_wall_shadow(texture: Texture2D, position: Vector2) -> void:
	draw_texture(texture, position + WALL_ART_OFFSET - Vector2(SHADOW_PADDING), WALL_SHADOW_MODULATE)


func _blend_east_floor_joint(contacts: Dictionary, position: Vector2) -> void:
	if floor_textures.size() != FLOOR_COUNT:
		return
	var origin_cell := Vector2i(position) / TILE
	for east: Vector2i in contacts:
		var floor_position := position + Vector2(east * TILE)
		var floor_texture := floor_textures[floor_index(origin_cell + east)]
		for row: int in contacts[east]:
			# Copy the neighboring stone's first interior pixel over its one-pixel joint.
			var destination := Rect2(floor_position + Vector2(0, row), Vector2.ONE)
			draw_texture_rect_region(floor_texture, destination, Rect2(1, row, 1, 1))


func _draw_foreground() -> void:
	if show_canopy and foreground_canopy != null:
		draw_texture(foreground_canopy, Vector2(ART_RECT.position) - ORIGIN)


func _draw_decoration() -> void:
	super._draw_decoration()
	if moss_atlas != null:
		for index in MOSS_JOINTS.size():
			var source := Rect2(index * MOSS_FRAME, 0, MOSS_FRAME, MOSS_FRAME)
			var top_left := Vector2(MOSS_JOINTS[index] * TILE) - source.size * 0.5
			draw_texture_rect_region(moss_atlas, Rect2(top_left, source.size), source)
	if show_canopy and show_shadows and canopy_shadow != null:
		draw_texture(canopy_shadow, Vector2(ART_RECT.position) - ORIGIN - Vector2(SHADOW_PADDING))


func _draw_wall_gallery() -> void:
	draw_string(_corner_title, Vector2(230, 112), "Walls · Twilight Forest", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, CREAM)
	var dimensions := Vector2i(4, 4)
	var bounds := Rect2(Vector2.ZERO, Vector2(dimensions * TILE))
	var piece_origin := Vector2(TILE, TILE)
	for index in WALL_PIECES.size():
		var panel := Vector2(230 + (index % 3) * 268, 156 + floori(index / 3.0) * 238)
		draw_set_transform(panel)
		for y in dimensions.y:
			for x in dimensions.x:
				_draw_floor(Vector2i(x, y), bounds, Color.WHITE)
		if wall_pieces.has(index):
			_blend_east_floor_joint(wall_east_contacts[index], piece_origin)
			if show_shadows:
				_draw_wall_piece_shadow(index, piece_origin)
			draw_texture(wall_pieces[index], piece_origin + WALL_ART_OFFSET)
		if show_grid:
			_draw_guide_lines(Vector2.ZERO, dimensions, Color(0.94, 0.82, 0.61, 0.56))
			for cell: Vector2i in WALL_PIECES[index]["cells"]:
				var outline := Rect2(rect_of(cell).position + piece_origin, Vector2(TILE, TILE))
				draw_rect(outline.grow(-3), Color(0.99, 0.58, 0.47, 0.7), false, 1)
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, panel + Vector2(0, 215), WALL_PIECES[index]["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CREAM)
