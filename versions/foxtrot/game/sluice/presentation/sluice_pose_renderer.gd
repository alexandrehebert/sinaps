extends Node2D
## Renders the body mesh, registered head, bandana, and ground shadow.

const Layout := preload("res://game/sluice/sluice_turn_layout.gd")
const View := Layout.View
const PANEL_SIZE := Layout.PANEL_SIZE
const PLAY_ORIGIN := Layout.PLAY_ORIGIN
const COMPARISON_RIGHT := Layout.COMPARISON_RIGHT
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const TurnBody := preload("res://game/sluice/presentation/body/route_body.gd")
const Wobble := preload("res://game/sluice/presentation/body/snake_wobble.gd")
const Cel := Routes.Cel
const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const BiteArt := preload("res://game/sluice/play/sluice_bite_art.gd")
const Tongue := preload("res://game/sluice/presentation/sluice_tongue.gd")
const HEAD_SOCKET := Vector2(54, 83)
const HEAD_EYE_ROWS := [66.0, 52.0, 49.0]
const DIAGONAL_SOCKET_X := 47.0
# The two side drawings have different framing. Match their eye-to-rail
# distances in Play while keeping the source registrations in the stills.
const LEFT_PROFILE_EYE_X := 39.0
const RIGHT_PROFILE_EYE_X := 105.0
const RIGHT_PLAY_SOCKET_X := RIGHT_PROFILE_EYE_X - (HEAD_SOCKET.x - LEFT_PROFILE_EYE_X)
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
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


var route: Routes.Id
var view := View.ENTRY
var pose: Dictionary
var head_cel := -1
var wobble_mode := Wobble.Mode.OFF
var _facings: Array
var _body_material: ShaderMaterial
var _body_outline: ShaderMaterial
var _head_base_texture: Texture2D
var _head_accessories: Dictionary
var _head_accessory: Sprite2D
var _blink := Blink.new()
var _bandana_ink: ShaderMaterial
var _bandana_material: ShaderMaterial
var _approach_edges := PackedVector2Array()
var _texture_loader: Callable
var _profile := ""

@onready var _shadow: Polygon2D = $Shadow
@onready var _outline: CanvasGroup = $Outline
@onready var _body: TurnBody = $Outline/Body
@onready var _head: Sprite2D = $Outline/Head
@onready var _tongue: Tongue = $TongueOutline/Tongue
@onready var _bandana_group: CanvasGroup = $BandanaOutline
@onready var _bandana: Sprite2D = $BandanaOutline/Bandana


func setup(turn: Routes.Id, bandana_color: Color, texture_loader: Callable = ResourceLoader.load) -> void:
	route = turn
	_texture_loader = texture_loader
	_facings = Routes.ROUTES[route].facings
	_shadow.color = GroundShadow.TINT
	_body_outline = ShaderMaterial.new()
	_body_outline.shader = Art.INK_SHADER
	_body_outline.set_shader_parameter("source_body_ink", true)
	_outline.material = _body_outline
	_bandana_ink = Art.bandana_outline(_body_outline)
	_bandana_group.material = _bandana_ink
	_body.match_profile_neck = true
	_body.use_full_body_paint = true
	_body.vertical_half_width_reduction = 2.0
	_body.neck_blend_length = 36.0 if route == Routes.Id.DOWN_RIGHT else 76.0
	_body.neck_rise = 22.0
	_body.uses_right_profile = route == Routes.Id.DOWN_RIGHT or _approaches_from_right() or route == Routes.Id.UP_RIGHT
	_body.from_up = _starts_up()
	_body.exits_right = _starts_up() and exit_facing() == "right"
	_body.approach_x = 1.0 if _approaches_from_right() else (-1.0 if horizontal_approach() else 0.0)
	_body.goes_up = turns_up()
	_body.curvature_ramp = 0.08
	_body._prepare_rail()
	_body.configure(null, Art.BODY_SHADER)
	_body_material = _body._skin.material as ShaderMaterial
	_body_material.set_shader_parameter("source_cream", _texture_loader.call(Art.BODY_CREAM_PATH))
	_body_material.set_shader_parameter("source_back_paint", _texture_loader.call(Art.BODY_BACK_PATH))

	_bandana_material = ShaderMaterial.new()
	_bandana_material.shader = Art.HEAD_LAYER_SHADER
	_bandana_material.set_shader_parameter("bandana_color", bandana_color)
	_bandana.material = _bandana_material


func set_bandana_color(color: Color) -> void:
	_bandana_material.set_shader_parameter("bandana_color", color)


func set_profile(profile: String) -> void:
	if profile == _profile:
		return
	_profile = profile
	_blink.set_profile(profile)
	var back_path := Art.BODY_BACK_PATH if profile.is_empty() else Art.profile_path(profile, "back.png")
	_body_material.set_shader_parameter("source_back_paint", _texture_loader.call(back_path))
	if head_cel >= 0:
		var cel := head_cel
		head_cel = -1
		_show_head_cel(cel, _cel_facing(cel))


func reset_face() -> void:
	_blink.reset()
	_tongue.reset()
	_head.texture = _head_base_texture


func set_head_accessories(accessories: Dictionary) -> void:
	if _head_accessories == accessories:
		return
	_head_accessories = accessories
	if _head_accessory == null:
		_head_accessory = Sprite2D.new()
		_head_accessory.centered = false
		add_child(_head_accessory)
	_tongue.reset()
	var cel := head_cel
	if cel >= 0:
		head_cel = -1
		_show_head_cel(cel, _cel_facing(cel))


func render_pose(station: float, cel: int, playback_station: float) -> void:
	_body.station = station
	_body.wobble.sample(wobble_mode if view == View.PLAY else Wobble.Mode.OFF,
		playback_station - TurnBody.START, playback_station, playback_station - TurnBody.BODY_LENGTH,
		_body._rail_tangent)
	var ground := _body._rail_point(_body._travel_distance(0.0))
	var facing := _cel_facing(cel)
	_show_head_cel(cel, facing)
	_head.position = _registered_head_position(ground, facing)
	if _head_accessory != null:
		_head_accessory.position = _head.position
	_bandana.position = _head.position
	_bandana_ink.set_shader_parameter("head_origin", _head.position)
	_tongue.align_to(_head.position, facing)
	_bandana_material.set_shader_parameter("cloth_flutter",
		_body.wobble.bandana_flutter(-1.0 if _mirrors_body() else 1.0))
	_fit_body_to_head(ground, facing)
	_update_shadow()


func _show_head_cel(next_cel: int, facing: String) -> void:
	if next_cel == head_cel:
		return
	Art.set_head_layers(_head, _bandana, _bandana_material, facing, _texture_loader, _profile)
	_head_base_texture = _head.texture
	if _head_accessory != null:
		var accessory: Dictionary = _head_accessories.get(facing, {})
		_head_accessory.visible = not accessory.is_empty()
		if _head_accessory.visible:
			var grip_face := BiteArt.path_for(facing, BiteArt.CLOSED, _profile)
			_head_base_texture = _texture_loader.call(grip_face) as Texture2D
			_head_accessory.texture = accessory.texture
			_head_accessory.offset = accessory.offset
			_head_accessory.position = _head.position
	_bandana_ink.set_shader_parameter("head_mask", _head_base_texture)
	head_cel = next_cel
	_head.texture = _blink.texture_for(facing, _head_base_texture)


func advance_face(delta: float) -> void:
	_blink.advance(delta)
	if _head_accessories.is_empty():
		_tongue.advance(delta)
	_head.texture = _blink.texture_for(_cel_facing(head_cel), _head_base_texture)


func _registered_head_position(ground: Vector2, facing: String) -> Vector2:
	if head_cel in [Cel.EARLY, Cel.LATE]:
		var socket: Vector2 = Art.SOCKETS[facing]
		return (board_point(ground) - socket).round()
	var head_position := board_point(ground) - HEAD_SOCKET
	if view == View.PLAY:
		# Register each drawing to the same eye line for every travel direction.
		head_position.y += HEAD_EYE_ROWS[2] - head_eye_row()
		if head_cel == Cel.DIAGONAL:
			var socket_x := 144.0 - DIAGONAL_SOCKET_X if facing == "down-right" else DIAGONAL_SOCKET_X
			head_position.x += HEAD_SOCKET.x - socket_x
		elif facing == "right":
			head_position.x += HEAD_SOCKET.x - RIGHT_PLAY_SOCKET_X
	if view != View.PLAY and reference_facing(view) == "right":
		head_position.y += 2.0
	# The profile reference plates keep their traced artwork anchors.
	var use_up_socket := (
		route == Routes.Id.LEFT_UP
		or (route == Routes.Id.RIGHT_UP and view != View.ENTRY)
		or (_starts_up() and view != View.EXIT)
	)
	if use_up_socket:
		head_position = board_point(ground) - up_route_head_socket()
	return head_position.round()


func _fit_body_to_head(ground: Vector2, facing: String) -> void:
	var seat: Rect2 = Art.SKIN_SEATS[facing]
	if route == Routes.Id.DOWN_LEFT and head_cel == Cel.LATE:
		# On this approach the bend enters the profile under the cheek.
		seat = Rect2(61, 67, 6, 2)
	var side_to_down := view == View.PLAY and horizontal_approach() and exit_facing() == "down"
	var board_seat := Rect2(_head.position + seat.position, seat.size)
	if side_to_down and head_cel not in [Cel.EARLY, Cel.LATE]:
		var shared_x := -1.0 if route == Routes.Id.RIGHT_DOWN else -7.0
		var shared_width := 6.0 if route == Routes.Id.RIGHT_DOWN else 7.0
		var shared := Rect2(board_point(ground).round() + Vector2(shared_x, -19.0),
			Vector2(shared_width, 1.0))
		var release := smoothstep(Routes.EXIT_START, 1.0, _body.station / _body.exit_station())
		board_seat = Rect2(shared.position.lerp(board_seat.position, release),
			shared.size.lerp(board_seat.size, release))
	var seat_start := _body.to_local(to_global(board_seat.position))
	var seat_end := _body.to_local(to_global(board_seat.end))
	var profile_join := facing == "left" or facing == "right"
	var allow_profile_curve := profile_join or side_to_down
	var approach_edges := _approach_edges if side_to_down and _body.station > 0.0 else PackedVector2Array()
	pose = _body.set_travel(0.0, Rect2(seat_start, seat_end - seat_start).abs(), allow_profile_curve, approach_edges)
	if side_to_down and _body.station <= 0.0:
		_approach_edges = _body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var jaw_blend := smoothstep(0.92, 1.0, absf(pose.forward.x)) if allow_profile_curve else 0.0
	_body_material.set_shader_parameter("profile_jaw", jaw_blend)


func head_shadow_footprint() -> PackedVector2Array:
	var footprint := PackedVector2Array()
	var socket: Vector2 = board_point(pose.ground)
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
	if turns_up() and view != View.ENTRY:
		var entry_direction: Vector2 = Routes.GAZE[entry_facing()]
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
		var side := 1.0 if exit_facing() == "right" else -1.0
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
	var footprint := head_shadow_footprint()
	var points := PackedVector2Array()
	var regions: Array[PackedInt32Array] = []
	var body_shadow: PackedVector2Array = pose.shadow.duplicate()
	if _mirrors_body():
		for index in range(body_shadow.size()):
			body_shadow[index] = board_point(body_shadow[index])
	for polygon in Geometry2D.merge_polygons(body_shadow, footprint):
		var region := PackedInt32Array()
		for point in polygon:
			region.append(points.size())
			points.append(point)
		regions.append(region)
	_shadow.polygon = points
	_shadow.polygons = regions


func entry_facing() -> String:
	return _facings[0]


func exit_facing() -> String:
	return _facings[2]


func horizontal_approach() -> bool:
	return entry_facing() in ["left", "right"]


func _approaches_from_right() -> bool:
	return entry_facing() == "right"


func turns_up() -> bool:
	return exit_facing() == "up"


func _starts_up() -> bool:
	return entry_facing() == "up"


func reference_facing(target: View) -> String:
	return entry_facing() if target == View.ENTRY else exit_facing()


func _cel_facing(cel: int) -> String:
	match cel:
		Cel.ENTRY:
			return entry_facing()
		Cel.EXIT:
			return exit_facing()
		Cel.DIAGONAL:
			return _facings[1]
		_:
			return Routes.inbetween_facing(entry_facing(), exit_facing(), cel as Routes.Cel)


func gaze_direction() -> Vector2:
	var entry: Vector2 = Routes.GAZE[entry_facing()]
	var exit: Vector2 = Routes.GAZE[exit_facing()]
	return entry.rotated(entry.angle_to(exit) * (head_cel / 4.0))


func _mirrors_body() -> bool:
	return route == Routes.Id.DOWN_RIGHT if view == View.PLAY else reference_facing(view) == "right"


func board_point(point: Vector2) -> Vector2:
	return Vector2(PANEL_SIZE.x - point.x, point.y) if _mirrors_body() else point


func board_direction(direction: Vector2) -> Vector2:
	return Vector2(-direction.x, direction.y) if _mirrors_body() else direction


func head_eye_row() -> float:
	if head_cel in [Cel.EARLY, Cel.LATE]:
		return Art.SOCKETS[_cel_facing(head_cel)].y - HEAD_SOCKET.y + HEAD_EYE_ROWS[2]
	var key := head_cel >> 1
	if route == Routes.Id.RIGHT_DOWN:
		return [47.0, 52.0, 66.0][key]
	if route == Routes.Id.LEFT_DOWN:
		return HEAD_EYE_ROWS[2 - key]
	return 47.0 if route == Routes.Id.DOWN_RIGHT and head_cel == Cel.EXIT else HEAD_EYE_ROWS[key]


func up_route_head_socket() -> Vector2:
	if head_cel in [Cel.EARLY, Cel.LATE]:
		return Art.SOCKETS[_cel_facing(head_cel)]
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


func set_bandana_visible(active: bool) -> void:
	_bandana.visible = active
	_update_shadow()


func bandana_visible() -> bool:
	return _bandana.visible


func set_shadow_visible(active: bool) -> void:
	_shadow.visible = active


func set_outline_visible(active: bool) -> void:
	_outline.material = _body_outline if active else null
	_bandana_ink.set_shader_parameter("draw_outline", active)
	_tongue.set_outline_visible(active)


func set_cream_visible(active: bool) -> void:
	_body_material.set_shader_parameter("show_source_cream", active)


func head_position() -> Vector2:
	return _head.position


func head_scale() -> Vector2:
	return _head.scale


func head_image() -> Image:
	return _head.texture.get_image()


func bandana_tint_mask() -> Image:
	return _bandana_material.get_shader_parameter("bandana_shades").get_image()


func body_vertices() -> PackedVector2Array:
	return _body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]


func approach_edges() -> PackedVector2Array:
	return _approach_edges


func unfitted_body_vertices() -> PackedVector2Array:
	var fitted := _body._skin.mesh
	_body.set_travel(0.0)
	var vertices := body_vertices()
	_body._skin.mesh = fitted
	return vertices


func neck_cap_in_head() -> PackedVector2Array:
	var vertices := body_vertices()
	return PackedVector2Array([
		_head.to_local(_body.to_global(vertices[-2])),
		_head.to_local(_body.to_global(vertices[-1])),
	])


func exit_station() -> float:
	return _body.exit_station()


func finish_station() -> float:
	return _body.finish_station()


func configure_view(next: Layout.View, enabled: bool, reference_offset: Vector2i) -> Dictionary:
	view = next
	var up_comparison := view != View.PLAY and reference_facing(view) == "up"
	# Calibrate the fill separately from the two outward ink pixels per edge.
	var registered_profile := enabled and not up_comparison
	var facing := reference_facing(view) if registered_profile else "down"
	_body.max_half_width = 16.5 if registered_profile and facing == "right" else (17.5 if registered_profile else 18.0)
	var flip_flank := facing != "down" if registered_profile else not (_approaches_from_right() or route == Routes.Id.UP_RIGHT)
	_body_material.set_shader_parameter("flip_source_body_paint", flip_flank)
	_body_material.set_shader_parameter("source_flank_width", 2.0 * _body.max_half_width)
	_body.reference_rail = null
	_body.finished_pose = up_comparison and view == View.EXIT
	_body.straight_up_reference = up_comparison and view == View.ENTRY
	var mirror := _mirrors_body()
	# The narrower Right reference mesh still casts to the same grout row.
	# Match the artwork's reach while keeping the common drop in motion.
	var shadow_drop := 14.5 if mirror and enabled else GroundShadow.SNAKE_DROP
	_body.shadow_offset = GroundShadow.DIRECTION * shadow_drop
	# Full-width flanks on the upper row need two more pixels to reach its grout.
	var uses_upper_row := (horizontal_approach() and exit_facing() == "down") or _starts_up()
	_body.horizontal_shadow_outset = 2.0 if view == View.PLAY and uses_upper_row else 0.0
	_body_outline.set_shader_parameter("source_single_inner_top_row", mirror or _approaches_from_right() and view == View.PLAY)
	# Align the Right reference's painted rows around the unchanged guide.
	_body.position = Vector2(PANEL_SIZE.x if mirror else 0.0, 0.5 if mirror and enabled else 0.0)
	_body.scale = Vector2(-1.0 if mirror else 1.0, 1.0)
	var guides := _configure_guide_rail(enabled, up_comparison, mirror, reference_offset)
	_body_material.set_shader_parameter("source_scute_limits",
		Vector2(0.995, 0.94) if view == View.PLAY or facing == "right" else Vector2(0.97, 0.77))
	var span: float = _body.reference_rail.get_baked_length() if registered_profile else _body.BODY_LENGTH
	_body_material.set_shader_parameter("source_body_span", span)
	var taper_pixels := 44.0
	if registered_profile:
		taper_pixels = 54.0 if facing == "left" else 43.0
	_body.tail_taper_length = taper_pixels * _body.BODY_LENGTH / span
	position = Vector2(COMPARISON_RIGHT if enabled else PLAY_ORIGIN)
	visible = enabled or view == View.PLAY
	return guides


func _configure_guide_rail(enabled: bool, up_comparison: bool, mirror: bool, offset: Vector2i) -> Dictionary:
	if view == View.PLAY:
		var path := _body.guide_path()
		if mirror:
			for index in range(path.size()):
				path[index] = board_point(path[index])
		return {"path": path}
	if up_comparison:
		var station := _body._travel_distance(0.0)
		var tail := _body._rail_point(station - _body.BODY_LENGTH)
		var head := _body._rail_point(station)
		return {"path": PackedVector2Array([tail, head]), "socket": head, "direction": Vector2.UP}

	var rail := Curve2D.new()
	rail.bake_interval = 1.0
	var rail_key := View.ENTRY if reference_facing(view) == "down" else View.EXIT
	var points: Array = RIGHT_RAIL if mirror else REFERENCE_RAILS[rail_key]
	var mesh_rail := Curve2D.new()
	mesh_rail.bake_interval = 1.0
	for point in points:
		var at: Vector2 = point[0] + Vector2(offset)
		rail.add_point(at, point[1], point[2])
		mesh_rail.add_point(board_point(at), board_direction(point[1]), board_direction(point[2]))
	if enabled:
		_body.reference_rail = mesh_rail
	var direction := Vector2.RIGHT if mirror else (Vector2.DOWN if reference_facing(view) == "down" else Vector2.LEFT)
	return {"path": rail.get_baked_points(), "socket": rail.get_point_position(rail.point_count - 1),
		"direction": direction}
