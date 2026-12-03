extends Node2D
## The head socket carries the collar; the continuous body runs underneath.

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Loader := preload("res://presentation/food_library.gd")
const SkinShader := preload("res://presentation/snake_skin.gdshader")
const NeckShader := preload("res://presentation/snake_neck.gdshader")
const BandanaShader := preload("res://presentation/snake_bandana.gdshader")
const BANDANA_ART := "res://art/exports/snake-bandana-v10/"
const HEAD_ART := "res://art/exports/snake-rig-v7/"
const ANTICIPATION := 0.22
const BITE_HOLD := 0.15
const RECOVERY := 0.32
const SKULL_JOIN := 52.0
const HEAD_SCALE := 1.0
const HEAD_SEAT := 38.0
const NECK_START := 50.0
const NECK_OVERLAP := 7.0
const BANDANA_DISTANCE := 43.0
const REAR_COLLAR_OVERLAP := 8.0
const PROFILE_COLLAR_OVERLAP := -4.0
const COLLAR_HALF_WIDTH := 15.0

var motion: Path
var issues := PackedStringArray()
var art: Dictionary = {}
var views: Array[Dictionary] = []
var bandana_views: Array[Dictionary] = []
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
var skull_collar_width := COLLAR_HALF_WIDTH
var neck_tip_distance := 0.0
var cloth_root_world := Vector2.ZERO
var bandana_offset := BANDANA_DISTANCE
var bandana_material := ShaderMaterial.new()
var _bandana_radius := 0.0
var _bandana_pose: Dictionary = {}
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
	_load_head_views()
	_load_bandana_views()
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
	neck_material.set_shader_parameter("body_image", body_texture)
	neck_material.set_shader_parameter("body_width", float(EastArt.BODY_WIDTH))
	head_mesh.material = neck_material
	bandana_material.shader = BandanaShader
	collar_mesh.material = bandana_material
	add_child(head_mesh)
	# The wrap covers the skin/skull join, including its near rim. Its painted
	# opening exposes the skull; drawing the entire wrap behind it loses that rim.
	add_child(collar_mesh)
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
		entry["collar_half_width"] = _skull_half_width(closed.get_image(), point(entry["socket"]), direction)
		entry["open_texture"] = opened
		entry["draw_rect"] = closed.get_image().get_used_rect().merge(opened.get_image().get_used_rect()).grow(2)
		art[key] = entry
		views.append(entry)
	if views.size() < 16:
		issues.append("Expected at least sixteen head-only directions")


func _skull_half_width(image: Image, socket: Vector2, direction: Vector2) -> float:
	var normal := Vector2(-direction.y, direction.x)
	var section := socket + direction * REAR_COLLAR_OVERLAP
	var bounds := Rect2i(Vector2i.ZERO, image.get_size())
	var left := 0
	var right := 0
	for across in range(-28, 29):
		var pixel := Vector2i((section + normal * float(across)).floor())
		if bounds.has_point(pixel) and image.get_pixelv(pixel).a >= 0.6:
			left = mini(left, across)
			right = maxi(right, across)
	return clampf(float(right - left + 1) * 0.5, 11.0, 21.0)


func _load_bandana_views() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BANDANA_ART + "manifest.json"))
	if not parsed is Dictionary or not parsed.get("views", null) is Array:
		issues.append("Unreadable directional bandana manifest")
		return
	var last_angle := -1.0
	for source: Dictionary in parsed["views"]:
		var angle := float(source["angle"])
		if not is_finite(angle) or angle < 0.0 or angle >= TAU or angle <= last_angle:
			issues.append("Invalid bandana direction order: " + str(angle))
			continue
		last_angle = angle
		var texture := _texture(str(source["image"]), BANDANA_ART)
		if texture == null:
			continue
		var anchor := point(source["anchor"])
		var bounds := Rect2(texture.get_image().get_used_rect())
		if not bounds.has_area() or not Rect2(Vector2.ZERO, texture.get_size()).has_point(anchor):
			issues.append("Invalid bandana artwork or collar anchor: " + str(source["image"]))
			continue
		for corner in [bounds.position, Vector2(bounds.end.x, bounds.position.y), Vector2(bounds.position.x, bounds.end.y), bounds.end]:
			_bandana_radius = maxf(_bandana_radius, anchor.distance_to(corner))
		var entry := source.duplicate()
		entry["texture"] = texture
		bandana_views.append(entry)
	_bandana_radius = ceilf(_bandana_radius) + 2.0
	if bandana_views.size() < 16:
		issues.append("Expected at least sixteen bandana directions")


func _texture(file: String, directory: String) -> Texture2D:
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


static func _direction_pair(angle: float, directions: Array[Dictionary]) -> Dictionary:
	var wrapped := fposmod(angle, TAU)
	for index in directions.size():
		var lower := directions[index]
		var upper := directions[(index + 1) % directions.size()]
		var start := float(lower["angle"])
		var span := fposmod(float(upper["angle"]) - start, TAU)
		var offset := fposmod(wrapped - start, TAU)
		if offset <= span:
			return {"lower": lower, "upper": upper, "blend": smoothstep(0.0, 1.0, offset / span)}
	return {}


func _face_pair(angle: float) -> Dictionary:
	var pair := _direction_pair(angle, views)
	if pair.is_empty():
		return {}
	if pair["blend"] <= 0.5:
		return {"primary": pair["lower"], "neighbor": pair["upper"], "blend": pair["blend"]}
	return {"primary": pair["upper"], "neighbor": pair["lower"], "blend": 1.0 - float(pair["blend"])}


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
	skull_collar_width = lerpf(float(primary["collar_half_width"]), float(neighbor["collar_half_width"]), blend)
	body_socket = head_position + skull_socket.rotated(heading.angle())
	neck_tip_distance = head_distance + skull_socket.x + NECK_OVERLAP
	_reaction()
	# Keep the tail material origin and garment independent of the selected skull.
	body_end = head_distance - SKULL_JOIN
	tail_join = minf(66.0, (motion.initial_length + head_lead - SKULL_JOIN) * 0.72)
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
	neck_material.set_shader_parameter("source_pose_origin", primary_to_pose.origin - skull_socket)
	neck_material.set_shader_parameter("source_pose_x", primary_to_pose.x)
	neck_material.set_shader_parameter("source_pose_y", primary_to_pose.y)
	var rear_join := smoothstep(0.55, 0.95, -heading.y)
	var socket_body_distance := head_distance + skull_socket.x - tail_join
	for material: ShaderMaterial in [neck_material, body_strip.material]:
		material.set_shader_parameter("rear_join", rear_join)
		material.set_shader_parameter("socket_body_distance", socket_body_distance)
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


func bandana_view_at(angle: float) -> Dictionary:
	var pair := _direction_pair(angle, bandana_views)
	if pair.is_empty():
		return {}
	return pair["lower"] if pair["blend"] <= 0.5 else pair["upper"]


func bandana_pose_report() -> Dictionary:
	return _bandana_pose.duplicate()


func _build_bandana() -> void:
	var rear_fit := smoothstep(0.35, 0.92, -heading.y)
	# One attachment frame in every direction. Following a second tangent down
	# the curved rail made the collar lag behind and slide across the skull.
	# The collar sits behind the cranium in profile and around its visible
	# shoulder from above. This projection remains entirely in skull space.
	var overlap := lerpf(PROFILE_COLLAR_OVERLAP, REAR_COLLAR_OVERLAP, rear_fit)
	bandana_offset = -skull_socket.x - overlap
	var distance := head_distance - bandana_offset
	var forward := heading
	var normal := Vector2(-forward.y, forward.x)
	var angle := fposmod(forward.angle(), TAU)
	var width_scale := skull_collar_width / COLLAR_HALF_WIDTH
	cloth_root_world = body_socket + heading * overlap
	cloth_angle = 0.0
	if not reduced_motion:
		var behind: Vector2 = _neck_path(maxf(0.0, distance - 12.0))["tangent"]
		var clock := motion.travel / motion.speed
		cloth_angle = clampf(sin(clock * 6.5) * 0.035 + behind.angle_to(forward) * 0.06, -0.07, 0.07)

	var pair := _direction_pair(angle, bandana_views)
	var lower: Dictionary = pair["lower"]
	var upper: Dictionary = pair["upper"]
	_bandana_pose = {
		"anchor": cloth_root_world,
		"angle": angle,
		"lower_angle": float(lower["angle"]),
		"upper_angle": float(upper["angle"]),
		"blend": float(pair["blend"]),
		"width_scale": width_scale,
		"visible": show_bandana,
	}
	collar_mesh.texture = lower["texture"]
	collar_mesh.visible = show_bandana
	bandana_material.set_shader_parameter("upper_image", upper["texture"])
	bandana_material.set_shader_parameter("lower_anchor", point(lower["anchor"]))
	bandana_material.set_shader_parameter("upper_anchor", point(upper["anchor"]))
	bandana_material.set_shader_parameter("lower_axis", Vector2.from_angle(float(lower["angle"])))
	bandana_material.set_shader_parameter("upper_axis", Vector2.from_angle(float(upper["angle"])))
	bandana_material.set_shader_parameter("direction_blend", float(pair["blend"]))
	bandana_material.set_shader_parameter("radius", _bandana_radius)
	collar_mesh.mesh = _bandana_mesh(forward, normal, width_scale, rear_fit)


func _bandana_mesh(forward: Vector2, normal: Vector2, width_scale: float, rear_fit: float) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	# Keep the wrap pinned at the anchor. Only the painted trailing cloth gets
	# the small deterministic sway, introduced between the two rear columns.
	var columns: Array[float] = [-_bandana_radius, maxf(-_bandana_radius, -22.0), -7.0, 0.0, _bandana_radius]
	var rows: Array[float] = [-_bandana_radius, -COLLAR_HALF_WIDTH, -7.5, 0.0, 7.5, COLLAR_HALF_WIDTH, _bandana_radius]
	for y: float in rows:
		for x: float in columns:
			var local := Vector2(x, y)
			var sway := local.x * smoothstep(7.0, 22.0, -local.x) * cloth_angle
			var across := minf(absf(y) / COLLAR_HALF_WIDTH, 1.0)
			var rim := rear_fit * across * across * 6.0 * smoothstep(-17.0, 0.0, x)
			var world := cloth_root_world + forward * (local.x + rim) + normal * (local.y * width_scale + sway)
			vertices.append(Vector3(world.x, world.y, 0.0))
			uvs.append(local / (2.0 * _bandana_radius) + Vector2(0.5, 0.5))
	for row in range(rows.size() - 1):
		for column in range(columns.size() - 1):
			var top := row * columns.size() + column
			var bottom := top + columns.size()
			indices.append_array(PackedInt32Array([top, top + 1, bottom, top + 1, bottom + 1, bottom]))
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
