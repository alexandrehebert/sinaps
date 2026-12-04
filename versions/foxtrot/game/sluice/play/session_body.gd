extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Uses the player's recorded path as the rail for the shared snake mesh.

const Session := preload("res://game/sluice/play/sluice_session.gd")
var session: Session


func set_travel(progress: float, neck_seat := Rect2(), profile_join := false,
		approach_edges := PackedVector2Array()) -> Dictionary:
	var head := session.head_station()
	wobble.sample(Wobble.Mode.SMOOTH, head, head, session.tail_station(), _rail_tangent)
	return super.set_travel(progress, neck_seat, profile_join, approach_edges)


func make_shadow_mesh(outline: PackedVector2Array) -> ArrayMesh:
	# Pair the shadow rails in tail-to-head order to reuse the skin strip's triangles.
	var vertices := PackedVector2Array()
	vertices.resize(outline.size())
	for section in range(sample_count + 1):
		vertices[section * 2] = outline[section]
		vertices[section * 2 + 1] = outline[-section - 1]
	var attributes := []
	attributes.resize(Mesh.ARRAY_MAX)
	attributes[Mesh.ARRAY_VERTEX] = vertices
	attributes[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, attributes, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh


func _body_length() -> float:
	return session.head_station() - session.tail_station()


func _travel_distance(_progress: float) -> float:
	return session.head_station()


func _rail_point(station: float) -> Vector2:
	return session.point_at(station)


func _rail_tangent(station: float) -> Vector2:
	return session.direction_at(station)
