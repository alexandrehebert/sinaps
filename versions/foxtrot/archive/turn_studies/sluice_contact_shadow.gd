extends Node2D
## Project the reference shadow paint under the live body and head.

const PAINT: Texture2D = preload("res://archive/art/runtime/sluice-b-contact-shadows-v1.png")
const PAINT_SHADER := preload("res://archive/turn_studies/sluice_contact_shadow.gdshader")
const CENTERS := [
	Vector2(37, 17), Vector2(35, 16), Vector2(34, 22),
	Vector2(0, 65), Vector2(0, 66), Vector2(0, 65), Vector2(-10, 17),
]
const COMPACT_OFFSETS := [
	Vector2.ZERO, Vector2.ZERO, Vector2(-11, -12),
	Vector2(0, -56), Vector2(0, -56), Vector2(0, -56), Vector2.ZERO,
]
# Each join finishes inside the source footprint. East and southeast join
# its left edge beneath the cloth. South meets it from behind the muzzle.
const JOINS := [
	Vector2(30, 18), Vector2(28, 18), Vector2(26, 25),
	Vector2(0, 65), Vector2(0, 66), Vector2(0, 65), Vector2(-9, 19),
]
const BELLY_DEPTH := [7.0, 7.0, 7.0, 5.0, 5.0, 5.0, 8.0]
const BELLY_DROP := [10.0, 10.0, 10.0, 7.0, 7.0, 8.0, 9.0]
const DRAW_BOUNDS := [
	Vector2(-90, -75), Vector2(100, -75), Vector2(100, 105), Vector2(-90, 105),
]

var _body: Polygon2D
var _join: Polygon2D
var _head: Polygon2D
var _belly_material: ShaderMaterial
var _head_material: ShaderMaterial

func _ready() -> void:
	_belly_material = _material(false)
	_head_material = _material(true)
	_body = _polygon(_belly_material)
	_join = _polygon(_belly_material)
	_head = _polygon(_head_material)
	_head.polygon = PackedVector2Array(DRAW_BOUNDS)

func _material(head_layer: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = PAINT_SHADER
	material.set_shader_parameter("paint", PAINT)
	material.set_shader_parameter("head_layer", head_layer)
	return material

func _polygon(material: ShaderMaterial) -> Polygon2D:
	var polygon := Polygon2D.new()
	polygon.texture = PAINT
	polygon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	polygon.material = material
	add_child(polygon)
	return polygon

func put_pose(body_outline: PackedVector2Array, socket: Vector2, yaw: float,
		compact_head: bool) -> void:
	var keys := _keys(socket, yaw, compact_head)
	var first := int(keys.x)
	var last := int(keys.y)
	var phase := keys.z
	for material in [_belly_material, _head_material]:
		material.set_shader_parameter("first_key", first)
		material.set_shader_parameter("last_key", last)
		material.set_shader_parameter("phase", phase)
	var first_center: Vector2 = CENTERS[first]
	var last_center: Vector2 = CENTERS[last]
	var offset: Vector2 = COMPACT_OFFSETS[first].lerp(COMPACT_OFFSETS[last], phase) if compact_head else Vector2.ZERO
	var center := first_center.lerp(last_center, phase) + offset
	_head.position = socket.round()
	_head_material.set_shader_parameter("first_shift", first_center - center)
	_head_material.set_shader_parameter("last_shift", last_center - center)

	var depth := lerpf(BELLY_DEPTH[first], BELLY_DEPTH[last], phase)
	var drop := lerpf(BELLY_DROP[first], BELLY_DROP[last], phase)
	var join_start := _put_belly(body_outline, depth, drop)
	var target: Vector2 = JOINS[first].lerp(JOINS[last], phase) + offset + _head.position
	_put_join(join_start, target, depth)

func _keys(socket: Vector2, yaw: float, compact_head: bool) -> Vector3:
	var south_spacing := 40.0 if compact_head else 64.0
	var south := clampf((socket.y - 278.0) / south_spacing, 0.0, 2.0)
	if socket.y >= 405.0:
		south = 2.0
	if absf(yaw - PI / 4.0) <= 0.0001:
		return Vector3(2, 2, 0.0)
	if yaw <= PI / 4.0:
		var approach := clampf((socket.x - 300.0) / 25.0, 0.0, 1.0)
		var position := approach + clampf(yaw / (PI / 4.0), 0.0, 1.0)
		if position <= 1.0:
			return Vector3(0, 1, position)
		return Vector3(1, 2, position - 1.0)
	if yaw < PI / 2.0 and not is_equal_approx(yaw, PI / 2.0):
		var next_yaw := inverse_lerp(PI / 4.0, PI / 2.0, yaw)
		return Vector3(2, 3, next_yaw)
	if yaw <= PI / 2.0 or is_equal_approx(yaw, PI / 2.0):
		if south <= 1.0:
			return Vector3(3, 4, south)
		return Vector3(4, 5, south - 1.0)
	return Vector3(5, 6, clampf(inverse_lerp(PI / 2.0, PI, yaw), 0.0, 1.0))

func _put_belly(outline: PackedVector2Array, depth: float, drop: float) -> Vector2:
	var vertices := outline.duplicate()
	var uv := PackedVector2Array()
	uv.resize(vertices.size())
	var count := vertices.size() / 2
	for index in range(count):
		var opposite := vertices.size() - 1 - index
		var shift := (drop - 8.0) * smoothstep(0.0, 9.0, float(index))
		vertices[index].y += shift
		vertices[opposite].y += shift
		var edge := maxf(vertices[index].y, vertices[opposite].y)
		for vertex in [index, opposite]:
			var point := vertices[vertex]
			uv[vertex] = Vector2(point.x, depth + point.y - edge)
	_body.polygon = vertices
	_body.uv = uv
	var left := vertices[count - 3]
	var right := vertices[count + 2]
	var center := (left + right) * 0.5
	# Start the overlap in the painted band directly under the scutes.
	center.y = lerpf(center.y, maxf(left.y, right.y) - 4.0, 0.85)
	return center

func _put_join(start: Vector2, target: Vector2, depth: float) -> void:
	# Extend the painted contact band past the end of the skin mesh. Keeping
	# both ends inside the two silhouettes removes the gap as the head turns.
	var direction := (target - start).normalized()
	var normal := direction.orthogonal()
	start -= direction * 4.0
	_join.polygon = PackedVector2Array([
		start + normal * 6.0, start - normal * 6.0,
		target - normal * 5.0, target + normal * 5.0,
	])
	_join.uv = PackedVector2Array([
		Vector2(start.x, 1), Vector2(start.x, depth - 1.0),
		Vector2(target.x, depth - 1.0), Vector2(target.x, 1),
	])
