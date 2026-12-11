extends RefCounted
## Samples the existing run for artwork without owning gameplay state.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Motion := preload("res://game/sluice/sluice_movement.gd")
const DOOR_HOP_START := 0.26
const DOOR_DARK_START := 22.0
const DOOR_DARK_END := 53.0
const DOOR_PULL_PIXELS := 11.0
const DOOR_STRETCH_DEPTH := 36.0
const FORAGE_ALTAR_RISE := 8.0


static func opening_look_weight(session: Session) -> float:
	if not session.opening_look:
		return 0.0
	return 1.0 - smoothstep(0.0, Session.CELL_SIZE * 0.4, session.head_station())


static func camera_focus(session: Session) -> Vector2:
	if session.active_crossing_kind() < 0:
		return session.point_at(session.head_station())
	return session.active_crossing_endpoint(true).lerp(session.active_crossing_endpoint(false),
		smoothstep(0.0, 1.0, session.segment_progress))


static func locked_door_approach(session: Session) -> float:
	if session.key_cell == Session.NO_FRUIT or session.door_cell == Session.NO_FRUIT \
			or session.door_open or session.is_door_opening():
		return 0.0
	if session.phase == Session.Phase.LOST:
		return 1.0 if session.collision == Session.Collision.LOCKED_EXIT else 0.0
	var direction := session.next_heading if session.segment_active else session.heading
	if session.phase != Session.Phase.RUNNING or direction != Vector2i.UP \
			or session.cells[0].x != session.door_cell.x:
		return 0.0
	var distance := session.point_at(session.head_station()).y - session.door_ground().y
	return 1.0 - smoothstep(12.0, Session.CELL_SIZE * 1.8, distance) if distance >= 0.0 else 0.0


static func door_alignment(session: Session) -> float:
	return smoothstep(0.0, Session.DOOR_ALIGN_SECONDS, session.door_align_elapsed) \
		if session.segment_active else 0.0


static func door_approach_point(session: Session) -> Vector2:
	var approach := Session.cell_center(session.door_cell + Vector2i.DOWN)
	return approach + Vector2.UP * (Session.CELL_SIZE * (session.segment_progress - 0.5))


static func door_reach_weight(session: Session) -> float:
	if session.key_cell == Session.NO_FRUIT:
		return 0.0
	if session.is_door_opening():
		return 1.0
	if session.door_open and session.segment_active:
		var stop := Motion.fraction_at(Session.DOOR_APPROACH_END, Motion.Mode.QUICK)
		return 1.0 - inverse_lerp(stop, 1.0, session.segment_progress)
	return smoothstep(DOOR_HOP_START, Session.DOOR_HOP_CONTACT, session.door_use_progress())


static func door_entry_stretch(session: Session, ground_y: float) -> float:
	const preparation := 0.27
	if session.is_forage_objective():
		if session.phase != Session.Phase.EXITING \
				and (not session.segment_active or session.next_cell != session.door_cell):
			return 0.0
		return smoothstep(0.0, 13.0, session.door_ground().y - ground_y) if session.door_open else 0.0
	if session.is_door_opening():
		return preparation * smoothstep(0.20, 1.0, session.door_opening_progress())
	if not session.door_open:
		return 0.0
	var stop := Motion.fraction_at(Session.DOOR_APPROACH_END, Motion.Mode.QUICK)
	var start_depth := Session.DOOR_FLOOR_INSET - (1.5 - stop) * Session.CELL_SIZE
	var depth := session.door_ground().y - ground_y
	return lerpf(preparation, 1.0, smoothstep(start_depth, 13.0, depth))


static func door_depth_at(session: Session, station: float) -> float:
	return smoothstep(DOOR_DARK_START, DOOR_DARK_END, _door_distance_inside(session, station))


static func door_stretch_at(session: Session, station: float) -> float:
	return smoothstep(0.0, DOOR_STRETCH_DEPTH, _door_distance_inside(session, station))


static func door_opacity_at(session: Session, station: float) -> float:
	var remaining := 1.0 - smoothstep(0.0, DOOR_DARK_END, _door_distance_inside(session, station))
	return remaining * remaining


static func _door_distance_inside(session: Session, station: float) -> float:
	if session.phase != Session.Phase.EXITING or station < session.segment_index * Session.CELL_SIZE:
		return 0.0
	return session.door_ground().y - session.point_at(station).y
