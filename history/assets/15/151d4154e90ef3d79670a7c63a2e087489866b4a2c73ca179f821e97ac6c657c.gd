extends SceneTree
## Regressions for the user's turn glitches: compare rendered meshes on both
## sides of an infinitesimal head-view change, and expose the skin without cloth.

const Scene := preload("res://presentation/snake_review.tscn")
const Rig := preload("res://presentation/snake_rig.gd")
var failures := PackedStringArray()
var boundary_states := 0
var visibility_states := 0
var largest_cloth_step := 0.0
var largest_socket_step := 0.0
var join_states := 0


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
		_check_boundaries(scene)
		_check_visibility(scene)
		_check_skin_join(scene)
		_check_growth(scene)
		_check_pause_stop_reduced(scene)
	scene.queue_free()
	if failures.is_empty():
		print("PASS continuous snake skin and cloth · %d view-boundary states, %d naked/dressed states, %d shared skin joins; largest cloth/socket step %.5f/%.5f px; held material, shared roots, pause and stopped meshes" % [boundary_states, visibility_states, join_states, largest_cloth_step, largest_socket_step])
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _cloth_meshes(rig: Node2D) -> Array[MeshInstance2D]:
	var result: Array[MeshInstance2D] = []
	var queue: Array[Node] = [rig]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		for child: Node in node.get_children():
			queue.append(child)
		if node is MeshInstance2D and node not in [rig.body_strip, rig.tail_strip, rig.head_mesh]:
			result.append(node)
	return result


func _check_bare_art(rig: Node2D) -> void:
	for key: String in Rig.ORDER:
		var entry: Dictionary = rig.art[key]
		var anchor := Rig.point(entry["anchor"])
		var heading := Rig.point(entry["heading"])
		var mouth: Image = entry["mouth_mask_texture"].get_image()
		for field in ["closed_texture", "open_texture"]:
			var image: Image = entry[field].get_image()
			var garment_pixels := 0
			for y in image.get_height():
				for x in image.get_width():
					var along := (Vector2(x + 0.5, y + 0.5) - anchor).dot(heading)
					if along >= -8.0 or along < -46.0 or mouth.get_pixel(x, y).r > 0.5:
						continue
					var paint := image.get_pixel(x, y)
					# The full approved skull includes amber eye shading. Gold has
					# substantially more green than blue; coral fabric does not.
					garment_pixels += int(paint.a > 0.8 and paint.b > 0.08 and paint.g <= paint.b * 2.0 and paint.r > 0.35 and paint.r > paint.g * 1.4 and paint.r > paint.b * 1.3)
			_check(garment_pixels == 0, "the bare head has no coral garment paint behind the face · " + key + " · " + field)


func _snapshot(meshes: Array[MeshInstance2D]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node: MeshInstance2D in meshes:
		_check(node.mesh != null and node.mesh.get_surface_count() == 1, "each cloth layer has one actual mesh surface")
		if node.mesh == null:
			continue
		var arrays: Array = node.mesh.surface_get_arrays(0)
		result.append({"vertices": arrays[Mesh.ARRAY_VERTEX], "uv": arrays[Mesh.ARRAY_TEX_UV], "colors": arrays[Mesh.ARRAY_COLOR], "indices": arrays[Mesh.ARRAY_INDEX], "texture": node.texture})
	return result


func _largest_step(before: Array[Dictionary], after: Array[Dictionary]) -> float:
	_check(before.size() == after.size(), "cloth layer count is independent of head view")
	if before.size() != after.size():
		return INF
	var largest := 0.0
	for layer in before.size():
		var a: PackedVector3Array = before[layer]["vertices"]
		var b: PackedVector3Array = after[layer]["vertices"]
		_check(a.size() == b.size(), "canonical cloth topology is independent of head view")
		_check(before[layer]["uv"] == after[layer]["uv"] and before[layer]["texture"] == after[layer]["texture"], "view changes cannot swap cloth artwork or material coordinates")
		if a.size() != b.size():
			return INF
		for index in a.size():
			_check(a[index].is_finite() and b[index].is_finite(), "actual cloth vertices are finite")
			largest = maxf(largest, a[index].distance_to(b[index]))
	return largest


func _key_at_time(scene: Node2D, time: float) -> String:
	var distance: float = scene.motion.initial_length + minf(scene.motion.maximum_travel, time * scene.motion.speed)
	var front: Dictionary = scene.motion.sample_rail(distance)
	var lead := maxf(0.0, Rig.SKULL_JOIN + 12.0 - scene.motion.initial_length)
	var seat: Vector2 = scene.motion.sample_rail(distance + lead - Rig.HEAD_SEAT)["position"]
	var heading: Vector2 = (Vector2(front["position"]) + Vector2(front["tangent"]) * lead - seat).normalized()
	return Rig.ORDER[posmod(roundi(heading.angle() / (PI / 4.0)), 8)]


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
				var meshes := _cloth_meshes(scene.rig)
				_check(meshes.size() == 3, "the collar and exactly two cloth tips are separate continuous layers")
				var before := _snapshot(meshes)
				var socket: Vector2 = scene.rig.body_socket
				var body_uv: PackedVector2Array = scene.rig.body_strip.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
				var cut: float = scene.rig.body_end
				var view: String = scene.rig.view_key
				scene.seek_motion(time + 0.000002)
				_check(scene.rig.view_key != view, "the regression crosses an actual authored head-view boundary")
				var step := _largest_step(before, _snapshot(_cloth_meshes(scene.rig)))
				var socket_step := socket.distance_to(scene.rig.body_socket)
				largest_cloth_step = maxf(largest_cloth_step, step)
				largest_socket_step = maxf(largest_socket_step, socket_step)
				_check(step < 0.02, "bandana geometry is continuous through view switches; measured %.5f px" % step)
				_check(socket_step < 0.02 and absf(scene.rig.body_end - cut) < 0.001, "the skin join does not jump with the authored head view")
				_check(body_uv == scene.rig.body_strip.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV], "view switches keep the actual body UV coordinates unchanged")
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
				_check_roots(scene.rig)
				var before := _skin_snapshot(scene.rig)
				var report: Dictionary = scene.motion.report()
				scene.set_bandana(false)
				_check(before == _skin_snapshot(scene.rig), "removing the bandana preserves every skin vertex, UV, color, triangle and head painting")
				_check(report == scene.motion.report(), "bandana visibility does not change movement or events")
				for node: MeshInstance2D in _cloth_meshes(scene.rig):
					_check(not node.is_visible_in_tree(), "bandana off hides collar and both tips")
				scene.set_bandana(true)
				_check(before == _skin_snapshot(scene.rig), "restoring cloth cannot restore a different or covered skin rig")
				visibility_states += 2


func _point_in_mesh(node: MeshInstance2D, target: Vector2) -> Vector3:
	var arrays: Array = node.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for index in range(0, indices.size(), 3):
		var a: int = indices[index]
		var b: int = indices[index + 1]
		var c: int = indices[index + 2]
		var first := uvs[b] - uvs[a]
		var second := uvs[c] - uvs[a]
		var delta := target - uvs[a]
		var determinant := first.cross(second)
		if absf(determinant) < 0.0000001:
			continue
		var wb := delta.cross(second) / determinant
		var wc := first.cross(delta) / determinant
		var wa := 1.0 - wb - wc
		if minf(wa, minf(wb, wc)) >= -0.0001:
			return vertices[a] * wa + vertices[b] * wb + vertices[c] * wc
	return Vector3(INF, INF, INF)


func _check_roots(rig: Node2D) -> void:
	_check(rig.tip_meshes.size() == 2 and rig.bandana_roots.size() == 2 and rig.bandana_root_uvs.size() == 2, "both tips have their own source and world attachment roots")
	for index in rig.tip_meshes.size():
		var uv: Vector2 = rig.bandana_root_uvs[index]
		var tip := _point_in_mesh(rig.tip_meshes[index], uv)
		var collar := _point_in_mesh(rig.collar_mesh, uv)
		var root: Vector2 = rig.bandana_roots[index]
		_check(tip.is_finite() and collar.is_finite(), "both rendered cloth surfaces cover the attachment root")
		_check(tip.distance_to(collar) < 0.35 and Vector2(tip.x, tip.y).distance_to(root) < 0.35, "each tip remains on the same actual collar vertex neighborhood")


func _head_sample(rig: Node2D, source: Vector2) -> Dictionary:
	var arrays: Array = rig.head_mesh.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var target: Vector2 = source / rig.head_mesh.texture.get_size()
	for index in range(0, indices.size(), 3):
		var a: int = indices[index]
		var b: int = indices[index + 1]
		var c: int = indices[index + 2]
		var first := uvs[b] - uvs[a]
		var second := uvs[c] - uvs[a]
		var point := target - uvs[a]
		var determinant := first.cross(second)
		if absf(determinant) < 0.0000001:
			continue
		var wb := point.cross(second) / determinant
		var wc := first.cross(point) / determinant
		var wa := 1.0 - wb - wc
		if minf(wa, minf(wb, wc)) < -0.0001:
			continue
		var position: Vector3 = vertices[a] * wa + vertices[b] * wb + vertices[c] * wc
		var color: Color = colors[a] * wa + colors[b] * wb + colors[c] * wc
		return {"position": position, "color": color}
	return {}


func _decode_along(color: Color) -> float:
	# The shader must use floating interpolation of both bytes; rounding the
	# interpolated bytes separately breaks the coordinate inside a triangle.
	return (color.r * 255.0 + color.g * 255.0 * 256.0) / 16.0


func _check_skin_join(scene: Node2D) -> void:
	scene.set_feeding(false)
	scene.set_length(3)
	for route in 3:
		scene.select_route(route)
		var duration: float = scene.motion.maximum_travel / scene.motion.speed
		for index in 61:
			scene.seek_motion(duration * index / 60.0)
			var rig: Node2D = scene.rig
			var entry: Dictionary = rig.art[rig.view_key]
			var head := _head_sample(rig, Rig.point(entry["body_socket"]))
			var body := _section_uv(rig, rig.body_strip.mesh, rig.body_end, rig.tail_join, INF)
			_check(not head.is_empty() and not body.is_empty(), "actual GPU skin sections exist at the head/body cut")
			if head.is_empty() or body.is_empty():
				continue
			var color: Color = head["color"]
			var along := _decode_along(color)
			var body_uv: Vector2 = body["uv"]
			var body_along: float = body_uv.x * Rig.EastArt.BODY_WIDTH + rig.tail_join
			_check(absf(along - body_along) < 0.12, "the GPU head/neck material U matches the body at the shared cut · " + rig.view_key)
			_check(Vector3(head["position"]).distance_to(body["position"]) < 1.2, "the actual skin cut shares one rendered position · " + rig.view_key)
			var body_color: Color = body["color"]
			_check(absf(color.b - body_color.r) * 64.0 < 0.25, "the GPU neck material row centers on the same body sample · " + rig.view_key)
			_check(absf(color.a - body_color.g) < 0.02, "the neck uses its local section tangent rather than the head tangent · " + rig.view_key)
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
	var cloth := _snapshot(_cloth_meshes(scene.rig))
	var state: Dictionary = scene.motion.report()
	scene.advance_motion(4.0)
	_check(skin == _skin_snapshot(scene.rig) and cloth == _snapshot(_cloth_meshes(scene.rig)) and state == scene.motion.report(), "pause freezes actual skin, collar and tip meshes")
	scene.set_motion_paused(false)
	var stopped: float = scene.motion.maximum_travel / scene.motion.speed
	scene.seek_motion(stopped + 0.2)
	cloth = _snapshot(_cloth_meshes(scene.rig))
	skin = _skin_snapshot(scene.rig)
	scene.seek_motion(stopped + 1.8)
	_check(skin == _skin_snapshot(scene.rig) and cloth == _snapshot(_cloth_meshes(scene.rig)), "stopped cloth and skin retain identical geometry")
	scene.seek_motion(2.5)
	var before := _skin_snapshot(scene.rig)
	scene.set_reduced_motion(true)
	_check(before == _skin_snapshot(scene.rig) and is_zero_approx(scene.rig.cloth_angle), "reduced motion suppresses secondary cloth motion and preserves skin")
	scene.set_reduced_motion(false)
