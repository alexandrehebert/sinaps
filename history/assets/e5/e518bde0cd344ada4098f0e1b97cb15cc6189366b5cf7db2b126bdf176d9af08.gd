extends "res://presentation/arena_review_v4.gd"
## Approved-art movement study, with one shared contact, growth and digestion timeline.

const CONTACT_FOOD_ID := "rosehip"
const ContactCalibration := preload("res://presentation/motion_contact_calibration.gd")
const MotionPath := preload("res://presentation/arena_motion_path.gd")
const MotionBody := preload("res://presentation/arena_motion_body.gd")
const CompositeShader := preload("res://presentation/arena_motion_composite.gdshader")

var motion := MotionPath.new()
var animated_body := MotionBody.new()
var snake_view := SubViewport.new()
var composite_view := SubViewport.new()
var composite := Sprite2D.new()
var composite_material := ShaderMaterial.new()
var ready_for_motion := false
var autoplay := true
var _pause_button: CheckButton
var _status: Label


func _ready() -> void:
	super._ready()
	if not charlie_assets.has("e") or not food_assets.has(CONTACT_FOOD_ID):
		issues.append("Motion study requires the East painting and its contact food")
		return
	var east: Dictionary = charlie_assets["e"]
	var texture: Texture2D = east["finished_texture"]
	var anchor: Vector2 = east["anchor"]
	var head := center_of(HEAD_CELLS["e"])
	var splice := head - Vector2(anchor.x - ComparisonPose.SPLICE_X, 0)
	var food: Dictionary = food_assets[CONTACT_FOOD_ID]
	var food_position_on_board := food_center(CONTACT_FOOD_ID)
	var contact := ContactCalibration.distance(texture.get_image(), anchor, head, food, food_position_on_board)
	if not is_finite(contact):
		issues.append("The mouth and food have no common contact row")
		return
	motion.configure(splice, contact, 72.0, food_position_on_board.x - splice.x)
	_build_composite(texture, anchor)
	ready_for_motion = true
	_mode_button.disabled = true
	_direction_button.disabled = true
	_pixel_style_button.disabled = true
	_motion_study_button.text = tr("Static review")
	_add_motion_controls()
	_refresh_motion()


func _build_composite(texture: Texture2D, anchor: Vector2) -> void:
	for viewport in [snake_view, composite_view]:
		viewport.size = GRID * TILE
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport.disable_3d = true
		add_child(viewport)
	snake_view.add_child(animated_body)
	animated_body.configure(texture.get_image(), anchor, motion)
	composite_view.add_child(composite)
	composite.texture = snake_view.get_texture()
	composite.centered = false
	composite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	composite_material.shader = CompositeShader
	composite_material.set_shader_parameter("snake_image", snake_view.get_texture())
	composite.material = composite_material


func _add_motion_controls() -> void:
	var controls := _mode_button.get_parent()
	_pause_button = CheckButton.new()
	_pause_button.text = tr("Pause · Space")
	_pause_button.toggled.connect(set_motion_paused)
	controls.add_child(_pause_button)
	var reset := Button.new()
	reset.text = tr("Restart · R")
	reset.pressed.connect(reset_motion)
	controls.add_child(reset)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(175, 0)
	controls.add_child(_status)


func _open_motion_study() -> void:
	get_tree().change_scene_to_file("res://presentation/arena_review_v4.tscn")


func _process(delta: float) -> void:
	if ready_for_motion and autoplay and motion.playing and not motion.finished:
		advance_motion(delta)


func advance_motion(delta: float) -> void:
	motion.advance(delta)
	_refresh_motion()


func seek_motion(time: float) -> void:
	var was_paused := not motion.playing
	motion.reset()
	motion.advance(time)
	motion.set_paused(was_paused)
	_refresh_motion()


func reset_motion() -> void:
	motion.reset()
	_pause_button.set_pressed_no_signal(false)
	_refresh_motion()


func set_motion_paused(paused: bool) -> void:
	motion.set_paused(paused)
	_pause_button.set_pressed_no_signal(paused)
	_refresh_motion()


func _refresh_motion() -> void:
	if not ready_for_motion:
		return
	animated_body.refresh()
	composite_material.set_shader_parameter("head_anchor", animated_body.head_position)
	composite_material.set_shader_parameter("shadows_enabled", show_shadows)
	_status.text = "\n".join([
		tr("East profile study"),
		tr("Food events · %d") % motion.ingestion_count,
		tr("Growth · %.0f / %.0f px") % [motion.growth, MotionPath.GROWTH_DISTANCE],
	])
	if motion.finished:
		_status.text += "\n" + tr("Complete · Restart to replay")
	elif motion.growth > 0.0 and motion.growth < MotionPath.GROWTH_DISTANCE:
		_status.text += "\n" + tr("Growing · tail holds one step")
	elif motion.travel >= motion.maximum_travel:
		_status.text += "\n" + tr("Final pose · food stays in place")
	elif motion.growth >= MotionPath.GROWTH_DISTANCE:
		_status.text += "\n" + tr("Moving · tail following again")
	queue_redraw()


func charlie_center() -> Vector2:
	if ready_for_motion:
		return animated_body.head_position
	return super.charlie_center()


func _draw_food() -> void:
	for id: String in FOOD_CELLS:
		if id == CONTACT_FOOD_ID and ready_for_motion and not motion.food_visible:
			continue
		if not food_assets.has(id):
			continue
		var asset: Dictionary = food_assets[id]
		var position := food_position(id)
		if show_shadows:
			_draw_food_shadow(asset, position)
		if asset["outline"] != null:
			draw_texture(asset["outline"], position)
		draw_texture(asset["texture"], position)


func _draw_charlie() -> void:
	if ready_for_motion:
		draw_texture(composite_view.get_texture(), Vector2.ZERO)


func _draw_guides() -> void:
	super._draw_guides()
	if not ready_for_motion:
		return
	var centerline := PackedVector2Array()
	for step in range(ceili(motion.body_length / 3.0) + 1):
		centerline.append(motion.sample(minf(step * 3.0, motion.body_length))["position"])
	centerline.append(animated_body.head_position)
	draw_polyline(centerline, Color("7de0c8"), 1.0)
	for cell: Vector2i in MotionPath.ROUTE_CELLS:
		draw_circle(center_of(cell), 2.0, Color("f2d48a"))


func set_direction(key: String) -> void:
	if not ready_for_motion:
		super.set_direction(key)


func set_shadows(enabled: bool) -> void:
	super.set_shadows(enabled)
	if ready_for_motion:
		composite_material.set_shader_parameter("shadows_enabled", enabled)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				set_motion_paused(motion.playing)
				return
			KEY_R:
				reset_motion()
				return
	super._unhandled_key_input(event)
