extends SceneTree
## Check the assembled-frame contract, deterministic distance clock and unchanged paint.

const Study := preload("res://presentation/charlie2d/charlie_2d.gd")
var failures := PackedStringArray()
var checks := 0
var scene: Study


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition and not failures.has(message):
		failures.append(message)


func _run() -> void:
	scene = Study.new()
	root.add_child(scene)
	scene.set_paused(true)
	_check(scene.errors.is_empty(), "all complete painted frames load with matching canvas dimensions")
	_check(scene.frame_count() >= 2, "the study contains multiple assembled poses")
	if scene.frame_count() >= 2:
		_check_art_and_frames()
		_check_clock()
	var count := scene.frame_count()
	scene.free()
	await process_frame
	for message in failures:
		push_error(message)
	print("%s Charlie 2D master · %d checks · %d assembled frames · distance clock, exact paint, pause, speed, clamp and repeat" % ["PASS" if failures.is_empty() else "FAIL", checks, count])
	quit(0 if failures.is_empty() else 1)


func _check_art_and_frames() -> void:
	_check(scene.sprite.centered == false and scene.sprite.position == Vector2.ZERO, "the assembled canvas is drawn without separate fitting")
	_check(scene.sprite.scale == Vector2.ONE and scene.sprite.rotation == 0.0, "the authored silhouette is neither warped nor rotated")
	_check(scene.viewport.size == scene.frame_size, "native viewport uses the exact frame canvas")
	_check(scene.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "native painting uses nearest filtering")
	_check(scene.sprite.get_child_count() == 0, "complete Charlie has no independently fitted face, neck or garment")
	for i in scene.frame_count():
		var frame: Dictionary = scene.manifest.frames[i]
		var source := Image.new()
		var decoded := source.load_png_from_buffer(FileAccess.get_file_as_bytes(Study.ART_DIRECTORY + str(frame.file)))
		_check(decoded == OK, "source PNG decodes for direct paint comparison")
		if decoded != OK:
			continue
		var displayed := scene.frames[i].get_image()
		source.convert(Image.FORMAT_RGBA8)
		displayed.convert(Image.FORMAT_RGBA8)
		_check(source.get_data() == displayed.get_data(), "runtime texture preserves every exported RGBA value")
		scene.seek_distance((float(i) + 0.5) * scene.frame_spacing)
		_check(scene.current_frame() == i, "distance interval selects its authored pose")
		_check(scene.sprite.texture == scene.frames[i], "selected whole pose appears without blending")
		if i > 0:
			scene.seek_distance(float(i) * scene.frame_spacing - 0.001)
			_check(scene.current_frame() == i - 1, "the preceding authored frame holds until the distance boundary")
			scene.seek_distance(float(i) * scene.frame_spacing)
			_check(scene.current_frame() == i, "the next frame starts at the exact distance boundary")


func _check_clock() -> void:
	scene.loop = false
	scene.seek(-1.0)
	_check(scene.travel_distance == 0.0 and scene.current_frame() == 0, "negative seeks clamp to the first frame")
	scene.seek(10000.0)
	_check(scene.travel_distance == scene.total_distance() and scene.current_frame() == scene.frame_count() - 1, "completed movement holds the final pose")
	scene.seek_distance(scene.frame_spacing * minf(2.5, float(scene.frame_count()) - 0.5))
	var before := scene.travel_distance
	var index := scene.current_frame()
	var texture := scene.sprite.texture
	scene.set_paused(true)
	scene._process(0.75)
	_check(scene.travel_distance == before and scene.current_frame() == index and scene.sprite.texture == texture, "pause freezes travel and selected painting")
	scene.set_speed(scene.base_speed * 0.25)
	_check(scene.travel_distance == before and scene.current_frame() == index, "speed changes do not move the snake or switch its pose")
	scene.seek(before / scene.speed)
	_check(is_equal_approx(scene.travel_distance, before) and scene.current_frame() == index, "quarter speed reaches the same pose at the same travelled distance")
	scene.set_speed(scene.base_speed * 2.0)
	scene.seek(before / scene.speed)
	_check(is_equal_approx(scene.travel_distance, before) and scene.current_frame() == index, "double speed reaches the same pose at the same travelled distance")
	scene.set_paused(false)
	scene._process(0.01)
	_check(is_equal_approx(scene.travel_distance, before + scene.speed * 0.01), "one playback clock advances distance at the selected speed")
	scene.loop = true
	scene.seek_distance(scene.total_distance() + scene.frame_spacing * 0.5)
	_check(is_equal_approx(scene.travel_distance, scene.frame_spacing * 0.5) and scene.current_frame() == 0, "repeat wraps by the complete authored distance")
	scene.loop = false
	scene.step_frame(1)
	_check(scene.paused and scene.current_frame() == 1, "frame stepping pauses and selects the next whole painting")
	scene.step_frame(-1)
	_check(scene.paused and scene.current_frame() == 0, "reverse stepping selects the preceding whole painting")
	scene.restart()
	_check(not scene.paused and scene.travel_distance == 0.0 and scene.current_frame() == 0, "restart restores the initial painting and clock")
