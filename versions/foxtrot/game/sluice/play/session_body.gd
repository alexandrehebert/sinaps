extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Uses the player's recorded path as the rail for the shared snake mesh.

const Session := preload("res://game/sluice/play/sluice_session.gd")

var session: Session


func _body_length() -> float:
	return session.head_station() - session.tail_station()


func _travel_distance(_progress: float) -> float:
	return session.head_station()


func _rail_point(station: float) -> Vector2:
	return session.point_at(station)


func _rail_tangent(station: float) -> Vector2:
	return session.direction_at(station)
