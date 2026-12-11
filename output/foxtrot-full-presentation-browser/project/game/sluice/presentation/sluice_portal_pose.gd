extends RefCounted
## Portal appearance sampled from the committed gameplay rail.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const HEAD_INTAKE_AT_LIP := 0.50
const INTAKE_REACH := Session.CELL_SIZE * 1.10
const RETURN_REACH := INTAKE_REACH
const UPRIGHT_MOUTH_DEPTH := 56.0


static func approach_pull(session: Session) -> float:
	if not session.has_floor_vortices or session.phase in [Session.Phase.LOST, Session.Phase.WON, Session.Phase.EXITING]:
		return 0.0
	if session.segment_active:
		var crossing := session.active_crossing_kind()
		if crossing >= 0:
			return 0.0 if crossing == 1 else 1.0 - smoothstep(0.0, 0.26, session.segment_progress)
		if session.next_collision != Session.Collision.NONE:
			return 0.0
		if session.can_enter_floor_portal(session.next_cell):
			var starting_pull := 0.42 if session.next_heading == session.heading else 0.0
			return lerpf(starting_pull, 1.0, smoothstep(0.0, 1.0, session.segment_progress))
		if session.turns_empty and session.can_enter_floor_portal(session.next_cell + session.next_heading):
			return 0.42 * smoothstep(0.08, 1.0, session.segment_progress)
		return 0.0
	if session.can_enter_floor_portal(session.cells[0]):
		return 1.0
	return 0.42 if session.turns_empty and session.can_enter_floor_portal(session.cells[0] + session.heading) else 0.0


static func approach_field(session: Session) -> Vector2:
	var pull := approach_pull(session)
	if pull <= 0.0:
		return Vector2.ZERO
	return Vector2(pull, 0.0) if session.portal_approach_cell() == session.blue_vortex else Vector2(0.0, pull)


static func head_target(session: Session) -> Vector2i:
	if session.portal_distance_at(session.head_station()) < 0.0:
		return session.cells[0]
	return session.portal_approach_cell() if approach_pull(session) > 0.0 else Session.NO_FRUIT


static func entry_direction(session: Session) -> Vector2:
	if session.segment_active and session.active_crossing_kind() < 0:
		return Vector2(session.next_heading)
	return Vector2(session.heading)


static func head_intake(session: Session, target: Vector2i) -> float:
	var station := session.head_station()
	var distance := session.portal_distance_at(station)
	if distance < 0.0:
		var under := smoothstep(-Session.CELL_SIZE * 0.50, -Session.CELL_SIZE * 0.10, distance)
		return lerpf(HEAD_INTAKE_AT_LIP, 1.0, under)
	var gap := session.point_at(station).distance_to(Session.cell_center(target))
	return HEAD_INTAKE_AT_LIP * (1.0 - smoothstep(Session.CELL_SIZE * 0.50, Session.CELL_SIZE * 1.10, gap))


static func body_pull(session: Session, station: float, distance: float) -> float:
	var gap := absf(distance)
	if gap >= Session.PORTAL_TETHER_REACH:
		return 0.0
	var spread := 1.0 - smoothstep(Session.CELL_SIZE * 0.50, Session.PORTAL_TETHER_REACH, gap)
	if distance < 0.0:
		var head_distance := session.head_station() - station + distance
		spread *= smoothstep(-Session.CELL_SIZE * 0.50, -Session.CELL_SIZE * 0.15, head_distance)
	return spread


static func opacity(sink: float) -> float:
	return 1.0 - smoothstep(0.05, 0.86, sink * sink * sink)


static func contacts(session: Session, standing := false) -> Vector2:
	var result := Vector2.ZERO
	for index in session.portal_break_count:
		var crossing := session.portal_break_at(index)
		if session.crossing_is_upright(crossing) != standing:
			continue
		var arrival := smoothstep(crossing - Session.CELL_SIZE * 0.85, crossing, session.head_station())
		var departure := smoothstep(crossing - Session.CELL_SIZE * 0.16, crossing + Session.CELL_SIZE * 0.25, session.head_station())
		var entrance := arrival * (1.0 - smoothstep(crossing - Session.CELL_SIZE * 0.42, crossing, session.tail_station()))
		var exit := departure * (1.0 - smoothstep(crossing, crossing + Session.CELL_SIZE * 0.55, session.tail_station()))
		var pair := Vector2(entrance, exit)
		result = result.max(pair if session.crossing_entrance_is_blue(crossing) else Vector2(pair.y, pair.x))
	if session.segment_active and session.next_collision == Session.Collision.NONE \
			and session.can_enter_portal_kind(session.next_cell, session.next_heading, standing):
		var approach := 0.35 * smoothstep(0.0, 1.0, session.segment_progress)
		if session.next_cell == (session.blue_pool if standing else session.blue_vortex):
			result.x = maxf(result.x, approach)
		else:
			result.y = maxf(result.y, approach)
	return result


static func upright_crossing_pulse(session: Session) -> Vector2:
	var station := session.latest_crossing(true)
	if not is_finite(station):
		return Vector2.ZERO
	var distance := (session.head_station() - station) / Session.CELL_SIZE
	return Vector2(clampf(inverse_lerp(-0.50, 0.07, distance), 0.0, 1.0),
		clampf(inverse_lerp(-0.10, 0.72, distance), 0.0, 1.0))


static func upright_floor(session: Session, station: float) -> float:
	if session.upright_portals and session.portal_break_count > 0 and session.crossing_is_upright(station):
		return Session.cell_center(session.blue_pool).y - UPRIGHT_MOUTH_DEPTH
	return -INF


static func upright_reflection_progress(session: Session) -> Vector2:
	if not session.upright_portals or not session.segment_active \
			or session.active_crossing_kind() != 1 or not session.active_crossing_entrance_is_blue():
		return Vector2.ZERO
	var progress := session.segment_progress
	var inlet := maxf(0.0, inverse_lerp(0.14, 0.56, progress)) if progress < 0.56 else 0.0
	var outlet := maxf(0.0, inverse_lerp(0.49, 0.86, progress)) if progress < 0.86 else 0.0
	return Vector2(inlet, outlet)


static func upright_head_threshold(session: Session) -> float:
	if session.upright_portals:
		if session.segment_active and session.next_collision == Session.Collision.NONE \
				and session.can_enter_portal_kind(session.next_cell, session.next_heading, true):
			return Session.cell_center(session.blue_pool).y
		if session.head_station() <= session.latest_crossing(true) + Session.CELL_SIZE * 1.5:
			return Session.cell_center(session.blue_pool).y
	return -INF


static func upright_side_intake(session: Session) -> float:
	if not session.upright_portals:
		return -1.0
	if session.segment_active:
		var crossing := session.active_crossing_kind()
		if crossing >= 0:
			return session.segment_progress * 2.0 if crossing == 1 and session.active_crossing_entry().x != 0.0 \
				and session.segment_progress < 0.5 else -1.0
		if session.next_collision == Session.Collision.NONE \
				and session.next_cell == session.blue_pool and session.next_heading.x != 0:
			return 0.0
	return 0.0 if session.cells[0] == session.blue_pool and session.heading.x != 0 else -1.0


static func upright_pull(distance: float) -> float:
	return smoothstep(-49.0, -22.0, distance) * (1.0 - smoothstep(14.0, 86.0, distance))


static func head_twirl(session: Session) -> bool:
	if not session.has_floor_vortices:
		return false
	var station := session.head_station()
	var distance := session.portal_distance_at(station)
	return (distance > -INTAKE_REACH and distance < RETURN_REACH) \
		or session.floor_portal_approach_station() - station < INTAKE_REACH


static func visual_pull(session: Session) -> float:
	var station := session.head_station()
	var distance := session.portal_distance_at(station)
	var approach_distance := station - session.floor_portal_approach_station()
	if absf(approach_distance) < absf(distance):
		distance = approach_distance
	var pull := approach_pull(session)
	return pull * (1.0 - intake_engagement(distance)) if distance < 0.0 else pull


static func intake_engagement(distance: float) -> float:
	return smoothstep(-Session.CELL_SIZE * 1.35, -Session.CELL_SIZE * 0.45, distance)
