extends Node2D
## A composed visual review scene, with actual PNGs on a calculated grid.

const Snake = preload("res://presentation/reference_snake.gd")
const FoodLibrary = preload("res://presentation/food_library.gd")
const TILE := 48
const GRID := Vector2i(12, 12)
const TERRAIN_ROOT := "res://art/exports/reference-terrain-v1/"
const WALL_CELLS := [Vector2i(2, 2), Vector2i(3, 2), Vector2i(7, 10), Vector2i(8, 10)]

var snake: Node2D
var show_grid := false
var pose_index := 0
var assets: Dictionary = {}
var issues := PackedStringArray()
var food_library := FoodLibrary.new()
var food_assets: Dictionary = {}
var _title_font: SystemFont
var _ui: CanvasLayer
var _animation_button: Button
var _grid_button: Button
var _paused := true


func world_origin() -> Vector2:
	return Vector2(roundf((get_viewport_rect().size.x - 576) * 0.5), 200)


func _ready() -> void:
	get_window().content_scale_size = Vector2i(720, 1080)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_title_font = SystemFont.new()
	_title_font.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
	for key in ["floor_0", "floor_1", "floor_2", "floor_3", "wall", "foliage", "rock_flowers", "lantern"]:
		var texture := FoodLibrary.read_texture(TERRAIN_ROOT + key + ".png")
		if texture == null:
			issues.append("Missing scenery: " + key)
		else:
			assets[key] = texture
	food_assets = food_library.load_biome(1)
	snake = Snake.new()
	snake.position = world_origin()
	add_child(snake)
	_build_ui()
	get_viewport().size_changed.connect(func() -> void:
		snake.position = world_origin()
		queue_redraw())
	queue_redraw()


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var controls := HBoxContainer.new()
	controls.position = Vector2(72, 912)
	controls.add_theme_constant_override("separation", 12)
	_ui.add_child(controls)
	var pose := Button.new()
	pose.text = "Change pose"
	pose.pressed.connect(func() -> void: set_pose(pose_index + 1))
	controls.add_child(pose)
	_grid_button = Button.new()
	_grid_button.text = "Grid"
	_grid_button.toggle_mode = true
	_grid_button.toggled.connect(set_grid)
	controls.add_child(_grid_button)
	_animation_button = Button.new()
	_animation_button.text = "Body wave"
	_animation_button.toggle_mode = true
	_animation_button.toggled.connect(func(enabled: bool) -> void:
		snake.animated = enabled
		_paused = not enabled
		queue_redraw())
	controls.add_child(_animation_button)
	var digestion_button := Button.new()
	digestion_button.text = "Digestion"
	digestion_button.toggle_mode = true
	digestion_button.toggled.connect(func(enabled: bool) -> void:
		snake.digestion = enabled
		snake._refresh())
	controls.add_child(digestion_button)
	var back := Button.new()
	back.text = "Earlier sprite lab"
	back.position = Vector2(72, 966)
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://presentation/sprite_lab.tscn"))
	_ui.add_child(back)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = world_origin() + Vector2(530, -66)
	pause.custom_minimum_size = Vector2(44, 42)
	pause.pressed.connect(func() -> void: _animation_button.button_pressed = not _animation_button.button_pressed)
	_ui.add_child(pause)


func set_pose(index: int) -> void:
	pose_index = posmod(index, Snake.reference_paths().size())
	snake.set_pose(pose_index)
	queue_redraw()


func set_grid(enabled: bool) -> void:
	show_grid = enabled
	snake.show_guides = enabled
	snake.queue_redraw()
	if _grid_button != null:
		_grid_button.set_pressed_no_signal(enabled)
	queue_redraw()


func set_clean_capture() -> void:
	# Keep the product header; hide only review controls at the bottom.
	for child in _ui.get_children():
		if child.position.y >= 900:
			child.hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_G: set_grid(not show_grid)
		KEY_P: set_pose(pose_index + 1)
		KEY_SPACE: _animation_button.button_pressed = not _animation_button.button_pressed


func _draw() -> void:
	var viewport := get_viewport_rect()
	draw_rect(viewport, Color("241a30"))
	var origin := world_origin()
	var world := Rect2(origin, Vector2(GRID * TILE))
	var cream := Color("f5dfb1")
	var gold := Color("c29b63")
	var title_size := _title_font.get_string_size("SINAPS", HORIZONTAL_ALIGNMENT_LEFT, -1, 52)
	draw_string(_title_font, Vector2((viewport.size.x - title_size.x) / 2, 82), "SINAPS", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, cream)
	draw_line(Vector2(72, 110), Vector2(viewport.size.x - 72, 110), gold.darkened(0.35), 1)
	draw_string(_title_font, origin + Vector2(0, -34), "TWILIGHT FOREST", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, cream)
	draw_rect(Rect2(world.position - Vector2.ONE * 12, world.size + Vector2.ONE * 24), Color("1a1828"))
	if assets.size() != 8:
		draw_string(ThemeDB.fallback_font, Vector2(40, 160), "Assets in preparation", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, cream)
		return
	draw_set_transform(origin)
	for y in GRID.y:
		for x in GRID.x:
			var variation := posmod(x * 17 + y * 7 + x * y, 4)
			draw_texture_rect(assets["floor_" + str(variation)], Rect2(Vector2(x, y) * TILE, Vector2.ONE * TILE), false, Color(0.8, 0.8, 0.9))
	_draw_environment()
	_draw_food()
	if show_grid:
		for y in GRID.y:
			for x in GRID.x:
				var color := Color(1, 0.4, 0.3, 0.3) if WALL_CELLS.has(Vector2i(x, y)) else Color(0.9, 0.83, 0.62, 0.35)
				draw_rect(Rect2(Vector2(x, y) * TILE, Vector2.ONE * TILE), color, false, 1)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(world.position - Vector2.ONE * 13, world.size + Vector2.ONE * 26), gold, false, 1)
	draw_string(_title_font, Vector2(72, 854), review_title(), HORIZONTAL_ALIGNMENT_LEFT, -1, 23, cream)
	draw_string(ThemeDB.fallback_font, Vector2(72, 884), review_subtitle(), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("b7a7b7"))


func review_title() -> String:
	return "Charlie · reference study"


func review_subtitle() -> String:
	return "Godot scene · static poses"


func _draw_environment() -> void:
	# Border decorations remain outside the route; walls occupy explicit cells.
	for point in [Vector2(-24, -49), Vector2(100, -44), Vector2(252, -51), Vector2(402, -48), Vector2(514, -43)]:
		_draw_asset("foliage", point)
	for point in [Vector2(0, 535), Vector2(158, 542), Vector2(335, 528), Vector2(490, 539)]:
		_draw_asset("foliage", point)
	for y in [80, 250, 430]:
		_draw_asset("foliage", Vector2(-55, y))
		_draw_asset("foliage", Vector2(538, y + 35))
	_draw_asset("rock_flowers", Vector2(-18, 495))
	_draw_asset("rock_flowers", Vector2(480, -20))
	_draw_asset("wall", Vector2(2, 2) * TILE)
	_draw_asset("wall", Vector2(7, 10) * TILE)
	_draw_asset("lantern", Vector2(-10, 10))
	_draw_asset("lantern", Vector2(537, 450))


func _draw_asset(key: String, position: Vector2) -> void:
	draw_texture(assets[key], position)


func _draw_food() -> void:
	if food_assets.is_empty() or snake == null or snake.path.is_empty():
		return
	var cell: Vector2i = snake.path[-1] + Vector2i.RIGHT
	var food_id := "blueberry"
	var region: Array = food_assets["frames"][food_id]["rect"]
	draw_texture_rect_region(food_assets["texture"], Rect2(Vector2(cell) * TILE, Vector2.ONE * TILE), Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3])))
