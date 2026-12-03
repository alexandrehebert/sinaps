extends "res://tests/capture_snake_head_only.gd"
## Native coverage at authored headings, between paintings and on curved rails.

const LOCK_OUTPUT := "res://art/previews/round-32-head-locked-bandana/"


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_feeding(false)
	DirAccess.make_dir_recursive_absolute(LOCK_OUTPUT)
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	var version := "before-v13" if baseline else "v13"
	var size := Vector2i(128, 128)
	var sheet := Image.create_empty(size.x * 8, size.y * 8, false, Image.FORMAT_RGBA8)
	for index in 64:
		_set_heading(float(index) * TAU / 64.0)
		scene.set_bandana(true)
		await _render()
		sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), Vector2i(index % 8, index / 8) * size)
		if not baseline:
			atlas_states.append(await _verify_pixels())
	_check(sheet.save_png(LOCK_OUTPUT + "directions-" + version + ".png") == OK, "save native direction sheet")
	if not baseline:
		await _turns_and_coverage()
		if OS.get_cmdline_user_args().has("--record"):
			await _record("/tmp/sinaps-bandana-lock-v13/")
	var report := FileAccess.open(LOCK_OUTPUT + "native-checks-" + version + ".json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"straight_directions": 64, "pixel_checks": atlas_states, "turns": turn_states, "failures": Array(failures)}, "\t") + "\n")
	report.close()
	for failure in failures:
		push_error(failure)
	print("%s native head-locked bandana %s · 64 headings, %d curved states" % ["PASS" if failures.is_empty() else "FAIL", version, turn_states.size()])
	quit(0 if failures.is_empty() else 1)


func _turns_and_coverage() -> void:
	var size := Vector2i(144, 144)
	for route in 3:
		scene.select_route(route)
		var duration: float = scene.motion.maximum_travel / scene.motion.speed
		var sheet := Image.create_empty(size.x * 8, size.y * 8, false, Image.FORMAT_RGBA8)
		for index in 32:
			scene.seek_motion(duration * float(index) / 31.0)
			scene.set_bandana(true)
			await _render()
			var pose: Dictionary = scene.rig.bandana_pose_report()
			var panel := Vector2i(index % 8, index / 8)
			sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), panel * size)
			scene.set_bandana(false)
			await _render()
			sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), (panel + Vector2i(0, 4)) * size)
			turn_states.append({"route": route, "seconds": scene.motion.elapsed, "head_angle": scene.rig.heading.angle(), "bandana": pose, "pixels": await _verify_pixels()})
		_check(sheet.save_png(LOCK_OUTPUT + "route-%d-paired-v13.png" % route) == OK, "save paired curved poses")


func _verify_pixels() -> Dictionary:
	scene.set_bandana(true)
	await _render()
	var dressed: Image = scene.snake_view.get_texture().get_image()
	scene.set_bandana(false)
	await _render()
	var bare: Image = scene.snake_view.get_texture().get_image()
	scene.set_bandana(true)
	for layer in [scene.rig.head_mesh, scene.rig.body_strip, scene.rig.tail_strip]:
		layer.hide()
	await _render()
	var cloth: Image = scene.snake_view.get_texture().get_image()
	for layer in [scene.rig.head_mesh, scene.rig.body_strip, scene.rig.tail_strip]:
		layer.show()
	var socket: Vector2 = scene.rig.body_socket
	var head: Vector2 = scene.rig.head_position
	var axis: Vector2 = scene.rig.heading
	var overlap := 0
	var protected := 0
	var changed_face := 0
	for y in range(floori(head.y) - 70, ceili(head.y) + 71):
		for x in range(floori(head.x) - 70, ceili(head.x) + 71):
			var pixel := Vector2i(x, y)
			if not Rect2i(Vector2i.ZERO, bare.get_size()).has_point(pixel):
				continue
			var world := Vector2(pixel) + Vector2.ONE * 0.5
			var at := (world - socket).rotated(-axis.angle())
			if absf(at.x) <= 20.0 and absf(at.y) <= 24.0 and bare.get_pixelv(pixel).a > 0.9 and cloth.get_pixelv(pixel).a > 0.9:
				overlap += 1
			var face := (world - head).rotated(-axis.angle())
			if face.x >= -10.0 and bare.get_pixelv(pixel).a > 0.9:
				protected += 1
				changed_face += int(dressed.get_pixelv(pixel) != bare.get_pixelv(pixel))
	_check(overlap >= 12, "opaque fabric covers skin at the attachment · %.2f° (%d pixels)" % [rad_to_deg(axis.angle()), overlap])
	_check(protected >= 20 and changed_face == 0, "bandana preserves the face/muzzle · %.2f° (%d changed)" % [rad_to_deg(axis.angle()), changed_face])
	return {"angle_degrees": rad_to_deg(axis.angle()), "opaque_attachment_overlap": overlap, "protected_face_pixels": protected, "changed_face_pixels": changed_face}
