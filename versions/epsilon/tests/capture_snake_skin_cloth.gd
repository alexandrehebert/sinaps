extends SceneTree
## Captures the live directional rig at the approved arena scale, including turn midpoints.

const Scene := preload("res://presentation/snake_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const OUTPUT := "res://art/previews/round-21-snake-v2/"
var scene: Node2D
var failures := PackedStringArray()
var states: Array[Dictionary] = []
var neck_flow := {}
var view_skin: Array[Dictionary] = []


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
	_check(capture.save_png(OUTPUT + name + "-v2.png") == OK, "save " + name)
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
		"bandana": scene.rig.show_bandana, "view": scene.rig.view_key, "jaw_open": scene.rig.jaw_open, "ingestions": scene.motion.ingestion_count,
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
	scene.set_bandana(false)
	await _capture(0.0, "start-bare")
	scene.set_bandana(true)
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
			scene.set_bandana(false)
			await _capture(time, "route-%d-turn-%d-bare" % [route, index])
			scene.set_bandana(true)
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
		scene.set_bandana(false)
		await _capture(time, "length-%d-turn-bare" % count)
		scene.set_bandana(true)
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
	await _check_neck_flow()
	await _check_view_skin()
	if OS.get_cmdline_user_args().has("--record") and failures.is_empty():
		await _record()
	var report := {"engine": Engine.get_version_info(), "states": states, "neck_flow": neck_flow, "view_switch_skin": view_skin, "stopped_pixels_identical": same,
		"failures": Array(failures), "artistic_approval": "pending", "platform": "native macOS"}
	var file := FileAccess.open(OUTPUT + "native-checks-v2.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s native continuous skin and cloth capture · %d states, all turn quadrants, feeding, short bodies, stopped and pause pixels" % ["PASS" if failures.is_empty() else "FAIL", states.size()])
	quit(0 if failures.is_empty() else 1)


func _check_neck_flow() -> void:
	scene.set_bandana(false)
	scene.set_length(3)
	scene.select_route(0)
	var food: Dictionary = scene.motion.foods[0]
	var contact: float = (float(food["contact_distance"]) - scene.motion.initial_length) / scene.motion.speed
	var first: float = contact + 12.0 / scene.motion.speed
	var second: float = contact + 36.0 / scene.motion.speed
	await _capture(first, "neck-growth-early-bare")
	var tail: float = scene.motion.tail_distance
	var reference: Image = scene.snake_view.get_texture().get_image()
	var samples: Array[Vector2i] = []
	# These pixels start in the moving neck, then become ordinary body while
	# the tail holds. Both surfaces must show the same scales at the same place.
	for remaining in [18.0, 19.0, 20.0, 21.0]:
		var state: Dictionary = scene.motion.sample(scene.motion.body_length - remaining)
		for across in [-5.0, 0.0, 5.0]:
			samples.append(Vector2i((Vector2(state["position"]) + Vector2(state["normal"]) * float(across)).floor()))
	await _capture(second, "neck-growth-late-bare")
	var later: Image = scene.snake_view.get_texture().get_image()
	var unchanged := 0
	var maximum := 0.0
	for position: Vector2i in samples:
		var delta := reference.get_pixelv(position) - later.get_pixelv(position)
		var difference := maxf(absf(delta.r), maxf(absf(delta.g), absf(delta.b)))
		maximum = maxf(maximum, difference)
		unchanged += int(difference < 0.025)
	neck_flow = {"checked_pixels": samples.size(), "matching_pixels": unchanged,
		"maximum_rgb_delta": maximum, "tail_held": absf(scene.motion.tail_distance - tail) < 0.001}
	_check(unchanged >= samples.size() - 1, "neck/body material pixels changed during held-tail growth: " + JSON.stringify(neck_flow))
	_check(absf(scene.motion.tail_distance - tail) < 0.001, "native neck check runs during held-tail growth")
	scene.set_bandana(true)


func _key_at(time: float) -> int:
	var distance: float = scene.motion.initial_length + time * scene.motion.speed
	var tangent: Vector2 = scene.motion.sample_rail(distance)["tangent"]
	return posmod(roundi(tangent.angle() / (PI / 4.0)), 8)


func _check_view_skin() -> void:
	scene.set_feeding(false)
	scene.set_bandana(false)
	scene.set_length(3)
	for route in [0, 1]:
		scene.select_route(route)
		var previous := _key_at(0.0)
		var end: float = scene.motion.maximum_travel / scene.motion.speed
		for step in range(1, ceili(end / 0.01)):
			var time := step * 0.01
			var key := _key_at(time)
			if key == previous:
				continue
			var low := time - 0.01
			var high := time
			for iteration in 22:
				var mid := (low + high) * 0.5
				if _key_at(mid) == previous:
					low = mid
				else:
					high = mid
			var boundary := (low + high) * 0.5
			scene.seek_motion(boundary - 0.000002)
			await _render()
			var before: Image = scene.snake_view.get_texture().get_image()
			var points: Array[Vector2i] = []
			for remaining in range(18, 35):
				var sample: Dictionary = scene.motion.sample(scene.motion.body_length - remaining)
				for across in [-6.0, -3.0, 0.0, 3.0, 6.0]:
					points.append(Vector2i((Vector2(sample["position"]) + Vector2(sample["normal"]) * float(across)).floor()))
			scene.seek_motion(boundary + 0.000002)
			await _render()
			var after: Image = scene.snake_view.get_texture().get_image()
			var unchanged := 0
			var maximum := 0.0
			for pixel: Vector2i in points:
				var difference := before.get_pixelv(pixel) - after.get_pixelv(pixel)
				var delta := maxf(absf(difference.r), maxf(absf(difference.g), absf(difference.b)))
				maximum = maxf(maximum, delta)
				unchanged += int(delta < 0.025)
			var check := {"route": route, "time": boundary, "from": previous, "to": key,
				"matching_pixels": unchanged, "checked_pixels": points.size(), "maximum_rgb_delta": maximum}
			view_skin.append(check)
			_check(unchanged >= points.size() - 4, "skin jumps at a head view switch: " + JSON.stringify(check))
			previous = key
	scene.set_feeding(true)
	scene.set_bandana(true)


func _record() -> void:
	var frame_dir := OS.get_environment("SINAPS_SNAKE_FRAMES")
	if frame_dir.is_empty():
		frame_dir = "/tmp/sinaps-snake-motion-v2/"
	frame_dir = frame_dir.trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(frame_dir)
	var comparison_dir := frame_dir.trim_suffix("/") + "-comparison/"
	DirAccess.make_dir_recursive_absolute(comparison_dir)
	scene.set_grid(false)
	scene.set_length(3)
	scene.select_route(0)
	var fps := 24.0
	for index in range(ceili(scene.motion.duration * fps) + 1):
		scene.set_bandana(true)
		scene.seek_motion(minf(index / fps, scene.motion.duration))
		await _render()
		var screen := root.get_texture().get_image()
		var frame := screen.get_region(Review.ART_RECT)
		_check(frame.save_png(frame_dir + "frame-%04d.png" % index) == OK, "save video frame")
		var crop := Rect2i(Vector2i((Review.ORIGIN + scene.rig.head_position).round()) - Vector2i(112, 112), Vector2i(224, 224))
		var dressed := screen.get_region(crop)
		scene.set_bandana(false)
		await _render()
		var bare := root.get_texture().get_image().get_region(crop)
		dressed.resize(448, 448, Image.INTERPOLATE_NEAREST)
		bare.resize(448, 448, Image.INTERPOLATE_NEAREST)
		var comparison := Image.create_empty(896, 448, false, Image.FORMAT_RGBA8)
		comparison.blit_rect(dressed, Rect2i(0, 0, 448, 448), Vector2i.ZERO)
		comparison.blit_rect(bare, Rect2i(0, 0, 448, 448), Vector2i(448, 0))
		_check(comparison.save_png(comparison_dir + "frame-%04d.png" % index) == OK, "save comparison frame")
	scene.set_bandana(true)
	print("Recorded snake frames: " + frame_dir)
