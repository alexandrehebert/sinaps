extends Node2D
## Skin is continuous without clothing. One path-fitted bandana is independent of head views.

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Loader := preload("res://presentation/food_library.gd")
const SkinShader := preload("res://presentation/snake_skin.gdshader")
const NeckShader := preload("res://presentation/snake_neck.gdshader")
const ART := "res://art/exports/snake-rig-v3/"
const HEAD_ART := "res://art/exports/snake-rig-v7/"
const ANTICIPATION := 0.22
const BITE_HOLD := 0.15
const RECOVERY := 0.32
const MESH_STEP := 2.0
const SKULL_JOIN := 52.0
const HEAD_SCALE := 1.0
const HEAD_SEAT := 38.0
const NECK_START := 50.0
const NECK_OVERLAP := 7.0
const BANDANA_DISTANCE := 43.0

var motion: Path
var issues := PackedStringArray()
var art: Dictionary = {}
var views: Array[Dictionary] = []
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
var body_end := 0.0
var body_socket := Vector2.ZERO
var skull_socket := Vector2(-HEAD_SEAT, 0.0)
var skull_mouth := Vector2.ZERO
var neck_tip_distance := 0.0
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
	_load_head_views()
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
	for node: MeshInstance2D in bandana_meshes:
		bandana_rects.append(node.texture.get_image().get_used_rect().grow(3))
		add_child(node)
	add_child(head_mesh)
	refresh()


func _load_head_views() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(HEAD_ART + "manifest.json"))
	if not parsed is Dictionary or not parsed.get("views", null) is Array:
		issues.append("Unreadable head-only snake manifest")
		return
	var last_angle := -1.0
	for source: Dictionary in parsed["views"]:
		var entry := source.duplicate()
		var key := str(entry["id"])
		var angle := float(entry["angle"])
		if key.is_empty() or art.has(key) or angle < 0.0 or angle >= TAU or angle <= last_angle:
			issues.append("Invalid head direction order: " + key)
			continue
		last_angle = angle
		var direction := Vector2.from_angle(angle)
		entry["heading"] = [direction.x, direction.y]
		var anchor := point(entry["anchor"])
		var local_socket := (point(entry["socket"]) - anchor).rotated(-angle)
		var local_mouth := (point(entry["mouth"]) - anchor).rotated(-angle)
		if local_socket.x > -NECK_OVERLAP or local_socket.x < -NECK_START:
			issues.append("Head socket is outside the neck overlap range: " + key)
		if local_mouth.x - local_socket.x < 8.0:
			issues.append("Head mouth is too close to its socket: " + key)
		entry["local_socket"] = local_socket
		entry["local_mouth"] = local_mouth
		var closed := _texture(str(entry["closed"]), HEAD_ART)
		var opened := _texture(str(entry["open"]), HEAD_ART)
		if closed == null or opened == null:
			continue
		if closed.get_size() != opened.get_size():
			issues.append("Mismatched head canvas: " + key)
			continue
		var size := closed.get_size()
		entry["size"] = [size.x, size.y]
		entry["closed_texture"] = closed
		entry["open_texture"] = opened
		entry["draw_rect"] = closed.get_image().get_used_rect().merge(opened.get_image().get_used_rect()).grow(2)
		art[key] = entry
		views.append(entry)
	if views.size() < 16:
		issues.append("Expected at least sixteen head-only directions")


func _texture(file: String, directory := ART) -> Texture2D:
	var result := Loader.read_texture(directory + file) if not file.is_empty() else null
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


func _face_pair(angle: float) -> Dictionary:
	var wrapped := fposmod(angle, TAU)
	for index in views.size():
		var first := views[index]
		var second := views[(index + 1) % views.size()]
		var start := float(first["angle"])
		var finish := float(second["angle"])
		var span := fposmod(finish - start, TAU)
		var offset := fposmod(wrapped - start, TAU)
		if offset <= span:
			var fraction := offset / span
			if fraction <= 0.5:
				return {"primary": first, "neighbor": second, "blend": smoothstep(0.0, 1.0, fraction)}
			return {"primary": second, "neighbor": first, "blend": smoothstep(0.0, 1.0, 1.0 - fraction)}
	return {}


func face_view_at(angle: float) -> Dictionary:
	return _face_pair(angle).get("primary", {})


func head_pose_report() -> Dictionary:
	return {
		"anchor": head_position,
		"socket": body_socket,
		"mouth": head_position + skull_mouth.rotated(heading.angle()),
		"neck_tip": _neck_path(neck_tip_distance)["position"],
		"neck_tip_distance": neck_tip_distance,
		"direction": view_key,
	}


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
	var pair := _face_pair(heading.angle())
	var primary: Dictionary = pair["primary"]
	var neighbor: Dictionary = pair["neighbor"]
	var blend: float = pair["blend"]
	view_key = primary["id"]
	skull_socket = Vector2(primary["local_socket"]).lerp(neighbor["local_socket"], blend)
	skull_mouth = Vector2(primary["local_mouth"]).lerp(neighbor["local_mouth"], blend)
	body_socket = head_position + skull_socket.rotated(heading.angle())
	neck_tip_distance = head_distance + skull_socket.x + NECK_OVERLAP
	_reaction()
	# Keep the tail material origin and garment independent of the selected skull.
	body_end = head_distance - SKULL_JOIN
	tail_join = minf(66.0, (motion.initial_length + head_lead - SKULL_JOIN) * 0.72)
	bandana_offset = BANDANA_DISTANCE
	_build_body()
	_build_face(primary, neighbor, blend)
	_build_bandana()


func _head_paint_transform(entry: Dictionary) -> Transform2D:
	var anchor := point(entry["anchor"])
	var source_angle := float(entry["angle"])
	var source_socket: Vector2 = entry["local_socket"]
	var source_span: Vector2 = Vector2(entry["local_mouth"]) - source_socket
	var posed_span := skull_mouth - skull_socket
	# Both paintings meet the same socket and muzzle. Transverse scale stays
	# fixed so the face keeps its approved height at every angle.
	var axial_fit := (posed_span - Vector2(0.0, source_span.y)) / source_span.x
	var fit := Transform2D(axial_fit, Vector2.DOWN, Vector2.ZERO)
	fit.origin = skull_socket - fit * source_socket
	return fit * Transform2D(-source_angle, -anchor.rotated(-source_angle))


func _build_face(entry: Dictionary, neighbor: Dictionary = {}, blend: float = 0.0) -> void:
	var pose := "open_texture" if jaw_open else "closed_texture"
	head_mesh.texture = entry[pose]
	var bounds: Rect2i = entry["draw_rect"]
	var primary_to_pose := _head_paint_transform(entry)
	neck_material.set_shader_parameter("view_blend", blend)
	if blend > 0.0:
		var neighbor_to_primary := primary_to_pose.affine_inverse() * _head_paint_transform(neighbor)
		var primary_to_neighbor := neighbor_to_primary.affine_inverse()
		neck_material.set_shader_parameter("neighbor_image", neighbor[pose])
		neck_material.set_shader_parameter("neighbor_origin", primary_to_neighbor.origin)
		neck_material.set_shader_parameter("neighbor_basis_x", primary_to_neighbor.x)
		neck_material.set_shader_parameter("neighbor_basis_y", primary_to_neighbor.y)
		var fitted := neighbor_to_primary * Rect2(neighbor["draw_rect"])
		var top_left := Vector2i(fitted.position.floor())
		bounds = bounds.merge(Rect2i(top_left, Vector2i(fitted.end.ceil()) - top_left))
	var to_world := Transform2D(heading.angle(), head_position) * primary_to_pose
	head_mesh.mesh = _build_head(entry, bounds, to_world)


func _build_body() -> void:
	sections.clear()
	var overlap_end := neck_tip_distance
	var samples: Array[float] = [0.0, tail_join, body_end, head_distance + skull_socket.x, overlap_end]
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
	var weight := 1.0 - smoothstep(-skull_socket.x, NECK_START, back)
	var normal := Vector2(-heading.y, heading.x)
	var skull_center := head_position - heading * back + normal * skull_socket.y
	state["position"] = Vector2(state["position"]).lerp(skull_center, weight)
	var tangent := Vector2(state["tangent"]).lerp(heading, weight).normalized()
	state["tangent"] = tangent
	state["normal"] = Vector2(-tangent.y, tangent.x)
	# Keep the exposed neck at body width. Only the overlapping end tapers
	# beneath the skull, so the attachment never has a visible stalk.
	var tip_taper := smoothstep(head_distance + skull_socket.x, neck_tip_distance, along)
	state["width_scale"] *= lerpf(1.0, 0.48, tip_taper)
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


func map_head_point(source: Vector2, entry: Dictionary) -> Vector2:
	return Transform2D(heading.angle(), head_position) * _head_paint_transform(entry) * source


func _build_head(entry: Dictionary, bounds: Rect2i, to_world: Transform2D) -> ArrayMesh:
	var size := point(entry["size"])
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	for corner in [bounds.position, Vector2i(bounds.end.x, bounds.position.y), Vector2i(bounds.position.x, bounds.end.y), bounds.end]:
		var source := Vector2(corner)
		var world := to_world * source
		vertices.append(Vector3(world.x, world.y, 0.0))
		uvs.append(source / size)
	return _mesh(vertices, uvs, PackedInt32Array([0, 1, 2, 1, 3, 2]))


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
	# In the overhead projection the middle of the fabric reaches forward
	# around the rounded neck, with the sides curving back toward the knot.
	# Apply the same projection to the collar and both tip roots.
	var overhead := dorsal_visibility(heading)
	var across := (local.y + 2.5) / 19.0
	var wrap := maxf(0.0, 1.0 - across * across)
	var distance := head_distance - bandana_offset + local.x + 8.0 * overhead * wrap
	var bounded := clampf(distance, 0.0, motion.body_length)
	var state := _neck_path(bounded)
	# Loose cloth may extend beyond a short tail; retain its shape instead of
	# crushing those pixels onto the endpoint. Both actual roots stay on the body.
	state["position"] = Vector2(state["position"]) + Vector2(state["tangent"]) * (distance - bounded)
	var tangent: Vector2 = state["tangent"]
	return Vector2(state["position"]) + Vector2(-tangent.y, tangent.x) * local.y * lerpf(1.0, 0.9, overhead) * float(state["width_scale"])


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


func _bandana_axis(start: int, finish: int, axis: int) -> Array[float]:
	var samples: Array[float] = []
	for value in range(start, finish, int(MESH_STEP)):
		samples.append(float(value))
	samples.append(float(finish))
	for tip: Dictionary in manifest["bandana"]["tips"]:
		var root := float(tip["root"][axis])
		if root > start and root < finish and not samples.has(root):
			samples.append(root)
	samples.sort()
	return samples


func _bandana_mesh(tip_index: int) -> ArrayMesh:
	var size := point(manifest["bandana"]["size"])
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var bounds: Rect2i = bandana_rects[tip_index + 1]
	# The shared anchors are exact vertices on the collar and tips even on the
	# sharper part of the neck curve, so the fabric cannot detach mid-turn.
	var across := _bandana_axis(bounds.position.x, bounds.end.x, 0)
	var down := _bandana_axis(bounds.position.y, bounds.end.y, 1)
	for y: float in down:
		for x: float in across:
			var source := Vector2(x, y)
			var world := _bandana_point(source, tip_index)
			vertices.append(Vector3(world.x, world.y, 0))
			uvs.append(source / size)
	var columns := across.size()
	for row in range(down.size() - 1):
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
