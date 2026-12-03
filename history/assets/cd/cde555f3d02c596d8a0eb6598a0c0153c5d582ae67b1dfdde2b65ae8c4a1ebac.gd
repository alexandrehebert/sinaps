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
var largest_anchor_step := 0.0
var join_states := 0
var head_lock_states := 0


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
		print("PASS head-locked collar · %d curved/feeding/short-body states; actual wrap vertices share the skull frame in every direction" % head_lock_states)
		print("PASS continuous snake skin and cloth · %d view-boundary states, %d naked/dressed states, %d shared skin joins; largest cloth/socket step %.5f/%.5f px; held material, continuous cloth anchor (max step %.5f px), pause and stopped meshes" % [boundary_states, visibility_states, join_states, largest_cloth_step, largest_socket_step, largest_anchor_step])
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
	for entry: Dictionary in rig.views:
		var key: String = entry["id"]
		var anchor := Rig.point(entry["anchor"])
		var heading := Vector2.from_angle(float(entry["angle"]))
		var socket := Rig.point(entry["socket"])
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
		_check(before[layer]["uv"] == after[layer]["uv"], "view changes retain stable cloth material coordinates")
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
				var meshes := _cloth_meshes(scene.rig)
				_check(meshes == [scene.rig.collar_mesh], "the complete bandana has a single rendered layer")
				var before := _snapshot(meshes)
				var socket: Vector2 = scene.rig.body_socket
				var anchor: Vector2 = scene.rig.bandana_pose_report()["anchor"]
				var cut: float = scene.rig.body_end
				var body := _section_uv(scene.rig, scene.rig.body_strip.mesh, cut, scene.rig.tail_join, INF)
				var view: String = scene.rig.view_key
				scene.seek_motion(time + 0.000002)
				_check(scene.rig.view_key != view, "the regression crosses an actual authored head-view boundary")
				var step := _largest_step(before, _snapshot(_cloth_meshes(scene.rig)))
				var socket_step := socket.distance_to(scene.rig.body_socket)
				var anchor_step := anchor.distance_to(scene.rig.bandana_pose_report()["anchor"])
				largest_anchor_step = maxf(largest_anchor_step, anchor_step)
				_check(anchor_step < 0.02, "the cloth anchor moves continuously through view switches")
				largest_cloth_step = maxf(largest_cloth_step, step)
				largest_socket_step = maxf(largest_socket_step, socket_step)
				_check(step < 0.02, "bandana geometry is continuous through view switches; measured %.5f px" % step)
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
				_check(scene.rig.collar_mesh.is_visible_in_tree(), "bandana on shows the whole authored cloth")
				var before := _skin_snapshot(scene.rig)
				var report: Dictionary = scene.motion.report()
				scene.set_bandana(false)
				_check(before == _skin_snapshot(scene.rig), "removing the bandana preserves every skin vertex, UV, color, triangle and head painting")
				_check(report == scene.motion.report(), "bandana visibility does not change movement or events")
				for node: MeshInstance2D in _cloth_meshes(scene.rig):
					_check(not node.is_visible_in_tree(), "bandana off hides the full cloth sprite")
				scene.set_bandana(true)
				_check(before == _skin_snapshot(scene.rig), "restoring cloth cannot restore a different or covered skin rig")
				visibility_states += 2


func _check_bandana_art(rig: Node2D) -> void:
	var views: Array = rig.bandana_views
	_check(views.size() >= 16, "the cloth has at least sixteen directional paintings")
	var distinct := {}
	var expected_angle := 0.0
	for entry: Dictionary in views:
		var angle := float(entry["angle"])
		var picture: Texture2D = entry["texture"]
		var anchor := Rig.point(entry["anchor"])
		var image := picture.get_image()
		var size := Vector2(image.get_size())
		_check(absf(angle - expected_angle) < 0.001, "the bandana paintings cover a full turn at regular intervals")
		_check(Rect2(Vector2.ZERO, size).has_point(anchor) and image.get_used_rect().has_area(),
			"the complete bandana image has a registered center and visible paint")
		_check(image.get_pixel(0, 0).a == 0.0 and image.get_pixel(image.get_width() - 1, image.get_height() - 1).a == 0.0,
			"bandana paintings have transparent padding")
		distinct[hash(image.get_data())] = true
		expected_angle += TAU / float(views.size())
	_check(distinct.size() == views.size(), "each direction has its own bandana painting")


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
				var neck_width: float = rig._neck_path(along)["width_scale"]
				var body_width: float = scene.motion.sample(along)["width_scale"]
				_check(is_equal_approx(neck_width, body_width), "the exposed neck retains the body width up to the skull socket")
			if rig.heading.y <= -0.92:
				var cloth: Dictionary = rig.bandana_pose_report()
				var expected := socket + Vector2(rig.heading) * Rig.REAR_COLLAR_OVERLAP
				_check(Vector2(cloth["anchor"]).distance_to(expected) < 0.001, "the rear collar is registered to the skull socket")
				_check(is_equal_approx(float(cloth["width_scale"]) * Rig.COLLAR_HALF_WIDTH, rig.skull_collar_width),
					"the rear collar follows the measured skull width")
			var overlap := (tip - socket).dot(rig.heading)
			_check(overlap > 0.0 and overlap < 16.0, "the continuous ribbon extends into the skull by a bounded distance")
			_check(absf((tip - socket).cross(rig.heading)) < 1.0, "the body ribbon is centered on the head socket")
			var body := _section_uv(rig, rig.body_strip.mesh, rig.body_end, rig.tail_join, INF)
			_check(not body.is_empty(), "the neck material begins on the continuous body mesh")
			if not body.is_empty():
				var body_uv: Vector2 = body["uv"]
				var body_along: float = body_uv.x * Rig.EastArt.BODY_WIDTH + rig.tail_join
				_check(absf(rig.body_end - body_along) < 0.001, "the continuous neck keeps the body texture phase")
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
	# A smooth path attachment can pass the old infinitesimal boundary test
	# while still sliding relative to the head over the course of a turn.
	for feeding in [false, true]:
		scene.set_feeding(feeding)
		for count in [1, 2, 3, 6]:
			scene.set_length(count)
			for route in 3:
				scene.select_route(route)
				var duration: float = scene.motion.duration
				for index in 81:
					scene.seek_motion(duration * float(index) / 80.0)
					var rig: Node2D = scene.rig
					var cloth: Dictionary = rig.bandana_pose_report()
					var axis := Vector2.from_angle(float(cloth["angle"]))
					_check(axis.distance_to(rig.heading) < 0.0001, "collar and skull share one heading on curved paths")
					var local: Vector2 = (Vector2(cloth["anchor"]) - rig.body_socket).rotated(-rig.heading.angle())
					_check(absf(local.y) < 0.001 and local.x >= Rig.PROFILE_COLLAR_OVERLAP - 0.001 and local.x <= Rig.REAR_COLLAR_OVERLAP + 0.001,
						"the collar remains on the skull attachment axis with bounded projection")
					_check(is_equal_approx(float(cloth["width_scale"]) * Rig.COLLAR_HALF_WIDTH, rig.skull_collar_width), "all headings use the skull width")
					_check(rig.collar_mesh.get_index() > rig.head_mesh.get_index(), "the near collar rim covers the head/body seam")
					var arrays: Array = rig.collar_mesh.mesh.surface_get_arrays(0)
					var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
					var pinned := 0
					for vertex in vertices.size():
						var source: Vector2 = (uvs[vertex] - Vector2(0.5, 0.5)) * (rig._bandana_radius * 2.0)
						if absf(source.x) > 0.001 or absf(source.y) > 7.6:
							continue
						var at: Vector2 = (Vector2(vertices[vertex].x, vertices[vertex].y) - Vector2(cloth["anchor"])).rotated(-rig.heading.angle())
						_check(absf(at.y - source.y * float(cloth["width_scale"])) < 0.001, "actual wrap vertices stay pinned; only trailing cloth may sway")
						pinned += 1
					_check(pinned == 3, "inspect three actual pinned wrap vertices")
					head_lock_states += 1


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
	_check(skin == _skin_snapshot(scene.rig) and cloth == _snapshot(_cloth_meshes(scene.rig)) and state == scene.motion.report(), "pause freezes actual skin and the complete cloth mesh")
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
