extends Node2D
## One registered head/neck/cloth unit extracted from one fitted master.
## No mouth-open frame is synthesized here: bite_amount is an anticipation tilt.
## The rear body socket can follow the rail independently of the rigid face.
## Skin and cloth use the same source-to-world neck deformation. The neck socket
## is the same material point on skin and collar. Ends rotate in source space
## around the knot before that deformation, so their root cannot detach.

const AssetLoader = preload("res://presentation/food_library.gd")
const MAX_BITE_TILT := 0.12
const MAX_CLOTH_SWAY := 0.18
const SPRING_FREQUENCY := 14.0

var canvas_size := Vector2i.ZERO
var head_anchor := Vector2.ZERO
var body_socket := Vector2.ZERO
var neck_socket := Vector2.ZERO
var collar_socket := Vector2.ZERO
var cloth_pivot := Vector2.ZERO
var cloth_root := Vector2.ZERO
var mouth_socket := Vector2.ZERO
var has_mouth_socket := false
var show_guides := false
var issues := PackedStringArray()
var textures: Dictionary = {}
var metadata: Dictionary = {}

var _heading := 0.0
var _bite := 0.0
var _time := 0.0
var _speed := 0.0
var _sway_angle := 0.0
var _sway_velocity := 0.0
var _last_time := 0.0
var _last_heading := 0.0
var _initialized := false
var _configured := false
var _paused := false
var _base_transform := Transform2D.IDENTITY
var _body_constrained := false
var _body_constraint_point := Vector2.ZERO
var _body_constraint_tangent := Vector2.RIGHT
var _meshes: Array[ArrayMesh] = []


func configure(asset_directory: String) -> void:
	issues.clear()
	textures.clear()
	metadata.clear()
	_configured = false
	_body_constrained = false
	_initialized = false
	_sway_angle = 0.0
	_sway_velocity = 0.0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var path := asset_directory.path_join("manifest.json")
	if not FileAccess.file_exists(path):
		issues.append("Missing master pose manifest: " + path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		issues.append("Invalid master pose manifest.")
		return
	metadata = parsed
	var size_data: Variant = metadata.get("canvas_size", [])
	if not size_data is Array or size_data.size() != 2:
		issues.append("canvas_size must describe the shared canvas.")
		return
	canvas_size = Vector2i(int(size_data[0]), int(size_data[1]))
	if canvas_size.x <= 0 or canvas_size.y <= 0:
		issues.append("The shared canvas is empty.")
		return
	head_anchor = _read_point("head_anchor")
	body_socket = _read_point("body_socket")
	neck_socket = _read_point("neck_socket")
	collar_socket = _read_point("collar_socket", neck_socket)
	cloth_pivot = _read_point("cloth_pivot")
	cloth_root = _read_point("cloth_root", cloth_pivot)
	has_mouth_socket = metadata.has("mouth_socket")
	if has_mouth_socket:
		mouth_socket = _read_point("mouth_socket")
	var layers: Variant = metadata.get("layers", {})
	if not layers is Dictionary:
		issues.append("layers must describe the registered layers.")
		return
	for raw_name in layers:
		var name: String = str(raw_name).replace("-", "_")
		var entry: Variant = layers[raw_name]
		var filename: String = str(entry.get("image", "")) if entry is Dictionary else str(entry)
		if filename.is_empty():
			issues.append("Missing layer image: " + name)
			continue
		var texture := AssetLoader.read_texture(asset_directory.path_join(filename))
		if texture == null:
			issues.append("Unreadable layer image: " + name)
		elif Vector2i(texture.get_size()) != canvas_size:
			issues.append("Canvas size mismatch for layer: " + name)
		else:
			textures[name] = texture
	if not textures.has("head_neck"):
		issues.append("The combined head and neck layer is required.")
	if not textures.has("collar_front"):
		issues.append("The visible collar layer is required.")
	_configured = issues.is_empty()
	_update_transforms()
	queue_redraw()


func _read_point(key: String, fallback := Vector2(INF, INF)) -> Vector2:
	var data: Variant = metadata.get(key, [])
	if data is Array and data.size() == 2:
		var point := Vector2(float(data[0]), float(data[1]))
		if point.is_finite():
			return point
	if fallback.is_finite():
		return fallback
	issues.append("Missing registered attachment: " + key)
	return Vector2.ZERO


func get_neck_offset() -> Vector2:
	return neck_socket - head_anchor


func get_body_offset() -> Vector2:
	return body_socket - head_anchor


func set_body_constraint(world_point: Vector2, world_tangent: Vector2) -> void:
	if _paused and _initialized:
		return
	if not world_point.is_finite() or not world_tangent.is_finite() or world_tangent.length_squared() < 0.000001:
		return
	_body_constraint_point = world_point
	_body_constraint_tangent = world_tangent.normalized()
	_body_constrained = true
	queue_redraw()


func clear_body_constraint() -> void:
	_body_constrained = false
	queue_redraw()


func reset_secondary_motion() -> void:
	_sway_angle = 0.0
	_sway_velocity = 0.0
	_initialized = false
	_paused = false
	_update_transforms()
	queue_redraw()


func set_state(head_world: Vector2, heading: float, bite_amount: float, time: float, speed: float, paused := false) -> void:
	# Freeze both the common transform and the secondary state during pause.
	# Keep the time origin current so resuming cannot accumulate a large impulse.
	if paused and _initialized:
		_last_time = time
		_paused = true
		return
	var elapsed := 0.0 if not _initialized or _paused else clampf(time - _last_time, 0.0, 0.25)
	var angular_velocity := 0.0
	if elapsed > 0.0:
		angular_velocity = angle_difference(_last_heading, heading) / elapsed
	if is_inside_tree():
		global_position = head_world
		global_rotation = heading
	else:
		position = head_world
		rotation = heading
	_heading = heading
	_bite = clampf(bite_amount, 0.0, 1.0)
	_time = time
	_speed = maxf(speed, 0.0)
	var target := sin(time * 6.0) * minf(_speed * 0.0005, 0.065) - angular_velocity * 0.025
	target = clampf(target, -MAX_CLOTH_SWAY, MAX_CLOTH_SWAY)
	if elapsed > 0.0:
		# Exact critically damped spring integration; no frame-rate-sized Euler kick.
		var displacement := _sway_angle - target
		var coefficient := _sway_velocity + SPRING_FREQUENCY * displacement
		var decay := exp(-SPRING_FREQUENCY * elapsed)
		_sway_angle = target + (displacement + coefficient * elapsed) * decay
		_sway_velocity = (_sway_velocity - SPRING_FREQUENCY * coefficient * elapsed) * decay
		_sway_angle = clampf(_sway_angle, -MAX_CLOTH_SWAY, MAX_CLOTH_SWAY)
	_last_time = time
	_last_heading = heading
	_initialized = true
	_paused = paused
	_update_transforms()
	queue_redraw()


func _update_transforms() -> void:
	var local_socket := get_body_offset()
	var canvas_translation := Transform2D(0.0, -body_socket)
	_base_transform = Transform2D(-_bite * MAX_BITE_TILT, local_socket) * canvas_translation


func _rigid_world(source_point: Vector2) -> Vector2:
	return global_transform * (_base_transform * source_point)


func _rigid_axis() -> Vector2:
	return (_rigid_world(body_socket + Vector2.RIGHT) - _rigid_world(body_socket)).normalized()


func _baseline(source_x: float) -> Dictionary:
	var start_x := body_socket.x
	var finish_x := neck_socket.x
	var span := maxf(0.001, finish_x - start_x)
	var tangent0 := _body_constraint_tangent
	var tangent1 := _rigid_axis()
	if source_x <= start_x:
		return {"position": _body_constraint_point + tangent0 * (source_x - start_x), "tangent": tangent0}
	var endpoint := _rigid_world(Vector2(finish_x, body_socket.y))
	if source_x >= finish_x:
		return {"position": endpoint + tangent1 * (source_x - finish_x), "tangent": tangent1}
	var u := (source_x - start_x) / span
	var u2 := u * u
	var u3 := u2 * u
	var p0 := _body_constraint_point
	var m0 := tangent0 * span
	var m1 := tangent1 * span
	var point := (2 * u3 - 3 * u2 + 1) * p0 + (u3 - 2 * u2 + u) * m0 + (-2 * u3 + 3 * u2) * endpoint + (u3 - u2) * m1
	var derivative := (6 * u2 - 6 * u) * p0 + (3 * u2 - 4 * u + 1) * m0 + (-6 * u2 + 6 * u) * endpoint + (3 * u2 - 2 * u) * m1
	var tangent := derivative.normalized() if derivative.length_squared() > 0.000001 else tangent0.lerp(tangent1, u).normalized()
	return {"position": point, "tangent": tangent}


func source_to_world(source_point: Vector2, loose_ends := false) -> Vector2:
	var point := source_point
	if loose_ends:
		point = cloth_pivot + (point - cloth_pivot).rotated(_sway_angle)
	if not _body_constrained or neck_socket.x <= body_socket.x or point.x >= neck_socket.x:
		return _rigid_world(point)
	var baseline: Dictionary = _baseline(point.x)
	var tangent: Vector2 = baseline["tangent"]
	var normal := Vector2(-tangent.y, tangent.x)
	return baseline["position"] + normal * (point.y - body_socket.y)


func map_source_to_world(source_point: Vector2, loose_end := false) -> Vector2:
	return source_to_world(source_point, loose_end)


func attachment_report() -> Dictionary:
	var body_world := source_to_world(body_socket)
	var neck_world := source_to_world(neck_socket)
	var collar_world := source_to_world(collar_socket)
	var knot_world := source_to_world(cloth_pivot)
	var pans_root_world := source_to_world(cloth_root, true)
	var body_tangent := _body_constraint_tangent if _body_constrained else _rigid_axis()
	var body_normal := Vector2(-body_tangent.y, body_tangent.x)
	var neck_centerline := PackedVector2Array()
	var centerline_steps := maxi(1, ceili((neck_socket.x - body_socket.x) / 2.0))
	for index in range(centerline_steps + 1):
		var source_x := lerpf(body_socket.x, neck_socket.x, float(index) / centerline_steps)
		neck_centerline.append(source_to_world(Vector2(source_x, body_socket.y)))
	return {
		"body_world": body_world,
		"body_tangent_world": body_tangent,
		"body_normal_world": body_normal,
		"body_diameter": float(metadata.get("body_diameter", 26.0)),
		"neck_world": neck_world,
		"collar_world": collar_world,
		"knot_world": knot_world,
		"pans_root_world": pans_root_world,
		"drawn_head_anchor_world": source_to_world(head_anchor),
		"mouth_world": source_to_world(mouth_socket) if has_mouth_socket else null,
		"has_mouth_socket": has_mouth_socket,
		"collar_error": neck_world.distance_to(collar_world),
		"pans_root_error": knot_world.distance_to(pans_root_world),
		"error": maxf(neck_world.distance_to(collar_world), knot_world.distance_to(pans_root_world)),
		"cloth_sway": _sway_angle,
		"cloth_velocity": _sway_velocity,
		"bite_tilt": -_bite * MAX_BITE_TILT,
		"heading": _heading,
		"time": _time,
		"speed": _speed,
		"paused": _paused,
		"jaw_animation": "not_delivered_anticipation_only",
		"registration_valid": _configured and issues.is_empty(),
		"body_constrained": _body_constrained,
		"neck_centerline_world": neck_centerline,
	}


func _build_mesh(loose_ends: bool) -> ArrayMesh:
	var xs := PackedFloat32Array([0.0, float(canvas_size.x)])
	for x in range(2, canvas_size.x, 2):
		xs.append(float(x))
	for x in [body_socket.x, neck_socket.x, cloth_pivot.x, head_anchor.x, mouth_socket.x]:
		if x > 0 and x < canvas_size.x and not xs.has(x):
			xs.append(x)
	xs.sort()
	var ys := PackedFloat32Array([0.0, float(canvas_size.y)])
	for y in range(3, canvas_size.y, 3):
		ys.append(float(y))
	for y in [body_socket.y, neck_socket.y, cloth_pivot.y, head_anchor.y, mouth_socket.y]:
		if y > 0 and y < canvas_size.y and not ys.has(y):
			ys.append(y)
	ys.sort()
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for y in ys:
		for x in xs:
			var source := Vector2(x, y)
			var point := to_local(source_to_world(source, loose_ends))
			vertices.append(Vector3(point.x, point.y, 0))
			uvs.append(source / Vector2(canvas_size))
	for y in range(ys.size() - 1):
		for x in range(xs.size() - 1):
			var a := y * xs.size() + x
			indices.append_array(PackedInt32Array([a, a + 1, a + xs.size(), a + 1, a + xs.size() + 1, a + xs.size()]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes.append(mesh)
	return mesh


func _draw() -> void:
	if not _configured or not issues.is_empty():
		return
	_meshes.clear()
	var body_mesh := _build_mesh(false)
	var ends_mesh := _build_mesh(true)
	# Contact shadows keep their offset in world coordinates even in a stress turn.
	var shadow_translation := Transform2D(0.0, to_local(global_position + Vector2(2, 4)))
	for layer in ["collar_back", "head_neck", "cloth_ends", "collar_front"]:
		if textures.has(layer):
			draw_mesh(ends_mesh if layer == "cloth_ends" else body_mesh, textures[layer], shadow_translation, Color(0, 0, 0, 0.24))
	for layer in ["collar_back", "head_neck", "cloth_ends", "collar_front"]:
		if textures.has(layer):
			draw_mesh(ends_mesh if layer == "cloth_ends" else body_mesh, textures[layer])
	if show_guides:
		var socket := to_local(source_to_world(body_socket))
		var neck := to_local(source_to_world(neck_socket))
		var knot := to_local(source_to_world(cloth_pivot))
		draw_circle(socket, 2.0, Color("63e7de"))
		draw_circle(neck, 2.0, Color("a0f08a"))
		draw_circle(knot, 2.0, Color("ffcf73"))
		draw_line(socket, knot, Color("e9ba70"), 1.0)
