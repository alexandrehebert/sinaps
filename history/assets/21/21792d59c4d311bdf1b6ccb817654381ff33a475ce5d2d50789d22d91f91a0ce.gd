extends Node2D
## Registered-master movement study. It deliberately does not implement gameplay.

const Path = preload("res://presentation/coordinated_path.gd")
const Head = preload("res://presentation/coordinated_head.gd")
const Assets = preload("res://presentation/food_library.gd")
const DIRECTORY := "res://art/exports/coordinated-charlie-v1/"
const START_DISTANCE := 174.0
const SPEED := 82.0
const FOOD_DISTANCE := 270.0

var rail := Path.new()
var head_rig: Node2D
var metadata: Dictionary = {}
var body_tail: Dictionary = {}
var issues := PackedStringArray()
var textures: Dictionary = {}
var geometry: Dictionary = {}
var elapsed := 0.0
var head_distance := START_DISTANCE
var playing := true
var time_scale := 1.0
var show_guides := false
var food_visible := true
var ingestion_count := 0
var ingestion_time := -1.0
var ingestion_front := -1.0
var contact_error := -1.0
var _contact_bite := 0.0
var body_length := 300.0
var joint_distance := 60.0
var _meshes: Array[ArrayMesh] = []
var _last_report: Dictionary = {}
var _food_pixels := PackedVector2Array()
var _logical_head_ground := Vector2.ZERO
var _projection_height := 0.0
var food_center_distance := -1.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var path := DIRECTORY + "manifest.json"
	if not FileAccess.file_exists(path):
		issues.append("Missing coordinated master")
		return
	metadata = JSON.parse_string(FileAccess.get_file_as_string(path))
	var food_library := Assets.new()
	var food: Dictionary = food_library.load_biome(1)
	if not food.is_empty():
		var rect: Array = food["frames"]["blueberry"]["rect"]
		var food_image: Image = food["texture"].get_image()
		for y in 48:
			for x in 48:
				if food_image.get_pixel(int(rect[0]) + x, int(rect[1]) + y).a >= 0.35:
					_food_pixels.append(Vector2(x + 0.5, y + 0.5) - Vector2.ONE * 24)
	body_tail = metadata.get("body_tail", {})
	for key in ["body", "tail"]:
		var filename: String = str(body_tail.get(key + "_image", ""))
		var texture := Assets.read_texture(DIRECTORY + filename)
		if texture == null:
			issues.append("Missing coordinated texture: " + key)
		else:
			textures[key] = texture
	body_length = float(body_tail.get("master_body_socket_x", 300)) - float(body_tail.get("master_tail_tip_x", 0))
	joint_distance = float(body_tail.get("tail_joint_x", 60)) - float(body_tail.get("tail_tip_x", 0))
	head_rig = Head.new()
	add_child(head_rig)
	head_rig.configure(DIRECTORY)
	issues.append_array(head_rig.issues)
	reset_demo()


func reset_demo() -> void:
	elapsed = 0
	head_distance = START_DISTANCE
	food_visible = true
	ingestion_count = 0
	ingestion_time = -1
	ingestion_front = -1
	contact_error = -1
	food_center_distance = -1
	_contact_bite = 0
	if head_rig != null:
		head_rig.reset_secondary_motion()
	_update_state(false)


func set_paused(paused: bool) -> void:
	playing = not paused
	_update_state(paused)


func _process(delta: float) -> void:
	if playing:
		advance(delta * time_scale)


func advance(delta: float) -> void:
	if not playing or not issues.is_empty():
		return
	var remaining := maxf(0, delta)
	while remaining > 0.0000001:
		var step := minf(remaining, 1.0 / 120.0)
		_step(step)
		remaining -= step


func _step(delta: float) -> void:
	var previous := head_distance
	elapsed += maxf(0, delta)
	head_distance += SPEED * maxf(0, delta)
	# Reset the food once per rail lap, never midway through its digestion.
	if floori((previous - START_DISTANCE) / rail.length) != floori((head_distance - START_DISTANCE) / rail.length):
		food_visible = true
		ingestion_time = -1
	_update_state(false)


func food_position() -> Vector2:
	return rail.sample(FOOD_DISTANCE)["position"]


func _update_state(paused: bool) -> void:
	if head_rig == null or not issues.is_empty():
		return
	var sampled: Dictionary = rail.sample(head_distance)
	var head_position: Vector2 = sampled["position"]
	_logical_head_ground = head_position
	_projection_height = head_rig.get_body_offset().y
	# The source is slightly raised: use its ground projection for the grid.
	# Keep the body's center on the rail; the anatomical face remains above it.
	var anatomical_head: Vector2 = head_position - sampled["normal"] * _projection_height
	var heading: float = sampled["tangent"].angle()
	var mouth_forward: float = (head_rig.mouth_socket - head_rig.head_anchor).x
	var ahead := fposmod(FOOD_DISTANCE - head_distance, rail.length) - mouth_forward
	var bite := exp(-pow((ahead - 24.0) / 16.0, 2)) if food_visible and ahead > -8 and ahead < 65 else 0.0
	if not food_visible and ingestion_time >= 0:
		bite = _contact_bite * maxf(0, 1 - (elapsed - ingestion_time) / 0.3)
	var body_front: float = head_distance + head_rig.get_body_offset().x
	var body_route: Dictionary = rail.sample(body_front)
	head_rig.set_body_constraint(to_global(body_route["position"]), Vector2(body_route["tangent"]).rotated(global_rotation))
	head_rig.set_state(to_global(anatomical_head), heading + global_rotation, bite, elapsed, SPEED if playing else 0.0, paused)
	_last_report = head_rig.attachment_report()
	head_rig.show_guides = show_guides
	if food_visible and _last_report.get("has_mouth_socket", false):
		var mouth: Vector2 = to_local(_last_report["mouth_world"])
		var separation := _food_surface_gap(mouth)
		if separation <= 3.0:
			food_visible = false
			ingestion_time = elapsed
			ingestion_front = head_distance
			ingestion_count += 1
			contact_error = separation
			food_center_distance = mouth.distance_to(food_position())
			_contact_bite = bite
	var body_socket: Vector2 = to_local(_last_report["body_world"])
	var body_tangent: Vector2 = Vector2(_last_report["body_tangent_world"]).rotated(-global_rotation)
	var bulge_back := -1.0
	if ingestion_time >= 0:
		bulge_back = maxf(0, (elapsed - ingestion_time) * 66 - 16)
		if bulge_back > body_length + 30:
			bulge_back = -1
	geometry = rail.body_samples(body_front, body_length, body_socket, body_tangent, elapsed, bulge_back, joint_distance, true)
	queue_redraw()


func _food_surface_gap(mouth: Vector2) -> float:
	var local := mouth - food_position()
	if local.length() > 38:
		return INF
	var nearest := INF
	for pixel in _food_pixels:
		nearest = minf(nearest, local.distance_to(pixel))
	return nearest


func _point_at(distance: float) -> Dictionary:
	var ratio: float = clampf(distance / body_length, 0, 1) * (geometry["points"].size() - 1)
	var low := floori(ratio)
	var high := mini(low + 1, geometry["points"].size() - 1)
	var fraction: float = ratio - low
	return {
		"position": Vector2(geometry["points"][low]).lerp(geometry["points"][high], fraction),
		"normal": Vector2(geometry["normals"][low]).lerp(geometry["normals"][high], fraction).normalized(),
		"scale": lerpf(geometry["width_scale"][low], geometry["width_scale"][high], fraction),
	}


func attachment_report() -> Dictionary:
	if geometry.is_empty():
		return {}
	var joint := _point_at(joint_distance)
	var final := _point_at(body_length)
	var expected_body: Vector2 = to_local(_last_report["body_world"])
	var tail_section := section_at(joint_distance, true)
	var body_section := section_at(joint_distance, false)
	return {
		"head": _last_report,
		"body_neck_error": Vector2(final["position"]).distance_to(expected_body),
		"body_neck_tangent_error": Vector2(final["normal"]).distance_to(Vector2(_last_report["body_normal_world"]).rotated(-global_rotation)),
		"tail_body_position": joint["position"],
		"tail_body_normal": joint["normal"],
		"tail_body_width_scale": joint["scale"],
		"tail_body_geometry_error": maxf(Vector2(tail_section["top"]).distance_to(body_section["top"]), Vector2(tail_section["bottom"]).distance_to(body_section["bottom"])),
		"tail_section": tail_section,
		"body_section": body_section,
		"food_visible": food_visible,
		"ingestion_count": ingestion_count,
		"ingestion_time": ingestion_time,
		"contact_error": contact_error,
		"food_center_distance": food_center_distance,
		"logical_head_ground": _logical_head_ground,
		"anatomical_head_projection_height": _projection_height,
		"digestion_age": elapsed - ingestion_time if ingestion_time >= 0 else -1.0,
		"elapsed": elapsed,
		"head_distance": head_distance,
		"body_length": body_length,
	}


func section_at(distance: float, is_tail: bool) -> Dictionary:
	var sampled := _point_at(distance)
	var texture: Texture2D = textures["tail" if is_tail else "body"]
	var height := float(texture.get_height())
	var center_y := float(body_tail.get("center_y", height / 2))
	var center: Vector2 = sampled["position"]
	var normal: Vector2 = sampled["normal"]
	var width_scale: float = sampled["scale"]
	var origin := float(body_tail.get("master_tail_tip_x", 0)) - float(body_tail.get("master_body_ribbon_x", 0))
	var source_x := distance + float(body_tail.get("tail_tip_x", 0)) if is_tail else distance + origin
	return {"top": center - normal * center_y * width_scale, "bottom": center + normal * (height - center_y) * width_scale, "source_x": source_x, "normal": normal, "center": center}


func _strip(start: float, end: float, is_tail: bool) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var texture: Texture2D = textures["tail" if is_tail else "body"]
	var height := float(texture.get_height())
	var center_y := float(body_tail.get("center_y", height / 2))
	var steps := maxi(1, ceili((end - start) / 2))
	var origin := float(body_tail.get("master_tail_tip_x", 0)) - float(body_tail.get("master_body_ribbon_x", 0))
	var samples: Array[float] = []
	for index in range(steps + 1):
		samples.append(lerpf(start, end, float(index) / steps))
	if joint_distance > start and joint_distance < end and not samples.has(joint_distance):
		samples.append(joint_distance)
		samples.sort()
	for along in samples:
		var sampled := _point_at(along)
		var source_x := along + float(body_tail.get("tail_tip_x", 0)) if is_tail else along + origin
		for side in [0.0, 1.0]:
			var transverse: float = (float(side) * height - center_y) * float(sampled["scale"])
			var point: Vector2 = sampled["position"] + sampled["normal"] * transverse
			vertices.append(Vector3(point.x, point.y, 0))
			uvs.append(Vector2(source_x / texture.get_width(), lerpf(0.5 / height, 1 - 0.5 / height, float(side))))
	for index in range(samples.size() - 1):
		var a := index * 2
		indices.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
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
	if geometry.is_empty() or not issues.is_empty():
		return
	_meshes.clear()
	var overlap := float(body_tail.get("overlap_px", 4))
	var tail := _strip(0, joint_distance + overlap, true)
	var body := _strip(joint_distance - overlap, body_length, false)
	var shadow := Transform2D(0, Vector2(2, 4).rotated(-global_rotation))
	draw_mesh(tail, textures["tail"], shadow, Color(0, 0, 0, 0.27))
	draw_mesh(body, textures["body"], shadow, Color(0, 0, 0, 0.27))
	draw_mesh(tail, textures["tail"])
	draw_mesh(body, textures["body"])
	if show_guides:
		draw_polyline(geometry["points"], Color(1, 0.85, 0.5, 0.7), 1)
		var joint := _point_at(joint_distance)
		draw_circle(joint["position"], 3, Color("f5afee"))
		draw_line(joint["position"] - joint["normal"] * 18, joint["position"] + joint["normal"] * 18, Color("f5afee"), 1)
