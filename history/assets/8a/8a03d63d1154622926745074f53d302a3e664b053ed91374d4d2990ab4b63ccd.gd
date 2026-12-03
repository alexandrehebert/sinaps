extends Node2D
## A steerable, full-length turn and two source-matched reference plates.

const ART := "res://art/runtime/sluice-source-milestone-v1/"
const SOURCE_BOARD := preload("res://live_sluice_turn.gd")
const GUIDES := preload("res://natural_sluice_guides.gd")
const INK := preload("res://sluice_outline.gdshader")
const HEAD_PALETTE := preload("res://sluice_head_palette.gdshader")
const PANEL_SIZE := Vector2i(495, 495)
const VIEWPORT_SIZE := Vector2i(1038, 576)
const COMPARISON_LEFT := Vector2i(16, 48)
const COMPARISON_RIGHT := Vector2i(527, 48)
const PLAY_ORIGIN := Vector2i(271, 48)
const HEAD_SOCKET := Vector2(54, 83)
const HEAD_POSES := ["down", "diagonal", "left"]
const HEAD_EYE_ROWS := [66.0, 52.0, 49.0]
const DIAGONAL_SOCKET_X := 47.0
# The two side drawings have different framing. Match their eye-to-rail
# distances in Play while keeping the source registrations in the stills.
const LEFT_PROFILE_EYE_X := 39.0
const RIGHT_PROFILE_EYE_X := 105.0
const RIGHT_PLAY_SOCKET_X := RIGHT_PROFILE_EYE_X - (HEAD_SOCKET.x - LEFT_PROFILE_EYE_X)
const HEAD_DIRECTIONS := [Vector2.DOWN, Vector2(-0.70710678, 0.70710678), Vector2.LEFT]
const DIAGONAL_START := 0.25
const EXIT_START := 0.625
const SPEED := 119.0
const SHADOW := Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)
const LABEL := Color("ffe0aa")
const TURN_SCENES := [
	"res://sluice_source_milestone.tscn",
	"res://sluice_source_down_right.tscn",
	"res://sluice_source_right_down.tscn",
	"res://sluice_source_left_down.tscn",
]

enum View { DOWN, EXIT, PLAY }

# Whole-pixel shifts onto the centerlines of the painted board. Move the
# source pixels and live rail together, preserving the painted silhouette.
const GRID_OFFSETS := {View.DOWN: Vector2i(-3, 0), View.EXIT: Vector2i(-8, 10)}

# Tail, bend and neck landmarks traced in the 495 px source panel coordinates.
const REFERENCE_RAILS := {
	View.DOWN: [
		[Vector2(82, 223), Vector2.ZERO, Vector2(15, 0)],
		[Vector2(305, 223), Vector2(-46, 0), Vector2(31, 0)],
		[Vector2(347, 257), Vector2(0, -24), Vector2(0, 24)],
		[Vector2(346, 337), Vector2(0, -18), Vector2.ZERO],
	],
	View.EXIT: [
		[Vector2(327, 107), Vector2.ZERO, Vector2(19, 5)],
		[Vector2(351, 152), Vector2(0, -23), Vector2(0, 38)],
		[Vector2(351, 303), Vector2(0, -29), Vector2(0, 24)],
		[Vector2(319, 340.5), Vector2(22, 0), Vector2(-26, 0)],
		[Vector2(232, 340.5), Vector2(23, 0), Vector2(-22, 0)],
		[Vector2(184, 337), Vector2(15, 0), Vector2(-14, 0)],
		[Vector2(137, 340), Vector2(20, 0), Vector2.ZERO],
	],
}

# Native east-facing reference from the top-left source panel.
const RIGHT_OFFSET := Vector2i(-3, -8)
const RIGHT_RAIL := [
	[Vector2(92, 107), Vector2.ZERO, Vector2(0, 24)],
	[Vector2(91, 195), Vector2(0, -25), Vector2(0, 20)],
	[Vector2(122, 230), Vector2(-19, 0), Vector2(28, 0)],
	[Vector2(311, 230), Vector2(-42, 0), Vector2.ZERO],
]


class TurnBody extends "res://natural_sluice_body.gd":
	const ENTRY := Vector2(407.0, 382.0)
	const RIGHT_DOWN_ENTRY := Vector2(377.0, 94.0)
	const LEFT_DOWN_ENTRY := Vector2(121.0, 94.0)
	const START := -55.0
	const CLEARANCE := 7.0
	# Source Left contour sampled in pixels behind the neck socket. The y/z
	# components are the lower and upper silhouette edges relative to the socket.
	const LEFT_SHOULDER := [
		Vector3(0, 0, -26),
		Vector3(18, 6, -23),
		Vector3(34, 11, -21),
		Vector3(45, 15, -19),
		Vector3(51, 16, -19),
		Vector3(60, 18, -19),
		Vector3(66, 19, -19),
		Vector3(96, 19, -19),
	]
	# Native Right outline starts rising in the last 24 px. The lower
	# silhouette climbs only about 5 px before the cloth covers it.
	const RIGHT_COLLAR_LENGTH := 24.0
	const RIGHT_BELLY_RISE := 5.0
	const RIGHT_SHOULDER_RISE := 3.0
	const RIGHT_COLLAR_OVERLAP := 6.0
	const RIGHT_BEND_SETTLE_LENGTH := 16.0
	const RIM_OUTSET := 2.0

	var station := START
	var uses_right_profile := false
	var approach_x := 0.0
	var reference_rail: Curve2D

	func _travel_distance(_progress: float) -> float:
		if reference_rail != null:
			return BODY_LENGTH
		return station

	func exit_station() -> float:
		return _curve_length

	func finish_station() -> float:
		return exit_station() + BODY_LENGTH + CLEARANCE

	func guide_path() -> PackedVector2Array:
		var start := START - BODY_LENGTH
		var span := finish_station() - start
		var segments := ceili(span / 3.0)
		var points := PackedVector2Array()
		for index in range(segments + 1):
			points.append(_rail_point(start + span * float(index) / segments))
		return points

	func _rail_point(distance: float) -> Vector2:
		if reference_rail != null:
			return reference_rail.sample_baked(distance * reference_rail.get_baked_length() / BODY_LENGTH)
		if approach_x != 0.0:
			var entry := RIGHT_DOWN_ENTRY if approach_x > 0.0 else LEFT_DOWN_ENTRY
			if distance < 0.0:
				return entry + Vector2(approach_x * distance, 0.0)
			return entry + _arc_point(distance) * Vector2(approach_x, 1.0) \
				+ Vector2.DOWN * maxf(distance - exit_station(), 0.0)
		if distance < 0.0:
			return ENTRY + Vector2.DOWN * distance
		if distance < exit_station():
			var bend := _arc_point(distance)
			return ENTRY + Vector2(-bend.y, bend.x)
		return ENTRY + Vector2(-TURN_SPAN - (distance - exit_station()), TURN_SPAN)

	func _rail_tangent(distance: float) -> Vector2:
		if reference_rail != null:
			return (_rail_point(distance + 1.0) - _rail_point(distance - 1.0)).normalized()
		if approach_x != 0.0:
			return Vector2.from_angle(_turn_angle(clampf(distance / exit_station(), 0.0, 1.0))) \
				* Vector2(approach_x, 1.0)
		if distance < 0.0:
			return Vector2.DOWN
		if distance >= exit_station():
			return Vector2.LEFT
		return Vector2.DOWN.rotated(_turn_angle(distance / exit_station()))

	func _neck_seating(_station: float, forward: Vector2) -> Vector2:
		if approach_x != 0.0 and reference_rail == null:
			# Seat the end inside the diagonal cloth before that cel appears.
			var phase := station / exit_station()
			var reach := smoothstep(0.0, DIAGONAL_START, phase)
			var release := smoothstep(EXIT_START, 1.0, phase)
			var profile_seat := Vector2(4.0, -5.0) if approach_x < 0.0 else Vector2(5.0, -4.0)
			var diagonal_seat := Vector2(7.0, -6.0) if approach_x < 0.0 else Vector2(12.0, -6.0)
			var seating := profile_seat.lerp(diagonal_seat, reach)
			return seating.lerp(Vector2(0.0, -3.0), release) * Vector2(approach_x, 1.0)
		if not uses_right_profile:
			return Vector2.ZERO
		return forward * RIGHT_COLLAR_OVERLAP * smoothstep(0.98, 1.0, -forward.x)

	func _neck_profile(forward: Vector2) -> float:
		# Use the same rising neck as Down → Left while the Right head
		# leads the bend, then settle into the fitted straight collar.
		if reference_rail != null or approach_x != 0.0:
			return 0.0
		var lift := super._neck_profile(forward)
		return lift * _right_bend_neck_weight() if uses_right_profile else lift

	func _right_bend_neck_weight() -> float:
		if reference_rail != null:
			return 0.0
		var exit := exit_station()
		var leading := smoothstep(0.42, EXIT_START, station / exit)
		var settling := smoothstep(exit, exit + RIGHT_BEND_SETTLE_LENGTH, station)
		return leading * (1.0 - settling)

	func _outer_edge(cursor: float, section: float, edge: Vector2) -> Vector2:
		if reference_rail != null or approach_x != 0.0:
			return edge
		var exit := exit_station()
		var angle := clampf(section / exit, 0.0, 1.0) * PI / 2.0
		# Set the radius from the full horizontal width so the circle's
		# outgoing tangent is the straight body's edge at its natural width.
		var radius := TURN_SPAN + max_half_width
		var vertical_half_width := max_half_width - vertical_half_width_reduction
		var center := ENTRY + Vector2(vertical_half_width - radius, 0.0)
		var circle := center + Vector2.from_angle(angle) * radius
		circle.y += minf(section, 0.0)
		circle.x -= maxf(section - exit, 0.0)
		var weight := smoothstep(-12.0, 0.0, section)
		weight *= 1.0 - smoothstep(exit, exit + 22.0, section)
		weight *= smoothstep(0.0, 15.0, cursor - section)
		weight *= smoothstep(0.0, tail_taper_length, section - cursor + BODY_LENGTH)
		return edge.lerp(circle, weight)

	func _neck_edge_offsets(behind: float, head: Vector2, head_direction: Vector2,
			section_direction: Vector2, edges_y: Vector2) -> Vector2:
		if approach_x != 0.0 and reference_rail == null:
			# Keep the profile level until the collar, then raise the lower
			# edge under the cloth. Release this fit into the tangent bend.
			var weight := 1.0 - smoothstep(0.0, DIAGONAL_START, station / exit_station())
			var collar := 1.0 - smoothstep(0.0, RIGHT_COLLAR_LENGTH, behind)
			var edges := Vector2(head.y - max_half_width - RIGHT_SHOULDER_RISE * collar,
				head.y + max_half_width - RIGHT_BELLY_RISE * collar)
			if approach_x < 0.0:
				edges = Vector2(edges.y, edges.x)
			return (edges - edges_y) * weight * (1.0 - smoothstep(20.0, 25.0, behind))
		if uses_right_profile:
			# The base mesh only tapers within 25 px of the neck. Restore
			# full width there until the belly reaches the cloth overlap.
			if behind >= 25.0:
				return Vector2.ZERO
			var horizontal := smoothstep(0.98, 1.0, -section_direction.x)
			if reference_rail != null:
				behind *= reference_rail.get_baked_length() / BODY_LENGTH
			var into_collar := 1.0 - smoothstep(0.0, RIGHT_COLLAR_LENGTH, behind)
			var shoulder := RIGHT_SHOULDER_RISE * into_collar * smoothstep(0.0, 8.0, behind)
			var belly := RIGHT_BELLY_RISE * into_collar
			var fitted_edges := Vector2(head.y + max_half_width - belly,
				head.y - max_half_width - shoulder)
			return (fitted_edges - edges_y) * horizontal * (1.0 - _right_bend_neck_weight())
		var profile_weight := smoothstep(0.65, 0.98, -head_direction.x)
		profile_weight *= smoothstep(0.68, 0.98, -section_direction.x)
		if is_zero_approx(profile_weight):
			return Vector2.ZERO
		if reference_rail != null:
			behind *= reference_rail.get_baked_length() / BODY_LENGTH
		profile_weight *= 1.0 - smoothstep(72.0, 96.0, behind)
		if is_zero_approx(profile_weight):
			return Vector2.ZERO
		for index in range(1, LEFT_SHOULDER.size()):
			var next: Vector3 = LEFT_SHOULDER[index]
			if behind > next.x:
				continue
			var previous: Vector3 = LEFT_SHOULDER[index - 1]
			var section := previous.lerp(next, inverse_lerp(previous.x, next.x, behind))
			# The live outline extends out from the mesh. Keep it within
			# the measured silhouette instead of adding to its width.
			var fill_edges := Vector2(head.y + section.y + 1.0 - RIM_OUTSET,
				head.y + section.z + RIM_OUTSET)
			return (fill_edges - edges_y) * profile_weight
		return Vector2.ZERO


@export var right_turn := false
@export var right_to_down := false
@export var left_to_down := false
@export var bandana_color := Color("e09139"):
	set(value):
		bandana_color = value
		_bandana_picker.color = value
		if _head_material != null:
			_head_material.set_shader_parameter("bandana_color", value)

var view := View.DOWN
var body := TurnBody.new()
var pose: Dictionary
var head_cel := -1
var turn_queued := false
var moving := false
var tail_clear := false
var _live_reference := false
var _floor: Texture2D
var _body_material: ShaderMaterial
var _body_outline: ShaderMaterial
var _head: Sprite2D
var _head_material: ShaderMaterial
var _shadow: Polygon2D
var _paint: Dictionary
var _stage := Node2D.new()
var _guide_view := SubViewport.new()
var _guides := GUIDES.new()
var _play_guides := Sprite2D.new()
var _comparison_guides := Sprite2D.new()
var _timeline := HSlider.new()
var _bandana_picker := ColorPickerButton.new()
var _distance_per_frame := SPEED / Engine.physics_ticks_per_second


func _ready() -> void:
	var window := get_window()
	window.content_scale_size = VIEWPORT_SIZE
	if window.size != VIEWPORT_SIZE:
		window.size = VIEWPORT_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for facing in [_entry_facing(), _exit_facing()]:
		for layer in ["reference", "grid-body", "grid-shadow", "head"]:
			var key := "%s-%s" % [facing, layer]
			_paint[key] = load(ART + key + ".png") as Texture2D
	_paint["entry-grid-reference"] = _grid_reference(_entry_facing(), _reference_offset(View.DOWN))
	_paint["exit-grid-reference"] = _grid_reference(_exit_facing(), _reference_offset(View.EXIT))
	var board_source := SOURCE_BOARD.new()
	_floor = board_source._clean_board()
	board_source.free()
	add_child(_stage)
	_stage.position = Vector2(PLAY_ORIGIN)

	_shadow = Polygon2D.new()
	_shadow.color = SHADOW
	_stage.add_child(_shadow)

	var body_ink := CanvasGroup.new()
	body_ink.fit_margin = 3.0
	body_ink.clear_margin = 4.0
	_body_outline = ShaderMaterial.new()
	_body_outline.shader = INK
	_body_outline.set_shader_parameter("source_body_ink", true)
	body_ink.material = _body_outline
	_stage.add_child(body_ink)
	body_ink.add_child(body)
	body.match_profile_neck = true
	body.use_full_body_paint = true
	body.vertical_half_width_reduction = 2.0
	body.neck_blend_length = 36.0 if right_turn else 76.0
	body.neck_rise = 22.0
	body.uses_right_profile = right_turn or right_to_down
	body.approach_x = 1.0 if right_to_down else (-1.0 if left_to_down else 0.0)
	body.curvature_ramp = 0.08
	body._prepare_rail()
	body.configure(null)
	_body_material = body._skin.material as ShaderMaterial
	_body_material.set_shader_parameter("use_source_body_paint", true)
	for facing in [_entry_facing(), _exit_facing()]:
		for layer in ["native-body", "native-olive"]:
			var key := "%s-%s" % [facing, layer]
			_paint[key] = load(ART + key + ".png") as Texture2D
	var play_prefix := "play-right" if right_turn or right_to_down else "play"
	for layer in ["base", "cream"]:
		_paint["play-" + layer] = load(ART + play_prefix + "-native-" + layer + ".png") as Texture2D
	_body_material.set_shader_parameter("source_vertical", load(ART + "vertical-native-body.png"))

	_head = Sprite2D.new()
	_head.centered = false
	_head_material = ShaderMaterial.new()
	_head_material.shader = HEAD_PALETTE
	_head_material.set_shader_parameter("bandana_color", bandana_color)
	_head.material = _head_material
	_stage.add_child(_head)

	_guide_view.size = PANEL_SIZE
	_guide_view.transparent_bg = true
	_guide_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_guide_view)
	if left_to_down:
		_guides.legend_offset.x = PANEL_SIZE.x - 160
	_guide_view.add_child(_guides)
	for sprite in [_play_guides, _comparison_guides]:
		sprite.texture = _guide_view.get_texture()
		sprite.centered = false
		add_child(sprite)
	_comparison_guides.position = Vector2(COMPARISON_RIGHT)
	_timeline.name = "TurnFrame"
	_timeline.position = Vector2(PLAY_ORIGIN) + Vector2(55, 500)
	_timeline.size = Vector2(326, 24)
	_timeline.max_value = ceilf((body.finish_station() - TurnBody.START) / _distance_per_frame)
	_timeline.step = 1.0
	_timeline.tooltip_text = "Select a frame. Press %s to play from there, or R to reset." % _exit_facing().capitalize()
	_timeline.value_changed.connect(_seek_frame)
	_timeline.drag_started.connect(_pause_for_scrub)
	_timeline.drag_ended.connect(func(_changed: bool) -> void: _timeline.release_focus())
	add_child(_timeline)
	_bandana_picker.position = Vector2(214, 12)
	_bandana_picker.size = Vector2(40, 24)
	_bandana_picker.edit_alpha = false
	_bandana_picker.color = bandana_color
	_bandana_picker.tooltip_text = "Change the bandana color for every pose."
	_bandana_picker.color_changed.connect(func(color: Color) -> void: bandana_color = color)
	add_child(_bandana_picker)
	_set_view(View.PLAY)


func _physics_process(delta: float) -> void:
	if view != View.PLAY or not moving:
		return
	var limit := body.finish_station() if turn_queued else 0.0
	body.station = minf(body.station + SPEED * delta, limit)
	moving = body.station < limit
	_update_pose()


func _pause_for_scrub() -> void:
	moving = false
	queue_redraw()


func _seek_frame(frame: float) -> void:
	if view != View.PLAY:
		return
	moving = false
	body.station = minf(TurnBody.START + frame * _distance_per_frame, body.finish_station())
	turn_queued = body.station > 0.0
	_update_pose()


func _update_pose() -> void:
	pose = body.set_travel(0.0)
	var next_cel := 2 if view == View.EXIT else 0
	if view == View.PLAY:
		var progress := body.station / body.exit_station()
		if progress >= EXIT_START:
			next_cel = 2
		elif progress >= DIAGONAL_START:
			next_cel = 1
	if next_cel != head_cel:
		var facing := _cel_facing(next_cel)
		_head.texture = load(ART + facing + "-head-fill.png") as Texture2D
		_head_material.set_shader_parameter("painted_inner_edge", next_cel == 1)
		_head_material.set_shader_parameter("bandana_shades", load(ART + facing + "-bandana-shades.png"))
		head_cel = next_cel
	var head_position := _board_point(pose.ground) - HEAD_SOCKET
	if view == View.PLAY:
		# Register each drawing to the same eye line for every travel direction.
		head_position.y += HEAD_EYE_ROWS[2] - head_eye_row()
		if head_cel == 1:
			var socket_x := 144.0 - DIAGONAL_SOCKET_X if right_turn or right_to_down else DIAGONAL_SOCKET_X
			head_position.x += HEAD_SOCKET.x - socket_x
		elif _cel_facing(head_cel) == "right":
			head_position.x += HEAD_SOCKET.x - RIGHT_PLAY_SOCKET_X
	if view != View.PLAY and _reference_facing(view) == "right":
		head_position.y += 2.0
	_head.position = head_position.round()
	if view == View.PLAY:
		_guides.show_pose(_board_point(pose.ground), _board_direction(pose.forward),
			_gaze_direction())
		var frame := roundf((body.station - TurnBody.START) / _distance_per_frame)
		_timeline.set_value_no_signal(_timeline.max_value if body.station >= body.finish_station() else frame)
	tail_clear = body.station - body.BODY_LENGTH >= body.exit_station()
	_update_shadow()
	queue_redraw()


func _update_shadow() -> void:
	var footprint := PackedVector2Array()
	var profile := absf(pose.forward.x)
	var profile_center := Vector2(9.0, 24.0)
	var profile_size := Vector2(39.0, 14.0)
	var shear := 0.0
	if _mirrors_body() or (right_to_down and view == View.PLAY):
		# In the Right painting the shadow widens under the muzzle. Fit
		# it in board coordinates so reflecting the body keeps the light fixed.
		profile_center = Vector2(28.0, 20.0)
		if view == View.PLAY:
			profile_center.x += HEAD_SOCKET.x - RIGHT_PLAY_SOCKET_X
		profile_size = Vector2(50.0, 17.0)
		shear = 0.8 * profile
	elif left_to_down and view == View.PLAY:
		profile_center = Vector2(1.0, 24.0)
		profile_size = Vector2(44.0, 14.0)
	var center := _board_point(pose.ground) + Vector2(3.0, 41.0).lerp(profile_center, profile)
	var size := Vector2(29.0, 18.0).lerp(profile_size, profile)
	for index in range(20):
		var point := Vector2.from_angle(TAU * index / 20.0) * size
		point.x += point.y * shear
		footprint.append(center + point)
	var points := PackedVector2Array()
	var regions: Array[PackedInt32Array] = []
	var body_shadow: PackedVector2Array = pose.shadow.duplicate()
	if _mirrors_body():
		for index in range(body_shadow.size()):
			body_shadow[index] = _board_point(body_shadow[index])
	for polygon in Geometry2D.merge_polygons(body_shadow, footprint):
		var region := PackedInt32Array()
		for point in polygon:
			region.append(points.size())
			points.append(point)
		regions.append(region)
	_shadow.polygon = points
	_shadow.polygons = regions


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_7, KEY_8, KEY_9, KEY_0:
			get_viewport().set_input_as_handled()
			var route_index: int = 3 if event.physical_keycode == KEY_0 else event.physical_keycode - KEY_7
			get_tree().change_scene_to_file(TURN_SCENES[route_index])
			return
		KEY_1:
			_set_view(View.DOWN)
		KEY_2:
			_set_view(View.EXIT)
		KEY_3:
			if view != View.PLAY:
				_show_live_reference(not _live_reference)
		KEY_P:
			_set_view(View.PLAY)
		KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
			var steering_right: bool = event.physical_keycode in [KEY_RIGHT, KEY_D]
			if _horizontal_approach():
				if steering_right == right_to_down and view == View.PLAY and body.station < 0.0:
					moving = true
			elif steering_right == right_turn and view == View.PLAY and body.station < body.finish_station():
				turn_queued = true
				moving = true
				queue_redraw()
		KEY_DOWN, KEY_S:
			if _horizontal_approach() and view == View.PLAY and body.station < body.finish_station():
				turn_queued = true
				moving = true
				queue_redraw()
			elif view == View.PLAY and body.station < 0.0:
				moving = true
		KEY_R:
			if view == View.PLAY:
				body.station = TurnBody.START
				moving = false
				turn_queued = false
				_update_pose()
		_:
			return
	get_viewport().set_input_as_handled()


func _set_view(next: View) -> void:
	view = next
	_timeline.visible = view == View.PLAY
	_bandana_picker.visible = view == View.PLAY
	_show_live_reference(false)


func _show_live_reference(enabled: bool) -> void:
	_live_reference = enabled
	# Calibrate the fill separately from the two outward ink pixels per edge.
	var facing := _reference_facing(view) if enabled else "down"
	body.max_half_width = 16.5 if enabled and facing == "right" else (17.5 if enabled else 18.0)
	_body_material.set_shader_parameter("flip_source_body_paint", not enabled and not right_to_down)
	body.reference_rail = null
	var mirror := _mirrors_body()
	# The narrower Right reference mesh still casts to the same grout row.
	# Match the artwork's reach while keeping the common drop in motion.
	var shadow_drop := 14.5 if mirror and enabled else 13.0
	body.shadow_offset = Vector2(-2.0 if mirror else 2.0, shadow_drop)
	# The incoming lane's lower grout is 32 px from its center. The
	# painted flank casts past its two outer ink pixels at full width.
	body.horizontal_shadow_outset = 2.0 if _horizontal_approach() and view == View.PLAY else 0.0
	_body_outline.set_shader_parameter("source_single_inner_top_row", mirror or right_to_down and view == View.PLAY)
	# Align the Right reference's painted rows around the unchanged guide.
	body.position = Vector2(PANEL_SIZE.x if mirror else 0.0, 0.5 if mirror and enabled else 0.0)
	body.scale = Vector2(-1.0 if mirror else 1.0, 1.0)
	if view == View.PLAY:
		var path := body.guide_path()
		if mirror:
			for index in range(path.size()):
				path[index] = _board_point(path[index])
		_guides.rail = path
	else:
		var rail := Curve2D.new()
		rail.bake_interval = 1.0
		var rail_key := View.DOWN if _reference_facing(view) == "down" else View.EXIT
		var points: Array = RIGHT_RAIL if mirror else REFERENCE_RAILS[rail_key]
		var mesh_rail := Curve2D.new()
		mesh_rail.bake_interval = 1.0
		for point in points:
			var at: Vector2 = point[0] + Vector2(_reference_offset(view))
			rail.add_point(at, point[1], point[2])
			mesh_rail.add_point(_board_point(at), _board_direction(point[1]), _board_direction(point[2]))
		_guides.rail = rail.get_baked_points()
		var direction := Vector2.RIGHT if mirror else (Vector2.DOWN if _reference_facing(view) == "down" else Vector2.LEFT)
		_guides.show_pose(rail.get_point_position(rail.point_count - 1), direction, direction)
		if enabled:
			body.reference_rail = mesh_rail
	_body_material.set_shader_parameter("use_source_vertical", facing == "down")
	_body_material.set_shader_parameter("source_belly_at_top", facing != "down")
	# The Right reference maps 33 fill pixels into a 36-row source strip.
	# Preserve native rows at the straight flank once the ink is in register.
	var horizontal_rows := Vector2(33.0 / 36.0, 2.0 / 36.0) if facing == "right" else Vector2(1.0, 0.0)
	_body_material.set_shader_parameter("source_horizontal_rows", horizontal_rows)
	_body_material.set_shader_parameter("source_scute_limits",
		Vector2(0.995, 0.94) if view == View.PLAY or facing == "right" else Vector2(0.97, 0.77))
	_body_material.set_shader_parameter("use_source_cream_layer", view == View.PLAY)
	_body_material.set_shader_parameter("source_cream", _paint["play-cream"])
	var strip := facing + "-native-body" if enabled else "play-base"
	body.set_full_body_paint(_paint[strip])
	_body_material.set_shader_parameter("source_olive", _paint[facing + "-native-olive"])
	var span: float = body.reference_rail.get_baked_length() if enabled else body.BODY_LENGTH
	_body_material.set_shader_parameter("source_body_span", span)
	var taper_pixels := 44.0
	if enabled:
		taper_pixels = 54.0 if facing == "left" else 43.0
	body.tail_taper_length = taper_pixels * body.BODY_LENGTH / span
	_stage.position = Vector2(COMPARISON_RIGHT if enabled else PLAY_ORIGIN)
	_stage.visible = enabled or view == View.PLAY
	_play_guides.position = Vector2(PLAY_ORIGIN if view == View.PLAY else COMPARISON_LEFT)
	set_guides_visible(true)
	_update_pose()

func _entry_facing() -> String:
	return "right" if right_to_down else ("left" if left_to_down else "down")


func _exit_facing() -> String:
	return "down" if _horizontal_approach() else ("right" if right_turn else "left")


func _horizontal_approach() -> bool:
	return right_to_down or left_to_down


func _reference_facing(target: View) -> String:
	return _entry_facing() if target == View.DOWN else _exit_facing()


func _cel_facing(cel: int) -> String:
	if cel == 1:
		return "diagonal-right" if right_turn or right_to_down else "diagonal"
	return _entry_facing() if cel == 0 else _exit_facing()


func _gaze_direction() -> Vector2:
	if right_to_down:
		return [Vector2.RIGHT, Vector2(0.70710678, 0.70710678), Vector2.DOWN][head_cel]
	if left_to_down:
		return HEAD_DIRECTIONS[2 - head_cel]
	return _board_direction(HEAD_DIRECTIONS[head_cel])


func _reference_offset(target: View) -> Vector2i:
	match _reference_facing(target):
		"right":
			return RIGHT_OFFSET
		"down":
			return GRID_OFFSETS[View.DOWN]
		_:
			return GRID_OFFSETS[View.EXIT]


func _mirrors_body() -> bool:
	return right_turn if view == View.PLAY else _reference_facing(view) == "right"


func _board_point(point: Vector2) -> Vector2:
	return Vector2(PANEL_SIZE.x - point.x, point.y) if _mirrors_body() else point


func _board_direction(direction: Vector2) -> Vector2:
	return Vector2(-direction.x, direction.y) if _mirrors_body() else direction


func head_eye_row() -> float:
	if right_to_down:
		return [47.0, 52.0, 66.0][head_cel]
	if left_to_down:
		return HEAD_EYE_ROWS[2 - head_cel]
	return 47.0 if right_turn and head_cel == 2 else HEAD_EYE_ROWS[head_cel]


func set_guides_visible(active: bool) -> void:
	_play_guides.visible = active
	_comparison_guides.visible = active and view != View.PLAY


func _grid_reference(facing: String, offset: Vector2i) -> Texture2D:
	var image := Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGBA8)
	var reference: Image = _paint[facing + "-reference"].get_image()
	reference.convert(Image.FORMAT_RGBA8)
	for layer in ["grid-body", "head"]:
		var mask: Image = _paint[facing + "-" + layer].get_image()
		image.blit_rect_mask(reference, mask, Rect2i(Vector2i.ZERO, PANEL_SIZE), offset)
	return ImageTexture.create_from_image(image)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(VIEWPORT_SIZE)), Color("322322"))
	if _paint.is_empty():
		return
	if view == View.PLAY:
		draw_texture(_floor, Vector2(PLAY_ORIGIN))
		_label(Vector2(142, 29), "Bandana", 15)
		_label(Vector2(PLAY_ORIGIN.x, 30), "%s → %s · native 1×" % [_entry_facing().capitalize(), _exit_facing().capitalize()], 19)
		var status := "%s Play    R Reset" % ("↓" if _horizontal_approach() else ("→" if right_turn else "←"))
		if body.station >= body.finish_station():
			status = "Tail clear    R Reset"
		elif moving:
			status = "Playing    R Reset"
		_label(Vector2(PLAY_ORIGIN.x + 338, 30), status, 15)
		_label(Vector2(PLAY_ORIGIN.x, 565), "Frame", 15)
		_label(Vector2(PLAY_ORIGIN.x + 394, 565), "%d / %d" % [_timeline.value, _timeline.max_value], 15)
		_label(Vector2(780, 70), "7  Down → Left", 15)
		_label(Vector2(780, 93), "8  Down → Right", 15)
		_label(Vector2(780, 116), "9  Right → Down", 15)
		_label(Vector2(780, 139), "0  Left → Down", 15)
	else:
		var facing := _reference_facing(view)
		var offset := Vector2(_reference_offset(view))
		draw_texture(_floor, Vector2(COMPARISON_LEFT))
		draw_texture(_paint[facing + "-grid-shadow"], Vector2(COMPARISON_LEFT) + offset)
		draw_texture(_paint[("entry" if view == View.DOWN else "exit") + "-grid-reference"], Vector2(COMPARISON_LEFT))
		draw_texture(_floor, Vector2(COMPARISON_RIGHT))
		if not _live_reference:
			for layer in ["grid-shadow", "grid-body", "head"]:
				draw_texture(_paint[facing + "-" + layer], Vector2(COMPARISON_RIGHT) + offset)
		_label(Vector2(COMPARISON_LEFT.x, 30), "%s · original paint on grid at 1×" % facing.capitalize(), 19)
		var render_label := "Godot · aligned live renderer at 1×" if _live_reference else "Godot · static source layers at 1×"
		_label(Vector2(COMPARISON_RIGHT.x, 30), render_label, 19)
		var detail := "Source paint and live rail on the same grid" if _live_reference else "Whole-pixel source alignment · shadow recomposited"
		_label(Vector2(COMPARISON_LEFT.x, 566), detail, 15)
		_label(Vector2(754, 566), "1 %s   2 %s   3 Live / Static   P Play" % [_entry_facing().capitalize(), _exit_facing().capitalize()], 15)


func _label(at: Vector2, value: String, size: int) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, LABEL)
