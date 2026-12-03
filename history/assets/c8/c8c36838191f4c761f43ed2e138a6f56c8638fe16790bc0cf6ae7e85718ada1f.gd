extends SceneTree
## Native frame readback: compare game paint to exports, show contact sheet and encode input.

const Study := preload("res://presentation/charlie2d/charlie_2d.gd")
const OUTPUT := "res://art/previews/round-40-charlie-2d-master/"
var scene: Study
var failures := PackedStringArray()
var report: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run")


func _draw() -> void:
	for i in 2:
		await process_frame
		RenderingServer.force_draw(false)


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _run() -> void:
	root.size = Vector2i(1200, 1040)
	scene = Study.new()
	root.add_child(scene)
	scene.set_paused(true)
	_check(scene.errors.is_empty(), "native scene loads the complete assembled artwork")
	if scene.frames.is_empty():
		await _finish()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var suffix := "master-v1"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="):
			suffix = argument.trim_prefix("--revision=")
	for output_name in ["native-frames-" + suffix + ".png", "workshop-" + suffix + ".png", "native-checks-" + suffix + ".json"]:
		if FileAccess.file_exists(OUTPUT + output_name):
			_check(false, "capture revision already exists; use a new suffix to preserve earlier evidence")
			await _finish()
			return
	var columns := 4
	var rows := ceili(float(scene.frame_count()) / float(columns))
	var sheet := Image.create_empty(scene.frame_size.x * columns, scene.frame_size.y * rows, false, Image.FORMAT_RGBA8)
	var exact_pixels := 0
	var comparison_pixels := 0
	var composited_pixels := 0
	var failed_composited_pixels := 0
	var maximum_rgb_difference := 0.0
	var tolerance := 2.0 / 255.0
	var native_frames: Array[Dictionary] = []
	for index in scene.frame_count():
		scene.seek_distance(float(index) * scene.frame_spacing)
		await _draw()
		var actual := scene.viewport.get_texture().get_image()
		actual.convert(Image.FORMAT_RGBA8)
		_check(actual.get_size() == scene.frame_size, "native view has the authored canvas dimensions")
		var source := scene.frames[index].get_image()
		source.convert(Image.FORMAT_RGBA8)
		var opaque := 0
		var equal := 0
		var high_alpha := 0
		var failed_composite := 0
		var frame_maximum_difference := 0.0
		for y in source.get_height():
			for x in source.get_width():
				var pigment := source.get_pixel(x, y)
				if pigment.a >= 0.95:
					high_alpha += 1
					var expected := Color(
						pigment.r * pigment.a + Study.BACKGROUND.r * (1.0 - pigment.a),
						pigment.g * pigment.a + Study.BACKGROUND.g * (1.0 - pigment.a),
						pigment.b * pigment.a + Study.BACKGROUND.b * (1.0 - pigment.a), 1.0)
					var readback := actual.get_pixel(x, y)
					var difference := maxf(absf(expected.r - readback.r), maxf(absf(expected.g - readback.g), absf(expected.b - readback.b)))
					frame_maximum_difference = maxf(frame_maximum_difference, difference)
					if difference > tolerance:
						failed_composite += 1
				if pigment.a == 1.0:
					opaque += 1
					if pigment.is_equal_approx(actual.get_pixel(x, y)):
						equal += 1
		_check(equal == opaque, "fully opaque painted pixels survive native rendering unchanged")
		_check(high_alpha > 0 and failed_composite == 0, "all source pixels with alpha >= 0.95 render with correct background composition within 2/255 RGB")
		composited_pixels += high_alpha
		failed_composited_pixels += failed_composite
		maximum_rgb_difference = maxf(maximum_rgb_difference, frame_maximum_difference)
		exact_pixels += equal
		comparison_pixels += opaque
		sheet.blit_rect(actual, Rect2i(Vector2i.ZERO, scene.frame_size), Vector2i(index % columns, index / columns) * scene.frame_size)
		native_frames.append({"frame": index, "opaque_source_pixels": opaque, "exact_native_pixels": equal, "composited_source_pixels": high_alpha, "failed_composited_pixels": failed_composite, "maximum_rgb_difference": frame_maximum_difference})
	_check(sheet.save_png(OUTPUT + "native-frames-" + suffix + ".png") == OK, "save native frame sheet")
	scene.seek_distance(scene.frame_spacing * floor(float(scene.frame_count()) * 0.5))
	await _draw()
	_check(root.get_texture().get_image().save_png(OUTPUT + "workshop-" + suffix + ".png") == OK, "save native workshop")
	var paused_image := scene.viewport.get_texture().get_image()
	var paused_distance := scene.travel_distance
	scene._process(0.75)
	await _draw()
	var paused_pixels_identical := scene.travel_distance == paused_distance and paused_image.get_data() == scene.viewport.get_texture().get_image().get_data()
	_check(paused_pixels_identical, "paused native view is pixel identical")
	report = {"revision": suffix, "native_size": [scene.frame_size.x, scene.frame_size.y], "frame_count": scene.frame_count(), "opaque_source_pixels": comparison_pixels, "exact_native_pixels": exact_pixels, "composited_source_pixels": composited_pixels, "failed_composited_pixels": failed_composited_pixels, "maximum_rgb_difference": maximum_rgb_difference, "rgb_tolerance": tolerance, "minimum_composited_source_alpha": 0.95, "background": Study.BACKGROUND.to_html(), "paint_readback_scope": "Render preservation of exported frames, not reference likeness or pose quality.", "paused_pixels_identical": paused_pixels_identical, "frames": native_frames, "failures": Array(failures)}
	if OS.get_cmdline_user_args().has("--record"):
		await _record(suffix)
	report["failures"] = Array(failures)
	var file := FileAccess.open(OUTPUT + "native-checks-" + suffix + ".json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	await _finish()


func _record(suffix: String) -> void:
	var directory := "/tmp/sinaps-charlie2d-" + suffix + "/"
	if DirAccess.dir_exists_absolute(directory):
		_check(false, "recording revision directory already exists; choose a new revision to preserve earlier frames")
		return
	_check(DirAccess.make_dir_recursive_absolute(directory) == OK, "create revision-specific native recording directory")
	var recording_fps := 24
	var frame_total := 144
	var first_hold := 0.5
	var normal_duration := scene.total_distance() / scene.base_speed
	var final_hold := 0.5
	var slow_start := first_hold + normal_duration + final_hold
	var slow_duration := normal_duration / 0.25
	var crop := Rect2i(0, 0, 1040, 720)
	scene.loop = false
	for index in frame_total:
		var time := float(index) / float(recording_fps)
		var mode := "NORMAL TURN / 1x speed"
		if time < slow_start:
			scene.set_speed(scene.base_speed)
			scene.seek(clampf(time - first_hold, 0.0, normal_duration))
		else:
			mode = "SLOW REVIEW / quarter speed"
			scene.set_speed(scene.base_speed * 0.25)
			scene.seek(clampf(time - slow_start, 0.0, slow_duration))
		scene.status.text = mode + "   ·   " + scene.status.text
		await _draw()
		var workshop := root.get_texture().get_image()
		_check(workshop.get_width() >= crop.size.x and workshop.get_height() >= crop.size.y, "native workshop contains the requested recording crop")
		_check(workshop.get_region(crop).save_png(directory + "frame-%04d.png" % index) == OK, "save native workshop video frame")
	report["video"] = {"directory": directory, "frames": frame_total, "fps": recording_fps, "duration_seconds": float(frame_total) / recording_fps, "revision": suffix, "recorded_size": [crop.size.x, crop.size.y], "native_art_size": [scene.frame_size.x, scene.frame_size.y], "initial_hold_seconds": first_hold, "normal_turn_seconds": normal_duration, "normal_final_hold_seconds": final_hold, "slow_turn_start_seconds": slow_start, "slow_turn_seconds": slow_duration, "slow_speed_multiplier": 0.25}


func _finish() -> void:
	if is_instance_valid(scene):
		scene.free()
	await process_frame
	for message in failures:
		push_error(message)
	print("%s native Charlie 2D master · assembled frames, exact opaque and composited paint readback, pause" % ("PASS" if failures.is_empty() else "FAIL"))
	quit(0 if failures.is_empty() else 1)
