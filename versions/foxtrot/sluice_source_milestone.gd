extends Node2D
## A steerable, full-length turn and two source-matched reference plates.

const Routes := preload("res://sluice_turn_routes.gd")
const TurnBody := preload("res://sluice_turn_body.gd")
const ART := "res://art/runtime/sluice-source-milestone-v1/"
const HEAD_ART := "res://art/runtime/sluice-layered-heads-v2/"
const SOURCE_BOARD := preload("res://sluice_board.gd")
const BODY_PAINT := preload("res://sluice_milestone_body.gdshader")
const GUIDES := preload("res://natural_sluice_guides.gd")
const INK := preload("res://sluice_outline.gdshader")
const BANDANA_PALETTE := preload("res://sluice_head_palette.gdshader")
const PANEL_SIZE := Vector2i(495, 495)
const VIEWPORT_SIZE := Vector2i(1038, 576)
const COMPARISON_LEFT := Vector2i(16, 48)
const COMPARISON_RIGHT := Vector2i(527, 48)
const PLAY_ORIGIN := Vector2i(271, 48)
const HEAD_SOCKET := Vector2(54, 83)
## Each region lies inside solid native skin with room for the whole neck cap.
## Profile caps tuck inside the cream jaw. The body supplies the throat.
const SKIN_SEATS := {
	"up": Rect2(32, 37, 23, 16), "up-right": Rect2(31, 39, 20, 12),
	"right": Rect2(89, 62, 6, 2), "down-right": Rect2(81, 53, 23, 9),
	"down": Rect2(42, 78, 26, 13), "down-left": Rect2(42, 56, 21, 11),
	"left": Rect2(47, 63, 7, 2), "up-left": Rect2(42, 39, 18, 12),
}
const HEAD_EYE_ROWS := [66.0, 52.0, 49.0]
const DIAGONAL_SOCKET_X := 47.0
# The two side drawings have different framing. Match their eye-to-rail
# distances in Play while keeping the source registrations in the stills.
const LEFT_PROFILE_EYE_X := 39.0
const RIGHT_PROFILE_EYE_X := 105.0
const RIGHT_PLAY_SOCKET_X := RIGHT_PROFILE_EYE_X - (HEAD_SOCKET.x - LEFT_PROFILE_EYE_X)
const SPEED := 119.0
const SHADOW := Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)
const LABEL := Color("ffe0aa")

enum View { ENTRY, EXIT, PLAY }

# Whole-pixel shifts onto the centerlines of the painted board. Move the
# source pixels and live rail together, preserving the painted silhouette.
const GRID_OFFSETS := {View.ENTRY: Vector2i(-3, 0), View.EXIT: Vector2i(-8, 10)}

# Tail, bend and neck landmarks traced in the 495 px source panel coordinates.
const REFERENCE_RAILS := {
	View.ENTRY: [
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


@export var route: Routes.Id = Routes.Id.DOWN_LEFT
@export var bandana_color := Color("e09139"):
	set(value):
		bandana_color = value
		_bandana_picker.color = value
		if _bandana_material != null:
			_bandana_material.set_shader_parameter("bandana_color", value)

var embedded_preview := false
var view := View.ENTRY
var body := TurnBody.new()
var _turn: Dictionary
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
var _bandana: Sprite2D
var _bandana_material: ShaderMaterial
var _shadow: Polygon2D
var _paint: Dictionary
var _stage := Node2D.new()
var _approach_edges := PackedVector2Array()
var _guide_view := SubViewport.new()
var _guides := GUIDES.new()
var _play_guides := Sprite2D.new()
var _comparison_guides := Sprite2D.new()
var _timeline := HSlider.new()
var _bandana_picker := ColorPickerButton.new()
var _distance_per_frame := SPEED / Engine.physics_ticks_per_second


func _ready() -> void:
	if not embedded_preview:
		var window := get_window()
		window.content_scale_size = VIEWPORT_SIZE
		if window.size != VIEWPORT_SIZE:
			window.size = VIEWPORT_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_turn = Routes.ROUTES[route]
	_load_reference_paint()
	_create_stage()
	_create_guides()
	_create_controls()
	_set_view(View.PLAY)


func _load_reference_paint() -> void:
	for facing in [_entry_facing(), _exit_facing()]:
		if facing == "up":
			for layer in ["artwork", "sprite"]:
				_paint["up-" + layer] = load(ART + _up_reference_name() + "-" + layer + ".png")
			_paint["up-floor-shadow"] = load(ART + _up_reference_name() + "-floor-shadow.png")
			continue
		for layer in ["reference", "grid-body", "grid-shadow", "head"]:
			var key := "%s-%s" % [facing, layer]
			_paint[key] = load(ART + key + ".png") as Texture2D
	if not _starts_up():
		_paint["entry-grid-reference"] = _grid_reference(_entry_facing(), _reference_offset(View.ENTRY))
	if not _turns_up():
		_paint["exit-grid-reference"] = _grid_reference(_exit_facing(), _reference_offset(View.EXIT))
	_floor = SOURCE_BOARD.clean()


func _create_stage() -> void:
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
	body.neck_blend_length = 36.0 if route == Routes.Id.DOWN_RIGHT else 76.0
	body.neck_rise = 22.0
	body.uses_right_profile = route == Routes.Id.DOWN_RIGHT or _approaches_from_right() or route == Routes.Id.UP_RIGHT
	body.from_up = _starts_up()
	body.exits_right = _starts_up() and _exit_facing() == "right"
	body.approach_x = 1.0 if _approaches_from_right() else (-1.0 if _horizontal_approach() else 0.0)
	body.goes_up = _turns_up()
	body.curvature_ramp = 0.08
	body._prepare_rail()
	body.configure(null, BODY_PAINT)
	_body_material = body._skin.material as ShaderMaterial
	_body_material.set_shader_parameter("source_cream", load(ART + "source-cream-paint.png"))
	_body_material.set_shader_parameter("source_back_paint", load(ART + "source-back-paint.png"))

	_head = Sprite2D.new()
	_head.centered = false
	body_ink.add_child(_head)
	_bandana = Sprite2D.new()
	_bandana.centered = false
	_bandana_material = ShaderMaterial.new()
	_bandana_material.shader = BANDANA_PALETTE
	_bandana_material.set_shader_parameter("bandana_color", bandana_color)
	_bandana.material = _bandana_material
	_stage.add_child(_bandana)


func _create_guides() -> void:
	_guide_view.size = PANEL_SIZE
	_guide_view.transparent_bg = true
	_guide_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_guide_view)
	if _entry_facing() == "left" or route == Routes.Id.UP_RIGHT:
		_guides.legend_offset.x = PANEL_SIZE.x - 160
	if _starts_up():
		# Keep the legend clear of both the incoming column and the top exit row.
		_guides.legend_offset.y = PANEL_SIZE.y - 60
	_guides.keep_up_arrows_on_board = _turns_up() or _starts_up()
	_guide_view.add_child(_guides)
	for sprite in [_play_guides, _comparison_guides]:
		sprite.texture = _guide_view.get_texture()
		sprite.centered = false
		add_child(sprite)
	_comparison_guides.position = Vector2(COMPARISON_RIGHT)


func _create_controls() -> void:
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
	var ground := body._rail_point(body._travel_distance(0.0))
	var next_cel := _pose_cel()
	var facing := _cel_facing(next_cel)
	_show_head_cel(next_cel, facing)
	_head.position = _registered_head_position(ground, facing)
	_bandana.position = _head.position
	_fit_body_to_head(ground, facing)
	if view == View.PLAY:
		_guides.show_pose(_board_point(pose.ground), _board_direction(pose.forward),
			_gaze_direction())
		var frame := roundf((body.station - TurnBody.START) / _distance_per_frame)
		_timeline.set_value_no_signal(_timeline.max_value if body.station >= body.finish_station() else frame)
	tail_clear = body.station - body.BODY_LENGTH >= body.exit_station()
	_update_shadow()
	queue_redraw()


func _pose_cel() -> int:
	var next_cel := 2 if view == View.EXIT else 0
	if view == View.PLAY:
		var progress := body.station / body.exit_station()
		if progress >= Routes.EXIT_START:
			next_cel = 2
		elif progress >= Routes.DIAGONAL_START:
			next_cel = 1
	return next_cel


func _show_head_cel(next_cel: int, facing: String) -> void:
	if next_cel == head_cel:
		return
	_head.texture = load(HEAD_ART + facing + "-skin.png") as Texture2D
	_bandana.texture = load(HEAD_ART + facing + "-cloth.png") as Texture2D
	_bandana_material.set_shader_parameter("bandana_shades", load(HEAD_ART + facing + "-dye.png"))
	head_cel = next_cel


func _registered_head_position(ground: Vector2, facing: String) -> Vector2:
	var head_position := _board_point(ground) - HEAD_SOCKET
	if view == View.PLAY:
		# Register each drawing to the same eye line for every travel direction.
		head_position.y += HEAD_EYE_ROWS[2] - head_eye_row()
		if head_cel == 1:
			var socket_x := 144.0 - DIAGONAL_SOCKET_X if facing == "down-right" else DIAGONAL_SOCKET_X
			head_position.x += HEAD_SOCKET.x - socket_x
		elif facing == "right":
			head_position.x += HEAD_SOCKET.x - RIGHT_PLAY_SOCKET_X
	if view != View.PLAY and _reference_facing(view) == "right":
		head_position.y += 2.0
	# The profile reference plates keep their traced artwork anchors.
	var use_up_socket := (
		route == Routes.Id.LEFT_UP
		or (route == Routes.Id.RIGHT_UP and view != View.ENTRY)
		or (_starts_up() and view != View.EXIT)
	)
	if use_up_socket:
		head_position = _board_point(ground) - up_route_head_socket()
	return head_position.round()


func _fit_body_to_head(ground: Vector2, facing: String) -> void:
	var seat: Rect2 = SKIN_SEATS[facing]
	var side_to_down := view == View.PLAY and _horizontal_approach() and _exit_facing() == "down"
	var board_seat := Rect2(_head.position + seat.position, seat.size)
	if side_to_down:
		var shared_x := -1.0 if route == Routes.Id.RIGHT_DOWN else -7.0
		var shared_width := 6.0 if route == Routes.Id.RIGHT_DOWN else 7.0
		var shared := Rect2(_board_point(ground).round() + Vector2(shared_x, -19.0),
			Vector2(shared_width, 1.0))
		var release := smoothstep(Routes.EXIT_START, 1.0, body.station / body.exit_station())
		board_seat = Rect2(shared.position.lerp(board_seat.position, release),
			shared.size.lerp(board_seat.size, release))
	var seat_start := body.to_local(_stage.to_global(board_seat.position))
	var seat_end := body.to_local(_stage.to_global(board_seat.end))
	var profile_join := facing == "left" or facing == "right"
	var allow_profile_curve := profile_join or side_to_down
	var approach_edges := _approach_edges if side_to_down and body.station > 0.0 else PackedVector2Array()
	pose = body.set_travel(0.0, Rect2(seat_start, seat_end - seat_start).abs(), allow_profile_curve, approach_edges)
	if side_to_down and body.station <= 0.0:
		_approach_edges = body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var jaw_blend := smoothstep(0.92, 1.0, absf(pose.forward.x)) if allow_profile_curve else 0.0
	_body_material.set_shader_parameter("profile_jaw", jaw_blend)


func _head_shadow_footprint() -> PackedVector2Array:
	var footprint := PackedVector2Array()
	var socket: Vector2 = _board_point(pose.ground)
	var profile := absf(pose.forward.x)
	var profile_center := Vector2(9.0, 24.0)
	var profile_size := Vector2(39.0, 14.0)
	var shear := 0.0
	if _mirrors_body() or (route == Routes.Id.RIGHT_DOWN and view == View.PLAY):
		# In the Right painting the shadow widens under the muzzle. Fit
		# it in board coordinates so reflecting the body keeps the light fixed.
		profile_center = Vector2(28.0, 20.0)
		if view == View.PLAY:
			profile_center.x += HEAD_SOCKET.x - RIGHT_PLAY_SOCKET_X
		profile_size = Vector2(50.0, 17.0)
		shear = 0.8 * profile
	elif route == Routes.Id.LEFT_DOWN and view == View.PLAY:
		profile_center = Vector2(1.0, 24.0)
		profile_size = Vector2(44.0, 14.0)
	var center := socket + Vector2(3.0, 41.0).lerp(profile_center, profile)
	var size := Vector2(29.0, 18.0).lerp(profile_size, profile)
	if _turns_up() and view != View.ENTRY:
		var entry_direction: Vector2 = Routes.GAZE[_entry_facing()]
		var phase := absf(pose.forward.angle_to(entry_direction)) / (PI * 0.5)
		var into_bend := smoothstep(0.0, 0.5, phase)
		var into_exit := smoothstep(0.5, 1.0, phase)
		var offset := Vector2(1.0, 24.0).lerp(Vector2(6.0, 7.0), into_bend)
		offset = offset.lerp(Vector2(4.0, 28.0), into_exit)
		if route == Routes.Id.RIGHT_UP:
			offset.x = lerpf(-offset.x, 4.0, into_exit)
		center = pose.ground + offset
		size = Vector2(44.0, 14.0).lerp(Vector2(38.0, 16.5), into_bend).lerp(Vector2(39.5, 24.5), into_exit)
	if _starts_up() and view != View.EXIT:
		var into_exit := smoothstep(0.0, 1.0, profile)
		var side := 1.0 if _exit_facing() == "right" else -1.0
		center = pose.ground + Vector2(4, 28).lerp(Vector2(9 * side, 24), into_exit)
		size = Vector2(39.5, 24.5).lerp(Vector2(42, 14), into_exit)
	if not _bandana.visible:
		center = socket + Vector2(3.0, 15.0)
		size = Vector2(27.0, 13.0)
		shear = 0.0
	# The vertical footprint follows the head socket on the column center.
	# Blend the lateral offset back in as the head turns into profile.
	center.x = lerpf(socket.x, center.x, smoothstep(0.0, 0.35, profile))
	for index in range(20):
		var point := Vector2.from_angle(TAU * index / 20.0) * size
		point.x += point.y * shear
		footprint.append(center + point)
	return footprint


func _update_shadow() -> void:
	var footprint := _head_shadow_footprint()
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
	if embedded_preview or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_F1:
		get_viewport().set_input_as_handled()
		get_tree().set_meta("foxtrot_debug_route", route)
		get_tree().change_scene_to_file("res://tools/sluice_debug.tscn")
		return
	for turn in Routes.ROUTES.values():
		if event.physical_keycode == turn.shortcut:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file(turn.scene)
			return
	match event.physical_keycode:
		KEY_1:
			_set_view(View.ENTRY)
		KEY_2:
			_set_view(View.EXIT)
		KEY_3:
			if view != View.PLAY:
				_show_live_reference(not _live_reference)
		KEY_P:
			_set_view(View.PLAY)
		KEY_B:
			_bandana.visible = not _bandana.visible
			_update_shadow()
		KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S, KEY_UP, KEY_W:
			_steer(Routes.WASD.get(event.physical_keycode, event.physical_keycode))
		KEY_R:
			if view == View.PLAY:
				body.station = TurnBody.START
				moving = false
				turn_queued = false
				_update_pose()
		_:
			return
	get_viewport().set_input_as_handled()


func _steer(key: Key) -> void:
	if view != View.PLAY:
		return
	if key == Routes.DIRECTION_KEYS[_exit_facing()] and body.station < body.finish_station():
		turn_queued = true
		moving = true
		queue_redraw()
	elif key == Routes.DIRECTION_KEYS[_entry_facing()] and body.station < 0.0:
		moving = true


func _set_view(next: View) -> void:
	view = next
	_timeline.visible = view == View.PLAY
	_bandana_picker.visible = view == View.PLAY
	_show_live_reference(false)


func _show_live_reference(enabled: bool) -> void:
	_live_reference = enabled
	var up_comparison := view != View.PLAY and _reference_facing(view) == "up"
	# Calibrate the fill separately from the two outward ink pixels per edge.
	var registered_profile := enabled and not up_comparison
	var facing := _reference_facing(view) if registered_profile else "down"
	body.max_half_width = 16.5 if registered_profile and facing == "right" else (17.5 if registered_profile else 18.0)
	var flip_flank := facing != "down" if registered_profile else not (_approaches_from_right() or route == Routes.Id.UP_RIGHT)
	_body_material.set_shader_parameter("flip_source_body_paint", flip_flank)
	_body_material.set_shader_parameter("source_flank_width", 2.0 * body.max_half_width)
	body.reference_rail = null
	body.finished_pose = up_comparison and view == View.EXIT
	body.straight_up_reference = up_comparison and view == View.ENTRY
	var mirror := _mirrors_body()
	# The narrower Right reference mesh still casts to the same grout row.
	# Match the artwork's reach while keeping the common drop in motion.
	var shadow_drop := 14.5 if mirror and enabled else 13.0
	body.shadow_offset = Vector2(-2.0 if mirror else 2.0, shadow_drop)
	# Full-width flanks on the upper row need two more pixels to reach its grout.
	var uses_upper_row := (_horizontal_approach() and _exit_facing() == "down") or _starts_up()
	body.horizontal_shadow_outset = 2.0 if view == View.PLAY and uses_upper_row else 0.0
	_body_outline.set_shader_parameter("source_single_inner_top_row", mirror or _approaches_from_right() and view == View.PLAY)
	# Align the Right reference's painted rows around the unchanged guide.
	body.position = Vector2(PANEL_SIZE.x if mirror else 0.0, 0.5 if mirror and enabled else 0.0)
	body.scale = Vector2(-1.0 if mirror else 1.0, 1.0)
	_configure_guide_rail(enabled, up_comparison, mirror)
	_body_material.set_shader_parameter("source_scute_limits",
		Vector2(0.995, 0.94) if view == View.PLAY or facing == "right" else Vector2(0.97, 0.77))
	var span: float = body.reference_rail.get_baked_length() if registered_profile else body.BODY_LENGTH
	_body_material.set_shader_parameter("source_body_span", span)
	var taper_pixels := 44.0
	if registered_profile:
		taper_pixels = 54.0 if facing == "left" else 43.0
	body.tail_taper_length = taper_pixels * body.BODY_LENGTH / span
	_stage.position = Vector2(COMPARISON_RIGHT if enabled else PLAY_ORIGIN)
	_stage.visible = enabled or view == View.PLAY
	_play_guides.position = Vector2(PLAY_ORIGIN if view == View.PLAY else COMPARISON_LEFT)
	set_guides_visible(true)
	_update_pose()


func _configure_guide_rail(enabled: bool, up_comparison: bool, mirror: bool) -> void:
	if view == View.PLAY:
		var path := body.guide_path()
		if mirror:
			for index in range(path.size()):
				path[index] = _board_point(path[index])
		_guides.rail = path
	elif up_comparison:
		var station := body._travel_distance(0.0)
		var tail := body._rail_point(station - body.BODY_LENGTH)
		var head := body._rail_point(station)
		_guides.rail = PackedVector2Array([tail, head])
		_guides.show_pose(head, Vector2.UP, Vector2.UP)
	else:
		var rail := Curve2D.new()
		rail.bake_interval = 1.0
		var rail_key := View.ENTRY if _reference_facing(view) == "down" else View.EXIT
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


func _entry_facing() -> String:
	return _cel_facing(0)


func _exit_facing() -> String:
	return _cel_facing(2)


func _horizontal_approach() -> bool:
	return _entry_facing() in ["left", "right"]


func _approaches_from_right() -> bool:
	return _entry_facing() == "right"


func _turns_up() -> bool:
	return _exit_facing() == "up"


func _starts_up() -> bool:
	return _entry_facing() == "up"


func _up_reference_name() -> String:
	return "up-east-lane" if route in [Routes.Id.RIGHT_UP, Routes.Id.UP_LEFT] else "up"


func _reference_facing(target: View) -> String:
	return _entry_facing() if target == View.ENTRY else _exit_facing()


func _cel_facing(cel: int) -> String:
	return _turn.facings[cel]


func _gaze_direction() -> Vector2:
	return Routes.GAZE[_cel_facing(head_cel)]


func _reference_offset(target: View) -> Vector2i:
	match _reference_facing(target):
		"right":
			return RIGHT_OFFSET
		"down":
			return GRID_OFFSETS[View.ENTRY]
		_:
			return GRID_OFFSETS[View.EXIT]


func _mirrors_body() -> bool:
	return route == Routes.Id.DOWN_RIGHT if view == View.PLAY else _reference_facing(view) == "right"


func _board_point(point: Vector2) -> Vector2:
	return Vector2(PANEL_SIZE.x - point.x, point.y) if _mirrors_body() else point


func _board_direction(direction: Vector2) -> Vector2:
	return Vector2(-direction.x, direction.y) if _mirrors_body() else direction


func head_eye_row() -> float:
	if route == Routes.Id.RIGHT_DOWN:
		return [47.0, 52.0, 66.0][head_cel]
	if route == Routes.Id.LEFT_DOWN:
		return HEAD_EYE_ROWS[2 - head_cel]
	return 47.0 if route == Routes.Id.DOWN_RIGHT and head_cel == 2 else HEAD_EYE_ROWS[head_cel]


func up_route_head_socket() -> Vector2:
	match _cel_facing(head_cel):
		"up":
			return Vector2(44, 51)
		"up-left":
			return Vector2(52, 58)
		"up-right":
			return Vector2(36, 59)
		"right":
			return Vector2(RIGHT_PLAY_SOCKET_X, 81)
		_:
			return HEAD_SOCKET


func set_guides_visible(active: bool) -> void:
	_play_guides.visible = active and not embedded_preview
	_comparison_guides.visible = _play_guides.visible and view != View.PLAY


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
		_draw_play()
	else:
		_draw_reference()


func _draw_play() -> void:
	draw_texture(_floor, Vector2(PLAY_ORIGIN))
	_label(Vector2(142, 29), "Bandana", 15)
	_label(Vector2(PLAY_ORIGIN.x, 30), "%s · native 1×" % Routes.title(_turn), 19)
	var play_key: String = Routes.ARROWS[_exit_facing()]
	var status := "%s Play    R Reset" % play_key
	if body.station >= body.finish_station():
		status = "Tail clear    R Reset"
	elif moving:
		status = "Playing    R Reset"
	_label(Vector2(PLAY_ORIGIN.x + 338, 30), status, 15)
	_label(Vector2(PLAY_ORIGIN.x, 565), "Frame", 15)
	_label(Vector2(PLAY_ORIGIN.x + 394, 565), "%d / %d" % [_timeline.value, _timeline.max_value], 15)
	var row := 70
	for turn in Routes.ROUTES.values():
		_label(Vector2(780, row), "%s  %s" % [OS.get_keycode_string(turn.shortcut), Routes.title(turn)], 15)
		row += 23
	_label(Vector2(780, 261), "B  Toggle bandana", 15)


func _draw_reference() -> void:
	if _reference_facing(view) == "up":
		draw_texture(_paint["up-artwork"], Vector2(COMPARISON_LEFT))
		draw_texture(_floor, Vector2(COMPARISON_RIGHT))
		if not _live_reference:
			draw_texture(_paint["up-floor-shadow"], Vector2(COMPARISON_RIGHT))
			draw_texture(_paint["up-sprite"], Vector2(COMPARISON_RIGHT))
		var reference_label := "Up · derived artwork at 1×" if _up_reference_name() == "up-east-lane" else "Up · approved artwork at 1×"
		_label(Vector2(COMPARISON_LEFT.x, 30), reference_label, 19)
	else:
		var facing := _reference_facing(view)
		var offset := Vector2(_reference_offset(view))
		draw_texture(_floor, Vector2(COMPARISON_LEFT))
		draw_texture(_paint[facing + "-grid-shadow"], Vector2(COMPARISON_LEFT) + offset)
		draw_texture(_paint[("entry" if view == View.ENTRY else "exit") + "-grid-reference"], Vector2(COMPARISON_LEFT))
		draw_texture(_floor, Vector2(COMPARISON_RIGHT))
		if not _live_reference:
			for layer in ["grid-shadow", "grid-body", "head"]:
				draw_texture(_paint[facing + "-" + layer], Vector2(COMPARISON_RIGHT) + offset)
		_label(Vector2(COMPARISON_LEFT.x, 30), "%s · original paint on grid at 1×" % facing.capitalize(), 19)
		var detail := "Source paint and live rail on the same grid" if _live_reference else "Whole-pixel source alignment · shadow recomposited"
		_label(Vector2(COMPARISON_LEFT.x, 566), detail, 15)
	var render_label := "Godot · aligned live renderer at 1×" if _live_reference else "Godot · static source layers at 1×"
	_label(Vector2(COMPARISON_RIGHT.x, 30), render_label, 19)
	_label(Vector2(754, 566), "1 %s   2 %s   3 Live / Static   P Play" % [_entry_facing().capitalize(), _exit_facing().capitalize()], 15)


func _label(at: Vector2, value: String, size: int) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, LABEL)
