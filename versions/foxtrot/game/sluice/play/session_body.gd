extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Uses the player's recorded path as the rail for the shared snake mesh.

const Session := preload("res://game/sluice/play/sluice_session.gd")
var session: Session


func set_travel(progress: float, neck_seat := Rect2(), profile_join := false,
		approach_edges := PackedVector2Array()) -> Dictionary:
	var head := session.head_station()
	wobble.sample(Wobble.Mode.SMOOTH, head, head, session.tail_station(), _rail_tangent)
	return super.set_travel(progress, neck_seat, profile_join, approach_edges)


func _body_length() -> float:
	return session.head_station() - session.tail_station()


func _travel_distance(_progress: float) -> float:
	return session.head_station()


func _rail_point(station: float) -> Vector2:
	return session.point_at(station)


func _rail_tangent(station: float) -> Vector2:
	return session.direction_at(station)
