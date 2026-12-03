extends Node2D
## Skin is continuous without clothing. One path-fitted bandana is independent of head views.

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Loader := preload("res://presentation/food_library.gd")
const SkinShader := preload("res://presentation/snake_skin.gdshader")
const NeckShader := preload("res://presentation/snake_neck.gdshader")
const ART := "res://art/exports/snake-rig-v3/"
const ORDER := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const ANTICIPATION := 0.22
const BITE_HOLD := 0.15
const RECOVERY := 0.32
const MESH_STEP := 2.0
const SKULL_JOIN := 52.0
const RIGID_FACE_REAR := 48.0
const HEAD_SCALE := 0.85
const VIEW_STEP := PI / 4.0
# Muzzle, both eye sockets, lower jaw and crown in the eight source paintings.
# Hidden eye sockets give emerging eyes a consistent trajectory around the skull.
const FACE_LANDMARKS := [
	[Vector2(108, 75), Vector2(84, 71), Vector2(88, 68), Vector2(99, 87), Vector2(70, 56)],
	[Vector2(119, 85), Vector2(99, 74), Vector2(111, 71), Vector2(111, 93), Vector2(90, 50)],
	[Vector2(96, 87), Vector2(111, 73), Vector2(80, 73), Vector2(96, 96), Vector2(96, 52)],
	[Vector2(79, 85), Vector2(89, 71), Vector2(101, 74), Vector2(88, 93), Vector2(109, 50)],
	[Vector2(87, 75), Vector2(106, 68), Vector2(113, 73), Vector2(98, 86), Vector2(120, 56)],
	[Vector2(82, 76), Vector2(100, 69), Vector2(106, 77), Vector2(95, 87), Vector2(115, 61)],
	[Vector2(96, 64), Vector2(81, 77), Vector2(110, 77), Vector2(96, 82), Vector2(96, 86)],
	[Vector2(119, 70), Vector2(96, 73), Vector2(103, 65), Vector2(106, 83), Vector2(91, 56)],
]
const HEAD_SEAT := 38.0
const NECK_START := 46.0
const NECK_TIP := 25.0
const BANDANA_DISTANCE := 48.0

var motion: Path
var issues := PackedStringArray()
var art: Dictionary = {}
var manifest: Dictionary = {}
var sections: Array[Dictionary] = []
var head_position := Vector2.ZERO
var logical_head_position := Vector2.ZERO
var head_lead := 0.0
var head_distance := 0.0
var heading := Vector2.RIGHT
var view_key := "e"
var jaw_open := false
var bite_amount := 0.0
var cloth_angle := 0.0
var reduced_motion := false
var show_bandana := true
var tail_join := 66.0
var neck_distance := SKULL_JOIN
var body_end := 0.0
var body_socket := Vector2.ZERO
var cloth_root_world := Vector2.ZERO
var bandana_offset := BANDANA_DISTANCE
var bandana_roots: Array[Vector2] = []
var bandana_root_uvs: Array[Vector2] = []
var bandana_meshes: Array[MeshInstance2D] = []
var tip_meshes: Array[MeshInstance2D] = []
var bandana_rects: Array[Rect2i] = []
var body_texture: Texture2D
var tail_texture: Texture2D
var body_strip := MeshInstance2D.new()
var tail_strip := MeshInstance2D.new()
var head_mesh := MeshInstance2D.new()
var collar_mesh := MeshInstance2D.new()
var neck_material := ShaderMaterial.new()


func configure(path: Path) -> void:
	motion = path
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ART + "manifest.json"))
	if not parsed is Dictionary:
		issues.append("Unreadable directional snake manifest")
		return
	manifest = parsed
	for key: String in ORDER:
		var info: Dictionary = manifest.get("directions", {}).get(key, {})
		if info.is_empty():
			issues.append("Missing snake view " + key)
			continue
		var entry := info.duplicate(true)
		var anchor := point(info["anchor"])
		var angle := point(info["heading"]).angle()
		var landmarks := PackedVector2Array()
		for landmark: Vector2 in FACE_LANDMARKS[ORDER.find(key)]:
			landmarks.append((landmark - anchor).rotated(-angle))
		entry["face_landmarks"] = landmarks
		for field in ["closed", "open", "flow_mask", "mouth_mask"]:
			entry[field + "_texture"] = _texture(str(info.get(field, "")))
		if info.has("approved_face_mask"):
			entry["approved_face_mask_texture"] = _texture(str(info["approved_face_mask"]))
		var closed: Texture2D = entry["closed_texture"]
		var opened: Texture2D = entry["open_texture"]
		if closed != null and opened != null:
			entry["draw_rect"] = closed.get_image().get_used_rect().merge(opened.get_image().get_used_rect()).grow(2)
			var socket := Vector2i(point(entry["body_socket"]).floor())
			entry["draw_rect"] = Rect2i(entry["draw_rect"]).merge(Rect2i(socket - Vector2i(2, 2), Vector2i(5, 5)))
		art[key] = entry
	var cloth: Dictionary = manifest.get("bandana", {})
	collar_mesh.texture = _texture(str(cloth.get("collar", "")))
	bandana_meshes.append(collar_mesh)
	for tip: Dictionary in cloth.get("tips", []):
		var node := MeshInstance2D.new()
		node.texture = _texture(str(tip["image"]))
		tip_meshes.append(node)
		bandana_meshes.append(node)
		bandana_root_uvs.append(point(tip["root"]) / point(cloth["size"]))
	if tip_meshes.size() != 2:
		issues.append("The bandana requires two independently rooted tips")
	if not issues.is_empty():
		return
	var east := Loader.read_texture("res://art/exports/arena-review-v4/charlie-east-finish-v1.png")
	var textures := EastArt.prepare(east.get_image(), Vector2(393, 30))
	body_texture = textures.body
	tail_texture = textures.tail
	for strip in [tail_strip, body_strip]:
		var material := ShaderMaterial.new()
		material.shader = SkinShader
		material.set_shader_parameter("body_image", body_texture)
		material.set_shader_parameter("source_image", tail_texture if strip == tail_strip else body_texture)
		material.set_shader_parameter("tail_piece", strip == tail_strip)
		material.set_shader_parameter("body_width", EastArt.BODY_WIDTH)
		strip.material = material
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		add_child(strip)
	tail_strip.texture = tail_texture
	body_strip.texture = body_texture
	neck_material.shader = NeckShader
	head_mesh.material = neck_material
	add_child(head_mesh)
	for node: MeshInstance2D in bandana_meshes:
		bandana_rects.append(node.texture.get_image().get_used_rect().grow(3))
		add_child(node)
	refresh()


func _texture(file: String) -> Texture2D:
	var result := Loader.read_texture(ART + file) if not file.is_empty() else null
	if result == null:
		issues.append("Missing snake texture " + file)
	return result


static func point(value: Array) -> Vector2:
	return Vector2(value[0], value[1])


func _reaction() -> void:
	bite_amount = 0.0
	jaw_open = false
	for food: Dictionary in motion.foods:
		var time := (float(food["contact_distance"]) - motion.initial_length) / motion.speed
		var age := motion.elapsed - time
		if age >= -ANTICIPATION and age < RECOVERY:
			var amount := smoothstep(-ANTICIPATION, -0.035, age) if age < 0.0 else 1.0 - smoothstep(BITE_HOLD, RECOVERY, age)
			bite_amount = maxf(bite_amount, amount)
			jaw_open = jaw_open or (age >= -0.16 and age <= BITE_HOLD)


func refresh() -> void:
	if motion == null or not issues.is_empty() or art.is_empty():
		return
	var front := motion.sample(motion.body_length)
	logical_head_position = front["position"]
	var travel_heading: Vector2 = front["tangent"]
	# A short presentation pose keeps room for the skull and collar.
	# This fixed initial lead never changes during growth or at a view boundary.
	head_lead = maxf(0.0, SKULL_JOIN + 12.0 - motion.initial_length)
	head_distance = motion.body_length + head_lead
	head_position = logical_head_position + travel_heading * head_lead
	var seat: Vector2 = motion.sample(head_distance - HEAD_SEAT)["position"]
	heading = (head_position - seat).normalized()
	var angle_step := heading.angle() / VIEW_STEP
	var nearest := roundi(angle_step)
	var residual := angle_step - float(nearest)
	view_key = ORDER[posmod(nearest, ORDER.size())]
	var neighbor: Dictionary = art[ORDER[posmod(nearest + (1 if residual >= 0.0 else -1), ORDER.size())]]
	var blend := smoothstep(0.0, 1.0, absf(residual))
	_reaction()
	# Neither the skin cut, its texture origin nor the garment depends on the selected painting.
	neck_distance = SKULL_JOIN
	body_end = head_distance - neck_distance
	tail_join = minf(66.0, (motion.initial_length + head_lead - neck_distance) * 0.72)
	bandana_offset = BANDANA_DISTANCE
	_build_body()
	body_socket = motion.sample(body_end)["position"]
	_build_face(art[view_key], neighbor, blend)
	_build_bandana()


func _build_face(entry: Dictionary, neighbor: Dictionary = {}, blend: float = 0.0) -> void:
	var pose := "open_texture" if jaw_open else "closed_texture"
	head_mesh.texture = entry[pose]
	var anchor := point(entry["anchor"])
	var source_heading := point(entry["heading"])
	var bounds: Rect2i = entry["draw_rect"]
	neck_material.set_shader_parameter("source_anchor", anchor)
	neck_material.set_shader_parameter("source_heading", source_heading)
	neck_material.set_shader_parameter("view_blend", blend)
	if blend > 0.0:
		var other_anchor := point(neighbor["anchor"])
		neck_material.set_shader_parameter("primary_landmarks", entry["face_landmarks"])
		neck_material.set_shader_parameter("neighbor_landmarks", neighbor["face_landmarks"])
		var other_heading := point(neighbor["heading"])
		var angle := source_heading.angle_to(other_heading)
		neck_material.set_shader_parameter("neighbor_image", neighbor[pose])
		neck_material.set_shader_parameter("neighbor_anchor", other_anchor)
		neck_material.set_shader_parameter("neighbor_rotation", Vector2.from_angle(angle))
		var other_rect := Rect2(neighbor["draw_rect"])
		var transform := Transform2D(-angle, anchor - other_anchor.rotated(-angle))
		var fitted := transform * other_rect
		var top_left := Vector2i(fitted.position.floor())
		bounds = bounds.merge(Rect2i(top_left, Vector2i(fitted.end.ceil()) - top_left)).grow(3)
	head_mesh.mesh = _build_head(entry, bounds)


func _build_body() -> void:
	sections.clear()
	var overlap_end := head_distance - NECK_TIP
	var samples: Array[float] = [0.0, tail_join, body_end, overlap_end]
	for step in range(1, ceili(overlap_end / 2.0)):
		samples.append(step * 2.0)
	samples.sort()
	for along: float in samples:
		var state := _neck_path(along)
		state["along"] = along
		sections.append(state)
	tail_strip.mesh = _strip_mesh(0.0, tail_join, true)
	body_strip.mesh = _strip_mesh(tail_join, overlap_end, false)


func _neck_path(along: float) -> Dictionary:
	var state := motion.sample(along)
	var back := head_distance - along
	var weight := 1.0 - smoothstep(NECK_TIP, NECK_START, back)
	var skull_center := head_position - heading * back
	state["position"] = Vector2(state["position"]).lerp(skull_center, weight)
	var tangent := Vector2(state["tangent"]).lerp(heading, weight).normalized()
	state["tangent"] = tangent
	state["normal"] = Vector2(-tangent.y, tangent.x)
	state["width_scale"] *= lerpf(1.0, 0.68, weight)
	return state


static func profile_row(across: float, tangent: Vector2) -> float:
	return 30.0 + across * (-1.0 if tangent.x < 0.0 else 1.0)


static func dorsal_visibility(tangent: Vector2) -> float:
	return smoothstep(0.20, 0.83, absf(tangent.y))


func _strip_mesh(start: float, end: float, tail: bool) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for section: Dictionary in sections:
		var along: float = section["along"]
		if along < start or along > end:
			continue
		var tangent: Vector2 = section["tangent"]
		var normal: Vector2 = section["normal"]
		var center: Vector2 = section["position"]
		var u := along / tail_join * 66.0 / 74.0 if tail else (along - tail_join) / EastArt.BODY_WIDTH
		for row in [0.0, 56.0]:
			var position: Vector2 = center + normal * (float(row) - 30.0) * float(section["width_scale"])
			vertices.append(Vector3(position.x, position.y, 0))
			uvs.append(Vector2(u, row / 56.0))
			colors.append(Color(clampf(profile_row(float(row) - 30.0, tangent) / 64.0, 0.0, 1.0), dorsal_visibility(tangent), 0.0, 1.0))
	for index in range(vertices.size() / 2 - 1):
		var first := index * 2
		indices.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	return _mesh(vertices, uvs, indices, colors)


func _neck_section(entry: Dictionary, along: float) -> Vector2:
	var data: Array = entry["neck_sections"]
	for index in range(data.size() - 1):
		if along <= float(data[index + 1]["along"]):
			var amount := clampf((along - float(data[index]["along"])) / (float(data[index + 1]["along"]) - float(data[index]["along"])), 0.0, 1.0)
			return Vector2(float(data[index]["center"]), float(data[index]["width"])).lerp(Vector2(float(data[index + 1]["center"]), float(data[index + 1]["width"])), amount)
	return Vector2(float(data[-1]["center"]), float(data[-1]["width"]))


func _head_state(source: Vector2, entry: Dictionary) -> Dictionary:
	var anchor := point(entry["anchor"])
	var source_heading := point(entry["heading"]).normalized()
	var relative := source - anchor
	var along := relative.dot(source_heading)
	var across := relative.dot(Vector2(-source_heading.y, source_heading.x))
	var section := _neck_section(entry, along)
	# Fully flowing skin also follows the rail completely. Blending its geometry
	# toward the face while already using body UVs would shear scales at view swaps.
	var deform := smoothstep(RIGID_FACE_REAR, SKULL_JOIN, -along)
	var aligned_across := (across - section.x) * 30.0 / maxf(1.0, section.y)
	var material_across := lerpf(across, aligned_across, deform)
	var distance := clampf(head_distance + along, 0.0, motion.body_length)
	var state := motion.sample(distance)
	var local_heading: Vector2 = state["tangent"]
	var rigid := head_position + relative.rotated(source_heading.angle_to(heading)) * HEAD_SCALE
	var bent: Vector2 = state["position"] + Vector2(-local_heading.y, local_heading.x) * aligned_across * float(state["width_scale"])
	return {"position": rigid.lerp(bent, deform), "distance": distance, "across": material_across, "tangent": local_heading}


func map_head_point(source: Vector2, entry: Dictionary, _cloth := false) -> Vector2:
	return _head_state(source, entry)["position"]


static func material_color(distance: float, across: float, tangent: Vector2) -> Color:
	# Two UNORM8 channels carry material distance at 1/16px resolution. Decoding
	# their weighted sum stays linear under interpolation, including byte carries.
	var encoded := clampi(roundi(distance * 16.0), 0, 65535)
	return Color(float(encoded % 256) / 255.0, float(encoded >> 8) / 255.0,
		clampf(profile_row(across, tangent) / 64.0, 0.0, 1.0), dorsal_visibility(tangent))


func _build_head(entry: Dictionary, bounds: Rect2i) -> ArrayMesh:
	var size := point(entry["size"])
	var anchor := point(entry["anchor"])
	var source_heading := point(entry["heading"]).normalized()
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var columns := ceili(bounds.size.x / MESH_STEP) + 1
	var rows := ceili(bounds.size.y / MESH_STEP) + 1
	for row in rows:
		for column in columns:
			var source := Vector2(bounds.position) + Vector2(minf(column * MESH_STEP, bounds.size.x), minf(row * MESH_STEP, bounds.size.y))
			var along := (source - anchor).dot(source_heading)
			if along < -neck_distance:
				source += source_heading * (-neck_distance - along)
			var state := _head_state(source, entry)
			var world: Vector2 = state["position"]
			vertices.append(Vector3(world.x, world.y, 0))
			uvs.append(source / size)
			colors.append(material_color(state["distance"], state["across"], state["tangent"]))
	for row in range(rows - 1):
		for column in range(columns - 1):
			var first := row * columns + column
			indices.append_array(PackedInt32Array([first, first + 1, first + columns, first + 1, first + columns + 1, first + columns]))
	return _mesh(vertices, uvs, indices, colors)


func _bandana_point(source: Vector2, tip_index := -1) -> Vector2:
	var cloth: Dictionary = manifest["bandana"]
	var origin := point(cloth["origin"])
	if tip_index >= 0:
		var root := point(cloth["tips"][tip_index]["root"])
		var offset := source - root
		# No stretching or rotation inside the attached root neighborhood.
		var weight := smoothstep(2.0, 12.0, offset.length())
		source = root + offset.rotated(_tip_angle(tip_index) * weight)
	var local := source - origin
	var distance := head_distance - bandana_offset + local.x
	var bounded := clampf(distance, 0.0, motion.body_length)
	var state := _neck_path(bounded)
	# Loose cloth may extend beyond a short tail; retain its shape instead of
	# crushing those pixels onto the endpoint. Both actual roots stay on the body.
	state["position"] = Vector2(state["position"]) + Vector2(state["tangent"]) * (distance - bounded)
	var tangent: Vector2 = state["tangent"]
	return Vector2(state["position"]) + Vector2(-tangent.y, tangent.x) * local.y * float(state["width_scale"])


func _tip_angle(index: int) -> float:
	if reduced_motion:
		return 0.0
	var clock := motion.travel / motion.speed
	var here: Vector2 = motion.sample(head_distance - bandana_offset)["tangent"]
	var behind: Vector2 = motion.sample(maxf(0.0, head_distance - bandana_offset - 12.0))["tangent"]
	return clampf(sin(clock * 6.5 + index * 1.7) * 0.035 + behind.angle_to(here) * 0.06, -0.07, 0.07)


func _build_bandana() -> void:
	bandana_roots.clear()
	cloth_angle = _tip_angle(0)
	for index in bandana_meshes.size():
		var node := bandana_meshes[index]
		node.visible = show_bandana
		node.mesh = _bandana_mesh(index - 1)
	for index in tip_meshes.size():
		bandana_roots.append(_bandana_point(point(manifest["bandana"]["tips"][index]["root"])))
	cloth_root_world = bandana_roots[0]


func _bandana_mesh(tip_index: int) -> ArrayMesh:
	var size := point(manifest["bandana"]["size"])
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var bounds: Rect2i = bandana_rects[tip_index + 1]
	var columns := ceili(bounds.size.x / MESH_STEP) + 1
	var rows := ceili(bounds.size.y / MESH_STEP) + 1
	for row in rows:
		for column in columns:
			var source := Vector2(bounds.position) + Vector2(minf(column * MESH_STEP, bounds.size.x), minf(row * MESH_STEP, bounds.size.y))
			var world := _bandana_point(source, tip_index)
			vertices.append(Vector3(world.x, world.y, 0))
			uvs.append(source / size)
	for row in range(rows - 1):
		for column in range(columns - 1):
			var first := row * columns + column
			indices.append_array(PackedInt32Array([first, first + 1, first + columns, first + 1, first + columns + 1, first + columns]))
	return _mesh(vertices, uvs, indices)


static func _mesh(vertices: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array, colors := PackedColorArray()) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	if not colors.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result
