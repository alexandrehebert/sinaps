extends "res://debug/sluice/sluice_greybox_presentation.gd"

const BODY_COLOR := Color("#89b45c")
const EYE_COLOR := Color("#172a20")
const CANDIDATE_SPACING := 4.0


func _draw_snake(session: Session, origin: Vector2) -> void:
	var head := session.head_station()
	var tail := session.tail_station()
	var length := head - tail
	var count := maxi(1, ceili(length / CANDIDATE_SPACING))
	for index in range(count + 1):
		var fraction := float(index) / count
		var station := lerpf(tail, head, fraction)
		var radius := Session.CELL_SIZE * (0.035 + 0.16 * sqrt(fraction))
		draw_circle(origin + session.point_at(station), radius, BODY_COLOR, true, -1.0, true)
	var center := origin + session.point_at(head)
	if PortalPose.opacity(session.portal_sink_at(head)) > 0.0:
		var direction := session.direction_at(head)
		draw_circle(center, Session.CELL_SIZE * 0.247, BODY_COLOR, true, -1.0, true)
		draw_circle(center + direction * 7.4 + direction.orthogonal() * -4.5, 2.0, EYE_COLOR, true, -1.0, true)
		if session.has_key:
			_draw_key(center + Vector2(18, -16))
