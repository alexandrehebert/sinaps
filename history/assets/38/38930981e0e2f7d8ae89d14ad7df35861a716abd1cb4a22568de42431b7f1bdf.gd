extends SceneTree
## Captures deterministic states from the actual moving scene.

const Scene := preload("res://presentation/arena_motion_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const OUTPUT := "res://art/previews/round-18-motion/"
var output_directory := OUTPUT
var scene: Node2D
var failed := false
var rendered_states := 0
var held_skin: PackedColorArray
var fitted_reference: PackedColorArray
var neck_pixel_checks := {}
var stopped_skin: PackedByteArray
var bulge_checks: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _capture(time: float, filename: String, guides := false) -> void:
	scene.seek_motion(time)
	scene.set_grid(guides)
	# The two dependent render targets must finish before taking the main viewport.
	for frame in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var capture := root.get_texture().get_image().get_region(Review.ART_RECT)
	if capture.save_png(output_directory + filename) != OK:
		failed = true
		push_error("Could not save " + filename)
	_validate_body()


func _check_held_skin(store_reference: bool) -> void:
	var painted: Image = scene.snake_view.get_texture().get_image()
	var colors := PackedColorArray()
	# These old body sections are well behind the new neck and swallowing bulge.
	for along in [100.0, 130.0, 160.0, 190.0, scene.motion.initial_length + 8.0]:
		var point: Vector2 = scene.motion.sample(along)["position"]
		colors.append(painted.get_pixelv(Vector2i(point.round())))
	if store_reference:
		held_skin = colors
	else:
		for index in colors.size():
			var difference := colors[index] - held_skin[index]
			if maxf(absf(difference.r), maxf(absf(difference.g), absf(difference.b))) > 0.01:
				failed = true
				push_error("Painted scales slid during the growth hold at sample " + str(index))


func _check_neck_skin(store_reference: bool) -> void:
	var painted: Image = scene.snake_view.get_texture().get_image()
	var body: Node2D = scene.animated_body
	var master: Image = body.head.get_image()
	var mask: Image = body.neck_mask.get_image()
	var colors := PackedColorArray()
	var flowing := 0
	var protected := 0
	for y in master.get_height():
		for x in master.get_width():
			var position: Vector2 = body.fitted.position + Vector2(x + 0.5, y + 0.5)
			var color := painted.get_pixelv(Vector2i(position.floor()))
			colors.append(color)
			if store_reference or master.get_pixel(x, y).a < 0.95:
				continue
			var difference := color - fitted_reference[y * master.get_width() + x]
			var change := maxf(absf(difference.r), maxf(absf(difference.g), absf(difference.b)))
			if mask.get_pixel(x, y).r > 0.5:
				flowing += int(change > 0.02)
			else:
				protected += 1
				if change > 0.01:
					failed = true
					push_error("Head or cloth paint changed at " + str(Vector2i(x, y)))
	if store_reference:
		fitted_reference = colors
	else:
		neck_pixel_checks = {"moving_skin_pixels": flowing, "protected_master_pixels": protected}
		if flowing < 8 or protected < 500:
			failed = true
			push_error("Neck skin is locked or the fitted master protection is missing")
		print("Native neck checks · " + JSON.stringify(neck_pixel_checks))
		var report := FileAccess.open(output_directory + "motion-neck-checks-v7.json", FileAccess.WRITE)
		report.store_string(JSON.stringify(neck_pixel_checks, "\t") + "\n")


func _validate_body() -> void:
	var painted: Image = scene.snake_view.get_texture().get_image()
	for along in range(12, int(scene.motion.body_length) - 1, 8):
		var position: Vector2 = scene.motion.sample(along)["position"]
		if painted.get_pixelv(Vector2i(position.round())).a < 0.55:
			failed = true
			push_error("Transparent centerline gap at " + str(position))
			return
	var head: Vector2 = scene.animated_body.head_position
	if painted.get_pixelv(Vector2i((head + Vector2(-10, -6)).round())).a < 0.55:
		failed = true
		push_error("Fitted head is absent")
	rendered_states += 1


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	var override := OS.get_environment("SINAPS_CAPTURE_DIR")
	if not override.is_empty():
		output_directory = override.trim_suffix("/") + "/"
	if DirAccess.make_dir_recursive_absolute(output_directory) != OK:
		push_error("Could not create capture directory: " + output_directory)
		quit(1)
		return
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	var contact: float = scene.motion.contact_travel / scene.motion.speed
	var growth_step: float = scene.motion.GROWTH_DISTANCE / scene.motion.speed
	await _capture(0.0, "motion-start-v7.png")
	await _capture(0.0, "motion-start-guides-v7.png", true)
	await _capture(contact, "motion-contact-v7.png")
	await _capture(contact + growth_step * 0.25, "motion-growth-early-v7.png")
	_check_held_skin(true)
	_check_neck_skin(true)
	await _capture(contact + growth_step * 0.75, "motion-growth-late-v7.png")
	_check_held_skin(false)
	_check_neck_skin(false)
	await _capture(contact + growth_step + 48.0 / scene.motion.speed, "motion-resumed-v7.png")
	await _capture(scene.motion.maximum_travel / scene.motion.speed, "motion-travel-end-v7.png")
	var stop: float = scene.motion.maximum_travel / scene.motion.speed
	await _capture(stop - 0.25, "motion-digestion-v7.png")
	_check_fixed_bulge()
	await _capture(stop + 0.25, "motion-stopped-early-v7.png")
	_check_fixed_bulge()
	stopped_skin = scene.snake_view.get_texture().get_image().get_data()
	await _capture(stop + 1.75, "motion-stopped-late-v7.png")
	_check_fixed_bulge()
	var same_pixels: bool = stopped_skin == scene.snake_view.get_texture().get_image().get_data()
	if not same_pixels:
		failed = true
		push_error("The stopped snake or its swallowed bulge changed pixels")
	var report := FileAccess.open(output_directory + "motion-bulge-checks-v7.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"stopped_pixels_identical": same_pixels, "states": bulge_checks}, "\t") + "\n")
	await _capture(stop + 1.75, "motion-stopped-guides-v7.png", true)
	await _capture(scene.motion.duration, "motion-complete-v7.png")
	if not failed and OS.get_cmdline_user_args().has("--record"):
		await _record()
	print("%s native motion capture · %d rendered states, body coverage, held scales, flowing neck skin and board-fixed bulge" % ["FAIL" if failed else "PASS", rendered_states])
	quit(1 if failed else 0)


func _record() -> void:
	var directory := "/tmp/sinaps-motion-verified-v7/"
	DirAccess.make_dir_recursive_absolute(directory)
	var fps := 24
	var frames := ceili(scene.motion.duration * fps) + 1
	for frame in frames:
		scene.seek_motion(float(frame) / fps)
		scene.set_grid(false)
		for render_pass in 3:
			await process_frame
			RenderingServer.force_draw(false)
		var capture := root.get_texture().get_image().get_region(Review.ART_RECT)
		if capture.save_png(directory + "%04d.png" % frame) != OK:
			failed = true
		if frame % 72 == 0:
			_validate_body()
			print("Recorded frame %d / %d" % [frame, frames])
	print("Native frames · " + directory)


func _check_fixed_bulge() -> void:
	var food: Vector2 = scene.food_center(scene.CONTACT_FOOD_ID)
	var peak: Dictionary = scene.animated_body.sections[0]
	for section: Dictionary in scene.animated_body.sections:
		if section["width"] > peak["width"]:
			peak = section
	var position: Vector2 = peak["center"]
	if position.distance_to(food) > 2.0 or peak["width"] < 1.10:
		failed = true
		push_error("Rendered bulge is not centered on the original rosehip cell")
	bulge_checks.append({"elapsed": scene.motion.elapsed, "travel": scene.motion.travel,
		"food_x": food.x, "food_y": food.y, "mesh_peak_x": position.x,
		"mesh_peak_y": position.y, "width_scale": peak["width"]})
