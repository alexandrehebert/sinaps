extends RefCounted
## Samples the painted snake's coil over the gameplay rail without moving it.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const SWEEP := -TAU


static func point_at(session: Session, station: float, raised: bool) -> Vector2:
	return _sample(session, station, false, raised)


static func direction_at(session: Session, station: float, raised: bool) -> Vector2:
	return _sample(session, station, true, raised)


static func _sample(session: Session, station: float, tangent: bool, raised: bool) -> Vector2:
	var sample := session.direction_at(station) if tangent else session.point_at(station)
	if not session.has_floor_vortices or raised:
		return sample
	var distance := session.portal_distance_at(station)
	var approach_distance := station - session.floor_portal_approach_station()
	var approaching := absf(approach_distance) < absf(distance)
	if approaching:
		distance = approach_distance
	var entering := distance < 0.0
	var reach := PortalPose.INTAKE_REACH if entering else PortalPose.RETURN_REACH
	if absf(distance) >= reach:
		return sample.normalized() if tangent else sample
	var crossing := station - distance
	var center := session.floor_portal_center_at(crossing, approaching, entering)
	var head_distance := session.head_station() - crossing
	var engagement := PortalPose.intake_engagement(head_distance) if entering else 1.0
	# Depth rises on entry and falls on exit, so the two sweeps unwind in opposite directions.
	var sweep := SWEEP * engagement
	var depth := 1.0 - absf(distance) / reach
	var angle := sweep * depth * depth
	if not entering:
		# Keep the full coil behind the head while anchoring the leading end to the exit rail.
		var head_depth := clampf(1.0 - head_distance / reach, 0.0, 1.0)
		angle -= sweep * head_depth * head_depth
	if not tangent:
		return center + (sample - center).rotated(angle)
	# Different sections rotate by different angles. Include that change when
	# orienting the head and the painted cross-section of the body.
	var radius := session.point_at(station) - center
	var turn_rate := -2.0 * signf(distance) * sweep * depth / reach
	return (sample + radius.orthogonal() * turn_rate).rotated(angle).normalized()
