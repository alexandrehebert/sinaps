extends SceneTree
## Independent checks inspect the meshes and registered pixels used by the review.

const Scene := preload("res://presentation/snake_review.tscn")
const Rig := preload("res://presentation/snake_rig.gd")
const Path := preload("res://presentation/motion/snake_motion_path.gd")
var failures := PackedStringArray()
var inspected_states := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	_check(scene.ready_for_motion and scene.issues.is_empty(), "directional scene and all registered art load")
	if not scene.ready_for_motion:
		_finish()
		return
	_check_registered_art(scene.rig)
	_check_routes_and_joins(scene)
	_check_feeding(scene)
	_check_growth_materials(scene)
	_check_pause_and_reduced_motion(scene)
	_check_stopped_pose(scene)
	scene.queue_free()
	_finish()


func _finish() -> void:
	if failures.is_empty():
		print("PASS directional snake rig · %d mesh states, authored skull-only views, short lengths, registered jaw/cloth, shared sockets, held materials, food contact, pause/reduced motion and stopped pose" % inspected_states)
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_registered_art(rig: Node2D) -> void:
	var distinct_closed := {}
	var previous_angle := -1.0
	var largest_gap := 0.0
	var articulated := 0
	for entry: Dictionary in rig.views:
		var key: String = entry["id"]
		var angle: float = entry["angle"]
		_check(angle > previous_angle and angle < TAU, "head-only artwork runs clockwise through the complete turn")
		if previous_angle >= 0.0:
			largest_gap = maxf(largest_gap, angle - previous_angle)
		previous_angle = angle
		var closed: Image = entry["closed_texture"].get_image()
		var opened: Image = entry["open_texture"].get_image()
		var socket := Rig.point(entry["socket"])
		_check(closed.get_size() == opened.get_size(), "registered closed and open canvases agree · " + key)
		_check(closed.get_used_rect().has_area() and opened.get_used_rect().has_area(), "every direction contains skull and jaw artwork · " + key)
		_check(closed.get_used_rect().grow(4).has_point(Vector2i(socket.floor())), "the neck socket meets the skull silhouette · " + key)
		distinct_closed[hash(closed.get_data())] = true
		articulated += int(closed.get_data() != opened.get_data())
	_check(rig.views.size() >= 16 and distinct_closed.size() == rig.views.size(), "at least sixteen directions have distinct skull artwork")
	_check(maxf(largest_gap, TAU - previous_angle) <= PI / 8.0 + 0.001, "no gap between authored head views exceeds 22.5 degrees")
	_check(articulated >= 12, "visible jaw art remains animated through the forward and side views")


func _check_routes_and_joins(scene: Node2D) -> void:
	var viewed := {}
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		for route in 3:
			scene.select_route(route)
			_check(scene.motion.issues.is_empty(), "all review routes accept short and long starting lengths")
			for index in 90:
				var time: float = (scene.motion.duration - Path.FINAL_HOLD_SECONDS) * index / 89.0
				scene.seek_motion(time)
				var rig: Node2D = scene.rig
				viewed[rig.view_key] = true
				_check_pose(scene)
	_check(viewed.size() >= 16, "normal routes exercise at least sixteen head-only views")


func _check_pose(scene: Node2D) -> void:
	var rig: Node2D = scene.rig
	var entry: Dictionary = rig.art[rig.view_key]
	var source_heading := Rig.point(entry["heading"]).normalized()
	var seat: Vector2 = scene.motion.sample(rig.head_distance - Rig.HEAD_SEAT)["position"]
	var heading: Vector2 = (rig.head_position - seat).normalized()
	_check(rig.heading.distance_to(heading) < 0.001, "the rigid skull points from the neck seat to the head anchor")
	_check(absf(source_heading.angle_to(heading)) <= PI / 8.0 + 0.001, "the selected authored view follows the neck-to-head axis")
	_check(rig.scale == Vector2.ONE and rig.head_mesh.scale == Vector2.ONE and rig.collar_mesh.scale == Vector2.ONE, "no authored view is mirrored by a node transform")
	for node: MeshInstance2D in [rig.tail_strip, rig.body_strip, rig.head_mesh] + rig.bandana_meshes:
		_check(node.mesh != null and node.mesh.get_surface_count() == 1, "each layer has one connected mesh surface")
		if node.mesh == null:
			continue
		var arrays: Array = node.mesh.surface_get_arrays(0)
		for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			_check(vertex.is_finite(), "actual rendered mesh vertices remain finite")
		_check(arrays[Mesh.ARRAY_INDEX].size() > 0, "rendered mesh has triangles")
	var pose: Dictionary = rig.head_pose_report()
	var texture_size: Vector2 = rig.head_mesh.texture.get_size()
	var rendered_socket := _mesh_point_at_uv(rig.head_mesh.mesh, Rig.point(entry["socket"]) / texture_size)
	var rendered_mouth := _mesh_point_at_uv(rig.head_mesh.mesh, Rig.point(entry["mouth"]) / texture_size)
	_check(rendered_socket.is_finite() and rendered_socket.distance_to(pose["socket"]) < 0.001, "rendered skull aligns with the continuous body socket")
	_check(rendered_mouth.is_finite() and rendered_mouth.distance_to(pose["mouth"]) < 0.001, "rendered skull preserves its interpolated contact point")
	for index in rig.tip_meshes.size():
		var root_uv: Vector2 = rig.bandana_root_uvs[index]
		var collar_root := _mesh_point_at_uv(rig.collar_mesh.mesh, root_uv)
		var tip_root := _mesh_point_at_uv(rig.tip_meshes[index].mesh, root_uv)
		_check(collar_root.is_finite() and tip_root.is_finite() and collar_root.distance_to(tip_root) < 0.8, "both tips retain their own collar attachment · " + rig.view_key)
	var body_join := _section_uv(rig, rig.body_strip.mesh, rig.tail_join, rig.tail_join, INF)
	var tail_join := _section_uv(rig, rig.tail_strip.mesh, rig.tail_join, 0.0, rig.tail_join)
	_check(Vector2(body_join.get("position", Vector2(INF, INF))).distance_to(tail_join.get("position", Vector2(-INF, -INF))) < 0.001, "tail and body use an identical shared section")
	var mesh_nodes := 0
	for child in rig.get_children():
		mesh_nodes += int(child is MeshInstance2D)
	_check(mesh_nodes == 6, "head, collar, two tips, body and one tail appear exactly once")
	inspected_states += 1


func _mesh_point_at_uv(mesh: ArrayMesh, target: Vector2) -> Vector2:
	var arrays: Array = mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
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
		if minf(wa, minf(wb, wc)) >= -0.0001:
			var result: Vector3 = vertices[a] * wa + vertices[b] * wb + vertices[c] * wc
			return Vector2(result.x, result.y)
	return Vector2(INF, INF)


func _section_uv(rig: Node2D, mesh: ArrayMesh, desired: float, start: float, end: float) -> Dictionary:
	var arrays: Array = mesh.surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index := 0
	for section: Dictionary in rig.sections:
		var along: float = section["along"]
		if along < start or along > end:
			continue
		if absf(along - desired) < 0.001:
			var vertex: Vector3 = vertices[index * 2].lerp(vertices[index * 2 + 1], 30.0 / 56.0)
			return {"uv": uvs[index * 2], "position": Vector2(vertex.x, vertex.y)}
		index += 1
	return {}


func _check_feeding(scene: Node2D) -> void:
	scene.set_length(3)
	for route in 3:
		scene.select_route(route)
		var foods: Array = scene.motion.foods.duplicate(true)
		for food: Dictionary in foods:
			var contact: float = (float(food["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
			var before_count := 0
			for other: Dictionary in foods:
				before_count += int(other["contact_distance"] < food["contact_distance"])
			scene.seek_motion(contact - 0.10)
			_check(scene.rig.jaw_open and scene.motion.ingestion_count == before_count, "painted jaw opens during the approach while food remains visible")
			_check(scene.rig.head_mesh.texture == scene.rig.art[scene.rig.view_key]["open_texture"], "the actual head renderer receives the open-jaw frame")
			scene.seek_motion(contact)
			_check(scene.motion.ingestion_count == before_count + 1 and scene.rig.jaw_open, "one accepted contact hides food during the visible bite")
			for state: Dictionary in scene.motion.foods:
				if state["event_id"] == food["event_id"]:
					_check(not state["visible"], "the consumed food is absent at contact")
			scene.seek_motion(contact + Rig.RECOVERY + 0.02)
			_check(not scene.rig.jaw_open and is_zero_approx(scene.rig.bite_amount), "the jaw returns to neutral after recovery")
			scene.seek_motion(contact + 48.0 / scene.motion.speed + 0.01)
			_check(scene.motion.growth >= (before_count + 1) * 48.0 - 0.01, "each isolated accepted contact completes one cell of growth")


func _check_growth_materials(scene: Node2D) -> void:
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		scene.select_route(0)
		var meal: Dictionary = scene.motion.foods[0]
		var contact: float = (float(meal["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
		scene.seek_motion(contact + 12.0 / scene.motion.speed)
		var stable_join: float = scene.rig.tail_join
		var tail_before := _section_uv(scene.rig, scene.rig.tail_strip.mesh, 2.0, 0.0, scene.rig.tail_join)
		var held_tail: float = scene.motion.tail_distance
		scene.seek_motion(contact + 36.0 / scene.motion.speed)
		var tail_during := _section_uv(scene.rig, scene.rig.tail_strip.mesh, 2.0, 0.0, scene.rig.tail_join)
		_check(absf(scene.rig.tail_join - stable_join) < 0.00001, "the tail material cut remains stable during growth at every initial length")
		_check(absf(scene.motion.tail_distance - held_tail) < 0.00001, "growth holds the tail while the head advances")
		_check(not tail_before.is_empty() and not tail_during.is_empty(), "the held-tail material sample exists in actual meshes")
		if not tail_before.is_empty() and not tail_during.is_empty():
			_check(Vector2(tail_before["uv"]).distance_to(tail_during["uv"]) < 0.00001 and Vector2(tail_before["position"]).distance_to(tail_during["position"]) < 0.001, "held tail scales retain both their rendered position and UV")


func _check_pause_and_reduced_motion(scene: Node2D) -> void:
	scene.set_length(2)
	scene.select_route(0)
	var contact: float = (float(scene.motion.foods[0]["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
	for time in [contact - 0.05, contact + 0.05]:
		scene.seek_motion(time)
		scene.set_motion_paused(true)
		var before: Dictionary = scene.motion.report()
		var head_before: Array = scene.rig.head_mesh.mesh.surface_get_arrays(0)
		var cloth_before: Array = scene.rig.collar_mesh.mesh.surface_get_arrays(0)
		var jaw_before: bool = scene.rig.jaw_open
		scene.advance_motion(4.0)
		_check(before == scene.motion.report() and jaw_before == scene.rig.jaw_open, "pause freezes event timing and jaw before and after contact")
		_check(head_before[Mesh.ARRAY_VERTEX] == scene.rig.head_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] and cloth_before[Mesh.ARRAY_VERTEX] == scene.rig.collar_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX], "pause freezes the actual head and cloth vertices")
		scene.set_motion_paused(false)
	scene.seek_motion(0.8)
	var model_before: Dictionary = scene.motion.report()
	scene.set_reduced_motion(true)
	_check(scene.rig.cloth_angle == 0.0 and model_before == scene.motion.report(), "reduced motion suppresses cosmetic cloth sway without changing events or movement")
	_check_pose(scene)
	scene.set_reduced_motion(false)
	scene.set_shadows(false)
	_check(scene.composite_material.get_shader_parameter("shadows_enabled") == false, "shadow toggle reaches the actual composite")
	scene.reset_motion()
	_check(scene.motion.elapsed == 0.0 and scene.motion.ingestion_count == 0 and scene.motion.playing, "restart restores food, event clock and running state")


func _check_stopped_pose(scene: Node2D) -> void:
	scene.select_route(0)
	var stopped: float = scene.motion.duration - Path.FINAL_HOLD_SECONDS
	scene.seek_motion(stopped + 0.25)
	var head_before: Array = scene.rig.head_mesh.mesh.surface_get_arrays(0)
	var cloth_before: Array = scene.rig.collar_mesh.mesh.surface_get_arrays(0)
	var body_before: Array = scene.rig.body_strip.mesh.surface_get_arrays(0)
	scene.seek_motion(stopped + 1.75)
	_check(head_before[Mesh.ARRAY_VERTEX] == scene.rig.head_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] and cloth_before[Mesh.ARRAY_VERTEX] == scene.rig.collar_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] and body_before[Mesh.ARRAY_VERTEX] == scene.rig.body_strip.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX], "the stopped final pose has unchanged head, cloth and body geometry")
