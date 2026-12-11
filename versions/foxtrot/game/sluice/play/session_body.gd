extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Uses the player's recorded path as the rail for the shared snake mesh.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const VortexRailPose := preload("res://game/sluice/presentation/body/sluice_vortex_rail_pose.gd")
const FORAGE_HALF_SPAN := Session.CELL_SIZE * 0.65
const FORAGE_HALF_OUTSET := 6.0
const BEND_LOOK_DISTANCE := 18.0
const PORTAL_TETHER_PIXELS := 12.0
const MIN_BODY_SECTIONS := 96
const LOW_POWER_BODY_SECTIONS := 48
const MAX_SECTION_LENGTH := Session.CELL_SIZE / 6.0
const SPAWN_WOBBLE_WEIGHT := 0.65
const ALTAR_TREAD_HALF_SIZE := Vector2(34.0, 10.0)
const ALTAR_SLOPE_SIZE := Vector2(23.0, 23.0)
const PLATE_TREAD_HALF_SIZE := Vector2(17.0, 10.0)
const PLATE_SLOPE_SIZE := Vector2(20.0, 16.0)
const PLATE_RISE := 8.0

var session: Session
var vortex_visuals: VortexDeformation.State
var low_power := false
var _head_station := 0.0
var _floor_crossing := false
var _floor_rail_distortion := false
var _upright_crossing := false
var _door_exit := false


func set_travel(progress: float, neck_seat := Rect2(), profile_join := false,
		approach_edges := PackedVector2Array()) -> Dictionary:
	_head_station = session.head_station()
	_floor_crossing = session.crossing_pending(false)
	_floor_rail_distortion = _floor_crossing or session.has_floor_vortex_approach()
	_upright_crossing = session.crossing_pending(true)
	_door_exit = session.phase == Session.Phase.EXITING
	# Keep at least six sections per cell on both profiles as the trail grows.
	var minimum := LOW_POWER_BODY_SECTIONS if low_power else MIN_BODY_SECTIONS
	sample_count = maxi(minimum, ceili(_body_length() / MAX_SECTION_LENGTH))
	wobble.sample(Wobble.Mode.SMOOTH, _head_station, _head_station, session.tail_station(),
		_rail_tangent, SPAWN_WOBBLE_WEIGHT)
	return super.set_travel(progress, neck_seat, profile_join, approach_edges)


func make_shadow_mesh(outline: PackedVector2Array, visible_indices: PackedInt32Array) -> ArrayMesh:
	# Pair the shadow rails in tail-to-head order to reuse the skin strip's triangles.
	var vertices := PackedVector2Array()
	vertices.resize(outline.size())
	var colors := PackedColorArray()
	var fade_active := _door_exit or _floor_crossing
	if fade_active:
		colors.resize(outline.size())
	var tail := session.tail_station()
	var length := _body_length()
	for section in range(sample_count + 1):
		vertices[section * 2] = outline[section]
		vertices[section * 2 + 1] = outline[-section - 1]
		if fade_active:
			var station := tail + length * float(section) / sample_count
			var color := Color(1.0, 1.0, 1.0, _rail_opacity(station))
			colors[section * 2] = color
			colors[section * 2 + 1] = color
	var attributes := []
	attributes.resize(Mesh.ARRAY_MAX)
	attributes[Mesh.ARRAY_VERTEX] = vertices
	attributes[Mesh.ARRAY_INDEX] = visible_indices
	if fade_active:
		attributes[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, attributes, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh


func _body_length() -> float:
	return session.head_station() - session.tail_station()


func _body_outset(station: float, behind_head: float) -> Vector2:
	var distance := session.distance_to_forage_pickup(station)
	if distance >= FORAGE_HALF_SPAN or behind_head <= 12.0:
		return Vector2.ZERO
	var fullness := 1.0 - smoothstep(0.0, FORAGE_HALF_SPAN, distance)
	fullness *= FORAGE_HALF_OUTSET * smoothstep(12.0, 40.0, behind_head)
	# Keep the inside edge from folding over itself on a tight bend.
	var before := _rail_tangent(station - BEND_LOOK_DISTANCE)
	var after := _rail_tangent(station + BEND_LOOK_DISTANCE)
	var turn := before.angle_to(after)
	var bias := signf(turn) * smoothstep(0.0, 0.45, absf(turn))
	return Vector2(1.0 + bias, 1.0 - bias) * fullness


func _travel_distance(_progress: float) -> float:
	return session.head_station()


func _rail_point(station: float) -> Vector2:
	var point := VortexRailPose.point_at(session, station, vortex_visuals.raised) \
		if _floor_rail_distortion else session.point_at(station)
	if _floor_crossing:
		point += portal_tether_offset(station)
	if _door_exit:
		point += Vector2.UP * RunPose.DOOR_PULL_PIXELS * RunPose.door_stretch_at(session, station)
	return point


func _section_pull(anchor: Vector2) -> Vector2:
	return VortexDeformation.flank_pull(session, vortex_visuals, anchor)

func _rail_tangent(station: float) -> Vector2:
	if _floor_rail_distortion:
		return VortexRailPose.direction_at(session, station, vortex_visuals.raised)
	var direction := session.direction_at(station)
	return direction.normalized() if session.has_floor_vortices else direction


func _rail_break_between(from: float, to: float) -> bool:
	return session.portal_break_between(from, to)


func _rail_width_scale(station: float) -> float:
	var upright_width := 1.0
	if _upright_crossing:
		var point := session.point_at(station)
		var blue := Session.cell_center(session.blue_pool)
		var amber := Session.cell_center(session.amber_pool)
		var across := minf(absf(point.x - blue.x), absf(point.x - amber.x))
		upright_width -= 0.30 * PortalPose.upright_pull(point.y - blue.y) * (1.0 - smoothstep(12.0, 26.0, across))
	# Thin the painted strip as it wraps the center, then taper into the throat.
	var portal_width := 1.0
	if _floor_crossing:
		var distance := session.portal_distance_at(station)
		var sink := 1.0 - smoothstep(0.0, Session.CELL_SIZE * 0.5, absf(distance))
		var body_pull := PortalPose.body_pull(session, station, distance)
		portal_width -= 0.50 * body_pull + 0.38 * sqrt(sink)
	var door_width := lerpf(1.0, 0.36, RunPose.door_stretch_at(session, station)) if _door_exit else 1.0
	return upright_width * portal_width * door_width


func portal_tether_offset(station: float) -> Vector2:
	var distance := session.portal_distance_at(station)
	var pull := PortalPose.body_pull(session, station, distance)
	if is_zero_approx(pull):
		return Vector2.ZERO
	# Tension stretches the trailing paint outside the tight part of the coil.
	var reach := smoothstep(20.0, 46.0, absf(distance))
	return session.direction_at(station) * (-signf(distance) * PORTAL_TETHER_PIXELS * pull * reach)


func _rail_opacity(station: float) -> float:
	var portal_opacity := PortalPose.opacity(session.portal_sink_at(station)) if _floor_crossing else 1.0
	var door_opacity := RunPose.door_opacity_at(session, station) if _door_exit else 1.0
	return portal_opacity * door_opacity


func _rail_floor_y(station: float) -> float:
	return PortalPose.upright_floor(session, station)


func surface_lift_at(point: Vector2) -> float:
	var lift := 0.0
	for cell: Vector2i in session.forage_altars:
		lift = maxf(lift, _tread_lift(point - Session.cell_center(cell),
			ALTAR_TREAD_HALF_SIZE, ALTAR_SLOPE_SIZE, RunPose.FORAGE_ALTAR_RISE))
	# Pressing a plate changes its inset while the stone collar still supports Charlie.
	for cell in session.pressure_plates:
		lift = maxf(lift, _tread_lift(point - Session.cell_center(cell),
			PLATE_TREAD_HALF_SIZE, PLATE_SLOPE_SIZE, PLATE_RISE))
	return lift


static func _tread_lift(offset: Vector2, tread: Vector2, slope_size: Vector2, rise: float) -> float:
	var beyond_tread := (offset.abs() - tread).max(Vector2.ZERO)
	return rise * (1.0 - smoothstep(0.0, 1.0, (beyond_tread / slope_size).length()))


func _behind_portal(station: float, point: Vector2) -> bool:
	return session.upright_portals and point.y < Session.cell_center(session.blue_pool).y \
		and not is_finite(PortalPose.upright_floor(session, station))
