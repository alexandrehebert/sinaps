extends SceneTree
## Geometry, loading and anti-reuse checks. Visual direction quality is reviewed separately.

const Review = preload("res://presentation/directional_review.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _trim(image: Image) -> Image:
	var region := image.get_used_rect()
	return image.get_region(region) if region.has_area() else image


func _same(first: Image, second: Image) -> bool:
	if first.get_size() != second.get_size():
		return false
	for y in first.get_height():
		for x in first.get_width():
			if first.get_pixel(x, y) != second.get_pixel(x, y):
				return false
	return true


func _transformed(image: Image, turns: int, mirror: bool) -> Image:
	var result := image.duplicate() as Image
	for index in turns:
		result.rotate_90(CLOCKWISE)
	if mirror:
		result.flip_x()
	return result


func _run() -> void:
	var scene: Node2D = load("res://presentation/directional_review.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	_check(scene.issues.is_empty(), "Review data is missing or invalid: " + "; ".join(scene.issues))
	_check(scene.textures.size() == 4, "Four painted textures are required")
	if scene.issues.is_empty() and scene.textures.size() == 4:
		_test_art_files(scene)
		_test_placement(scene)
		_test_motion(scene)
	if failures.is_empty():
		print("PASS · directional review, four distinct cardinal paintings, grid anchors, native scale, no exact rotation or mirror of East, and pause")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _test_art_files(scene: Node2D) -> void:
	var names := {}
	var east: Image = _trim(scene.textures["e"].get_image())
	for key in Review.ORDER:
		var frame: Dictionary = scene.frames[key]
		var filename: String = frame["image"]
		_check(not names.has(filename), "A file is reused across multiple directions")
		names[filename] = true
		_check(Review.point(frame["heading"]) == Vector2(Review.heading_for(key)), "Incorrect heading: " + key)
		var axis := Vector2(Review.heading_for(key))
		var anchor := Review.point(frame["anchor"])
		_check((Review.point(frame["mouth"]) - anchor).dot(axis) > 0, "Mouth is not in front: " + key)
		_check((Review.point(frame["body_socket"]) - anchor).dot(axis) < 0, "Body is not behind: " + key)
		var image: Image = scene.textures[key].get_image()
		_check(image.get_used_rect().has_area(), "Empty painting: " + key)
		var transparent := false
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x, y).a < 0.01:
					transparent = true
		_check(transparent, "Missing transparent cutout: " + key)
		for name in ["anchor", "mouth", "body_socket"]:
			_check(Rect2(Vector2.ZERO, Vector2(image.get_size())).has_point(Review.point(frame[name])), "Landmark outside the image: " + key + "/" + name)
		_check(float(frame["scale"]) > 0, "Production scale is missing: " + key)
		if key == "e":
			continue
		var direction := _trim(image)
		for turns in 4:
			for mirror in [false, true]:
				_check(not _same(direction, _transformed(east, turns, mirror)), "The painting " + key + " is a pixel-identical rotation or mirror of East")


func _test_placement(scene: Node2D) -> void:
	scene.set_motion(false)
	scene.clock = 0
	for index in Review.ORDER.size():
		var key: String = Review.ORDER[index]
		var area: Rect2 = scene.picture_rect(index)
		var state: Dictionary = scene.draw_state(key, area)
		var anchor: Vector2 = state["anchor_world"]
		_check(is_equal_approx(fposmod(anchor.x - area.position.x, 48), 24) and is_equal_approx(fposmod(anchor.y - area.position.y, 48), 24), "Anchor is not centered on a cell: " + key)
		_check(state["size"] == scene.textures[key].get_size() and state["scale"] == Vector2.ONE, "PNG was resized: " + key)
		_check(state["rotation"] == 0 and not state["flip_h"] and not state["flip_v"], "A transformed image replaces the directional painting: " + key)
		_check(area.encloses(Rect2(state["position"], state["size"])), "Painting exceeds the native panel: " + key)
		scene.set_direction(key)
		_check(scene.selected_direction == key and scene._direction_picker.selected == index, "Picker is out of sync")
	_check(scene.rotation == 0 and scene.scale == Vector2.ONE, "Scene transforms the directional units")


func _test_motion(scene: Node2D) -> void:
	scene.set_motion(true)
	scene.paused = false
	scene.slow_motion = false
	scene.clock = 0
	scene._process(0.25)
	_check(is_equal_approx(scene.clock, 0.25), "Incorrect translation clock")
	for index in Review.ORDER.size():
		var key: String = Review.ORDER[index]
		var state: Dictionary = scene.draw_state(key, scene.picture_rect(index))
		var motion: Vector2 = state["motion"]
		_check(motion.length() <= 48.001 and motion.dot(Vector2(Review.heading_for(key))) >= 0 and absf(motion.cross(Vector2(Review.heading_for(key)))) <= 0.001, "Translation leaves the painted axis")
	var previous := 0.0
	for sample in 121:
		scene.clock = sample / 12.0
		var distance: float = scene.draw_state("e", scene.picture_rect(0))["motion"].length()
		_check(distance >= previous and distance <= 48.001, "Preview moves backward or crosses more than one cell")
		previous = distance
	scene.paused = true
	var before: float = scene.clock
	scene._process(10)
	_check(scene.clock == before, "Presentation advances during pause")
	scene.paused = false
	scene.slow_motion = true
	scene._process(1)
	_check(is_equal_approx(scene.clock, before + 0.25), "Incorrect slow motion")
