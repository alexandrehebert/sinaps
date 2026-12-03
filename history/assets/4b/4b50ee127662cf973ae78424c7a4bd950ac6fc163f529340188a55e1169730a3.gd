extends SceneTree
## Filled energy is a presentation layer; stone apertures remain geometry authority.
const Review := preload("res://presentation/preproduction_review.gd")
const OUTPUT := "res://art/previews/round-23-portal-warp/"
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
	root.size = Review.SIZE
	root.content_scale_size = Review.SIZE
	var review := Review.new()
	root.add_child(review)
	await process_frame
	_check(review.issues.is_empty(), "Review assets load")
	var entries: Dictionary = review.portal_warps.get("entries", {})
	_check(entries.size() == 2, "Exactly two active warp variants")
	for color: String in ["blue", "orange"]:
		var id := "portal_" + color + "_active"
		var entry: Dictionary = entries[id]
		var stone_frame: Dictionary = review.mechanisms["frames"][id]
		_check(entry["anchor"] == stone_frame["anchor"] and entry["threshold"] == stone_frame["threshold"], "Unchanged anchor and threshold")
		var stone := _image("res://" + str(entry["stone_image"]))
		var energy := _image(Review.WARP_ROOT + str(entry["energy_image"]))
		var mask := _image(Review.WARP_ROOT + str(entry["aperture_mask"]))
		var full := _image(Review.WARP_ROOT + str(entry["review_composite"]))
		_check(stone.get_size() == Vector2i(144, 128) and energy.get_size() == stone.get_size(), "Shared canvas")
		var count := 0
		for y in 128:
			for x in 144:
				var e := energy.get_pixel(x, y)
				var s := stone.get_pixel(x, y)
				_check(e.a == 0.0 or e.a == 1.0, "Crisp energy alpha")
				if e.a > 0:
					count += 1
					_check(s.a == 0.0 and mask.get_pixel(x, y).a == 1.0 and y <= 110, "Aperture-only energy")
				_check(full.get_pixel(x, y).is_equal_approx(s if s.a > 0 else e), "Exact stone composition")
		_check(count > 1500 and energy.get_pixel(72, 78).a == 1.0, "Filled magical center")
		var actual := review.mechanism_texture(id, stone_frame).get_image()
		_check(actual.get_data() == full.get_data(), "Native review selects filled active portal")
		var inactive_id := "portal_" + color + "_inactive"
		var inactive_frame: Dictionary = review.mechanisms["frames"][inactive_id]
		var inactive := _image(Review.MECHANISM_ROOT + str(inactive_frame["image"]))
		_check(not entries.has(inactive_id) and review.mechanism_texture(inactive_id, inactive_frame).get_image().get_data() == inactive.get_data(), "Inactive stays dormant")
		_check(entry["animation"]["frames"].size() == 1 and entry["animation"]["fixed_registration"], "Static registered layer for later animation")
	review.page = 1
	if OS.get_cmdline_user_args().has("--capture") and failures.is_empty():
		for guides in [false, true]:
			review.guides = guides
			review.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var filename := "native-mechanisms-" + ("guides" if guides else "clean") + "-v1.png"
			_check(root.get_texture().get_image().save_png(OUTPUT + filename) == OK, "Native capture: " + filename)
	if failures.is_empty():
		print("PASS · blue/orange filled warp layers, aperture-only alpha, exact stone pixels, unchanged thresholds, dormant inactive states and native selection")
		quit(0)
	else:
		for failure in failures.slice(0, 30):
			push_error(failure)
		quit(1)
