extends Node2D
## One rail supplies a continuous body and one authored whole head/neck front.
## Artwork is selected in world headings. No sprite rotation or face crossfade.

const MotionPath := preload("res://presentation/motion/snake_motion_path.gd")
const SkinShader := preload("res://presentation/charlie2d/perspective_skin.gdshader")
const ART_DIRECTORY := "res://art/exports/charlie-2d-perspective-v2/"
const MANIFEST_PATH := ART_DIRECTORY + "manifest.json"
const BODY_SOURCE := "res://art/exports/arena-review-v4/charlie-east-finish-v1.png"
const HALF_WIDTH := 15.0
const SAMPLE_STEP := 1.5
const FRONT_OVERLAP := 3.0
const SOURCE_WIDTH := 249.0

var motion: MotionPath
var issues := PackedStringArray()
var views: Array[Dictionary] = []
var body_sections: Array[Dictionary] = []
var port_section: Dictionary = {}
var vertices := PackedVector2Array()
var uvs := PackedVector2Array()
var mesh_colors := PackedColorArray()
var indices := PackedInt32Array()
var body_strip := MeshInstance2D.new()
var front_sprite := Sprite2D.new()
var body_material := ShaderMaterial.new()
var front_material := ShaderMaterial.new()
var body_texture: Texture2D
var body_length := 0.0
var head_position := Vector2.ZERO
var muzzle_position := Vector2.ZERO
var heading := Vector2.RIGHT
var view_key := ""
var selected_view: Dictionary = {}
var plain_mode := false
var show_guides := false
var _override := false
var _override_angle := 0.0
var _override_length := 144.0
var _override_anchor := Vector2(372, 320)


func configure(path: MotionPath) -> void:
	motion = path
	issues.clear()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ensure_nodes()
	_load_body()
	_load_fronts()
	refresh()


func _ensure_nodes() -> void:
	if body_strip.get_parent() == null:
		body_strip.name = "ContinuousBodyAndTail"
		body_strip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(body_strip)
	if front_sprite.get_parent() == null:
		front_sprite.name = "WholeAuthoredHeadAndBareNeck"
		front_sprite.centered = false
		front_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(front_sprite)
	body_material.shader = SkinShader
	body_material.set_shader_parameter("front_piece", false)
	body_strip.material = body_material
	front_material.shader = SkinShader
	front_material.set_shader_parameter("front_piece", true)
	front_sprite.material = front_material


func _read_image(path: String) -> Image:
	if not FileAccess.file_exists(path):
		issues.append("Missing perspective artwork: " + path)
		return null
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		issues.append("Cannot decode perspective artwork: " + path)
		return null
	return image


func _load_body() -> void:
	var image := _read_image(BODY_SOURCE)
	if image == null:
		return
	if image.get_width() < 315 or image.get_height() < 56:
		issues.append("Approved body reference has unexpected dimensions.")
		return
	body_texture = ImageTexture.create_from_image(image.get_region(Rect2i(66, 0, 249, 56)))
	body_strip.texture = body_texture
	body_material.set_shader_parameter("body_image", body_texture)


func _load_fronts() -> void:
	views.clear()
	if not FileAccess.file_exists(MANIFEST_PATH):
		issues.append("Missing authored perspective-front manifest: " + MANIFEST_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not parsed is Dictionary or not parsed.get("views", null) is Array:
		issues.append("Perspective manifest requires a views array.")
		return
	var ids := {}
	for source: Dictionary in parsed["views"]:
		var key := str(source.get("id", ""))
		var angle := float(source.get("angle", -1.0))
		var port: Variant = source.get("port", [])
		var muzzle: Variant = source.get("muzzle", [])
		if key.is_empty() or ids.has(key) or angle < 0.0 or angle >= TAU or not port is Array or port.size() != 2 or not muzzle is Array or muzzle.size() != 2:
			issues.append("Invalid perspective-front entry: " + key)
			continue
		var name := str(source.get("texture", ""))
		var path := name if name.begins_with("res://") else ART_DIRECTORY + name
		var image := _read_image(path)
		if image == null:
			continue
		var entry := source.duplicate(true)
		entry["port_point"] = Vector2(float(port[0]), float(port[1]))
		entry["muzzle_point"] = Vector2(float(muzzle[0]), float(muzzle[1]))
		entry["texture_resource"] = ImageTexture.create_from_image(image)
		entry["image_size"] = image.get_size()
		views.append(entry)
		ids[key] = true
	views.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["angle"]) < float(b["angle"]))
	if views.size() < 8:
		issues.append("A full directional review requires at least eight authored fronts.")


func set_pose_override(angle_rad: float, length_px: float, anchor: Vector2 = Vector2(372, 320)) -> void:
	_override = true
	_override_angle = fposmod(angle_rad, TAU)
	_override_length = maxf(length_px, 1.0)
	_override_anchor = anchor
	refresh()


func clear_pose_override() -> void:
	_override = false
	refresh()


func _sample(along: float) -> Dictionary:
	if _override:
		var axis := Vector2.from_angle(_override_angle)
		return {"position": _override_anchor - axis * (body_length - along), "tangent": axis, "normal": Vector2(-axis.y, axis.x), "width_scale": 1.0}
	return motion.sample(along)


func _nearest_view(angle: float) -> Dictionary:
	var best: Dictionary = {}
	var error := INF
	for view: Dictionary in views:
		var difference := absf(wrapf(angle - float(view["angle"]), -PI, PI))
		if difference < error:
			error = difference
			best = view
	return best


func refresh() -> void:
	if motion == null and not _override:
		return
	body_length = _override_length if _override else motion.body_length
	if body_length <= 0.0:
		return
	body_material.set_shader_parameter("plain_mode", plain_mode)
	front_material.set_shader_parameter("plain_mode", plain_mode)
	var state := _sample(body_length)
	head_position = state["position"]
	heading = state["tangent"]
	selected_view = _nearest_view(fposmod(heading.angle(), TAU))
	_rebuild_body()
	if not selected_view.is_empty():
		view_key = str(selected_view["id"])
		front_sprite.texture = selected_view["texture_resource"]
		front_sprite.position = head_position - Vector2(selected_view["port_point"])
		front_sprite.rotation = 0.0
		front_sprite.scale = Vector2.ONE
		muzzle_position = front_sprite.position + Vector2(selected_view["muzzle_point"])
	queue_redraw()


func _section(along: float, state: Dictionary, half_width: float) -> Dictionary:
	var axis: Vector2 = state["tangent"]
	var normal := Vector2(-axis.y, axis.x)
	var center: Vector2 = state["position"]
	var visibility := pow(absf(axis.x), 1.6)
	return {"along": along, "material_distance": along + 16.0, "position": center, "tangent": axis, "normal": normal, "half_width": half_width, "left": center - normal * half_width, "right": center + normal * half_width, "ventral_visibility": visibility}


func _rebuild_body() -> void:
	body_sections.clear()
	vertices.clear()
	uvs.clear()
	mesh_colors.clear()
	indices.clear()
	var steps := maxi(1, ceili(body_length / SAMPLE_STEP))
	var taper := minf(36.0, body_length * 0.6)
	# A measured source-port width may differ by a native pixel or two. Only
	# the last straight section changes width; there is no fitted neck curve.
	var port_width := clampf(float(selected_view.get("port_half_width_px", HALF_WIDTH)), HALF_WIDTH - 3.0, HALF_WIDTH + 3.0)
	for index in steps + 1:
		var along := body_length * float(index) / float(steps)
		var state := _sample(along)
		var width := HALF_WIDTH * smoothstep(0.0, taper, along)
		width = maxf(0.65, width) * float(state.get("width_scale", 1.0))
		width = lerpf(width, port_width, smoothstep(maxf(taper, body_length - 8.0), body_length, along))
		var section := _section(along, state, width)
		body_sections.append(section)
	port_section = body_sections[-1].duplicate(true)
	var final_state := {"position": Vector2(port_section["position"]) + Vector2(port_section["tangent"]) * FRONT_OVERLAP, "tangent": port_section["tangent"]}
	body_sections.append(_section(body_length + FRONT_OVERLAP, final_state, float(port_section["half_width"])))
	for index in body_sections.size():
		var section := body_sections[index]
		var normal: Vector2 = section["normal"]
		vertices.append(section["left"])
		vertices.append(section["right"])
		var material: float = section["material_distance"]
		uvs.append(Vector2(material / SOURCE_WIDTH, 0.0))
		uvs.append(Vector2(material / SOURCE_WIDTH, 1.0))
		# Quantized lower-side assignment can switch only at vertical, where the
		# ventral band is zero. Dorsal samples remain unmirrored and continuous.
		var lower_side := 1.0 if normal.y >= 0.0 else 0.0
		var color := Color(float(section["ventral_visibility"]), lower_side, 0.0, 1.0)
		mesh_colors.append(color)
		mesh_colors.append(color)
		if index > 0:
			var p := (index - 1) * 2
			indices.append_array(PackedInt32Array([p, p + 2, p + 1, p + 1, p + 2, p + 3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = mesh_colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	body_strip.mesh = mesh


func geometry_report() -> Dictionary:
	var reversed := 0
	var degenerate := 0
	var minimum_area := INF
	var finite := true
	for vertex: Vector2 in vertices:
		finite = finite and is_finite(vertex.x) and is_finite(vertex.y)
	for at in range(0, indices.size(), 3):
		var a := vertices[indices[at]]
		var b := vertices[indices[at + 1]]
		var c := vertices[indices[at + 2]]
		var twice_area := (b - a).cross(c - a)
		minimum_area = minf(minimum_area, absf(twice_area) * 0.5)
		reversed += int(twice_area < -0.00001)
		degenerate += int(absf(twice_area) <= 0.00001)
	var selected_angle := float(selected_view.get("angle", 0.0))
	return {"view": view_key, "heading": [heading.x, heading.y], "heading_radians": heading.angle(), "authored_heading_radians": selected_angle, "authored_heading_error_degrees": rad_to_deg(absf(wrapf(heading.angle() - selected_angle, -PI, PI))), "head_position": [head_position.x, head_position.y], "muzzle_position": [muzzle_position.x, muzzle_position.y], "body_length": body_length, "sections": body_sections.size(), "vertices": vertices.size(), "triangles": indices.size() / 3, "finite_vertices": finite, "reversed_triangles": reversed, "degenerate_triangles": degenerate, "minimum_triangle_area": minimum_area, "tail_count": 1, "port_half_width": port_section.get("half_width", 0.0), "front_overlap_px": FRONT_OVERLAP, "front_rotation": front_sprite.rotation, "front_scale": [front_sprite.scale.x, front_sprite.scale.y], "port_ventral_visibility": port_section.get("ventral_visibility", 0.0), "override": _override, "plain_mode": plain_mode}


func _draw() -> void:
	if not show_guides or body_sections.size() < 2:
		return
	var line := PackedVector2Array()
	for section: Dictionary in body_sections:
		line.append(section["position"])
	draw_polyline(line, Color(0.3, 0.9, 1.0, 0.8), 1.0)
	for i in range(0, body_sections.size(), 10):
		var section := body_sections[i]
		draw_line(section["left"], section["right"], Color(0.3, 0.9, 1.0, 0.5), 1.0)
	draw_line(head_position, head_position + heading * 72.0, Color(1.0, 0.8, 0.25), 1.0)
	draw_circle(head_position, 3.0, Color(1.0, 0.8, 0.25), false, 1.0)
