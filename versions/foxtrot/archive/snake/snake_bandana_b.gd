extends RefCounted
## B's saffron wrap. Both attachment points are fixed on the fitted throat.
## The near layer exposes only the portion of each fabric piece facing the camera.

const BEHIND_JAW := 4.5
const HALF_LENGTH := 2.1
const CAMERA_HEIGHT := 0.82
const INK := Color("51341d")
const SHADE := Color("a15b18")
const FOLD := Color("cb801e")
const GOLD := Color("e4a928")
const LIGHT := Color("fad25a")

var far_layer := Node2D.new()
var near_layer := Node2D.new()
var center := Vector2.ZERO
var triangle_root := Vector2.ZERO
var knot_root := Vector2.ZERO

var _front := PackedVector2Array()
var _back := PackedVector2Array()
var _right := Vector2.DOWN
var _forward := Vector2.RIGHT
var _triangle_depth := 0.0
var _size := 1.0
var _lag := 0.0
var _distance_from_head := 0.0


func _init() -> void:
	far_layer.name = "BandanaBehindNeck"
	near_layer.name = "BandanaOnThroat"
	far_layer.draw.connect(_draw_far)
	near_layer.draw.connect(_draw_near)


func set_dressed(dressed: bool) -> void:
	far_layer.visible = dressed
	near_layer.visible = dressed


func fit(vertices: PackedVector2Array, distances: PackedFloat32Array, heading: Vector2) -> void:
	# Distances are measured from the head socket. The wrap overlaps the
	# base of the skull and follows the last narrow section of the neck.
	_distance_from_head = minf(BEHIND_JAW, distances[0] * 0.55)
	var length := minf(HALF_LENGTH, _distance_from_head * 0.45)
	var middle := _section(vertices, distances, _distance_from_head)
	_front = _section(vertices, distances, _distance_from_head - length)
	_back = _section(vertices, distances, _distance_from_head + length)
	center = _middle(middle)
	_right = (middle[1] - middle[0]).normalized()
	_forward = _right.orthogonal()
	_size = clampf(middle[0].distance_to(middle[1]) / 9.0, 0.65, 1.20)
	_lag = _forward.cross(heading.normalized())

	# Facing the crown from above compresses the transverse profile. Looking
	# from north or south exposes the edges of the same two sewn flank roots.
	var camera := Vector2(_right.y, CAMERA_HEIGHT).normalized()
	_triangle_depth = camera.x
	triangle_root = _surface(camera.y, 0.50)
	knot_root = _surface(-camera.y, 0.57)
	far_layer.queue_redraw()
	near_layer.queue_redraw()


func report() -> Dictionary:
	return {
		"center": center,
		"distance_from_head": _distance_from_head,
		"right": _right,
		"triangle_root": triangle_root,
		"knot_root": knot_root,
		"triangle_depth": _triangle_depth,
		"knot_depth": -_triangle_depth,
	}


func _section(vertices: PackedVector2Array, distances: PackedFloat32Array,
		distance: float) -> PackedVector2Array:
	for i in range(distances.size() - 2, -1, -1):
		if distances[i] >= distance:
			var weight := inverse_lerp(distances[i], distances[i + 1], distance)
			return PackedVector2Array([
				vertices[2 * i].lerp(vertices[2 * i + 2], weight),
				vertices[2 * i + 1].lerp(vertices[2 * i + 3], weight),
			])
	return vertices.slice(0, 2)


func _middle(section: PackedVector2Array) -> Vector2:
	return section[0].lerp(section[1], 0.5)


func _surface(flank: float, length: float) -> Vector2:
	var u := (flank + 1.0) * 0.5
	var crown := sqrt(maxf(0.0, 1.0 - flank * flank))
	var front := _front[0].lerp(_front[1], u)
	var back := _back[0].lerp(_back[1], u)
	return front.lerp(back, length) - _forward * (1.45 * _size * crown)


func _draw_far() -> void:
	if _front.is_empty():
		return
	_draw_triangle(far_layer)
	_draw_knot(far_layer)


func _draw_near() -> void:
	if _front.is_empty():
		return
	_draw_hem(0.0, 1.0, INK)
	_draw_hem(0.17, 0.81, FOLD)
	_draw_hem(0.20, 0.42, GOLD)
	_draw_triangle(near_layer)
	_draw_knot(near_layer)


func _draw_hem(start: float, end: float, color: Color) -> void:
	const FACETS := 10
	for index in range(FACETS):
		var left := -1.0 + 2.0 * float(index) / FACETS
		var right := -1.0 + 2.0 * float(index + 1) / FACETS
		var a := _surface(left, start)
		var b := _surface(right, start)
		var c := _surface(left, end)
		var d := _surface(right, end)
		_draw_convex(near_layer, PackedVector2Array([a, b, c]), color)
		_draw_convex(near_layer, PackedVector2Array([c, b, d]), color)


func _draw_triangle(layer: Node2D) -> void:
	var root := triangle_root
	var along := _forward * _size
	var out := _right * _size
	var drop := Vector2.DOWN * _size
	# On an end-on view the hanging corner peeks around the skull. Only
	# the loose end opens out; the sewn point stays on the throat surface.
	var axial := absf(_forward.y)
	var spread := axial * (3.55 + _forward.y * 1.05)
	var profile := absf(_forward.x)
	var upper := root + along * 5.7 - out * 2.15 + drop * (3.5 * profile)
	var shoulder := root - along * 5.15 - out * 1.3
	var lower := root - along * 7.0 + out * (3.65 + 0.58 * spread)
	var fall := 5.7 + 4.4 * maxf(_right.y, 0.0) + axial * 1.4
	var tip := root + along * 2.0 + out * (3.1 + spread) + drop * fall - _right * _lag * 1.3
	var depth := _triangle_depth
	var tint := smoothstep(-0.75, 0.55, depth)
	var fabric := FOLD.lerp(GOLD, tint)
	# Two facets retain a robust contour even when gravity foreshortens the flap.
	_piece(layer, [upper, shoulder, lower], INK, root, _right, depth)
	_piece(layer, [upper, lower, tip], INK, root, _right, depth)
	var middle := (upper + shoulder + lower + tip) * 0.25
	var inner_front := upper.lerp(middle, 0.24)
	var inner_back := shoulder.lerp(middle, 0.24)
	var inner_lower := lower.lerp(middle, 0.19)
	var point := tip.lerp(middle, 0.16)
	_piece(layer, [inner_front, inner_back, inner_lower], fabric, root, _right, depth)
	_piece(layer, [inner_front, inner_lower, point], fabric, root, _right, depth)
	var crease := inner_lower.lerp(point, 0.62).lerp(inner_front, 0.24)
	_piece(layer, [inner_front, point, crease], FOLD.lerp(LIGHT, tint * 0.55), root, _right, depth)
	_piece(layer, [inner_back, inner_lower, crease], SHADE, root, _right, depth)


func _draw_knot(layer: Node2D) -> void:
	var root := knot_root
	var along := _forward * _size
	var outward := -_right
	var out := outward * _size
	var depth := -_triangle_depth
	var spread := maxf(_forward.y, 0.0)
	var far_profile := maxf(_right.y, 0.0)
	var first_tip := root + out * (6.6 + 2.2 * spread + 1.1 * far_profile)
	first_tip -= along * (2.45 + 2.65 * far_profile)
	var second_tip := root + out * (3.6 + 1.65 * spread + 1.05 * far_profile)
	second_tip -= along * (6.0 + 2.9 * far_profile)
	_draw_tie(layer, root, first_tip, 2.25 * _size, outward, depth)
	_draw_tie(layer, root, second_tip, 1.85 * _size, outward, depth)
	_piece(layer, [root + along * 1.95, root + out * 2.55, root - along * 1.95,
		root - out * 1.15], INK, root, outward, depth)
	_piece(layer, [root + along, root + out * 1.35, root - along,
		root - out * 0.5], GOLD, root, outward, depth)


func _draw_tie(layer: Node2D, root: Vector2, tip: Vector2, width: float,
		outward: Vector2, depth: float) -> void:
	var perpendicular := (tip - root).normalized().orthogonal() * width
	var shoulder := root.lerp(tip, 0.61)
	var rounded_end := root.lerp(tip, 0.88)
	_piece(layer, [root, shoulder + perpendicular, rounded_end + perpendicular * 0.48,
		tip, rounded_end - perpendicular * 0.48, shoulder - perpendicular],
		INK, root, outward, depth)
	_piece(layer, [root, shoulder + perpendicular * 0.52, root.lerp(tip, 0.82),
		shoulder - perpendicular * 0.46], FOLD.lerp(GOLD, smoothstep(-0.7, 0.35, depth)),
		root, outward, depth)


func _piece(layer: Node2D, polygon: PackedVector2Array, color: Color, root: Vector2,
		outward: Vector2, depth: float) -> void:
	if layer == near_layer:
		polygon = _clip_to_front(polygon, root, outward, depth)
	_draw_convex(layer, polygon, color)


func _clip_to_front(points: PackedVector2Array, root: Vector2, outward: Vector2,
		depth: float) -> PackedVector2Array:
	# Clip the same piece in contact space. As the root approaches the horizon,
	# the exposed area changes continuously instead of replacing the whole sprite.
	var clipped := PackedVector2Array()
	var previous := points[-1]
	var before := depth + (previous - root).dot(outward) * 0.17
	for point in points:
		var after := depth + (point - root).dot(outward) * 0.17
		if (before > 0.0) != (after > 0.0):
			clipped.append(previous.lerp(point, before / (before - after)))
		if after > 0.0:
			clipped.append(point)
		previous = point
		before = after
	return clipped


func _draw_convex(layer: Node2D, points: PackedVector2Array, color: Color) -> void:
	if points.size() < 3:
		return
	var first := points[0]
	for index in range(1, points.size() - 1):
		var second := points[index]
		var third := points[index + 1]
		if absf((second - first).cross(third - first)) > 0.01:
			layer.draw_colored_polygon(PackedVector2Array([first, second, third]), color)
