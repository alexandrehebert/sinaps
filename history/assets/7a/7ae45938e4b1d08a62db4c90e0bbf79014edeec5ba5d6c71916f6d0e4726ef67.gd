extends SceneTree

const Scene := preload("res://presentation/arena_motion_review.tscn")
const CORNER_CELLS := [Vector2i(3, 8), Vector2i(3, 4), Vector2i(6, 4), Vector2i(6, 6)]
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and message not in failures:
		failures.append(message)


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	_check(scene.issues.is_empty(), "motion assets and contact rows load")
	for id: String in scene.FOOD_CELLS:
		var asset: Dictionary = scene.food_assets[id]
		var body: Rect2 = asset["body_bounds"]
		var placed_center: Vector2 = scene.food_position(id) + body.get_center()
		_check(placed_center.distance_to(scene.center_of(scene.FOOD_CELLS[id])) < 0.001,
			"main food volume is centered on its cell · " + id)
	_check(scene.charlie_center().distance_to(scene.center_of(scene.HEAD_CELLS["e"])) < 0.10 and scene.motion.contact_travel > 0.0,
		"head starts on its cell with a clear approach to food")
	_check(Vector2(scene.motion.sample(0.0)["position"]).distance_to(scene.center_of(Vector2i(2, 8))) < 0.1,
		"the moving tail starts at the center of its grid cell")
	var expected: Image = scene.animated_body.head.get_image()
	_check(expected.get_size() == Vector2i(97, 56), "head and fitted collar remain one shared painting")
	for time in [0.0, 0.5, 1.0, 2.0, 3.6, 6.0, 9.0]:
		scene.seek_motion(time)
		var body: Node2D = scene.animated_body
		var last: Dictionary = body.sections[-1]
		_check(Vector2(last["center"]).distance_to(body.splice) < 0.001, "body ends on the head-neck cut")
		_check(body.fitted.position + Vector2(0, body.source_anchor.y) == body.splice, "cloth and head share the cut through movement")
		_check(body.fitted.rotation == 0.0 and body.fitted.scale == Vector2.ONE, "the East view retains its authored orientation")
		_check(body.tail_strip.mesh.get_surface_count() == 1 and body.body_strip.mesh.get_surface_count() == 1, "tail and body surfaces exist")
		var shared_count := 0
		for section: Dictionary in body.sections:
			shared_count += int(is_equal_approx(section["along"], body.TAIL_JOIN))
			_check(Vector2(section["center"]).is_finite(), "finite moving surface")
			_check_body_grid_center(section["center"])
		_check(shared_count >= 1, "tail and body share one sampled section")
	_check_food_anchor(scene)
	_check_growth_material_anchor(scene)
	_check_neck_texture_flow(scene)
	scene.seek_motion(scene.motion.ingestion_time if scene.motion.ingestion_time > 0.0 else 1.0)
	scene.set_motion_paused(true)
	var paused: Dictionary = scene.motion.report()
	var splice: Vector2 = scene.animated_body.splice
	var paused_neck_phase: float = scene.animated_body.fitted_material.get_shader_parameter("body_phase")
	scene.advance_motion(10.0)
	_check(scene.motion.report() == paused and scene.animated_body.splice == splice, "pause freezes geometry and ingestion")
	_check(is_equal_approx(float(scene.animated_body.fitted_material.get_shader_parameter("body_phase")), paused_neck_phase),
		"pause freezes the fitted neck texture phase")
	scene.seek_motion(0.5)
	_check(not scene.motion.playing and is_equal_approx(scene.motion.elapsed, 0.5), "seeking updates the pose and preserves pause")
	scene.set_shadows(false)
	_check(scene.composite_material.get_shader_parameter("shadows_enabled") == false, "shadow control reaches the moving composite")
	scene.reset_motion()
	_check(scene.motion.ingestion_count == 0 and scene.motion.food_visible and scene.motion.playing, "restart restores food and motion")
	scene.set_direction("n")
	_check(scene.direction == "e", "the profile study keeps its authored East view")
	current_scene = scene
	scene._open_motion_study()
	await process_frame
	await process_frame
	_check(current_scene.get_script().resource_path == "res://presentation/arena_review_v4.gd", "return to the static review")
	current_scene._open_motion_study()
	await process_frame
	await process_frame
	_check(current_scene.get_script().resource_path == "res://presentation/arena_motion_review.gd" and current_scene.ready_for_motion,
		"the normal review button opens the motion scene")
	if failures.is_empty():
		print("PASS arena motion review · fitted head/collar, shared cut, moving surfaces, pause/reset and shadows")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_body_grid_center(point: Vector2) -> void:
	for cell: Vector2i in CORNER_CELLS:
		if Rect2(Vector2(cell) * 48.0, Vector2(48, 48)).has_point(point):
			return
	var grid_error := minf(absf(fposmod(point.x, 48.0) - 24.0), absf(fposmod(point.y, 48.0) - 24.0))
	_check(grid_error < 0.1,
		"rendered body centers stay on grid axes outside rounded turn cells throughout movement and growth")


func _body_surface_sample(body: Node2D, along: float) -> Dictionary:
	# Inspect the UVs actually supplied to the GPU, away from the fitted neck blend.
	var arrays: Array = body.body_strip.mesh.surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var surface_section := 0
	for section: Dictionary in body.sections:
		if float(section["along"]) < body.TAIL_JOIN:
			continue
		if is_equal_approx(float(section["along"]), along):
			var vertex := surface_section * 2
			var center := vertices[vertex].lerp(vertices[vertex + 1], body.source_anchor.y / body.SECTION_HEIGHT)
			return {"uv": uvs[vertex], "center": Vector2(center.x, center.y)}
		surface_section += 1
	_check(false, "the material regression sample exists in the rendered mesh")
	return {"uv": Vector2.ZERO, "center": Vector2.ZERO}


func _check_growth_material_anchor(scene: Node2D) -> void:
	var contact_time: float = scene.motion.contact_travel / scene.motion.speed
	var cell_seconds: float = 48.0 / scene.motion.speed
	scene.seek_motion(contact_time + cell_seconds * 0.25)
	var before := _body_surface_sample(scene.animated_body, 200.0)
	var tail_before: Vector2 = scene.motion.sample(0.0)["position"]
	var head_before: Vector2 = scene.animated_body.head_position
	scene.seek_motion(contact_time + cell_seconds * 0.75)
	var during := _body_surface_sample(scene.animated_body, 200.0)
	_check(Vector2(before["uv"]).distance_to(during["uv"]) < 0.00001,
		"existing scales keep their rendered UV during the growth hold")
	_check(Vector2(before["center"]).distance_to(during["center"]) < 0.001,
		"the existing body section stays anchored while the neck extends")
	_check(tail_before.distance_to(scene.motion.sample(0.0)["position"]) < 0.001,
		"the tail stays at the same place during growth")
	_check(absf(scene.animated_body.head_position.x - head_before.x - 24.0) < 0.10,
		"the head continues moving while the body material holds")
	scene.seek_motion(contact_time + cell_seconds * 1.5)
	var resumed := _body_surface_sample(scene.animated_body, 200.0)
	_check(Vector2(resumed["center"]).distance_to(during["center"]) > 20.0,
		"the body section resumes following the path after growth")
	_check(Vector2(resumed["uv"]).distance_to(during["uv"]) < 0.00001,
		"the same scales move with the resumed body section")
	_check(tail_before.distance_to(scene.motion.sample(0.0)["position"]) > 20.0,
		"the tail resumes after one cell, independently of digestion")


func _check_neck_texture_flow(scene: Node2D) -> void:
	var contact_time: float = scene.motion.contact_travel / scene.motion.speed
	var cell_seconds: float = 48.0 / scene.motion.speed
	var phases: Array[float] = []
	for fraction in [0.25, 0.75, 1.5, 2.0]:
		scene.seek_motion(contact_time + cell_seconds * fraction)
		var body: Node2D = scene.animated_body
		var phase: float = body.fitted_material.get_shader_parameter("body_phase")
		phases.append(phase)
		_check(body.fitted.material == body.fitted_material,
			"the fitted skin uses the shared moving body material")
		var arrays: Array = body.body_strip.mesh.surface_get_arrays(0)
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		_check(absf(uvs[-1].x - phase) < 0.00001,
			"the body and fitted neck use a continuous texture phase at their cut")
	_check(absf((phases[1] - phases[0]) * scene.animated_body.BODY_WIDTH - 24.0) < 0.001,
		"scales flow behind the bandana during the one-cell growth hold")
	_check(absf(phases[3] - phases[2]) < 0.00001,
		"neck and body texture travel together after growth ends")


func _check_food_anchor(scene: Node2D) -> void:
	var food: Vector2 = scene.food_center(scene.CONTACT_FOOD_ID)
	var stop: float = scene.motion.maximum_travel / scene.motion.speed
	for time in [stop - 0.25, stop, stop + 0.5, scene.motion.duration]:
		scene.seek_motion(time)
		var along: float = scene.motion.body_length - scene.motion.digestion_distance()
		_check(scene.motion.digestion_distance() > scene.motion.BULGE_HALF_LENGTH,
			"the swallowed food is visible behind the fitted head before and after stopping")
		_check(Vector2(scene.motion.sample(along)["position"]).distance_to(food) < 0.1,
			"the actual rosehip cell anchors the bulge while Charlie moves over it and stops")

		_check(scene.animated_body.fitted.position.x + scene.animated_body.head.get_width() <= scene.GRID.x * scene.TILE,
			"the full fitted head remains inside the rendered board at the final stop")
