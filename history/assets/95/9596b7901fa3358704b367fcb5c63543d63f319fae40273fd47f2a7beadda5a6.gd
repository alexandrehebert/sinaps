extends Node2D
## Eight authored head views share a deforming neck, tail material and event clock.

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Loader := preload("res://presentation/food_library.gd")
const SkinShader := preload("res://presentation/snake_skin.gdshader")
const NeckShader := preload("res://presentation/snake_neck.gdshader")
const ART := "res://art/exports/snake-rig-v1/"
const ORDER := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const ANTICIPATION := 0.22
const BITE_HOLD := 0.15
const RECOVERY := 0.32
const MESH_STEP := 3.0
const NECK_OVERLAP := 12.0

var motion: Path
var issues := PackedStringArray()
var art: Dictionary = {}
var manifest: Dictionary = {}
var sections: Array[Dictionary] = []
var head_position := Vector2.ZERO
var heading := Vector2.RIGHT
var view_key := "e"
var jaw_open := false
var bite_amount := 0.0
var cloth_angle := 0.0
var reduced_motion := false
var tail_join := 66.0
var neck_distance := 0.0
var body_end := 0.0
var body_socket := Vector2.ZERO
var cloth_root_world := Vector2.ZERO
var body_texture: Texture2D
var tail_texture: Texture2D
var body_strip := MeshInstance2D.new()
var tail_strip := MeshInstance2D.new()
var head_mesh := MeshInstance2D.new()
var cloth_mesh := MeshInstance2D.new()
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
		for field in ["closed", "open", "cloth_ends", "skin_mask"]:
			var file: String = info.get(field, "")
			var image := Loader.read_texture(ART + file) if not file.is_empty() else null
			if image == null:
				issues.append("Missing %s for %s" % [field, key])
			entry[field + "_texture"] = image
		art[key] = entry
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
		material.set_shader_parameter("tail_piece", strip == tail_strip)
		strip.material = material
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		add_child(strip)
	tail_strip.texture = tail_texture
	body_strip.texture = body_texture
	neck_material.shader = NeckShader
	neck_material.set_shader_parameter("body_image", body_texture)
	head_mesh.material = neck_material
	add_child(head_mesh)
	add_child(cloth_mesh)
	refresh()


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
			# A true painted open jaw is shown through contact and closure.
			jaw_open = jaw_open or (age >= -0.16 and age <= BITE_HOLD)


func refresh() -> void:
	if motion == null or not issues.is_empty() or art.is_empty():
		return
	var front := motion.sample(motion.body_length)
	head_position = front["position"]
	heading = front["tangent"]
	var view_index := posmod(roundi(heading.angle() / (PI / 4.0)), 8)
	view_key = ORDER[view_index]
	_reaction()
	var entry: Dictionary = art[view_key]
	var requested_neck := float(entry["neck_distance"])
	neck_distance = minf(requested_neck, maxf(8.0, motion.body_length - 14.0))
	body_end = maxf(1.0, motion.body_length - neck_distance)
	# Tail material never changes its scale when length grows or the head view changes.
	var longest_neck := 0.0
	for view: Dictionary in art.values():
		longest_neck = maxf(longest_neck, float(view["neck_distance"]))
	var initial_body_end := motion.initial_length - minf(longest_neck, maxf(8.0, motion.initial_length - 14.0))
	tail_join = minf(66.0, initial_body_end * 0.72)
	# No cosmetic time passes when the snake is stopped or paused.
	var moving_clock := motion.travel / motion.speed
	var bend := heading.angle_to(motion.sample(maxf(0.0, motion.body_length - 22.0))["tangent"])
	cloth_angle = 0.0 if reduced_motion else clampf(sin(moving_clock * 9.0) * 0.065 + bend * 0.16, -0.15, 0.15)
	_build_body()
	body_socket = motion.sample(body_end)["position"]
	head_mesh.texture = entry["open_texture"] if jaw_open else entry["closed_texture"]
	cloth_mesh.texture = entry["cloth_ends_texture"]
	neck_material.set_shader_parameter("skin_mask", entry["skin_mask_texture"])
	neck_material.set_shader_parameter("source_anchor", point(entry["anchor"]))
	neck_material.set_shader_parameter("source_heading", point(entry["heading"]))
	neck_material.set_shader_parameter("body_length", motion.body_length)
	neck_material.set_shader_parameter("tail_join", tail_join)
	neck_material.set_shader_parameter("neck_compression", neck_distance / requested_neck)
	var source_heading := point(entry["heading"]).normalized()
	var socket_offset := point(entry["body_socket"]) - point(entry["anchor"])
	neck_material.set_shader_parameter("socket_across", socket_offset.dot(Vector2(-source_heading.y, source_heading.x)))
	neck_material.set_shader_parameter("source_neck_distance", requested_neck)
	neck_material.set_shader_parameter("socket_width", float(entry.get("body_socket_width", 30.0)))
	neck_material.set_shader_parameter("dorsal", smoothstep(0.2, 0.83, absf(heading.y)))
	neck_material.set_shader_parameter("profile_side", -1.0 if heading.x < -0.1 else 1.0)
	head_mesh.mesh = _build_head(entry, false)
	cloth_mesh.mesh = _build_head(entry, true)
	cloth_root_world = map_head_point(point(entry["cloth_root"]), entry, false)


func _build_body() -> void:
	sections.clear()
	var overlap_end := minf(motion.body_length, body_end + NECK_OVERLAP)
	var samples: Array[float] = [0.0, tail_join, body_end, overlap_end]
	for step in range(1, ceili(overlap_end / 2.0)):
		samples.append(minf(step * 2.0, motion.body_length))
	samples.sort()
	for along: float in samples:
		var state := motion.sample(along)
		state["along"] = along
		sections.append(state)
	tail_strip.mesh = _strip_mesh(0.0, tail_join, true)
	body_strip.mesh = _strip_mesh(tail_join, overlap_end, false)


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
			colors.append(Color(smoothstep(0.2, 0.83, absf(tangent.y)), 0.0 if tangent.x < -0.1 else 1.0, 0.0, 1.0))
	for index in range(vertices.size() / 2 - 1):
		var first := index * 2
		indices.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	return _mesh(vertices, uvs, indices, colors)


func map_head_point(source: Vector2, entry: Dictionary, cloth: bool) -> Vector2:
	var anchor := point(entry["anchor"])
	var source_heading := point(entry["heading"]).normalized()
	var relative := source - anchor
	if cloth:
		var root := point(entry["cloth_root"])
		# Rotation occurs before neck deformation; the pivot itself never moves.
		relative = root - anchor + (source - root).rotated(cloth_angle)
	var along := relative.dot(source_heading)
	var across := relative.dot(Vector2(-source_heading.y, source_heading.x))
	var socket_offset := point(entry["body_socket"]) - anchor
	var socket_across := socket_offset.dot(Vector2(-source_heading.y, source_heading.x))
	# The generated three-quarter necks are offset from the face axis. Remove that
	# offset gradually so the measured rear skin socket meets the sampled body.
	var rear := clampf(-along / float(entry["neck_distance"]), 0.0, 1.0)
	across -= socket_across * rear
	across *= lerpf(1.0, 30.0 / float(entry.get("body_socket_width", 30.0)), smoothstep(0.0, 1.0, rear))
	var compression := neck_distance / float(entry["neck_distance"])
	var mapped_along := along * compression if along < 0.0 else along
	var sample := motion.sample(clampf(motion.body_length + mapped_along, 0.0, motion.body_length))
	var local_heading: Vector2 = sample["tangent"]
	var rigid := head_position + relative.rotated(source_heading.angle_to(heading))
	# Only the neck bends along the path. The face keeps its authored proportions.
	var deform := smoothstep(8.0, maxf(9.0, float(entry["neck_distance"]) * 0.8), -along)
	var bent: Vector2 = sample["position"] + Vector2(-local_heading.y, local_heading.x) * across
	return rigid.lerp(bent, deform)


func _build_head(entry: Dictionary, cloth: bool) -> ArrayMesh:
	var size := point(entry["size"])
	var anchor := point(entry["anchor"])
	var source_heading := point(entry["heading"]).normalized()
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var columns := ceili(size.x / MESH_STEP) + 1
	var rows := ceili(size.y / MESH_STEP) + 1
	for row in rows:
		for column in columns:
			var source := Vector2(minf(column * MESH_STEP, size.x), minf(row * MESH_STEP, size.y))
			# End on the measured socket plane instead of leaving a painted rear cap.
			var along := (source - anchor).dot(source_heading)
			if along < -float(entry["neck_distance"]):
				source += source_heading * (-float(entry["neck_distance"]) - along)
			var world := map_head_point(source, entry, cloth)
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
