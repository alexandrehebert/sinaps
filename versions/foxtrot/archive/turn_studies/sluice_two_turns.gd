extends "res://archive/turn_studies/sluice_south_west_turn.gd"

const SHARED_OUTLINE := preload("res://game/sluice/presentation/materials/sluice_outline.gdshader")
const PIXEL_SCALE := 2

@export var unified_outline := false
@export var opening_gaze_ease := 0.0
@export var start_at_half_resolution := false
@export var allow_half_resolution_preview := false
@export_enum("Authored holds:0", "Five poses:5", "Three poses:3") var start_pose_count := 0

@onready var east_head = $Panel/EastHead

var _snake: CanvasGroup
var _snake_viewport: SubViewport
var _snake_display: Sprite2D
var _pose_count := 0


func _ready() -> void:
	east_head.configure(CELLS, FLOOR)
	super._ready()
	var raster_preview := start_at_half_resolution or allow_half_resolution_preview
	if unified_outline or raster_preview:
		_snake = CanvasGroup.new()
		_snake.name = "Snake"
		_snake.fit_margin = 2.0
		_snake.clear_margin = 3.0
		if unified_outline:
			var shader_material := ShaderMaterial.new()
			shader_material.shader = SHARED_OUTLINE
			_snake.material = shader_material
		$Panel.add_child(_snake)
		body.reparent(_snake, false)
		head.reparent(_snake, false)
		east_head.reparent(_snake, false)
	if raster_preview:
		_snake_viewport = SubViewport.new()
		_snake_viewport.name = "SnakeRaster"
		# Round the odd-sized panel up to a whole pair of display pixels.
		_snake_viewport.size = Vector2i((Vector2(PANEL) / PIXEL_SCALE).ceil())
		_snake_viewport.transparent_bg = true
		_snake_viewport.disable_3d = true
		$Panel.add_child(_snake_viewport)
		_snake_display = Sprite2D.new()
		_snake_display.centered = false
		_snake_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_snake_display.texture = _snake_viewport.get_texture()
		_snake_display.scale = Vector2.ONE * PIXEL_SCALE
		$Panel.add_child(_snake_display)
		_set_half_resolution(start_at_half_resolution)
	if start_pose_count != 0:
		_set_pose_count(start_pose_count)


func _set_half_resolution(enabled: bool) -> void:
	if enabled:
		_snake.reparent(_snake_viewport, false)
		_snake.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_snake.scale = Vector2.ONE / PIXEL_SCALE
		_snake_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		if _snake.get_parent() != $Panel:
			_snake.reparent($Panel, false)
		_snake.scale = Vector2.ONE
		_snake_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_snake_display.visible = enabled
	_update_caption()
	_put_head_pose()


func _set_pose_count(count: int) -> void:
	var east_poses := [1, 4, 6, 9, 12] if count == 5 else [1, 6, 12]
	var east_omitted := PackedInt32Array()
	var west_omitted := PackedInt32Array()
	for pose in range(1, 13):
		if not east_poses.has(pose):
			east_omitted.append(pose)
		if not east_poses.has(13 - pose):
			west_omitted.append(pose)
	east_head.set_omitted_held_poses(east_omitted)
	head.set_omitted_held_poses(west_omitted)
	_pose_count = count
	_update_caption()
	_put_head_pose()


func _update_caption() -> void:
	var half_resolution := _snake_display != null and _snake_display.visible
	var scale_label := "Half-resolution snake · 2×" if half_resolution else "Full-resolution snake"
	if _pose_count > 0:
		scale_label = "%d poses per turn · %s" % [_pose_count, "2× raster" if half_resolution else "Full raster"]
	$Caption.text = "East → South → West · " + scale_label


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_P:
				if _snake_display != null:
					_set_half_resolution(not _snake_display.visible)
					get_viewport().set_input_as_handled()
					return
			KEY_3, KEY_5:
				if _pose_count > 0:
					_set_pose_count(3 if event.physical_keycode == KEY_3 else 5)
					get_viewport().set_input_as_handled()
					return
	super._unhandled_key_input(event)


func _head_direction(progress: float, travel_direction: Vector2) -> Vector2:
	var gaze := super._head_direction(progress, travel_direction)
	if opening_gaze_ease > 0.0 and _elapsed < opening_gaze_ease:
		var lead := angle_difference(travel_direction.angle(), gaze.angle())
		gaze = travel_direction.rotated(lead * smoothstep(0.0, opening_gaze_ease, _elapsed))
		guides.show_pose(_ground, travel_direction, gaze)
	return gaze


func _put_head_pose() -> void:
	# Both strips contain the same south-facing pixels at the same socket.
	var use_east := absf(_yaw) <= PI / 2.0
	east_head.visible = use_east
	head.visible = not use_east
	if use_east:
		east_head.put_pose(_ground, _yaw)
	else:
		super._put_head_pose()
	if _snake_display != null:
		var active: Sprite2D = east_head if use_east else head
		var cel_offset := -Vector2(active._cel_socket())
		if _snake_display.visible:
			# Keep the held drawing on a fixed texel phase as the socket
			# glides. The logical position still drives the body and shadow.
			var cel_origin := active.position + cel_offset
			cel_offset += cel_origin.snapped(Vector2.ONE * PIXEL_SCALE) - cel_origin
		active.offset = cel_offset
