extends RefCounted
## Screen-space cloth over the same fitted edges that the skin mesh draws.
## The two root angles are fixed around the throat. Only their projection changes.

const BEHIND_JAW := 12.0
const WRAP_HALF_LENGTH := 2.15
const TRIANGLE_ANGLE := -0.20
const CAMERA_ELEVATION := 0.80
const INK := Color("693243")
const SHADE := Color("a04449")
const CORAL := Color("d45d50")
const FOLD := Color("ee8068")
const RIM := Color("ffa685")

var far_layer := Node2D.new()
var near_layer := Node2D.new()
var center := Vector2.ZERO
var triangle_root := Vector2.ZERO
var knot_root := Vector2.ZERO
var distance_behind_jaw := 0.0

var _rim: PackedVector2Array
var _back: PackedVector2Array
var _across := Vector2.RIGHT
var _forward := Vector2.UP
var _triangle_near := false
var _knot_near := false
var _size := 1.0


func _init() -> void:
	far_layer.name = "BandanaBehindNeck"
	near_layer.name = "BandanaOnThroat"
	far_layer.draw.connect(_draw_far)
	near_layer.draw.connect(_draw_near)


func set_dressed(dressed: bool) -> void:
	far_layer.visible = dressed
	near_layer.visible = dressed


func fit(vertices: PackedVector2Array, distances: PackedFloat32Array) -> void:
	distance_behind_jaw = minf(BEHIND_JAW, distances[0] * 0.55)
	var half_length := minf(WRAP_HALF_LENGTH, distance_behind_jaw * 0.39)
	var section := _section(vertices, distances, distance_behind_jaw)
	_rim = _section(vertices, distances, distance_behind_jaw - half_length)
	_back = _section(vertices, distances, distance_behind_jaw + half_length)
	center = _middle(section)
	_across = (section[1] - section[0]).normalized()
	_forward = (_middle(_rim) - _middle(_back)).normalized()
	_size = clampf(section[0].distance_to(section[1]) / 13.0, 0.20, 1.05)

	# Resolve each anatomical root into transverse screen position and depth.
	# A half revolution negates both, so the knot never trades sides with the flap.
	var view_angle := atan2(CAMERA_ELEVATION, _across.y * 0.95)
	var relative_angle := TRIANGLE_ANGLE - view_angle
	var lateral := -sin(relative_angle)
	var depth := cos(relative_angle)
	triangle_root = _surface(lateral, 0.52)
	knot_root = _surface(-lateral, 0.52)
	_triangle_near = depth >= 0.0
	_knot_near = not _triangle_near
	far_layer.queue_redraw()
	near_layer.queue_redraw()


func _section(vertices: PackedVector2Array, distances: PackedFloat32Array,
		distance: float) -> PackedVector2Array:
	for i in range(distances.size() - 2, -1, -1):
		if distances[i] >= distance:
			var weight := inverse_lerp(distances[i], distances[i + 1], distance)
			return PackedVector2Array([vertices[i * 2].lerp(vertices[i * 2 + 2], weight),
				vertices[i * 2 + 1].lerp(vertices[i * 2 + 3], weight)])
	return vertices.slice(0, 2)


func _middle(section: PackedVector2Array) -> Vector2:
	return (section[0] + section[1]) * 0.5


func _surface(lateral: float, across_fold: float) -> Vector2:
	var u := (lateral + 1.0) * 0.5
	var bow := sqrt(maxf(0.0, 1.0 - lateral * lateral))
	var rim := _rim[0].lerp(_rim[1], u)
	var back := _back[0].lerp(_back[1], u)
	return rim.lerp(back, across_fold) - _forward * ((2.55 * bow + 0.65 * lateral) * _size)


func _draw_far() -> void:
	if _rim.is_empty():
		return
	if not _triangle_near:
		_draw_triangle(far_layer, SHADE)
	if not _knot_near:
		_draw_knot(far_layer, SHADE)


func _draw_near() -> void:
	if _rim.is_empty():
		return
	_draw_fold(0.0, 1.0, INK)
	_draw_fold(0.10, 0.83, SHADE)
	_draw_fold(0.14, 0.62, CORAL)
	_draw_fold(0.14, 0.28, FOLD)
	if _triangle_near:
		_draw_triangle(near_layer, CORAL)
	if _knot_near:
		_draw_knot(near_layer, CORAL)


func _draw_fold(start: float, end: float, color: Color) -> void:
	const SAMPLES := 12
	var front := _surface(-1.0, start)
	var back := _surface(-1.0, end)
	# A tight raised neck can fold the projected hem back across itself.
	# Tessellate locally so a wrinkle never drops the entire visible band.
	for i in range(1, SAMPLES + 1):
		var u := -1.0 + 2.0 * float(i) / SAMPLES
		var next_front := _surface(u, start)
		var next_back := _surface(u, end)
		_draw_facet(front, next_front, back, color)
		_draw_facet(back, next_front, next_back, color)
		front = next_front
		back = next_back


func _draw_facet(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	if absf((b - a).cross(c - a)) > 0.001:
		near_layer.draw_colored_polygon(PackedVector2Array([a, b, c]), color)


func _draw_triangle(layer: Node2D, color: Color) -> void:
	var root := triangle_root
	var side := signf((root - center).dot(_across))
	var outward := _across * side * _size
	var axis := _across.orthogonal()
	if axis.dot(_forward) < 0.0:
		axis = -axis
	var forward := axis * _size
	var drape := clampf(Vector2.DOWN.dot(axis) * 4.8 - 3.1, -7.0, 2.0)
	var upper := root + forward * 2.0 - outward * 2.4
	var lower := root - forward * 5.0 - outward * 2.0
	var tip := root + forward * drape + outward * 5.6
	layer.draw_colored_polygon(PackedVector2Array([upper, tip, lower]), INK)
	var inset := (upper + lower + tip) / 3.0
	var lip := upper.lerp(inset, 0.26)
	var edge := tip.lerp(inset, 0.24)
	var hem := lower.lerp(inset, 0.24)
	layer.draw_colored_polygon(PackedVector2Array([lip, edge, hem]), color)
	if layer == near_layer:
		layer.draw_colored_polygon(PackedVector2Array([lip, edge.lerp(lip, 0.22),
			lip.lerp(hem, 0.51).lerp(inset, 0.35)]), FOLD)
		layer.draw_line(lip, lip.lerp(edge, 0.36), RIM, 0.8 * _size)


func _draw_knot(layer: Node2D, color: Color) -> void:
	var root := knot_root
	var side := signf((root - center).dot(_across))
	var outward := _across * side * _size
	var forward := _forward * _size
	var tip := root + outward * 4.9
	layer.draw_polygon(PackedVector2Array([root + forward * 1.8 - outward,
		root + outward * 1.4 + forward * 1.8, tip + forward * 2.4,
		tip + forward * 0.3, root + outward * 3.0 - forward * 0.6,
		tip - forward * 2.8, root + outward * 1.4 - forward * 3.3,
		root - forward * 1.6 - outward]), PackedColorArray([INK]))
	layer.draw_polygon(PackedVector2Array([root + forward * 0.85, tip + forward * 1.6,
		tip * 0.5 + root * 0.5 - forward * 0.4, tip - forward * 2.1,
		root + outward * 1.45 - forward * 2.35, root - forward * 0.75]),
		PackedColorArray([color]))
