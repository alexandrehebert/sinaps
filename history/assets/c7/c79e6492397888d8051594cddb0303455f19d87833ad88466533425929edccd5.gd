extends Node2D
## Head and cloth share one authored directional frame and continuous socket fit.

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Loader := preload("res://presentation/food_library.gd")
const SkinShader := preload("res://presentation/snake_skin.gdshader")
const NeckShader := preload("res://presentation/snake_neck.gdshader")
const BANDANA_ART := "res://art/exports/snake-bandana-v15/"
const HEAD_ART := "res://art/exports/snake-rig-v7/"
const ANTICIPATION := 0.22
const BITE_HOLD := 0.15
const RECOVERY := 0.32
const SKULL_JOIN := 52.0
const HEAD_SCALE := 1.0
const HEAD_SEAT := 38.0
const NECK_START := 68.0
const NECK_SKIN_START := 50.0
const NECK_OVERLAP := 7.0
const SHOULDER_ADVANCE := 6.0
const NECK_HALF_WIDTH := 15.0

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
var reduced_motion := false
var show_bandana := true
var tail_join := 66.0
var body_end := 0.0
var body_socket := Vector2.ZERO
var skull_socket := Vector2(-HEAD_SEAT, 0.0)
var skull_mouth := Vector2.ZERO
var neck_tip_distance := 0.0
var neck_curve_start := 0.0
var _neck_curve_span := 0.0
var _neck_curve_p := Vector2.ZERO
var _neck_curve_m0 := Vector2.ZERO
var _neck_curve_m1 := Vector2.ZERO
var _bandana_pose: Dictionary = {}
var body_texture: Texture2D
var body_cream := Vector3.ONE
var tail_texture: Texture2D
var body_strip := MeshInstance2D.new()
var tail_strip := MeshInstance2D.new()
var head_mesh := MeshInstance2D.new()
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
	var body_image := body_texture.get_image()
	var cream_sum := Vector3.ZERO
	var cream_samples := 0
	for x in body_image.get_width():
		for y in range(35, 42):
			var color := body_image.get_pixel(x, y)
			cream_sum += Vector3(color.r, color.g, color.b)
			cream_samples += 1
	body_cream = cream_sum / float(cream_samples)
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
		_calibrate_shoulder(entry, closed.get_image(), opened.get_image())
		_calibrate_throat(entry, closed.get_image())
		entry["draw_rect"] = closed.get_image().get_used_rect().merge(opened.get_image().get_used_rect()).grow(2)
		art[key] = entry
		views.append(entry)
	if views.size() < 16:
		issues.append("Expected at least sixteen head-only directions")


func _calibrate_shoulder(entry: Dictionary, closed: Image, opened: Image) -> void:
	# The old landmark was an opaque pixel near the posterior tip. In some
	# up-right views it lay on the lower outline, leaving half the body outside
	# the skull. Seat the full-width neck inside a section that can cover it.
	var original := point(entry["socket"])
	var axis := Vector2.from_angle(float(entry["angle"]))
	var normal := Vector2(-axis.y, axis.x)
	var low := 0.0
	var high := 0.0
	# These near-overhead paintings expose the jaw farther forward than the
	# rear skull landmark. Continue the full tube to that jaw-root section.
	var degrees := rad_to_deg(float(entry["angle"]))
	var jaw_seat := smoothstep(285.0, 300.0, degrees) * (1.0 - smoothstep(307.5, 315.0, degrees))
	var minimum_advance := lerpf(SHOULDER_ADVANCE, 12.0, jaw_seat)
	var advance := minimum_advance
	for step in range(ceili(minimum_advance), 13):
		advance = float(step)
		low = INF
		high = -INF
		for sample in range(-72, 73):
			var across := float(sample) * 0.5
			var pixel := Vector2i((original + axis * advance + normal * across).floor())
			if Rect2i(Vector2i.ZERO, closed.get_size()).has_point(pixel) and minf(closed.get_pixelv(pixel).a, opened.get_pixelv(pixel).a) >= 0.9:
				low = minf(low, across)
				high = maxf(high, across)
		if high - low >= NECK_HALF_WIDTH * 2.0 + 1.0:
			break
	if not is_finite(low) or high - low < NECK_HALF_WIDTH * 2.0:
		issues.append("Skull shoulder cannot cover the neck: " + str(entry["id"]))
		return
	# Use the smallest correction that fits both edges. Centering the entire
	# tall profile cranium would pull the belly away from the painted throat.
	var shift := clampf(lerpf(0.0, high - NECK_HALF_WIDTH, jaw_seat), low + NECK_HALF_WIDTH, high - NECK_HALF_WIDTH)
	var socket := original + axis * advance + normal * shift
	entry["authored_socket"] = entry["socket"].duplicate()
	entry["shoulder_fit"] = {"original_socket": original, "advance": advance, "transverse_shift": shift, "section": Vector2(low, high)}
	entry["socket"] = [socket.x, socket.y]
	entry["local_socket"] = (socket - point(entry["anchor"])).rotated(-float(entry["angle"]))


func _calibrate_throat(entry: Dictionary, image: Image) -> void:
	# Match the exposed ventral material to the rear of this painted jaw.
	# The width and lengthwise body texture remain owned by the ribbon.
	var angle := float(entry["angle"])
	var axis := Vector2.from_angle(angle)
	var normal := Vector2(-axis.y, axis.x)
	var anchor := point(entry["anchor"])
	var cream: Array[Vector2] = []
	var cream_sum := Vector3.ZERO
	var rear := INF
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			if color.a > 0.9 and color.r > 0.35 and color.r - color.g > 0.025 and color.r - color.g < 0.25 and color.g - color.b > 0.005 and color.g - color.b < 0.25:
				var delta := Vector2(x + 0.5, y + 0.5) - anchor
				var local := Vector2(delta.dot(axis), delta.dot(normal))
				cream.append(local)
				cream_sum += Vector3(color.r, color.g, color.b)
				rear = minf(rear, local.x)
	var upper := INF
	for local in cream:
		if local.x >= rear + 2.0 and local.x <= rear + 8.0:
			upper = minf(upper, local.y)
	entry["throat_edge"] = clampf(30.0 + upper - Vector2(entry["local_socket"]).y, 32.0, 42.0) if is_finite(upper) else 36.0
	entry["throat_color"] = cream_sum / float(cream.size()) if not cream.is_empty() else Vector3.ONE


static func throat_fit_at(angle: float) -> float:
	var degrees := rad_to_deg(fposmod(angle, TAU))
	return smoothstep(285.0, 300.0, degrees) * (1.0 - smoothstep(345.0, 360.0, degrees))


func _load_bandana_views() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BANDANA_ART + "manifest.json"))
	if not parsed is Dictionary or not parsed.get("views", null) is Array:
		issues.append("Unreadable registered head/cloth manifest")
		return
	var last_angle := -1.0
	var seen := {}
	for source: Dictionary in parsed["views"]:
		var key := str(source.get("id", ""))
		var angle := float(source["angle"])
		if not art.has(key) or seen.has(key) or not is_finite(angle) or angle <= last_angle:
			issues.append("Invalid registered cloth pose: " + key)
			continue
		last_angle = angle
		seen[key] = true
		var head: Dictionary = art[key]
		var texture := _texture(str(source["image"]), BANDANA_ART)
		if texture == null:
			continue
		var anchor := point(source["anchor"])
		var bounds := texture.get_image().get_used_rect()
		if absf(angle - float(head["angle"])) > 0.00001 or anchor != point(head["anchor"]) or texture.get_size() != point(head["size"]) or not bounds.has_area():
			issues.append("Cloth must share the head canvas, pivot and angle: " + key)
			continue
		head["cloth_texture"] = texture
		# Bounds never depend on the Bandana toggle. Exposed skin keeps exactly
		# the same mesh, texture coordinates and body material phase.
		head["draw_rect"] = Rect2i(head["draw_rect"]).merge(bounds.grow(2))
		var entry := source.duplicate()
		entry["texture"] = texture
		bandana_views.append(entry)
	if bandana_views.size() != views.size():
		issues.append("Every head pose needs its registered cloth export")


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
	body_socket = head_position + skull_socket.rotated(heading.angle())
	neck_tip_distance = head_distance + skull_socket.x + NECK_OVERLAP
	_reaction()
	# Keep the tail material origin and garment independent of the selected skull.
	body_end = head_distance - SKULL_JOIN
	tail_join = minf(66.0, (motion.initial_length + head_lead - SKULL_JOIN) * 0.72)
	_prepare_neck_curve()
	_build_body()
	_build_face(primary, neighbor, blend)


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
	if neighbor.is_empty():
		neighbor = entry
	var pose := "open_texture" if jaw_open else "closed_texture"
	head_mesh.texture = entry[pose]
	var bounds: Rect2i = entry["draw_rect"]
	var primary_to_pose := _head_paint_transform(entry)
	# The socket/muzzle fit interpolates continuously, but the painting uses
	# one authored direction. Alpha-crossfading different painted eyes and
	# scales made intermediate heads muddy and doubled their outlines.
	neck_material.set_shader_parameter("view_blend", 0.0)
	neck_material.set_shader_parameter("source_pose_origin", primary_to_pose.origin - skull_socket)
	neck_material.set_shader_parameter("source_pose_x", primary_to_pose.x)
	neck_material.set_shader_parameter("source_pose_y", primary_to_pose.y)
	neck_material.set_shader_parameter("cloth_image", entry["cloth_texture"])
	neck_material.set_shader_parameter("neighbor_cloth_image", neighbor["cloth_texture"])
	neck_material.set_shader_parameter("show_bandana", show_bandana)
	var throat_fit := throat_fit_at(heading.angle())
	var rear_join := smoothstep(0.55, 0.95, -heading.y) * (1.0 - throat_fit)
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
	var to_source := to_world.affine_inverse()
	var material: ShaderMaterial = body_strip.material
	material.set_shader_parameter("shoulder_clip", true)
	material.set_shader_parameter("shoulder_image", entry[pose])
	material.set_shader_parameter("shoulder_origin", to_source.origin)
	material.set_shader_parameter("shoulder_x", to_source.x)
	material.set_shader_parameter("shoulder_y", to_source.y)
	material.set_shader_parameter("shoulder_socket", (to_world * point(entry["authored_socket"])).lerp(body_socket, throat_fit))
	material.set_shader_parameter("shoulder_axis", heading)
	material.set_shader_parameter("throat_fit", throat_fit)
	material.set_shader_parameter("throat_edge", lerpf(float(entry["throat_edge"]), float(neighbor["throat_edge"]), blend))
	var throat_color: Vector3 = Vector3(entry["throat_color"]).lerp(neighbor["throat_color"], blend)
	material.set_shader_parameter("throat_tint", throat_color / body_cream)
	neck_material.set_shader_parameter("rim_head_image", entry[pose])
	_update_throat_rim(material, throat_fit)
	head_mesh.mesh = _build_head(entry, bounds, to_world)
	_bandana_pose = {
		"anchor": head_position,
		"angle": fposmod(heading.angle(), TAU),
		"primary": entry["id"],
		"neighbor": neighbor["id"],
		"blend": 0.0,
		"artwork_blend": 0.0,
		"geometry_blend": blend,
		"frame_mode": "authored",
		"visible": show_bandana,
		"shared_canvas": point(entry["size"]),
		"source_to_world": to_world,
	}


func _update_throat_rim(material: ShaderMaterial, amount: float) -> void:
	# Only an internal dark skull edge may yield to the body beneath it. Send
	# the actual final triangles, so curved/short bodies use their true coverage.
	neck_material.set_shader_parameter("throat_fit", amount)
	neck_material.set_shader_parameter("throat_edge", material.get_shader_parameter("throat_edge"))
	neck_material.set_shader_parameter("throat_tint", material.get_shader_parameter("throat_tint"))
	var clip: Vector2 = material.get_shader_parameter("shoulder_socket")
	neck_material.set_shader_parameter("rim_clip_x", (clip - body_socket).dot(heading))
	if amount <= 0.0:
		neck_material.set_shader_parameter("rim_body_count", 0)
		return
	var arrays: Array = body_strip.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var first := maxi(0, vertices.size() - 48)
	var samples := PackedVector4Array()
	var fits := PackedVector2Array()
	for index in range(first, vertices.size()):
		var local := (Vector2(vertices[index].x, vertices[index].y) - body_socket).rotated(-heading.angle())
		samples.append(Vector4(local.x, local.y, uvs[index].x, uvs[index].y))
		fits.append(Vector2(colors[index].a, colors[index].b))
	neck_material.set_shader_parameter("rim_body_count", samples.size())
	samples.resize(48)
	fits.resize(48)
	neck_material.set_shader_parameter("rim_body_vertex", samples)
	neck_material.set_shader_parameter("rim_body_fit", fits)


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


func _prepare_neck_curve() -> void:
	# Keep the held tail/body join on its original rail. Choose a continuous
	# entrance-safe handle analytically rather than switching among candidates.
	neck_curve_start = maxf(tail_join, head_distance - NECK_START)
	_neck_curve_span = head_distance + skull_socket.x - neck_curve_start
	var rail := motion.sample(neck_curve_start)
	_neck_curve_p = rail["position"]
	var entrance: Vector2 = rail["tangent"]
	_neck_curve_m1 = heading * _neck_curve_span
	# k(0) = |u0 x (6*delta - 2*m1)| / length0^2. Stay below
	# the opaque section's bend limit so its entrance retains the full width.
	var delta := body_socket - _neck_curve_p
	var safe_curvature := 0.045 / maxf(1.0, float(rail["width_scale"]))
	var minimum := sqrt(absf(entrance.cross(delta * 6.0 - _neck_curve_m1 * 2.0)) / safe_curvature)
	_neck_curve_m0 = entrance * maxf(_neck_curve_span, minimum)


func _neck_path(along: float) -> Dictionary:
	var state := motion.sample(along)
	var start := neck_curve_start
	var socket_distance := head_distance + skull_socket.x
	var span := socket_distance - start
	var weight := smoothstep(head_distance - NECK_SKIN_START, socket_distance, along)
	var tangent: Vector2 = state["tangent"]
	var curvature := 0.0
	var signed_curvature := 0.0
	if along >= socket_distance:
		state["position"] = body_socket + heading * (along - socket_distance)
		tangent = heading
	elif along > start:
		var p := _neck_curve_p
		var m0 := _neck_curve_m0
		var m1 := _neck_curve_m1
		var t := (along - start) / span
		var t2 := t * t
		var t3 := t2 * t
		state["position"] = (2.0 * t3 - 3.0 * t2 + 1.0) * p + (t3 - 2.0 * t2 + t) * m0 + (-2.0 * t3 + 3.0 * t2) * body_socket + (t3 - t2) * m1
		# Orient width sections from the nominal bend curve. Their projected
		# center may shift outward when the inside of the bend compresses.
		var derivative := (6.0 * t2 - 6.0 * t) * p + (3.0 * t2 - 4.0 * t + 1.0) * m0 + (-6.0 * t2 + 6.0 * t) * body_socket + (3.0 * t2 - 2.0 * t) * m1
		var acceleration := (12.0 * t - 6.0) * p + (6.0 * t - 4.0) * m0 + (-12.0 * t + 6.0) * body_socket + (6.0 * t - 2.0) * m1
		tangent = derivative.normalized()
		signed_curvature = derivative.cross(acceleration) / maxf(0.00001, pow(derivative.length(), 3.0))
		curvature = absf(signed_curvature)
	state["tangent"] = tangent
	state["normal"] = Vector2(-tangent.y, tangent.x)
	# Carry the same neck blend to the skin material. Profile calibration can
	# meet the throat without moving longitudinal UVs or the body silhouette.
	state["neck_blend"] = weight
	# Compress the inside of a tight bend while keeping the outside bulk.
	# Symmetric shrinking made a thin stalk. The nominal curve and source UVs
	# stay fixed; the projected section moves outward by half the compression.
	var base_width: float = state["width_scale"]
	var inner_ratio := minf(1.0, 0.9 / maxf(0.00001, curvature * 18.0 * base_width))
	var bend_scale := (1.0 + inner_ratio) * 0.5
	state["width_scale"] = base_width * bend_scale
	state["normal_offset"] = signf(signed_curvature) * 18.0 * base_width * (inner_ratio - 1.0) * 0.5
	state["bend_scale"] = bend_scale
	state["inner_ratio"] = inner_ratio
	state["curvature"] = curvature
	# The overlap alone tapers into the covered skull port. Exposed straight
	# skin stays full width; tight bends may compress within their radius.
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
		var center: Vector2 = Vector2(section["position"]) + normal * float(section.get("normal_offset", 0.0))
		var u := along / tail_join * 66.0 / 74.0 if tail else (along - tail_join) / EastArt.BODY_WIDTH
		var ventral_start := maxf(tail_join, head_distance - NECK_START)
		var ventral_end := maxf(tail_join + NECK_START - NECK_SKIN_START, head_distance - NECK_SKIN_START)
		var ventral_fit := smoothstep(ventral_start, ventral_end, along) if not tail else 0.0
		for row in [0.0, 56.0]:
			var position: Vector2 = center + normal * (float(row) - 30.0) * float(section["width_scale"])
			vertices.append(Vector3(position.x, position.y, 0))
			uvs.append(Vector2(u, row / 56.0))
			colors.append(Color(clampf(profile_row(float(row) - 30.0, tangent) / 64.0, 0.0, 1.0), dorsal_visibility(tangent), float(section["neck_blend"]), ventral_fit))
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
	var key := str(face_view_at(angle).get("id", ""))
	for entry: Dictionary in bandana_views:
		if entry["id"] == key:
			return entry
	return {}


func bandana_pose_report() -> Dictionary:
	return _bandana_pose.duplicate()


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
