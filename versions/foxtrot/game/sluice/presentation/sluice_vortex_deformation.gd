extends RefCounted
## Presentation-only stretching around the session's floor portal mouths.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const OPEN_SECONDS := 0.28
const SEAL_SECONDS := 0.46
const OPEN_REACH := Session.CELL_SIZE * 2.5
const HOLD_REACH := Session.CELL_SIZE * 2.75
const STRETCH_REACH := Session.CELL_SIZE * 1.60
const STRETCH_AMOUNT := 0.62


class State:
	var raised := false
	var painted_surface := false
	var entry_aperture := 1.0
	var exit_aperture := 1.0


static func sample_apertures(session: Session, current: Vector2, delta: float, amber_seals: bool) -> Vector2:
	var target := Vector2.ZERO
	if session.phase == Session.Phase.RUNNING and session.crossing_pending(false):
		target = Vector2.ONE
	elif session.phase == Session.Phase.RUNNING:
		var head := session.point_at(session.head_station())
		target.x = float(_near_mouth(Session.cell_center(session.blue_vortex) - head, session.heading, current.x))
		if session.bidirectional_vortices:
			if amber_seals:
				target.y = float(PortalPose.approach_field(session).y > 0.0)
			else:
				target.y = float(_near_mouth(Session.cell_center(session.amber_vortex) - head,
					session.heading, current.y))
	var travel := delta / OPEN_SECONDS
	var amber_travel := delta / SEAL_SECONDS if amber_seals and target.y == 0.0 else travel
	return Vector2(move_toward(current.x, target.x, travel), move_toward(current.y, target.y, amber_travel))


static func _near_mouth(offset: Vector2, heading: Vector2i, aperture: float) -> bool:
	if aperture > 0.0:
		return offset.length_squared() <= HOLD_REACH * HOLD_REACH
	return offset.length_squared() <= OPEN_REACH * OPEN_REACH and offset.dot(Vector2(heading)) > 0.0


static func stretch(session: Session, state: State, anchor: Vector2) -> Transform2D:
	if not session.has_floor_vortices or state.raised:
		return Transform2D.IDENTITY
	var blue := Session.cell_center(session.blue_vortex) - anchor
	var amber := Session.cell_center(session.amber_vortex) - anchor
	return _pool_stretch(blue, state.entry_aperture) \
		* _pool_stretch(amber, state.exit_aperture)


static func stretch_about(session: Session, state: State, anchor: Vector2) -> Transform2D:
	var result := stretch(session, state, anchor)
	result.origin = anchor - result.basis_xform(anchor)
	return result


static func nearest_center(session: Session, anchor: Vector2) -> Vector2:
	var blue := Session.cell_center(session.blue_vortex)
	var amber := Session.cell_center(session.amber_vortex)
	return blue if anchor.distance_squared_to(blue) < anchor.distance_squared_to(amber) else amber


static func flank_pull(session: Session, state: State, anchor: Vector2) -> Vector2:
	if not session.has_floor_vortices or state.raised:
		return Vector2.ZERO
	var blue := Session.cell_center(session.blue_vortex) - anchor
	var amber := Session.cell_center(session.amber_vortex) - anchor
	var blue_gap := blue.length_squared()
	var amber_gap := amber.length_squared()
	var from_blue := blue_gap < amber_gap
	var gap := blue_gap if from_blue else amber_gap
	if gap >= STRETCH_REACH * STRETCH_REACH:
		return Vector2.ZERO
	var distance := sqrt(gap)
	var strength := _pool_pull_strength(distance)
	if strength == 0.0:
		return Vector2.ZERO
	var toward := blue if from_blue else amber
	var aperture := state.entry_aperture if from_blue else state.exit_aperture
	return (toward / distance) * strength * aperture


static func _pool_stretch(toward: Vector2, aperture: float) -> Transform2D:
	var strength := _pool_pull_strength(toward.length()) * aperture
	if strength == 0.0:
		return Transform2D.IDENTITY
	var axis := toward.normalized()
	return Transform2D(Vector2.RIGHT + axis * (axis.x * strength),
		Vector2.DOWN + axis * (axis.y * strength), Vector2.ZERO)


static func _pool_pull_strength(distance: float) -> float:
	if distance >= STRETCH_REACH or distance <= Session.CELL_SIZE * 0.20:
		return 0.0
	return (1.0 - smoothstep(Session.CELL_SIZE * 0.50, STRETCH_REACH, distance)) \
		* smoothstep(Session.CELL_SIZE * 0.20, Session.CELL_SIZE * 0.65, distance) * STRETCH_AMOUNT
