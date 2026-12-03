extends SceneTree
## Captures the live directional rig at the approved arena scale, including turn midpoints.

const Scene := preload("res://presentation/snake_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const OUTPUT := "res://art/previews/round-21-snake/"
var scene: Node2D
var failures := PackedStringArray()
var states: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)


func _render() -> void:
	for frame in 3:
		await process_frame
		RenderingServer.force_draw(false)


func _capture(time: float, name: String, guides := false) -> void:
	scene.seek_motion(time)
	scene.set_grid(guides)
	await _render()
	var capture := root.get_texture().get_image().get_region(Review.ART_RECT)
	_check(capture.save_png(OUTPUT + name + "-v1.png") == OK, "save " + name)
	var painted: Image = scene.snake_view.get_texture().get_image()
	var gaps: Array[float] = []
	var spikes: Array[float] = []
	for along in range(6, floori(scene.motion.body_length) - 1, 3):
		var position: Vector2 = scene.motion.sample(along)["position"]
		if painted.get_pixelv(Vector2i(position.round())).a < 0.55:
			gaps.append(along)
		if along < scene.rig.tail_join + 8.0 or along > scene.motion.body_length - 120.0:
			continue
		var normal: Vector2 = scene.motion.sample(along)["normal"]
		for side in [-1.0, 1.0]:
			var outside := Vector2i((position + normal * float(side) * 24.0).round())
			if painted.get_pixelv(outside).a >= 0.55:
				spikes.append(along)
	_check(gaps.is_empty(), "centerline gaps in " + name + ": " + str(gaps))
	_check(spikes.is_empty(), "paint outside body envelope in " + name + ": " + str(spikes))
	states.append({"name": name, "time": time, "route": scene.route_index, "initial_cells": scene.length_cells,
		"view": scene.rig.view_key, "jaw_open": scene.rig.jaw_open, "ingestions": scene.motion.ingestion_count,
		"centerline_gaps": gaps, "body_envelope_spikes": spikes, "body_length": scene.motion.body_length, "head": [scene.rig.head_position.x, scene.rig.head_position.y]})


func _time_at_angle(angle: float, after: float) -> float:
	var best := INF
	var chosen := after
	for index in range(ceili(scene.motion.maximum_travel / 0.5) + 1):
		var distance: float = scene.motion.initial_length + index * 0.5
		var time: float = (distance - scene.motion.initial_length) / scene.motion.speed
		if time < after:
			continue
		var heading: Vector2 = scene.motion.sample_rail(distance)["tangent"]
		var error := absf(wrapf(heading.angle() - angle, -PI, PI))
		if error < best:
			best = error
			chosen = time
	return chosen


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	await _capture(0.0, "start")
	var meal: Dictionary = scene.motion.foods[0]
	var contact: float = (float(meal["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
	await _capture(contact - 0.08, "anticipation")
	await _capture(contact, "bite")
	await _capture(contact + 0.34, "growth")
	await _capture(contact + 0.85, "recovery")
	for route in [0, 1]:
		scene.select_route(route)
		var after := 0.0
		var angles := [PI / 4.0, 3.0 * PI / 4.0, -3.0 * PI / 4.0, -PI / 4.0] if route == 0 else [-PI / 4.0, -3.0 * PI / 4.0, 3.0 * PI / 4.0, PI / 4.0]
		for index in angles.size():
			var time := _time_at_angle(angles[index], after)
			await _capture(time, "route-%d-turn-%d" % [route, index])
			after = time + 0.1
		for index in scene.motion.foods.size():
			var food: Dictionary = scene.motion.foods[index]
			var time: float = (float(food["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
			await _capture(time, "route-%d-feeding-%d" % [route, index])
	scene.set_feeding(false)
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		scene.select_route(2)
		var time := _time_at_angle(-PI / 4.0, 0.0)
		await _capture(time, "length-%d-turn" % count, true)
	scene.set_feeding(true)
	scene.set_length(3)
	scene.select_route(0)
	var stopped: float = scene.motion.maximum_travel / scene.motion.speed
	await _capture(stopped + 0.25, "stopped-early")
	var early: PackedByteArray = scene.snake_view.get_texture().get_image().get_data()
	await _capture(stopped + 1.75, "stopped-late")
	var same: bool = early == scene.snake_view.get_texture().get_image().get_data()
	_check(same, "stopped geometry, cloth and digestion retain identical pixels")
	scene.seek_motion(contact)
	scene.set_motion_paused(true)
	await _render()
	var paused: PackedByteArray = scene.snake_view.get_texture().get_image().get_data()
	scene.advance_motion(3.0)
	await _render()
	_check(paused == scene.snake_view.get_texture().get_image().get_data(), "pause retains exact rendered feeding pose")
	scene.set_motion_paused(false)
	if OS.get_cmdline_user_args().has("--record") and failures.is_empty():
		await _record()
	var report := {"engine": Engine.get_version_info(), "states": states, "stopped_pixels_identical": same,
		"failures": Array(failures), "artistic_approval": "pending", "platform": "native macOS"}
	var file := FileAccess.open(OUTPUT + "native-checks-v1.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s native directional snake capture · %d states, all turn quadrants, feeding, short bodies, stopped and pause pixels" % ["PASS" if failures.is_empty() else "FAIL", states.size()])
	quit(0 if failures.is_empty() else 1)


func _record() -> void:
	var frame_dir := OS.get_environment("SINAPS_SNAKE_FRAMES")
	if frame_dir.is_empty():
		frame_dir = "/tmp/sinaps-snake-motion-v1/"
	frame_dir = frame_dir.trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(frame_dir)
	scene.set_grid(false)
	scene.set_length(3)
	scene.select_route(0)
	var fps := 24.0
	for index in range(ceili(scene.motion.duration * fps) + 1):
		scene.seek_motion(minf(index / fps, scene.motion.duration))
		await _render()
		var frame := root.get_texture().get_image().get_region(Review.ART_RECT)
		_check(frame.save_png(frame_dir + "frame-%04d.png" % index) == OK, "save video frame")
	print("Recorded snake frames: " + frame_dir)
