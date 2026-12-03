extends SceneTree
## Regressions for the user's turn glitches: compare rendered meshes on both
## sides of an infinitesimal head-view change, and expose the skin without cloth.

const Scene := preload("res://presentation/snake_review.tscn")
const Rig := preload("res://presentation/snake_rig.gd")
var failures := PackedStringArray()
var boundary_states := 0
var visibility_states := 0
var largest_registration_error := 0.0
var largest_socket_step := 0.0
var largest_anchor_step := 0.0
var join_states := 0
var head_lock_states := 0
var recomposed_pixels := 0
var largest_recomposition_byte := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	_check(scene.ready_for_motion and scene.issues.is_empty(), "skin and cloth review assets load")
	if scene.ready_for_motion:
		_check_bare_art(scene.rig)
		_check_bandana_art(scene.rig)
		_check_boundaries(scene)
		_check_visibility(scene)
		_check_skin_join(scene)
		_check_head_lock(scene)
		_check_growth(scene)
		_check_pause_stop_reduced(scene)
	scene.queue_free()
	if failures.is_empty():
		print("PASS shared head/cloth master · %d curved/feeding/short-body states; one source canvas, pose pair, transform and assembled renderer" % head_lock_states)
		print("PASS split-master reconstruction · %d RGBA pixels, maximum error %d byte; original bare heads plus registered cloth" % [recomposed_pixels, largest_recomposition_byte])
		print("PASS continuous snake skin and cloth · %d view-boundary states, %d naked/dressed states, %d shared skin joins; largest registered-point error/socket step %.5f/%.5f px; held material, continuous cloth anchor (max step %.5f px), pause and stopped meshes" % [boundary_states, visibility_states, join_states, largest_registration_error, largest_socket_step, largest_anchor_step])
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _assembled_meshes(rig: Node2D) -> Array[MeshInstance2D]:
	return [rig.head_mesh]


func _check_bare_art(rig: Node2D) -> void:
	for entry: Dictionary in rig.views:
		var key: String = entry["id"]
		var anchor := Rig.point(entry["anchor"])
		var heading := Vector2.from_angle(float(entry["angle"]))
		var socket := Rig.point(entry.get("authored_socket", entry["socket"]))
		for field in ["closed_texture", "open_texture"]:
			var image: Image = entry[field].get_image()
			var rear_pixels := 0
			var garment_pixels := 0
			for y in image.get_height():
				for x in image.get_width():
					var pixel := Vector2(x + 0.5, y + 0.5)
					var paint := image.get_pixel(x, y)
					if paint.a < 0.55:
						continue
					# This includes the curved rear cranium around the seat.
					# A painted neck stub would extend farther than this allowance.
					rear_pixels += int((pixel - socket).dot(heading) < -18.0)
					var behind_face := (pixel - anchor).dot(heading) < -8.0
					# Open-jaw sprites may contain warm mouth paint.
					if field == "closed_texture" and behind_face:
						garment_pixels += int(paint.a > 0.8 and paint.b > 0.08 and paint.g <= paint.b * 2.0 and paint.r > 0.35 and paint.r > paint.g * 1.4 and paint.r > paint.b * 1.3)
			_check(rear_pixels == 0, "the head texture ends at the cranium and has no neck stub · " + key)
			_check(garment_pixels == 0, "the bare skull has no coral garment paint · " + key)


func _snapshot(meshes: Array[MeshInstance2D]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node: MeshInstance2D in meshes:
		_check(node.mesh != null and node.mesh.get_surface_count() == 1, "the assembled head and cloth share one actual mesh surface")
		if node.mesh == null:
			continue
		var arrays: Array = node.mesh.surface_get_arrays(0)
		result.append({"vertices": arrays[Mesh.ARRAY_VERTEX], "uv": arrays[Mesh.ARRAY_TEX_UV], "colors": arrays[Mesh.ARRAY_COLOR], "indices": arrays[Mesh.ARRAY_INDEX], "texture": node.texture})
	return result


func _registered_mesh_point(rig: Node2D, source: Vector2) -> Vector2:
	var arrays: Array = rig.head_mesh.mesh.surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var entry: Dictionary = rig.art[rig.view_key]
	var uv := source / Rig.point(entry["size"])
	# The shared head/cloth surface is one affine quad. Measure actual GPU
	# vertices at a cloth source pixel, rather than trusting a reported pivot.
	var horizontal := (uv.x - uvs[0].x) / (uvs[1].x - uvs[0].x)
	var vertical := (uv.y - uvs[0].y) / (uvs[2].y - uvs[0].y)
	var at := vertices[0] + (vertices[1] - vertices[0]) * horizontal + (vertices[2] - vertices[0]) * vertical
	return Vector2(at.x, at.y)


func _key_at_time(scene: Node2D, time: float) -> String:
	var distance: float = scene.motion.initial_length + minf(scene.motion.maximum_travel, time * scene.motion.speed)
	var front: Dictionary = scene.motion.sample_rail(distance)
	var lead := maxf(0.0, Rig.SKULL_JOIN + 12.0 - scene.motion.initial_length)
	var seat: Vector2 = scene.motion.sample_rail(distance + lead - Rig.HEAD_SEAT)["position"]
	var heading: Vector2 = (Vector2(front["position"]) + Vector2(front["tangent"]) * lead - seat).normalized()
	return str(scene.rig.face_view_at(heading.angle())["id"])


func _boundaries(scene: Node2D) -> Array[float]:
	var result: Array[float] = []
	var last := _key_at_time(scene, 0.0)
	var duration: float = scene.motion.maximum_travel / scene.motion.speed
	for index in range(1, ceili(duration / 0.01) + 1):
		var time := minf(index * 0.01, duration)
		var key := _key_at_time(scene, time)
		if key == last:
			continue
		var low := maxf(0.0, time - 0.01)
		var high := time
		for iteration in 22:
			var mid := (low + high) * 0.5
			if _key_at_time(scene, mid) == last:
				low = mid
			else:
				high = mid
		result.append((low + high) * 0.5)
		last = key
	return result


func _check_boundaries(scene: Node2D) -> void:
	scene.set_feeding(false)
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		for route in 3:
			scene.select_route(route)
			for time: float in _boundaries(scene):
				scene.seek_motion(time - 0.000002)
				_check_shared_pose(scene.rig)
				var socket: Vector2 = scene.rig.body_socket
				var anchor: Vector2 = scene.rig.bandana_pose_report()["anchor"]
				var cut: float = scene.rig.body_end
				var body := _section_uv(scene.rig, scene.rig.body_strip.mesh, cut, scene.rig.tail_join, INF)
				var view: String = scene.rig.view_key
				scene.seek_motion(time + 0.000002)
				_check(scene.rig.view_key != view, "the regression crosses an actual authored head-view boundary")
				_check_shared_pose(scene.rig)
				var socket_step := socket.distance_to(scene.rig.body_socket)
				var anchor_step := anchor.distance_to(scene.rig.bandana_pose_report()["anchor"])
				largest_anchor_step = maxf(largest_anchor_step, anchor_step)
				largest_socket_step = maxf(largest_socket_step, socket_step)
				_check(anchor_step < 0.02, "the shared presentation anchor moves continuously through view switches")
				_check(socket_step < 0.02 and absf(scene.rig.body_end - cut) < 0.001, "the skin join does not jump with the authored head view")
				var body_after := _section_uv(scene.rig, scene.rig.body_strip.mesh, scene.rig.body_end, scene.rig.tail_join, INF)
				_check(not body.is_empty() and not body_after.is_empty() and Vector2(body["uv"]).distance_to(body_after["uv"]) < 0.00001, "view switches keep the exposed body material phase unchanged")
				boundary_states += 2


func _skin_snapshot(rig: Node2D) -> Array:
	var result: Array = []
	for node: MeshInstance2D in [rig.tail_strip, rig.body_strip, rig.head_mesh]:
		var arrays: Array = node.mesh.surface_get_arrays(0)
		result.append([arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_TEX_UV], arrays[Mesh.ARRAY_COLOR], arrays[Mesh.ARRAY_INDEX], node.texture])
	return result


func _check_visibility(scene: Node2D) -> void:
	scene.set_feeding(false)
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		for route in 3:
			scene.select_route(route)
			var duration: float = scene.motion.maximum_travel / scene.motion.speed
			for index in 17:
				scene.seek_motion(duration * index / 16.0)
				scene.set_bandana(true)
				_check(scene.rig.neck_material.get_shader_parameter("show_bandana") == true, "bandana on enables the cloth sampler in the assembled pose")
				var before := _skin_snapshot(scene.rig)
				var report: Dictionary = scene.motion.report()
				scene.set_bandana(false)
				_check(before == _skin_snapshot(scene.rig), "removing cloth preserves every skin vertex, UV, color, triangle and head painting")
				_check(report == scene.motion.report(), "bandana visibility does not change movement or events")
				_check(scene.rig.neck_material.get_shader_parameter("show_bandana") == false, "bandana off disables cloth without replacing the bare head")
				scene.set_bandana(true)
				_check(before == _skin_snapshot(scene.rig), "restoring cloth cannot restore a different or covered skin rig")
				visibility_states += 2


func _check_bandana_art(rig: Node2D) -> void:
	var views: Array = rig.bandana_views
	_check(views.size() == 32 and views.size() == rig.views.size(), "all 32 head directions have a matching cloth export")
	var seen := {}
	for entry: Dictionary in views:
		var key: String = entry["id"]
		_check(rig.art.has(key) and not seen.has(key), "cloth and head share unique pose ids · " + key)
		seen[key] = true
		if not rig.art.has(key):
			continue
		var head: Dictionary = rig.art[key]
		var picture: Texture2D = entry["texture"]
		var anchor := Rig.point(entry["anchor"])
		var image := picture.get_image()
		_check(is_equal_approx(float(entry["angle"]), float(head["angle"])), "cloth uses its head's authored direction · " + key)
		_check(anchor == Rig.point(head["anchor"]) and Vector2(image.get_size()) == Rig.point(head["size"]), "split exports retain one canvas and pivot · " + key)
		_check(image.get_used_rect().has_area(), "registered cloth contains visible artwork · " + key)
		_check(Rect2i(head["draw_rect"]).encloses(image.get_used_rect()), "the assembled draw bounds include every cloth pixel · " + key)
		_check(image.get_pixel(0, 0).a == 0.0 and image.get_pixel(image.get_width() - 1, image.get_height() - 1).a == 0.0, "cloth canvases retain transparent padding · " + key)
		_check_master_recomposition(head, entry, image)


func _check_master_recomposition(head: Dictionary, cloth_entry: Dictionary, cloth: Image) -> void:
	var key: String = cloth_entry["id"]
	var master_file := Rig.BANDANA_ART + str(cloth_entry.get("master", ""))
	_check(FileAccess.file_exists(master_file), "registered assembled master exists · " + key)
	if not FileAccess.file_exists(master_file):
		return
	var master := Image.new()
	_check(master.load_png_from_buffer(FileAccess.get_file_as_bytes(master_file)) == OK, "assembled master PNG decodes · " + key)
	var skin: Image = head["closed_texture"].get_image()
	_check(master.get_size() == skin.get_size(), "master and split exports share one canvas · " + key)
	if master.get_size() != skin.get_size():
		return
	var changed := 0
	for y in skin.get_height():
		for x in skin.get_width():
			var under := skin.get_pixel(x, y)
			var over := cloth.get_pixel(x, y)
			var alpha := over.a + under.a * (1.0 - over.a)
			# A zero-alpha source leaves the destination's hidden RGB bytes
			# unchanged, matching PNG layer composition without inventing color.
			var expected := under
			if alpha > 0.0:
				var factor := under.a * (1.0 - over.a)
				expected = Color((over.r * over.a + under.r * factor) / alpha,
					(over.g * over.a + under.g * factor) / alpha,
					(over.b * over.a + under.b * factor) / alpha, alpha)
			var actual := master.get_pixel(x, y)
			var error := maxi(maxi(absi(actual.r8 - expected.r8), absi(actual.g8 - expected.g8)), maxi(absi(actual.b8 - expected.b8), absi(actual.a8 - expected.a8)))
			largest_recomposition_byte = maxi(largest_recomposition_byte, error)
			changed += int(error > 1)
			recomposed_pixels += 1
	_check(changed == 0, "split head and cloth reproduce the dressed master within one RGBA byte · %s (%d mismatches)" % [key, changed])


func _check_skin_join(scene: Node2D) -> void:
	scene.set_feeding(false)
	scene.set_length(3)
	for route in 3:
		scene.select_route(route)
		var duration: float = scene.motion.maximum_travel / scene.motion.speed
		for index in 61:
			scene.seek_motion(duration * index / 60.0)
			var rig: Node2D = scene.rig
			var pose: Dictionary = rig.head_pose_report()
			var socket: Vector2 = pose["socket"]
			var tip: Vector2 = pose["neck_tip"]
			var socket_distance: float = pose["neck_tip_distance"] - Rig.NECK_OVERLAP
			for behind in [0.0, 2.0, 6.0, 10.0]:
				var along := socket_distance - float(behind)
				var neck: Dictionary = rig._neck_path(along)
				var neck_width: float = neck["width_scale"]
				var body_width: float = scene.motion.sample(along)["width_scale"]
				_check(neck_width > 0.0 and neck_width <= body_width + 0.00001, "neck bend fitting cannot expand or invert the projected skin")
				if behind == 0.0 or float(neck.get("curvature", 0.0)) < 0.00001:
					_check(is_equal_approx(neck_width, body_width), "straight neck skin and the covered skull port retain the body width")
			# Bends may compress their projected width to avoid inside-out skin,
			# but the held tail/body join must keep the original rail and section.
			var held: Dictionary = rig._neck_path(rig.tail_join)
			var rail: Dictionary = scene.motion.sample(rig.tail_join)
			_check(Vector2(held["position"]).distance_to(rail["position"]) < 0.001 and is_equal_approx(float(held["width_scale"]), float(rail["width_scale"])), "neck fitting leaves the held tail/body section fixed at its original width")
			var overlap := (tip - socket).dot(rig.heading)
			_check(overlap > 0.0 and overlap < 16.0, "the continuous ribbon extends into the skull by a bounded distance")
			_check(absf((tip - socket).cross(rig.heading)) < 1.0, "the body ribbon is centered on the head socket")
			var body := _section_uv(rig, rig.body_strip.mesh, rig.body_end, rig.tail_join, INF)
			_check(not body.is_empty(), "the neck material begins on the continuous body mesh")
			if not body.is_empty():
				var body_uv: Vector2 = body["uv"]
				var body_along: float = body_uv.x * Rig.EastArt.BODY_WIDTH + rig.tail_join
				_check(absf(rig.body_end - body_along) < 0.001, "the continuous neck keeps the body texture phase")
				_check(Color(body["color"]).b < 0.001, "neck profile calibration does not reach the body behind the join")
			var at_socket := _section_uv(rig, rig.body_strip.mesh, socket_distance, rig.tail_join, INF)
			_check(not at_socket.is_empty() and Color(at_socket.get("color", Color.BLACK)).b > 0.999, "the actual neck material reaches the throat profile at the skull socket")
			join_states += 1


func _section_uv(rig: Node2D, mesh: ArrayMesh, desired: float, start: float, end: float) -> Dictionary:
	var arrays: Array = mesh.surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var index := 0
	for section: Dictionary in rig.sections:
		var along: float = section["along"]
		if along < start or along > end:
			continue
		if absf(along - desired) < 0.001:
			var point: Vector3 = vertices[index * 2].lerp(vertices[index * 2 + 1], 30.0 / 56.0)
			var color: Color = colors[index * 2].lerp(colors[index * 2 + 1], 30.0 / 56.0)
			return {"uv": uvs[index * 2], "position": point, "color": color}
		index += 1
	return {}


func _check_head_lock(scene: Node2D) -> void:
	for feeding in [false, true]:
		scene.set_feeding(feeding)
		for count in [1, 2, 3, 6]:
			scene.set_length(count)
			for route in 3:
				scene.select_route(route)
				var duration: float = scene.motion.duration
				for index in 81:
					scene.seek_motion(duration * float(index) / 80.0)
					_check_shared_pose(scene.rig)
					head_lock_states += 1


func _check_shared_pose(rig: Node2D) -> void:
	var report: Dictionary = rig.bandana_pose_report()
	var primary: Dictionary = rig.art[rig.view_key]
	var neighbor: Dictionary = rig.art[str(report["neighbor"])]
	_check(report["primary"] == rig.view_key and Vector2(report["anchor"]).distance_to(rig.head_position) < 0.001,
		"cloth uses the head's selected pose and presentation anchor")
	_check(Vector2.from_angle(float(report["angle"])).distance_to(rig.heading) < 0.0001, "cloth has no independent rotation")
	_check(rig.neck_material.get_shader_parameter("cloth_image") == primary["cloth_texture"] and rig.neck_material.get_shader_parameter("neighbor_cloth_image") == neighbor["cloth_texture"],
		"both cloth samplers use the same pose pair as the head")
	_check(is_equal_approx(float(report["blend"]), float(rig.neck_material.get_shader_parameter("view_blend"))), "head and cloth have one assembled-pose blend")
	_check(report["frame_mode"] == "authored" and is_zero_approx(float(report["artwork_blend"])) and is_zero_approx(float(rig.neck_material.get_shader_parameter("view_blend"))),
		"runtime displays one authored head/cloth frame; painted features are never alpha-crossfaded")
	_check(float(report["geometry_blend"]) >= 0.0 and float(report["geometry_blend"]) <= 0.5, "socket/muzzle geometry keeps its continuous fit independently of artwork selection")
	_check(rig.bandana_view_at(rig.heading.angle())["id"] == rig.view_key, "cloth selection cannot lag the head at a turn")
	var mesh_nodes := 0
	for child in rig.get_children():
		mesh_nodes += int(child is MeshInstance2D)
	_check(mesh_nodes == 3, "tail, body and assembled head draw once; no independent collar renderer")
	var cloth: Texture2D = primary["cloth_texture"]
	var bounds := cloth.get_image().get_used_rect()
	for source in [Vector2(bounds.position), Vector2(bounds.end), Vector2(bounds.get_center())]:
		var measured := _registered_mesh_point(rig, source)
		var expected: Vector2 = rig.map_head_point(source, primary)
		var error := measured.distance_to(expected)
		largest_registration_error = maxf(largest_registration_error, error)
		_check(error < 0.001, "cloth source pixels share the actual head mesh transform")


func _check_growth(scene: Node2D) -> void:
	scene.set_feeding(true)
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		scene.select_route(0)
		var meal: Dictionary = scene.motion.foods[0]
		var contact: float = (float(meal["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
		scene.seek_motion(contact + 10.0 / scene.motion.speed)
		var before := _section_uv(scene.rig, scene.rig.body_strip.mesh, scene.rig.tail_join, scene.rig.tail_join, INF)
		var held_tail: float = scene.motion.tail_distance
		var join: float = scene.rig.tail_join
		scene.seek_motion(contact + 38.0 / scene.motion.speed)
		var after := _section_uv(scene.rig, scene.rig.body_strip.mesh, scene.rig.tail_join, scene.rig.tail_join, INF)
		_check(not before.is_empty() and not after.is_empty(), "growth material samples exist in the actual body mesh")
		_check(before == after and absf(held_tail - scene.motion.tail_distance) < 0.00001 and absf(join - scene.rig.tail_join) < 0.00001, "existing skin remains anchored while the neck reveals growth")


func _check_pause_stop_reduced(scene: Node2D) -> void:
	scene.set_length(3)
	scene.select_route(0)
	scene.seek_motion(2.5)
	scene.set_motion_paused(true)
	var skin := _skin_snapshot(scene.rig)
	var cloth := _snapshot(_assembled_meshes(scene.rig))
	var state: Dictionary = scene.motion.report()
	scene.advance_motion(4.0)
	_check(skin == _skin_snapshot(scene.rig) and cloth == _snapshot(_assembled_meshes(scene.rig)) and state == scene.motion.report(), "pause freezes actual skin and the complete cloth mesh")
	scene.set_motion_paused(false)
	var stopped: float = scene.motion.maximum_travel / scene.motion.speed
	scene.seek_motion(stopped + 0.2)
	cloth = _snapshot(_assembled_meshes(scene.rig))
	skin = _skin_snapshot(scene.rig)
	scene.seek_motion(stopped + 1.8)
	_check(skin == _skin_snapshot(scene.rig) and cloth == _snapshot(_assembled_meshes(scene.rig)), "stopped cloth and skin retain identical geometry")
	scene.seek_motion(2.5)
	var before := _skin_snapshot(scene.rig)
	scene.set_reduced_motion(true)
	_check(before == _skin_snapshot(scene.rig), "reduced motion preserves the registered head/cloth geometry")
	scene.set_reduced_motion(false)
