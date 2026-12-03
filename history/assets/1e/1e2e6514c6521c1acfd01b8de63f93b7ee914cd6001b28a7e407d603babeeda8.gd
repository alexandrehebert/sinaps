extends SceneTree
## Integration of the new art library, separate from the legacy food review.

const Review := preload("res://presentation/preproduction_review.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)


func _image(path: String) -> Image:
	var image := Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK, "PNG load: " + path)
	return image


func _run() -> void:
	var scene := Review.new()
	root.add_child(scene)
	await process_frame
	_check(scene.issues.is_empty(), "Scene asset loading: " + str(scene.issues))
	_check(scene.food_sets.size() == 9, "Nine biome sets")
	var food_count := 0
	for data: Dictionary in scene.food_sets:
		var biome: Dictionary = data["biome"]
		var manifest: Dictionary = data["atlas"]
		var directory := Review.FOOD_ROOT + str(biome["id"]) + "/"
		var atlas := _image(directory + str(manifest["image"]))
		_check(atlas != null and atlas.get_size() == Vector2i(224, 112), "Atlas size: " + str(biome["id"]))
		_check(manifest["frames"].size() == 8, "Eight frames per biome")
		for food: Dictionary in biome["foods"]:
			var id: String = food["id"]
			var frame: Dictionary = manifest["frames"][id]
			var image := _image(directory + str(frame["image"]))
			_check(image != null and image.get_size() == Vector2i(56, 56), "56 px frame: " + id)
			if image == null:
				continue
			var used := image.get_used_rect()
			_check(used.has_area() and maxi(used.size.x, used.size.y) <= 49, "Paint extent: " + id)
			_check(Rect2i(2, 2, 52, 52).encloses(used), "Transparent gutter: " + id)
			_check(frame["body_bounds_reviewed"], "Body bounds reviewed: " + id)
			var body: Array = frame["body_rect"]
			var anchor: Array = frame["anchor"]
			_check(is_equal_approx(anchor[0], body[0] + body[2] / 2.0) and is_equal_approx(anchor[1], body[1] + body[3] / 2.0), "Edible-body pivot: " + id)
			var r: Array = frame["rect"]
			for y in 56:
				for x in 56:
					var pixel := image.get_pixel(x, y)
					_check(pixel.a == 0.0 or pixel.a == 1.0, "Crisp binary alpha: " + id)
					_check(pixel.is_equal_approx(atlas.get_pixel(int(r[0]) + x, int(r[1]) + y)), "Atlas/frame pixel mismatch: " + id)
			food_count += 1
	_check(food_count == 72, "72 unique food appearances")
	var mechanisms: Dictionary = scene.mechanisms.get("frames", {})
	_check(mechanisms.size() >= 20, "Pilot mechanism state coverage")
	var mechanism_atlas := _image(Review.MECHANISM_ROOT + str(scene.mechanisms["image"]))
	for id: String in mechanisms:
		var frame: Dictionary = mechanisms[id]
		var image := _image(Review.MECHANISM_ROOT + str(frame["image"]))
		_check(image != null and image.get_used_rect().has_area(), "Mechanism painting: " + id)
		_check(image.get_used_rect().get_area() < image.get_width() * image.get_height(), "Mechanism transparency: " + id)
		var r: Array = frame["rect"]
		_check(image.get_size() == Vector2i(r[2], r[3]), "Mechanism rectangle: " + id)
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x, y)
				_check(pixel.a == 0.0 or pixel.a == 1.0, "Mechanism alpha: " + id)
				_check(pixel.is_equal_approx(mechanism_atlas.get_pixel(int(r[0]) + x, int(r[1]) + y)), "Mechanism atlas pixels: " + id)
		if frame.has("layers"):
			var back := _image(Review.MECHANISM_ROOT + str(frame["layers"]["back"]))
			var front := _image(Review.MECHANISM_ROOT + str(frame["layers"]["front"]))
			var mask := _image(Review.MECHANISM_ROOT + str(frame["layers"]["keep_mask"]))
			var threshold := int(frame["threshold"]["point"][1])
			for y in image.get_height():
				for x in image.get_width():
					var rear := back.get_pixel(x, y)
					var fore := front.get_pixel(x, y)
					_check(rear.a * fore.a == 0.0, "Nonoverlapping lips: " + id)
					_check((fore if fore.a > 0 else rear).is_equal_approx(image.get_pixel(x, y)), "Exact lip recomposition: " + id)
					_check(mask.get_pixel(x, y).a == (1.0 if y >= threshold else 0.0), "South approach keep mask: " + id)
		if frame.has("aperture_at_threshold"):
			var opening: Array = frame["aperture_at_threshold"]
			_check(opening[2] >= 56, "Opening clearance for 49 px transverse reference: " + id)
			for x in range(int(opening[0]), int(opening[0] + opening[2])):
				_check(image.get_pixel(x, int(opening[1])).a == 0.0, "Measured transparent aperture: " + id)
	scene.page = 1
	scene.guides = true
	scene.queue_redraw()
	await process_frame
	_check(scene.issues.is_empty(), "Both review pages load without errors")
	if failures.is_empty():
		print("PASS · 72 foods, edible-body pivots, binary alpha, atlas identity, mechanism states and both native review pages")
		quit(0)
	else:
		for failure in failures.slice(0, 30):
			push_error(failure)
		quit(1)
