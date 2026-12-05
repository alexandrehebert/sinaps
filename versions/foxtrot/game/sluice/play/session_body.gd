extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Uses the player's recorded path as the rail for the shared snake mesh.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const FORAGE_HALF_SPAN := Session.CELL_SIZE * 0.65
const FORAGE_HALF_OUTSET := 6.0
const BEND_LOOK_DISTANCE := 18.0
const PORTAL_TETHER_PIXELS := 12.0
const MIN_BODY_SECTIONS := 400
const MAX_SECTION_LENGTH := Session.CELL_SIZE / 6.0

var session: Session
var _head_station := 0.0


func set_travel(progress: float, neck_seat := Rect2(), profile_join := false,
		approach_edges := PackedVector2Array()) -> Dictionary:
	_head_station = session.head_station()
	# Keep the compact pose detail and add sections only as the trail grows.
	sample_count = maxi(MIN_BODY_SECTIONS, ceili(_body_length() / MAX_SECTION_LENGTH))
	wobble.sample(Wobble.Mode.SMOOTH, _head_station, _head_station, session.tail_station(), _rail_tangent)
	return super.set_travel(progress, neck_seat, profile_join, approach_edges)


func make_shadow_mesh(outline: PackedVector2Array, visible_indices: PackedInt32Array) -> ArrayMesh:
	# Pair the shadow rails in tail-to-head order to reuse the skin strip's triangles.
	var vertices := PackedVector2Array()
	vertices.resize(outline.size())
	var colors := PackedColorArray()
	var fade_active := session.phase == Session.Phase.EXITING \
		or (not session.upright_portals and session.portal_crossing_pending())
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
	return session.point_at(station, true) + portal_tether_offset(station) \
		+ Vector2.UP * Session.DOOR_PULL_PIXELS * session.door_stretch_at(station)


func _section_pull(anchor: Vector2) -> Vector2:
	return session.portal_flank_pull(anchor)

func _rail_tangent(station: float) -> Vector2:
	return session.direction_at(station, true)


func _rail_break_between(from: float, to: float) -> bool:
	return session.portal_break_between(from, to)


func _rail_width_scale(station: float) -> float:
	if session.upright_portals and session.portal_crossing_pending():
		var point := session.point_at(station)
		var blue := Session.cell_center(session.blue_pool)
		var amber := Session.cell_center(session.amber_pool)
		var across := minf(absf(point.x - blue.x), absf(point.x - amber.x))
		return 1.0 - 0.30 * Session.upright_pull(point.y - blue.y) * (1.0 - smoothstep(12.0, 26.0, across))
	var distance := session.portal_distance_at(station)
	var sink := 1.0 - smoothstep(0.0, Session.CELL_SIZE * 0.5, absf(distance))
	var body_pull := session.portal_body_pull(station, distance)
	# Thin the painted strip as it wraps the center, then taper into the throat.
	var portal_width := 1.0 - 0.50 * body_pull - 0.38 * sqrt(sink)
	return portal_width * lerpf(1.0, 0.36, session.door_stretch_at(station))


func portal_tether_offset(station: float) -> Vector2:
	var distance := session.portal_distance_at(station)
	var pull := session.portal_body_pull(station, distance)
	if is_zero_approx(pull):
		return Vector2.ZERO
	# Tension stretches the trailing paint outside the tight part of the coil.
	var reach := smoothstep(20.0, 46.0, absf(distance))
	return session.direction_at(station) * (-signf(distance) * PORTAL_TETHER_PIXELS * pull * reach)


func _rail_opacity(station: float) -> float:
	return Session.portal_opacity(session.portal_sink_at(station)) * session.door_opacity_at(station)


func _rail_floor_y(station: float) -> float:
	return session.upright_floor(station)


func _behind_portal(station: float, point: Vector2) -> bool:
	return session.upright_portals and point.y < Session.cell_center(session.blue_pool).y \
		and not is_finite(session.upright_floor(station))
