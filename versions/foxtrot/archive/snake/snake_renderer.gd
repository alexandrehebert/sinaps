extends Node2D
## The body, painted head and fitted cloth share one 480×300 native canvas.
## Source points are in ground space, from the tail toward the skull.

const SkinShader = preload("res://archive/snake/snake_skin.gdshader")
const OriginalSkin = preload("res://archive/snake/snake_skin_original.gdshader")
const OriginalHead = preload("res://archive/art/runtime/snake_head_art.gd")
const ThroatWrap = preload("res://archive/snake/snake_bandana.gd")
const NeutralHead = preload("res://archive/art/runtime/sluice_b_head.gd")
const NeutralSkin = preload("res://archive/snake/sluice_b_skin.gdshader")
const NEUTRAL_PAINT := "res://archive/art/runtime/sluice-b-body-paint-v1.png"
const NeutralWrap = preload("res://archive/snake/snake_bandana_b.gd")
const HeadTransition = preload("res://archive/art/runtime/sluice_head_transition.gd")
const REFERENCE_HEADS := "res://archive/art/runtime/sluice-b-sequential-heads-v1.png"
const ReferenceWrap = preload("res://archive/snake/snake_bandana_reference.gd")
const OutlineShader = preload("res://archive/snake/snake_outline.gdshader")
const HEAD_ATLAS := "res://archive/art/runtime/charlie-painted-heads-v1.png"
const SCALES_TEXTURE := "res://archive/art/runtime/charlie-painted-scales-v1.png"
const CLOTH_ATLAS := "res://archive/art/runtime/charlie-painted-cloth-v1.png"
const LANDMARKS := "res://archive/art/runtime/charlie-painted-landmarks-v1.json"
const HEAD_CELL := Vector2(64, 64)
const CANVAS_SIZE := Vector2i(480, 300)
const BODY_HALF_WIDTH := 8.2
const SHADOW_OUTER := Color(0.035, 0.09, 0.14, 0.26)
const SHADOW_CONTACT := Color(0.035, 0.055, 0.105, 0.46)
const ORIGINAL_MUZZLES := [Vector2(15, 3), Vector2(13, 7), Vector2(0, 9),
	Vector2(-13, 7), Vector2(-15, 3), Vector2(-13, -6), Vector2(0, -11), Vector2(13, -6)]

@export var original_pixel_art := false
@export var neutral_b_art := false
@export var reference_turn_art := false

var _head_frames: Array[Texture2D] = []
var _cloth_frames: Array[AtlasTexture] = []
var _cloth_landmarks := PackedVector2Array()
var _head_joins := PackedVector2Array()
var _head_muzzles := PackedVector2Array()
var _body: MeshInstance2D
var _head: Sprite2D
var _cloth: Sprite2D
var _wrap: ThroatWrap
var _neutral_wrap: NeutralWrap
var _shadow_outer: ArrayMesh
var _shadow_contact: ArrayMesh
var _pose_points := PackedVector2Array()
var _from_head := PackedFloat32Array()
var _body_widths := PackedFloat32Array()
var _dressed := false
var _cloth_center := Vector2.ZERO
var _head_index := 0
var _head_socket := Vector2.ZERO
var _mouth_position := Vector2.ZERO
var _lift := 0.0
var _reach := Vector2.ZERO

func _ready() -> void:
	var artwork := SubViewport.new()
	artwork.name = "SnakeArtwork"
	artwork.size = CANVAS_SIZE
	artwork.disable_3d = true
	artwork.transparent_bg = true
	artwork.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	artwork.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(artwork)

	if neutral_b_art:
		_neutral_wrap = ReferenceWrap.new() if reference_turn_art else NeutralWrap.new()
		artwork.add_child(_neutral_wrap.far_layer)
	elif original_pixel_art:
		_wrap = ThroatWrap.new()
		artwork.add_child(_wrap.far_layer)
	_body = MeshInstance2D.new()
	var skin_material := _material(OriginalSkin if original_pixel_art else SkinShader)
	if neutral_b_art:
		skin_material = _material(NeutralSkin)
		skin_material.set_shader_parameter("body_paint", load(NEUTRAL_PAINT))
	_body.material = skin_material
	artwork.add_child(_body)

	if neutral_b_art:
		var muzzles := [Vector2(18,-3), Vector2(16,1), Vector2(0,6), Vector2(-16,1),
			Vector2(-18,-3), Vector2(-13,-8), Vector2(0,-14), Vector2(13,-8)]
		if reference_turn_art:
			var atlas := load(REFERENCE_HEADS) as Texture2D
			_head_frames.assign(HeadTransition.frames(atlas.get_image()))
			muzzles = [Vector2(18,-2), Vector2(16,7), Vector2(0,8), Vector2(-16,7),
				Vector2(-18,-2), Vector2(-13,-8), Vector2(0,-14), Vector2(13,-8)]
		else:
			_head_frames.assign(NeutralHead.frames())
		var steps := _head_frames.size() / muzzles.size()
		for index in range(_head_frames.size()):
			var view := index / steps
			var next := posmod(view + 1, muzzles.size())
			var muzzle: Vector2 = muzzles[view].lerp(muzzles[next], float(index % steps) / steps)
			_head_joins.append(Vector2(NeutralHead.PIVOT))
			_head_muzzles.append(Vector2(NeutralHead.PIVOT) + muzzle)
		artwork.add_child(_neutral_wrap.near_layer)
	elif original_pixel_art:
		for frame in OriginalHead.frames():
			_head_frames.append(frame)
		for muzzle in ORIGINAL_MUZZLES:
			_head_joins.append(Vector2(OriginalHead.PIVOT))
			_head_muzzles.append(Vector2(OriginalHead.PIVOT) + muzzle)
		artwork.add_child(_wrap.near_layer)
	else:
		skin_material.set_shader_parameter("scale_paint", load(SCALES_TEXTURE))
		_load_head_art()
		_cloth = Sprite2D.new()
		_cloth.centered = false
		artwork.add_child(_cloth)
	_head = Sprite2D.new()
	_head.centered = false
	artwork.add_child(_head)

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

func _load_head_art() -> void:
	var atlas := load(HEAD_ATLAS) as Texture2D
	var cloth_atlas := load(CLOTH_ATLAS) as Texture2D
	var landmarks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LANDMARKS))
	var views: Array = landmarks["views"]
	for index in range(views.size()):
		var region := Rect2(Vector2(index * HEAD_CELL.x, 0), HEAD_CELL)
		_head_frames.append(_atlas_frame(atlas, region))
		_cloth_frames.append(_atlas_frame(cloth_atlas, region))
		_cloth_landmarks.append(Vector2(views[index]["cloth"][0], views[index]["cloth"][1]))
		_head_joins.append(Vector2(views[index]["join"][0], views[index]["join"][1]))
		_head_muzzles.append(Vector2(views[index]["muzzle"][0], views[index]["muzzle"][1]))

func _atlas_frame(atlas: Texture2D, region: Rect2) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = atlas
	frame.region = region
	frame.filter_clip = true
	return frame

func update_pose(points: PackedVector2Array, heading: Vector2, _travel: float, dressed: bool,
		bite_amount := 0.0, bite_target := Vector2.ZERO) -> void:
	_pose_points = _remove_duplicates(points)
	_dressed = dressed
	if not is_node_ready():
		return
	if _pose_points.size() < 2:
		_body.mesh = null
		_head.hide()
		if _neutral_wrap:
			_neutral_wrap.set_dressed(false)
		elif _wrap:
			_wrap.set_dressed(false)
		else:
			_cloth.hide()
		_dressed = false
		_shadow_outer = null
		_shadow_contact = null
		queue_redraw()
		return

	_measure_path()
	var head_ground := _pose_points[-1]
	var last_heading := _tangent(_pose_points.size() - 1)
	var forward := heading.normalized() if not heading.is_zero_approx() else last_heading
	var total := _from_head[0]
	var raised_height := minf(6.0, total * 0.27) if original_pixel_art else minf(10.0, total * 0.30)
	if neutral_b_art:
		raised_height = minf(8.0, total * 0.27)
	_lift = raised_height * lerpf(1.0, 0.08, bite_amount)
	_head_index = posmod(roundi(forward.angle() / TAU * _head_frames.size()), _head_frames.size())
	var join := _head_joins[_head_index]
	var rake := forward.x * bite_amount * 0.32
	_head.scale = Vector2(1.0, lerpf(1.0, 0.72, bite_amount))
	_head.rotation = rake
	_head.offset = -join
	var muzzle := ((_head_muzzles[_head_index] - join) * _head.scale).rotated(rake)
	var at_rest := head_ground - Vector2(0, _lift)
	var to_fruit := bite_target - Vector2(0, 2) - (at_rest + muzzle)
	# Feed the same projected reach back into the ribbon so the painted neck
	# stays attached as the muzzle dips towards the fruit.
	_reach = to_fruit.limit_length(22.0) * bite_amount * bite_amount
	_head_socket = (at_rest + _reach).round()
	_mouth_position = _head_socket + muzzle
	_head.texture = _head_frames[_head_index]
	_head.position = _head_socket
	_head.show()
	if _neutral_wrap:
		_neutral_wrap.set_dressed(dressed)
	elif _wrap:
		_wrap.set_dressed(dressed)
	else:
		_cloth.texture = _cloth_frames[_head_index]
		_cloth.offset = _head.offset
		_cloth.transform = _head.transform
		_cloth.visible = dressed
		_cloth_center = _head_socket + ((_cloth_landmarks[_head_index] - join) * _head.scale).rotated(rake)
	_body.mesh = _build_skin(forward)
	_shadow_outer = _build_shadow(forward, _lift, 2.8, 2.2)
	_shadow_contact = _build_shadow(forward, _lift, 0.1, 1.25)
	queue_redraw()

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
	return lift * _neck_weight(from_head)

func _neck_weight(from_head: float) -> float:
	if neutral_b_art:
		return 1.0 - smoothstep(3.0, 23.0, from_head)
	if original_pixel_art:
		return 1.0 - smoothstep(8.0, 22.0, from_head)
	return 1.0 - smoothstep(4.0, 43.0, from_head)

func _display_offset(from_head: float) -> Vector2:
	return (_reach - Vector2(0, _lift)) * _neck_weight(from_head)

func _half_width(from_head: float, total: float) -> float:
	var base_width := 7.4 if original_pixel_art else BODY_HALF_WIDTH
	if neutral_b_art:
		base_width = 5.6
	var grown_width := base_width - 1.2 * (1.0 - smoothstep(5.0, 21.0, from_head))
	var taper := _tail_taper_distance(total)
	var opening := pow(clampf((total - from_head) / taper, 0.0, 1.0), 0.7)
	return maxf(0.4, grown_width * opening)

func _tail_taper_distance(total: float) -> float:
	if neutral_b_art:
		return minf(19.0, total * 0.43)
	return clampf(total * 0.43, 7.0, 31.0)

func _build_skin(head_forward: Vector2) -> ArrayMesh:
	var centers := PackedVector2Array()
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var materials := PackedColorArray()
	var total := _from_head[0]
	_body_widths.resize(_pose_points.size())
	for i in range(_pose_points.size()):
		var from_head := _from_head[i]
		centers.append(_pose_points[i] + _display_offset(from_head))
		_body_widths[i] = _half_width(from_head, total)
	_body_widths = _fit_widths(centers, _body_widths)
	for i in range(_pose_points.size()):
		var from_head := _from_head[i]
		var along := _tangent(i)
		var normal := Vector2(-along.y, along.x)
		var width := _body_widths[i]
		var near_heading := lerpf(head_forward.x, along.x, smoothstep(2.0, 11.0, from_head))
		# Cream curves away toward vertical headings. Both sides share one material.
		var cream := pow(absf(near_heading), 0.65) * (0.29 if neutral_b_art else 0.34)
		var pigment := Color(cream if near_heading < 0.0 else 0.0,
			cream if near_heading > 0.0 else 0.0, width / 9.0 if original_pixel_art else 0.0, 1.0)
		vertices.append_array([centers[i] - normal * width, centers[i] + normal * width])
		# Growth extends the tail past the existing skin instead of repainting it.
		uvs.append_array([Vector2(-from_head, 0), Vector2(-from_head, 1)])
		materials.append_array([pigment, pigment])
	if _neutral_wrap:
		_neutral_wrap.fit(vertices, _from_head, head_forward)
		_cloth_center = _neutral_wrap.center
	elif _wrap:
		_wrap.fit(vertices, _from_head)
		_cloth_center = _wrap.center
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

func _draw() -> void:
	if _shadow_outer != null:
		draw_mesh(_shadow_outer, null, Transform2D.IDENTITY, SHADOW_OUTER)
	if _shadow_contact != null:
		draw_mesh(_shadow_contact, null, Transform2D.IDENTITY, SHADOW_CONTACT)

func pose_report() -> Dictionary:
	return {"heading_frame": _head_index, "path_length": _from_head[0] if not _from_head.is_empty() else 0.0,
		"head_position": _head_socket, "mouth_position": _mouth_position, "lift": _lift, "cloth_center": _cloth_center,
		"dressed": _dressed, "bandana": _neutral_wrap.report() if _neutral_wrap else {}}
