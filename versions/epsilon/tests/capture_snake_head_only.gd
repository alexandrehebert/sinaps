extends SceneTree
## Native atlas fit and turn capture against the live directional rig.

const Scene := preload("res://presentation/snake_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const OUTPUT := "res://art/previews/round-30-skull-collar/"
const PANEL := Vector2i(112, 112)
const SHEET_COLUMNS := 8
var scene: Node2D
var failures := PackedStringArray()
var atlas_states: Array[Dictionary] = []
var turn_states: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _render() -> void:
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)


func _check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)


func _screen_crop(size: Vector2i) -> Image:
	var center := Vector2i((Review.ORIGIN + scene.rig.head_position).round())
	return root.get_texture().get_image().get_region(Rect2i(center - size / 2, size))


func _set_heading(angle: float) -> void:
	# Use a straight native rail to put the exact authored heading at the same
	# screen position. The normal path and rig supply the body and skull.
	var forward := Vector2.from_angle(angle)
	var center := Vector2(330, 318)
	var curve := Curve2D.new()
	curve.bake_interval = 0.5
	curve.add_point(center - forward * scene.motion.initial_length)
	curve.add_point(center + forward * 100.0)
	scene.motion.curve = curve
	scene.seek_motion(0.0)


func _contact_pixels() -> Dictionary:
	scene.rig.head_mesh.hide()
	await _render()
	var neck: Image = scene.snake_view.get_texture().get_image()
	scene.rig.head_mesh.show()
	scene.rig.body_strip.hide()
	scene.rig.tail_strip.hide()
	await _render()
	var skull: Image = scene.snake_view.get_texture().get_image()
	scene.rig.body_strip.show()
	scene.rig.tail_strip.show()
	await _render()
	var pose: Dictionary = scene.rig.head_pose_report()
	var socket := Vector2i(Vector2(pose["socket"]).round())
	var tip := Vector2i(Vector2(pose["neck_tip"]).floor())
	var overlap := 0
	for y in range(-12, 13):
		for x in range(-12, 13):
			var pixel := socket + Vector2i(x, y)
			if neck.get_pixelv(pixel).a > 0.55 and skull.get_pixelv(pixel).a > 0.55:
				overlap += 1
	return {"shared_pixels": overlap, "skull_alpha_at_tip": skull.get_pixelv(tip).a}


func _capture_atlas() -> void:
	scene.select_route(0)
	scene.set_feeding(false)
	var views: Array = scene.rig.views
	var rows := ceili(float(views.size()) / SHEET_COLUMNS)
	var dressed := Image.create_empty(PANEL.x * SHEET_COLUMNS, PANEL.y * rows, false, Image.FORMAT_RGBA8)
	var bare := Image.create_empty(PANEL.x * SHEET_COLUMNS, PANEL.y * rows, false, Image.FORMAT_RGBA8)
	for index in views.size():
		var entry: Dictionary = views[index]
		_set_heading(float(entry["angle"]))
		var key: String = entry["id"]
		_check(scene.rig.view_key == key, "the normal renderer selects authored direction " + key)
		var blend: float = scene.rig.neck_material.get_shader_parameter("view_blend")
		_check(blend < 0.001, "the exact authored angle uses only its own painting · " + key)
		scene.set_bandana(true)
		await _render()
		var panel := Vector2i(index % SHEET_COLUMNS, floori(float(index) / SHEET_COLUMNS)) * PANEL
		dressed.blit_rect(_screen_crop(PANEL), Rect2i(Vector2i.ZERO, PANEL), panel)
		scene.set_bandana(false)
		await _render()
		bare.blit_rect(_screen_crop(PANEL), Rect2i(Vector2i.ZERO, PANEL), panel)
		if is_equal_approx(float(entry["angle"]), PI * 1.5):
			var pair := Image.create_empty(PANEL.x * 2, PANEL.y, false, Image.FORMAT_RGBA8)
			var area := Rect2i(panel, PANEL)
			pair.blit_rect(dressed, area, Vector2i.ZERO)
			pair.blit_rect(bare, area, Vector2i(PANEL.x, 0))
			pair.resize(PANEL.x * 6, PANEL.y * 3, Image.INTERPOLATE_NEAREST)
			_check(pair.save_png(OUTPUT + "rear-neck-fit-v11.png") == OK, "save paired rear view")
		var contact := await _contact_pixels()
		_check(contact["shared_pixels"] >= 4, "skull and exposed neck overlap at authored direction " + key)
		atlas_states.append({"direction": key, "angle_degrees": rad_to_deg(float(entry["angle"])), "blend": blend, "contact": contact})
	_check(dressed.save_png(OUTPUT + "directions-bandana-v11.png") == OK, "save clothed atlas")
	_check(bare.save_png(OUTPUT + "directions-bare-v11.png") == OK, "save bare atlas")


func _capture_turns() -> void:
	var frame_size := Vector2i(132, 132)
	for route in [0, 1]:
		scene.select_route(route)
		var before: String = scene.rig.view_key
		var duration: float = scene.motion.maximum_travel / scene.motion.speed
		var selected: Array[float] = []
		for step in range(1, ceili(duration / 0.025)):
			var time := step * 0.025
			scene.seek_motion(time)
			var after: String = scene.rig.view_key
			if before != after:
				selected.append(time)
			before = after
		_check(selected.size() >= 16, "regular route shows the denser direction sequence")
		var columns := 8
		var rows := ceili(float(selected.size()) / columns)
		var sheet := Image.create_empty(frame_size.x * columns, frame_size.y * rows * 2, false, Image.FORMAT_RGBA8)
		for index in selected.size():
			var time := selected[index]
			scene.seek_motion(time)
			var column := index % columns
			var row := floori(float(index) / columns)
			scene.set_bandana(true)
			await _render()
			sheet.blit_rect(_screen_crop(frame_size), Rect2i(Vector2i.ZERO, frame_size), Vector2i(column, row) * frame_size)
			scene.set_bandana(false)
			await _render()
			sheet.blit_rect(_screen_crop(frame_size), Rect2i(Vector2i.ZERO, frame_size), Vector2i(column, rows + row) * frame_size)
			var contact := await _contact_pixels()
			_check(contact["shared_pixels"] >= 4, "head and visible neck stay joined on route %d at %.3f seconds" % [route, time])
			turn_states.append({"route": route, "seconds": time, "direction": scene.rig.view_key, "contact": contact})
		_check(sheet.save_png(OUTPUT + "route-%d-turns-v11.png" % route) == OK, "save paired turns")


func _record(folder := "/tmp/sinaps-head-only-v11/") -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	scene.set_feeding(true)
	var index := 0
	var panel_size := Vector2i(160, 160)
	var frame := Image.create_empty(panel_size.x * 4, panel_size.y * 2, false, Image.FORMAT_RGBA8)
	for route in [0, 1]:
		scene.select_route(route)
		for tick in range(ceili(scene.motion.duration * 24.0) + 1):
			scene.seek_motion(minf(tick / 24.0, scene.motion.duration))
			for dressed in [true, false]:
				scene.set_bandana(dressed)
				await _render()
				var panel := _screen_crop(panel_size)
				panel.resize(panel_size.x * 2, panel_size.y * 2, Image.INTERPOLATE_NEAREST)
				frame.blit_rect(panel, Rect2i(Vector2i.ZERO, panel.get_size()), Vector2i(0 if dressed else panel_size.x * 2, 0))
			_check(frame.save_png(folder + "frame-%04d.png" % index) == OK, "save motion frame")
			index += 1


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
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	await _capture_atlas()
	await _capture_turns()
	if failures.is_empty() and OS.get_cmdline_user_args().has("--record"):
		await _record()
	var report := {"authored_directions": atlas_states, "route_turn_samples": turn_states, "failures": Array(failures)}
	var file := FileAccess.open(OUTPUT + "native-checks-v11.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	for problem in failures:
		push_error(problem)
	print("%s native head-only atlas · %d authored angles and %d dressed/bare turn poses" % ["PASS" if failures.is_empty() else "FAIL", atlas_states.size(), turn_states.size()])
	quit(0 if failures.is_empty() else 1)
