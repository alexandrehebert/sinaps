extends SceneTree
## Native readback of the directional blends and the body-to-tail seam.

const Scene := preload("res://presentation/snake_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const Rig := preload("res://presentation/snake_rig.gd")
const HISTORICAL_ORDER := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const HISTORICAL_VIEW_STEP := PI / 4.0
const OUTPUT := "res://art/previews/round-24-snake-continuity/"
var scene: Node2D
var failures := PackedStringArray()
var transitions: Array[Dictionary] = []


func _initialize() -> void:
	if is_equal_approx(Rig.HEAD_SCALE, 1.0):
		push_error("This historical capture requires the v5 rig from its archived sources.")
		quit(1)
		return
	call_deferred("_run")


func _render() -> void:
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)


func _heading_index(time: float) -> int:
	var distance: float = scene.motion.initial_length + time * scene.motion.speed
	var front: Vector2 = scene.motion.sample_rail(distance)["position"]
	var seat: Vector2 = scene.motion.sample_rail(distance - Rig.HEAD_SEAT)["position"]
	return posmod(roundi((front - seat).angle() / HISTORICAL_VIEW_STEP), HISTORICAL_ORDER.size())


func _capture_boundary(time: float, route: int, from: int, to: int) -> void:
	scene.seek_motion(time - 0.000001)
	await _render()
	var anchor := Vector2i(scene.rig.head_position.round())
	var rect := Rect2i(anchor - Vector2i(64, 64), Vector2i(128, 128))
	var left: Image = scene.snake_view.get_texture().get_image().get_region(rect)
	var first: float = scene.rig.neck_material.get_shader_parameter("view_blend")
	scene.seek_motion(time + 0.000001)
	await _render()
	var right: Image = scene.snake_view.get_texture().get_image().get_region(rect)
	var second: float = scene.rig.neck_material.get_shader_parameter("view_blend")
	var total := 0
	var changed := 0
	for y in rect.size.y:
		for x in rect.size.x:
			var a := left.get_pixel(x, y)
			var b := right.get_pixel(x, y)
			if maxf(a.a, b.a) < 0.05:
				continue
			total += 1
			if maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), maxf(absf(a.b - b.b), absf(a.a - b.a))) > 0.075:
				changed += 1
	var state := {"route": route, "from": HISTORICAL_ORDER[from], "to": HISTORICAL_ORDER[to], "seconds": time,
		"before_blend": first, "after_blend": second, "occupied_pixels": total, "changed_pixels": changed}
	transitions.append(state)
	if total < 800 or changed > total * 0.03 or absf(first - 0.5) > 0.001 or absf(second - 0.5) > 0.001:
		failures.append("Rendered view transition: " + str(state))
	if transitions.size() == 1 or transitions.size() == 9:
		var image := root.get_texture().get_image().get_region(Review.ART_RECT)
		if image.save_png(OUTPUT + "route-%d-head-blend-v5.png" % route) != OK:
			failures.append("Could not save head blend capture")


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	scene.set_feeding(false)
	for route in [0, 1]:
		scene.select_route(route)
		var from := _heading_index(0.0)
		for step in range(1, ceili(scene.motion.maximum_travel / scene.motion.speed / 0.02)):
			var time := step * 0.02
			var to := _heading_index(time)
			if from == to:
				continue
			var low := time - 0.02
			var high := time
			for iteration in 18:
				var mid := (low + high) * 0.5
				if _heading_index(mid) == from:
					low = mid
				else:
					high = mid
			await _capture_boundary((low + high) * 0.5, route, from, to)
			from = to
	var tails: Array[Dictionary] = []
	for length in [1, 3, 6]:
		scene.set_length(length)
		scene.select_route(0)
		scene.seek_motion(0.0)
		await _render()
		var pixels: Image = scene.snake_view.get_texture().get_image()
		var transparent := 0
		for offset in range(-4, 5):
			var point: Vector2 = scene.motion.sample(scene.rig.tail_join + offset)["position"]
			for y in range(-3, 4):
				transparent += int(pixels.get_pixelv(Vector2i(point.floor()) + Vector2i(0, y)).a < 0.95)
		tails.append({"length": length, "checked_pixels": 63, "transparent_pixels": transparent})
		if transparent > 0:
			failures.append("Transparent pixels around tail attachment at length %d" % length)
		var frame := root.get_texture().get_image().get_region(Review.ART_RECT)
		if frame.save_png(OUTPUT + "length-%d-tail-fit-v5.png" % length) != OK:
			failures.append("Could not save tail capture")
	if transitions.size() != 16:
		failures.append("Expected sixteen directional transitions")
	var report := {"transitions": transitions, "tail_attachment": tails, "failures": Array(failures)}
	var file := FileAccess.open(OUTPUT + "native-checks-v5.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	for problem in failures:
		push_error(problem)
	print("%s native snake continuity · %d directional boundaries and %d tail lengths" % ["PASS" if failures.is_empty() else "FAIL", transitions.size(), tails.size()])
	if failures.is_empty() and OS.get_cmdline_user_args().has("--record"):
		await _record()
	quit(0 if failures.is_empty() else 1)


func _record() -> void:
	scene.set_length(3)
	scene.set_feeding(true)
	scene.select_route(0)
	var folder := "/tmp/sinaps-snake-continuity-v5/"
	DirAccess.make_dir_recursive_absolute(folder)
	for index in range(ceili(scene.motion.duration * 24.0) + 1):
		scene.seek_motion(minf(index / 24.0, scene.motion.duration))
		await _render()
		var frame := root.get_texture().get_image().get_region(Review.ART_RECT)
		if frame.save_png(folder + "frame-%04d.png" % index) != OK:
			failures.append("Could not save replay frame %d" % index)
			return
