extends Node2D
## The body, painted head and fitted cloth share one 480×300 native canvas.
## Source points are in ground space, from the tail toward the skull.

const HeadArt = preload("res://art/runtime/snake_head_art.gd")
const SkinShader = preload("res://snake_skin.gdshader")
const OutlineShader = preload("res://snake_outline.gdshader")
const CANVAS_SIZE := Vector2i(480, 300)
const BODY_HALF_WIDTH := 7.4
const SHADOW_OUTER := Color(0.035, 0.09, 0.14, 0.26)
const SHADOW_CONTACT := Color(0.035, 0.055, 0.105, 0.46)
const CLOTH_DARK := Color("793344")
const CLOTH_BASE := Color("c64e4f")
const CLOTH_LIT := Color("ed7260")
const CLOTH_RIM := Color("ffad84")

var _head_frames: Array[ImageTexture]
var _body: MeshInstance2D
var _head: Sprite2D
var _cloth_under: Node2D
var _cloth_over: Node2D
var _shadow_outer: ArrayMesh
var _shadow_contact: ArrayMesh
var _pose_points := PackedVector2Array()
var _from_head := PackedFloat32Array()
var _body_widths := PackedFloat32Array()
var _dressed := false
var _cloth_center := Vector2.ZERO
var _cloth_forward := Vector2.RIGHT
var _cloth_width := BODY_HALF_WIDTH
var _cloth_tip_lag := 0.0
var _head_index := 0

func _ready() -> void:
	var artwork := SubViewport.new()
	artwork.name = "SnakeArtwork"
	artwork.size = CANVAS_SIZE
	artwork.disable_3d = true
	artwork.transparent_bg = true
	artwork.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	artwork.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(artwork)

	_cloth_under = Node2D.new()
	_cloth_under.draw.connect(_draw_back_cloth)
	artwork.add_child(_cloth_under)

	_body = MeshInstance2D.new()
	_body.material = _material(SkinShader)
	artwork.add_child(_body)

	_head_frames = HeadArt.frames()
	_head = Sprite2D.new()
	_head.centered = false
	artwork.add_child(_head)

	_cloth_over = Node2D.new()
	_cloth_over.draw.connect(_draw_front_cloth)
	artwork.add_child(_cloth_over)

	var composite := Sprite2D.new()
	composite.texture = artwork.get_texture()
	composite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	composite.centered = false
	composite.material = _material(OutlineShader)
	add_child(composite)

func _material(shader: Shader) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = shader
	return result

func update_pose(points: PackedVector2Array, heading: Vector2, travel: float, dressed: bool) -> void:
	_pose_points = _remove_duplicates(points)
	_dressed = dressed
	if not is_node_ready():
		return
	if _pose_points.size() < 2:
		_body.mesh = null
		_head.hide()
		_dressed = false
		_shadow_outer = null
		_shadow_contact = null
		_redraw()
		return

	_measure_path()
	var head_ground := _pose_points[-1]
	var last_heading := _tangent(_pose_points.size() - 1)
	var forward := heading.normalized() if not heading.is_zero_approx() else last_heading
	var total := _from_head[0]
	var lift := minf(6.0, total * 0.27)
	_head_index = posmod(roundi(forward.angle() / (PI / 4.0)), _head_frames.size())
	_head.texture = _head_frames[_head_index]
	_head.position = (head_ground - Vector2(0, lift)).round() - Vector2(HeadArt.PIVOT)
	_head.show()
	_body.mesh = _build_skin(forward, lift)
	_shadow_outer = _build_shadow(forward, lift, 2.8, 2.2)
	_shadow_contact = _build_shadow(forward, lift, 0.1, 1.25)
	_fit_cloth(total, lift, travel)
	_redraw()

func _remove_duplicates(points: PackedVector2Array) -> PackedVector2Array:
	var unique := PackedVector2Array()
	for point: Vector2 in points:
		if unique.is_empty() or point.distance_squared_to(unique[-1]) > 0.01:
			unique.append(point)
	return unique

func _measure_path() -> void:
	_from_head.resize(_pose_points.size())
	_from_head[-1] = 0.0
	for i in range(_pose_points.size() - 2, -1, -1):
		_from_head[i] = _from_head[i + 1] + _pose_points[i].distance_to(_pose_points[i + 1])

func _tangent(index: int) -> Vector2:
	var before := maxi(0, index - 1)
	var after := mini(_pose_points.size() - 1, index + 1)
	return (_pose_points[after] - _pose_points[before]).normalized()

func _neck_height(from_head: float, lift: float) -> float:
	return lift * (1.0 - smoothstep(8.0, 22.0, from_head))

func _half_width(from_head: float, total: float) -> float:
	var grown_width := BODY_HALF_WIDTH - 1.2 * (1.0 - smoothstep(5.0, 21.0, from_head))
	var taper := _tail_taper_distance(total)
	var opening := pow(clampf((total - from_head) / taper, 0.0, 1.0), 0.7)
	return maxf(0.4, grown_width * opening)

func _tail_taper_distance(total: float) -> float:
	return clampf(total * 0.43, 7.0, 31.0)

func _build_skin(head_forward: Vector2, lift: float) -> ArrayMesh:
	var centers := PackedVector2Array()
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var materials := PackedColorArray()
	var total := _from_head[0]
	_body_widths.resize(_pose_points.size())
	for i in range(_pose_points.size()):
		var from_head := _from_head[i]
		centers.append(_pose_points[i] - Vector2(0, _neck_height(from_head, lift)))
		_body_widths[i] = _half_width(from_head, total)
	_body_widths = _fit_widths(centers, _body_widths)
	for i in range(_pose_points.size()):
		var from_head := _from_head[i]
		var along := _tangent(i)
		var normal := Vector2(-along.y, along.x)
		var width := _body_widths[i]
		var near_heading := lerpf(head_forward.x, along.x, smoothstep(2.0, 11.0, from_head))
		# Cream curves away toward vertical headings. Both sides share one material.
		var cream := pow(absf(near_heading), 0.65) * 0.34
		var pigment := Color(cream if near_heading < 0.0 else 0.0,
			cream if near_heading > 0.0 else 0.0, width / 9.0, 1.0)
		vertices.append_array([centers[i] - normal * width, centers[i] + normal * width])
		# Growth extends the tail past the existing skin instead of repainting it.
		uvs.append_array([Vector2(-from_head, 0), Vector2(-from_head, 1)])
		materials.append_array([pigment, pigment])
	return _strip(vertices, uvs, materials)

func _build_shadow(head_forward: Vector2, lift: float, margin: float, spread: float) -> ArrayMesh:
	var total := _from_head[0]
	var centers := PackedVector2Array()
	var widths := PackedFloat32Array()
	var vertices := PackedVector2Array()
	for i in range(_pose_points.size()):
		var from_head := _from_head[i]
		var height := _neck_height(from_head, lift)
		var offset := Vector2(0.4, 1.0 + height * 0.54) * spread
		var fade := smoothstep(0.0, 12.0, total - from_head)
		centers.append(_pose_points[i] + offset)
		widths.append(_half_width(from_head, total) + margin * fade + 0.12 * height)
	widths = _fit_widths(centers, widths)
	for i in range(_pose_points.size()):
		var along := _tangent(i)
		var normal := Vector2(-along.y, along.x)
		vertices.append_array([centers[i] - normal * widths[i], centers[i] + normal * widths[i]])

	# Continue the silhouette under the muzzle, then close it in a rounded point.
	var head_normal := Vector2(-head_forward.y, head_forward.x)
	var nose := _pose_points[-1] + Vector2(0.4, 1.0 + lift * 0.54) * spread
	vertices.append_array([nose + head_forward * 8.0 - head_normal * (5.6 + margin),
		nose + head_forward * 8.0 + head_normal * (5.6 + margin)])
	vertices.append_array([nose + head_forward * 14.0 - head_normal * 0.35,
		nose + head_forward * 14.0 + head_normal * 0.35])
	return _strip(vertices)

func _fit_widths(centers: PackedVector2Array, widths: PackedFloat32Array) -> PackedFloat32Array:
	# Limit the inner rail to the available longitudinal room. Neck elevation
	# can shorten that room even though the logical ground path stays smooth.
	for i in range(1, centers.size()):
		var before := _tangent(i - 1)
		var after := _tangent(i)
		var turn := absf(before.cross(after))
		if turn < 0.0001:
			continue
		var delta := centers[i] - centers[i - 1]
		var room := minf(delta.dot(before), delta.dot(after))
		var maximum := maxf(0.4, room * 0.9 / turn)
		widths[i - 1] = minf(widths[i - 1], maximum)
		widths[i] = minf(widths[i], maximum)
	# Distribute the reduction across neighboring sections to retain a smooth silhouette.
	for i in range(1, widths.size()):
		widths[i] = minf(widths[i], widths[i - 1] + (_from_head[i - 1] - _from_head[i]) * 0.62)
	for i in range(widths.size() - 2, -1, -1):
		widths[i] = minf(widths[i], widths[i + 1] + (_from_head[i] - _from_head[i + 1]) * 0.62)
	return widths

func _strip(vertices: PackedVector2Array, uvs := PackedVector2Array(),
		colors := PackedColorArray()) -> ArrayMesh:
	var indices := PackedInt32Array()
	for second in range(2, vertices.size(), 2):
		indices.append_array([second - 2, second - 1, second, second - 1, second + 1, second])
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_INDEX] = indices
	if not uvs.is_empty():
		data[Mesh.ARRAY_TEX_UV] = uvs
	if not colors.is_empty():
		data[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	return mesh

func _fit_cloth(total: float, lift: float, travel: float) -> void:
	var wrap_position := minf(12.0, total * 0.47)
	for i in range(_pose_points.size() - 2, -1, -1):
		if _from_head[i] < wrap_position:
			continue
		var amount := inverse_lerp(_from_head[i], _from_head[i + 1], wrap_position)
		_cloth_center = _pose_points[i].lerp(_pose_points[i + 1], amount)
		_cloth_center.y -= _neck_height(wrap_position, lift)
		_cloth_forward = _tangent(i).lerp(_tangent(i + 1), amount).normalized()
		_cloth_width = lerpf(_body_widths[i], _body_widths[i + 1], amount)
		_cloth_tip_lag = sin(travel * 0.23) * 0.65
		return

func _redraw() -> void:
	queue_redraw()
	_cloth_under.queue_redraw()
	_cloth_over.queue_redraw()

func _draw() -> void:
	if _shadow_outer != null:
		draw_mesh(_shadow_outer, null, Transform2D.IDENTITY, SHADOW_OUTER)
	if _shadow_contact != null:
		draw_mesh(_shadow_contact, null, Transform2D.IDENTITY, SHADOW_CONTACT)

func _draw_back_cloth() -> void:
	if not _dressed:
		return
	if _cloth_forward.x < -0.27:
		_draw_flap(_cloth_under, false)
	else:
		_draw_knot(_cloth_under, false)

func _draw_front_cloth() -> void:
	if not _dressed:
		return
	var w := _cloth_width
	var bend := 2.0 * _cloth_forward.x
	# The wrap is one curved painted band, wide at the near lip and narrow over the crown.
	_cloth_polygon(_cloth_over, [[-2.0,-w], [1.0,-w], [2.3,-w * 0.6], [3.1,0],
		[1.7,w * 0.7], [-0.3,w + 0.4], [-5.2,w + 0.3], [-4.0,w * 0.56],
		[-2.2,0], [-1.9,-w * 0.55]], CLOTH_DARK, bend)
	_cloth_polygon(_cloth_over, [[-1.5,-w], [0.4,-w], [1.75,-w * 0.6], [2.35,0],
		[0.9,w * 0.7], [-1.0,w + 0.25], [-4.15,w + 0.05], [-3.2,w * 0.54],
		[-1.4,0], [-1.3,-w * 0.55]], CLOTH_BASE, bend)
	_cloth_polygon(_cloth_over, [[-1.1,-w], [-0.15,-w], [1.6,-w * 0.4], [1.75,0],
		[0.4,w * 0.55], [-1.8,w * 0.85], [-1.0,w * 0.46], [0.7,0]], CLOTH_RIM, bend)
	if _cloth_forward.x < -0.27:
		_draw_knot(_cloth_over, true)
	else:
		_draw_flap(_cloth_over, true)

func _draw_flap(layer: Node2D, near: bool) -> void:
	var w := _cloth_width
	var tip := w + 8.0 + _cloth_tip_lag
	var root := w * 0.42
	_cloth_polygon(layer, [[1,root], [0,w], [-2,w + 3], [-8,tip], [-10,tip - 2.3],
		[-12,w + 1.6], [-11,w - 1.0], [-7,w - 0.8], [-5,root + 0.35]], CLOTH_DARK)
	_cloth_polygon(layer, [[0,root + 0.5], [-0.7,w], [-2.9,w + 3], [-8,tip - 1.1],
		[-9.1,tip - 2.15], [-10.8,w + 1.4], [-9.9,w - 0.15], [-6.5,w], [-4.8,root + 0.8]], CLOTH_LIT if near else CLOTH_BASE)
	_cloth_polygon(layer, [[-0.7,root + 1], [-1.6,w + 1.5], [-5.8,w + 3.6],
		[-8.5,w + 5.7], [-9.45,w + 3.8], [-6.6,w + 1.1], [-4.4,w * 0.87]], CLOTH_BASE if near else CLOTH_DARK)
	if near:
		_cloth_polygon(layer, [[-0.8,root + 1], [-1.6,w + 0.7], [-4.8,w + 2],
			[-7.8,w + 3], [-8.5,w + 2.2], [-4.3,w + 1.4], [-2.45,w + 0.45]], CLOTH_RIM)

func _draw_knot(layer: Node2D, near: bool) -> void:
	var w := _cloth_width
	_cloth_polygon(layer, [[1,-w + 0.5], [-0.7,-w - 1.6], [-3,-w - 4.3], [-6,-w - 4.7],
		[-5.7,-w - 2.4], [-4.0,-w - 1.0], [-7.1,-w - 0.3], [-7.9,-w + 1.8],
		[-4.4,-w + 2.0], [-2.1,-w + 1.2]], CLOTH_DARK)
	_cloth_polygon(layer, [[-0.15,-w], [-1.4,-w - 1.7], [-3.1,-w - 3.6], [-4.9,-w - 3.85],
		[-4.55,-w - 2.45], [-2.5,-w - 0.65], [-4.1,-w - 0.36], [-6.5,-w + 0.7],
		[-6.75,-w + 1.05], [-4.1,-w + 1.25], [-2.15,-w + 0.5]], CLOTH_LIT if near else CLOTH_BASE)

func _cloth_polygon(layer: Node2D, coordinates: Array, color: Color, bend: float = 0.0) -> void:
	var across := Vector2(-_cloth_forward.y, _cloth_forward.x)
	var polygon := PackedVector2Array()
	for coordinate: Array in coordinates:
		var arc := 1.0 - clampf(absf(coordinate[1]) / _cloth_width, 0.0, 1.0)
		polygon.append(_cloth_center + across * coordinate[1] + _cloth_forward * (coordinate[0] + bend * arc))
	layer.draw_colored_polygon(polygon, color)

func pose_report() -> Dictionary:
	return {"heading_frame": _head_index, "path_length": _from_head[0] if not _from_head.is_empty() else 0.0,
		"head_position": _head.position + Vector2(HeadArt.PIVOT), "cloth_center": _cloth_center,
		"cloth_forward": _cloth_forward, "dressed": _dressed}
