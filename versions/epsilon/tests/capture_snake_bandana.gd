extends "res://tests/capture_snake_head_only.gd"
## Native fit of the complete directional bandana at authored headings and in turns.

const BANDANA_OUTPUT := "res://art/previews/round-28-bandana/"
const ATLAS_PANEL := Vector2i(132, 132)


func _capture_atlas() -> void:
	scene.select_route(0)
	scene.set_feeding(false)
	var views: Array = scene.rig.bandana_views
	var rows := ceili(float(views.size()) / SHEET_COLUMNS)
	var paired := Image.create_empty(ATLAS_PANEL.x * SHEET_COLUMNS, ATLAS_PANEL.y * rows * 2, false, Image.FORMAT_RGBA8)
	for index in views.size():
		var entry: Dictionary = views[index]
		var expected_angle := float(entry["angle"])
		_set_heading(expected_angle)
		var pose: Dictionary = scene.rig.bandana_pose_report()
		var at_view := absf(wrapf(float(pose["angle"]) - expected_angle, -PI, PI)) < 0.001
		_check(at_view, "the neck renderer reaches authored cloth heading %s" % rad_to_deg(expected_angle))
		var blend := float(pose["blend"])
		_check(minf(blend, 1.0 - blend) < 0.001, "authored heading selects one painted bandana")
		var panel := Vector2i(index % SHEET_COLUMNS, index / SHEET_COLUMNS)
		var coverage := await _capture_pair(paired, ATLAS_PANEL, panel, rows)
		var boundary := await _cloth_boundary(expected_angle)
		atlas_states.append({"angle_degrees": rad_to_deg(expected_angle), "blend": blend, "cloth_pixels": coverage,
			"boundary": boundary})
	_check(paired.save_png(BANDANA_OUTPUT + "directional-bandana-paired-v9.png") == OK, "save paired bandana atlas")


func _cloth_boundary(angle: float) -> Dictionary:
	scene.set_bandana(true)
	var layers: Array[MeshInstance2D] = [scene.rig.body_strip, scene.rig.tail_strip, scene.rig.head_mesh]
	for layer in layers:
		layer.hide()
	var samples: Array[Image] = []
	var size := Vector2i(110, 110)
	for offset in [-0.000001, 0.000001]:
		_set_heading(angle + offset)
		await _render()
		var center: Vector2 = scene.rig.bandana_pose_report()["anchor"]
		var rect := Rect2i(Vector2i(center.round()) - size / 2, size)
		var pixels: Image = scene.snake_view.get_texture().get_image()
		samples.append(pixels.get_region(rect))
	for layer in layers:
		layer.show()
	var visible := 0
	var changed := 0
	for y in size.y:
		for x in size.x:
			var first := samples[0].get_pixel(x, y)
			var second := samples[1].get_pixel(x, y)
			if maxf(first.a, second.a) < 0.1:
				continue
			visible += 1
			if not first.is_equal_approx(second):
				changed += 1
	_check(visible >= 20 and changed <= maxi(25, floori(visible * 0.06)),
		"isolated cloth remains stable across authored angle %.1f° · %d of %d pixels change" % [rad_to_deg(angle), changed, visible])
	return {"visible_pixels": visible, "changed_pixels": changed}


func _capture_pair(sheet: Image, size: Vector2i, panel: Vector2i, rows: int) -> int:
	scene.set_bandana(true)
	await _render()
	var dressed := _bandana_crop(size)
	scene.set_bandana(false)
	await _render()
	var bare := _bandana_crop(size)
	var rect := Rect2i(Vector2i.ZERO, size)
	sheet.blit_rect(dressed, rect, panel * size)
	sheet.blit_rect(bare, rect, (panel + Vector2i(0, rows)) * size)
	var changed := 0
	for y in size.y:
		for x in size.x:
			if dressed.get_pixel(x, y) != bare.get_pixel(x, y):
				changed += 1
	_check(changed >= 20, "visible painted cloth changes at least twenty native pixels")
	return changed


func _bandana_crop(size: Vector2i) -> Image:
	var anchor: Vector2 = scene.rig.bandana_pose_report()["anchor"]
	var center := Vector2i((Review.ORIGIN + anchor.lerp(scene.rig.head_position, 0.5)).round())
	return root.get_texture().get_image().get_region(Rect2i(center - size / 2, size))


func _capture_turns() -> void:
	var size := Vector2i(132, 132)
	const SAMPLES := 32
	var rows := SAMPLES / SHEET_COLUMNS
	for route in [0, 1]:
		scene.select_route(route)
		var duration: float = scene.motion.maximum_travel / scene.motion.speed
		var sheet := Image.create_empty(size.x * SHEET_COLUMNS, size.y * rows * 2, false, Image.FORMAT_RGBA8)
		var intermediate := 0
		for index in SAMPLES:
			var time := duration * float(index) / (SAMPLES - 1)
			scene.seek_motion(time)
			var pose: Dictionary = scene.rig.bandana_pose_report()
			var blend := float(pose["blend"])
			intermediate += int(blend > 0.001 and blend < 0.999)
			var panel := Vector2i(index % SHEET_COLUMNS, index / SHEET_COLUMNS)
			var coverage := await _capture_pair(sheet, size, panel, rows)
			turn_states.append({"route": route, "seconds": time, "angle_degrees": rad_to_deg(float(pose["angle"])),
				"blend": blend, "cloth_pixels": coverage})
		_check(intermediate > 0, "normal turns exercise in-between garment poses")
		_check(sheet.save_png(BANDANA_OUTPUT + "route-%d-bandana-v9.png" % route) == OK, "save paired turn sheet")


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
	DirAccess.make_dir_recursive_absolute(BANDANA_OUTPUT)
	await _capture_atlas()
	await _capture_turns()
	if failures.is_empty() and OS.get_cmdline_user_args().has("--record"):
		await _record("/tmp/sinaps-bandana-v9/")
	var report := {"authored_directions": atlas_states, "route_turn_samples": turn_states, "failures": Array(failures)}
	var file := FileAccess.open(BANDANA_OUTPUT + "native-checks-v9.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	for problem in failures:
		push_error(problem)
	print("%s native directional bandana · %d authored angles and %d dressed/bare turn poses" % ["PASS" if failures.is_empty() else "FAIL", atlas_states.size(), turn_states.size()])
	quit(0 if failures.is_empty() else 1)
