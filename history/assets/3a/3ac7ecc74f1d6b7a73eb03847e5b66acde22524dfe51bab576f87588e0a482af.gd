extends SceneTree

const Snake = preload("res://presentation/coordinated_snake.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _same_pixel(first: Color, second: Color) -> bool:
	return absf(first.r - second.r) < 0.005 and absf(first.g - second.g) < 0.005 and absf(first.b - second.b) < 0.005 and absf(first.a - second.a) < 0.005


func _run() -> void:
	var snake := Snake.new()
	root.add_child(snake)
	snake.set_process(false)
	_check(snake.issues.is_empty(), "Coordinated master assets are missing")
	if snake.issues.is_empty():
		_test_shared_pixels(snake)
		_test_sequence(snake)
		_test_framerates(snake)
	if failures.is_empty():
		print("PASS · coordination, matching pixels at both joins, 900 states, collar, neck and loose ends, contact to digestion, pause and 30/60/120 Hz")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _test_shared_pixels(snake: Node2D) -> void:
	var body: Image = snake.textures["body"].get_image()
	var tail: Image = snake.textures["tail"].get_image()
	var skin: Image = snake.head_rig.textures["head_neck"].get_image()
	var metadata: Dictionary = snake.body_tail
	_check(body.get_height() == tail.get_height(), "Cross-section canvas differs at the tail join")
	var half := int(metadata["overlap_px"])
	for y in body.get_height():
		for x in range(-half, half):
			_check(_same_pixel(tail.get_pixel(int(metadata["tail_joint_x"]) + x, y), body.get_pixel(int(metadata["body_joint_x"]) + x, y)), "Scales or belly differ at the body-to-tail cut")
	var head_origin: Array = snake.metadata["head_unit"]["master_origin"]
	var head_start := int(head_origin[0]) - int(metadata["master_body_ribbon_x"])
	var head_y := int(metadata["master_body_canvas_y"]) - int(head_origin[1])
	for y in body.get_height():
		for x in range(half * 2):
			_check(_same_pixel(body.get_pixel(head_start + x, y), skin.get_pixel(x, head_y + y)), "Skin differs at the body-to-neck cut")
	var position: Vector2 = snake.food_position()
	_check(is_equal_approx(fposmod(position.x, 48), 24) and is_equal_approx(fposmod(position.y, 48), 24), "Food is not centered on the grid")


func _test_sequence(snake: Node2D) -> void:
	snake.reset_demo()
	snake.set_paused(false)
	var saw_food := false
	var saw_digestion := false
	var saw_tail_bulge := false
	var saw_digestion_end := false
	var max_neck_distance := 0.0
	for index in 900:
		snake.advance(1.0 / 60.0)
		var report: Dictionary = snake.attachment_report()
		_check(float(report["body_neck_error"]) <= 0.001, "Body leaves the neck socket")
		_check(float(report["body_neck_tangent_error"]) <= 0.001, "Tangent leaves the body-to-neck cut")
		_check(float(report["tail_body_geometry_error"]) <= 0.001, "The two tail and body edges separate")
		_check(float(report["head"]["error"]) <= 0.001, "Collar or loose ends detach")
		if index % 15 == 0:
			for world_point in report["head"].get("neck_centerline_world", PackedVector2Array()):
				var point: Vector2 = snake.to_local(world_point)
				var nearest := INF
				for rail_point in snake.rail.points:
					nearest = minf(nearest, point.distance_to(rail_point))
				max_neck_distance = maxf(max_neck_distance, nearest)
		if not report["food_visible"]:
			saw_food = true
			_check(float(report["contact_error"]) <= 3.001, "Food removed before its painting is contacted")
			if float(report["digestion_age"]) > 0.5:
				saw_digestion = true
			var maximum := 1.0
			var maximum_index := 0
			for sample in snake.geometry["width_scale"].size():
				if snake.geometry["width_scale"][sample] > maximum:
					maximum = snake.geometry["width_scale"][sample]
					maximum_index = sample
			if maximum > 1.01 and snake.geometry["along"][maximum_index] < snake.joint_distance:
				saw_tail_bulge = true
			if float(report["digestion_age"]) > 6 and maximum < 1.0001:
				saw_digestion_end = true
		if index in [20, 90]:
			var before: Dictionary = snake.attachment_report()
			snake.set_paused(true)
			snake.advance(4)
			var after: Dictionary = snake.attachment_report()
			_check(after["elapsed"] == before["elapsed"] and after["head_distance"] == before["head_distance"], "Path advances during pause")
			_check(after["ingestion_count"] == before["ingestion_count"] and after["digestion_age"] == before["digestion_age"], "Ingestion or digestion advances during pause")
			snake.set_paused(false)
	_check(saw_food and saw_digestion, "The demo must show consumption followed by digestion")
	_check(saw_tail_bulge and saw_digestion_end, "Bulge must pass through the tail and finish without looping")
	_check(max_neck_distance <= 11.0, "Neck center strays too far from the control path")
	print("INFO ingestion_count=%d contact_surface_gap=%.3f max_neck_center_to_rail=%.3f" % [snake.ingestion_count, snake.contact_error, max_neck_distance])


func _test_framerates(snake: Node2D) -> void:
	var times: Array[float] = []
	for rate in [30, 60, 120]:
		snake.reset_demo()
		snake.set_paused(false)
		for index in range(rate * 2):
			snake.advance(1.0 / rate)
		_check(snake.ingestion_count == 1 and not snake.food_visible, "Contact missed at %d Hz" % rate)
		times.append(snake.ingestion_time)
	_check(times.max() - times.min() < 0.009, "Contact time depends on frame rate")
