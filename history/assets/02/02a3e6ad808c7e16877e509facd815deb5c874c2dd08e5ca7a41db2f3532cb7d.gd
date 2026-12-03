extends "res://presentation/arena_review_v4.gd"
## Directional character review on the approved arena's camera and tile scale.

const SnakePath := preload("res://presentation/motion/snake_motion_path.gd")
const SnakeRig := preload("res://presentation/snake_rig.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")
const Shadow := preload("res://presentation/snake_shadow.gdshader")

var motion := SnakePath.new()
var rig := SnakeRig.new()
var snake_view := SubViewport.new()
var composite_view := SubViewport.new()
var composite := Sprite2D.new()
var composite_material := ShaderMaterial.new()
var ready_for_motion := false
var autoplay := true
var route_index := 0
var length_cells := 3
var meals_enabled := true
var _route_picker: OptionButton
var _length_picker: OptionButton
var _pause: CheckButton
var _reduced: CheckButton
var _feeding: CheckButton
var _bandana: CheckButton
var _status: Label


func _ready() -> void:
	super._ready()
	for viewport in [snake_view, composite_view]:
		viewport.size = GRID * TILE
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport.disable_3d = true
		add_child(viewport)
	# Load the registered views before measuring the contact envelope.
	motion.configure(Routes.cells(0))
	snake_view.add_child(rig)
	rig.configure(motion)
	issues.append_array(rig.issues)
	if not issues.is_empty():
		return
	composite_view.add_child(composite)
	composite.texture = snake_view.get_texture()
	composite.centered = false
	composite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	composite_material.shader = Shadow
	composite_material.set_shader_parameter("snake_image", snake_view.get_texture())
	composite.material = composite_material
	ready_for_motion = true
	_mode_button.hide()
	_direction_button.hide()
	_pixel_style_button.hide()
	_motion_study_button.text = tr("East study")
	_add_snake_controls()
	select_route(0)


func _add_snake_controls() -> void:
	var controls := _mode_button.get_parent()
	controls.custom_minimum_size.x = 175
	_route_picker = OptionButton.new()
	for label in [tr("Clockwise turns"), tr("Counterclockwise turns"), tr("S bends")]:
		_route_picker.add_item(label)
	_route_picker.item_selected.connect(select_route)
	controls.add_child(_route_picker)
	_length_picker = OptionButton.new()
	for count in [1, 2, 3, 6]:
		_length_picker.add_item(tr("Initial length · %d cells") % count, count)
	_length_picker.select(2)
	_length_picker.item_selected.connect(func(index: int) -> void: set_length(_length_picker.get_item_id(index)))
	controls.add_child(_length_picker)
	_feeding = CheckButton.new()
	_feeding.text = tr("Feeding")
	_feeding.button_pressed = true
	_feeding.toggled.connect(set_feeding)
	controls.add_child(_feeding)
	_bandana = CheckButton.new()
	_bandana.text = tr("Bandana")
	_bandana.button_pressed = true
	_bandana.toggled.connect(set_bandana)
	controls.add_child(_bandana)
	_pause = CheckButton.new()
	_pause.text = tr("Pause · Space")
	_pause.toggled.connect(set_motion_paused)
	controls.add_child(_pause)
	var restart := Button.new()
	restart.text = tr("Restart · R")
	restart.pressed.connect(reset_motion)
	controls.add_child(restart)
	_reduced = CheckButton.new()
	_reduced.text = tr("Reduced motion")
	_reduced.toggled.connect(set_reduced_motion)
	controls.add_child(_reduced)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.x = 175
	controls.add_child(_status)


func select_route(index: int) -> void:
	route_index = clampi(index, 0, Routes.ROUTES.size() - 1)
	if _route_picker != null:
		_route_picker.select(route_index)
	motion.configure(Routes.cells(route_index), length_cells * 48.0)
	var meals: Array[Dictionary] = []
	for index_in_route in Routes.MEALS[route_index].size():
		var cell: Vector2i = Routes.MEALS[route_index][index_in_route]
		var rail := Routes.rail_at_cell(motion.curve, cell)
		var tangent: Vector2 = motion.sample_rail(rail)["tangent"]
		var key: String = SnakeRig.ORDER[posmod(roundi(tangent.angle() / (PI / 4.0)), 8)]
		var info: Dictionary = rig.art[key]
		var source_heading := SnakeRig.point(info["heading"])
		var mouth_offset := (SnakeRig.point(info["mouth"]) - SnakeRig.point(info["anchor"])).dot(source_heading)
		var id: String = Routes.FOOD_IDS[index_in_route]
		var bounds: Rect2 = food_assets[id]["body_bounds"]
		var radius := absf(tangent.x) * bounds.size.x * 0.5 + absf(tangent.y) * bounds.size.y * 0.5
		var contact := rail - maxf(8.0, mouth_offset * SnakeRig.HEAD_SCALE) - radius
		if meals_enabled and contact >= length_cells * 48.0 + 12.0:
			meals.append({"id": id, "rail_distance": rail, "contact_distance": contact, "cell": [cell.x, cell.y]})
	motion.configure(Routes.cells(route_index), length_cells * 48.0, 72.0, meals)
	_pause.set_pressed_no_signal(false)
	_refresh_motion()


func set_length(count: int) -> void:
	length_cells = count
	for index in _length_picker.item_count:
		if _length_picker.get_item_id(index) == count:
			_length_picker.select(index)
	select_route(route_index)


func set_feeding(enabled: bool) -> void:
	meals_enabled = enabled
	_feeding.set_pressed_no_signal(enabled)
	select_route(route_index)


func set_bandana(enabled: bool) -> void:
	rig.show_bandana = enabled
	_bandana.set_pressed_no_signal(enabled)
	_refresh_motion()


func _process(delta: float) -> void:
	if ready_for_motion and autoplay:
		advance_motion(delta)


func advance_motion(delta: float) -> void:
	motion.advance(delta)
	_refresh_motion()


func seek_motion(time: float) -> void:
	motion.seek(time)
	_refresh_motion()


func reset_motion() -> void:
	motion.reset()
	_pause.set_pressed_no_signal(false)
	_refresh_motion()


func set_motion_paused(paused: bool) -> void:
	motion.set_paused(paused)
	_pause.set_pressed_no_signal(paused)
	_refresh_motion()


func set_reduced_motion(enabled: bool) -> void:
	rig.reduced_motion = enabled
	_reduced.set_pressed_no_signal(enabled)
	_refresh_motion()


func _refresh_motion() -> void:
	if not ready_for_motion:
		return
	rig.refresh()
	composite_material.set_shader_parameter("head_anchor", rig.head_position)
	composite_material.set_shader_parameter("shadows_enabled", show_shadows)
	_status.text = "\n".join([
		tr("Directional snake review"),
		tr("Food events · %d") % motion.ingestion_count,
		tr("Length · %.1f cells") % (motion.body_length / 48.0),
		tr("Complete · Restart to replay") if motion.finished else tr("Open jaw") if rig.jaw_open else tr("Moving") if motion.playing else tr("Paused"),
	])
	queue_redraw()


func _draw_food() -> void:
	if not ready_for_motion:
		return
	for food: Dictionary in motion.foods:
		if not food["visible"]:
			continue
		var asset: Dictionary = food_assets[food["id"]]
		var bounds: Rect2 = asset["body_bounds"]
		var position: Vector2 = food["position"] - bounds.get_center()
		if show_shadows:
			_draw_food_shadow(asset, position)
		if asset["outline"] != null:
			draw_texture(asset["outline"], position)
		draw_texture(asset["texture"], position)


func _draw_charlie() -> void:
	if ready_for_motion:
		draw_texture(composite_view.get_texture(), Vector2.ZERO)


func charlie_center() -> Vector2:
	return rig.head_position if ready_for_motion else super.charlie_center()


func _draw_guides() -> void:
	_draw_guide_lines(Vector2.ZERO, GRID, Color(0.94, 0.82, 0.61, 0.56))
	if not ready_for_motion:
		return
	var line := PackedVector2Array()
	for step in range(ceili(motion.body_length / 2.0) + 1):
		line.append(motion.sample(minf(step * 2.0, motion.body_length))["position"])
	draw_polyline(line, Color("7de0c8"), 1.0)
	for cell: Vector2i in Routes.ROUTES[route_index]:
		draw_circle(center_of(cell), 2.0, Color("f2d48a"))
	draw_circle(rig.body_socket, 3.0, Color("ff9aa5"))
	draw_circle(rig.cloth_root_world, 2.0, Color("f2d48a"))


func set_shadows(enabled: bool) -> void:
	super.set_shadows(enabled)
	if ready_for_motion:
		composite_material.set_shader_parameter("shadows_enabled", enabled)


func _open_motion_study() -> void:
	get_tree().change_scene_to_file("res://presentation/arena_motion_review.tscn")


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				set_motion_paused(motion.playing)
				return
			KEY_R:
				reset_motion()
				return
			KEY_G:
				set_grid(not show_grid)
			KEY_O:
				set_shadows(not show_shadows)
