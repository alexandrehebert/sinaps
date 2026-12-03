extends "res://presentation/reference_scene.gd"

const CoordinatedSnake = preload("res://presentation/coordinated_snake.gd")
var _play_button: Button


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
	snake = CoordinatedSnake.new()
	snake.position = world_origin()
	add_child(snake)
	issues.append_array(snake.issues)
	_build_ui()
	get_viewport().size_changed.connect(func() -> void:
		snake.position = world_origin()
		snake._update_state(not snake.playing)
		queue_redraw())
	queue_redraw()


func review_title() -> String:
	return "Charlie · coordinated rig"


func review_subtitle() -> String:
	return "East master · test rotations · bite anticipation without jaw animation"


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var row := HBoxContainer.new()
	row.position = Vector2(72, 912)
	row.add_theme_constant_override("separation", 10)
	_ui.add_child(row)
	_play_button = Button.new()
	_play_button.text = "Pause"
	_play_button.pressed.connect(_toggle_play)
	row.add_child(_play_button)
	_grid_button = Button.new()
	_grid_button.text = "Attachments"
	_grid_button.toggle_mode = true
	_grid_button.toggled.connect(set_grid)
	row.add_child(_grid_button)
	var slow := Button.new()
	slow.text = "Slow motion"
	slow.toggle_mode = true
	slow.toggled.connect(func(enabled: bool) -> void: snake.time_scale = 0.25 if enabled else 1.0)
	row.add_child(slow)
	var reset := Button.new()
	reset.text = "Restart"
	reset.pressed.connect(func() -> void:
		snake.reset_demo()
		queue_redraw())
	row.add_child(reset)
	var previous := Button.new()
	previous.text = "Previous reference"
	previous.position = Vector2(72, 966)
	previous.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://presentation/reference_scene.tscn"))
	_ui.add_child(previous)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = world_origin() + Vector2(530, -66)
	pause.custom_minimum_size = Vector2(44, 42)
	pause.pressed.connect(_toggle_play)
	_ui.add_child(pause)


func _toggle_play() -> void:
	snake.set_paused(snake.playing)
	_play_button.text = "Pause" if snake.playing else "Resume"


func set_grid(enabled: bool) -> void:
	show_grid = enabled
	snake.show_guides = enabled
	snake._update_state(not snake.playing)
	if _grid_button != null:
		_grid_button.set_pressed_no_signal(enabled)
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_G: set_grid(not show_grid)
		KEY_SPACE: _toggle_play()
		KEY_R: snake.reset_demo()


func _process(_delta: float) -> void:
	# Redraw food from the same state that drives the mouth and digestion.
	queue_redraw()


func _draw_food() -> void:
	if food_assets.is_empty() or snake == null or not snake.food_visible:
		return
	var region: Array = food_assets["frames"]["blueberry"]["rect"]
	var position: Vector2 = snake.food_position() - Vector2.ONE * 24
	draw_texture_rect_region(food_assets["texture"], Rect2(position, Vector2.ONE * 48), Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3])))
