extends Node2D
## Board-space guide for the movement grid.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const INSET := 5.0
const CORNER_RADIUS := 11.0
const DASH_PERIOD := 25.0
const DASH_FRACTION := 0.54
const STROKE_WIDTH := 2.5
const SIDES := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const CORNERS := [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.ONE, Vector2i.DOWN]

var _dashes: Array[PackedVector2Array] = []
var _exit_clearance := Rect2()


func setup(session: Session, exit_clearance := Rect2()) -> void:
	_exit_clearance = exit_clearance.grow(STROKE_WIDTH) if exit_clearance.has_area() else Rect2()
	var edges: Dictionary[Vector4i, bool] = {}
	var doorway := Vector4i()
	for y in session.board_size.y:
		for x in session.board_size.x:
			var cell := Vector2i(x, y)
			if not session.is_walkable(cell):
				continue
			for side in SIDES.size():
				var neighbor: Vector2i = cell + SIDES[side]
				if session.is_walkable(neighbor):
					continue
				var start: Vector2i = cell + CORNERS[side]
				var end: Vector2i = cell + CORNERS[(side + 1) % CORNERS.size()]
				var edge := _edge(start, end)
				edges[edge] = true
				if side == 0 and neighbor == session.door_cell:
					doorway = edge

	# Trace with playable floor on the right, including around interior holes.
	# At a shared corner, turn right to keep diagonally touching banks separate.
	_dashes.clear()
	while not edges.is_empty():
		var first: Vector4i = doorway if edges.has(doorway) else edges.keys()[0]
		var start := Vector2i(first.x, first.y)
		var end := Vector2i(first.z, first.w)
		var path: Array[Vector2i] = [start]
		while edges.erase(_edge(start, end)):
			path.append(end)
			var heading := end - start
			var right := Vector2i(-heading.y, heading.x)
			start = end
			for step in [right, heading, -right]:
				end = start + step
				var next := _edge(start, end)
				if next == first or edges.has(next):
					break
		var closed := first != doorway
		if closed:
			path.pop_back()
		else:
			# The northbound exit gets one cell of clearance in the guide.
			path.pop_front()
		_add_dashes(_rounded_path(path, closed))
	queue_redraw()


func set_palette(light: Color, shadow: Color) -> void:
	var tint := light.lerp(shadow, 0.15)
	tint.a = 0.70
	self_modulate = tint


func _draw() -> void:
	for dash in _dashes:
		draw_polyline(dash, Color.WHITE, STROKE_WIDTH, true)


func _rounded_path(path: Array[Vector2i], closed: bool) -> Curve2D:
	var curve := Curve2D.new()
	curve.bake_interval = 2.0
	for index in path.size():
		var vertex := Vector2(path[index]) * Session.CELL_SIZE
		if not closed and (index == 0 or index == path.size() - 1):
			var step := path[1] - path[0] if index == 0 else path[index] - path[index - 1]
			curve.add_point(vertex + Vector2(-step.y, step.x) * INSET)
			continue
		var incoming := Vector2(path[index] - path[index - 1])
		var outgoing := Vector2(path[(index + 1) % path.size()] - path[index])
		if incoming == outgoing:
			continue
		var normal := Vector2(-incoming.y - outgoing.y, incoming.x + outgoing.x)
		vertex += normal * INSET
		var handle := CORNER_RADIUS * 0.552
		curve.add_point(vertex - incoming * CORNER_RADIUS, Vector2.ZERO, incoming * handle)
		curve.add_point(vertex + outgoing * CORNER_RADIUS, -outgoing * handle)
	if closed:
		curve.add_point(curve.get_point_position(0), curve.get_point_in(0))
	return curve


func _add_dashes(curve: Curve2D) -> void:
	var length := curve.get_baked_length()
	var count := maxi(1, roundi(length / DASH_PERIOD))
	var period := length / count
	var dash_length := period * DASH_FRACTION
	for index in count:
		var start := period * index + (period - dash_length) * 0.5
		var points := PackedVector2Array()
		var steps := maxi(1, ceili(dash_length / 2.0))
		for point in steps + 1:
			var sample := curve.sample_baked(start + dash_length * point / steps)
			if _exit_clearance.has_point(sample):
				break
			points.append(sample)
		if points.size() == steps + 1:
			_dashes.append(points)


static func _edge(start: Vector2i, end: Vector2i) -> Vector4i:
	return Vector4i(start.x, start.y, end.x, end.y)
