extends "res://tests/capture_belly_jaw.gd"
## Native assembled layers, bare joins and both turn orders at arena scale.

const MASTER_OUTPUT := "res://art/previews/round-37-belly-jaw/"


func _run() -> void:
	var source_hashes := _capture_source_hashes()
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_feeding(false)
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(MASTER_OUTPUT)
	await _atlas()
	print("Native belly/jaw atlas captured · 64 authored/midpoint states")
	await _routes()
	print("Native belly/jaw routes captured · %d states" % turn_states.size())
	if failures.is_empty() and OS.get_cmdline_user_args().has("--record"):
		print("Recording belly/jaw replay to /tmp/sinaps-belly-jaw-v18/")
		await _record("/tmp/sinaps-belly-jaw-v18/")
	_check(source_hashes == _capture_source_hashes(), "runtime sources stayed unchanged throughout native capture")
	var file := FileAccess.open(MASTER_OUTPUT + "native-checks-v18.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"source_sha256": source_hashes, "directions": atlas_states, "curved_states": turn_states, "failures": Array(failures)}, "\t") + "\n")
	file.close()
	for failure in failures:
		push_error(failure)
	print("%s native assembled bandana masters · %d authored/midpoint poses, %d curved/feeding/short states" % ["PASS" if failures.is_empty() else "FAIL", atlas_states.size(), turn_states.size()])
	quit(0 if failures.is_empty() else 1)


func _capture_source_hashes() -> Dictionary:
	var hashes := {}
	for path in ["res://presentation/snake_rig.gd", "res://presentation/snake_skin.gdshader", "res://presentation/snake_neck.gdshader"]:
		hashes[path] = FileAccess.get_file_as_string(path).sha256_text()
	return hashes


func _atlas() -> void:
	var size := Vector2i(144, 144)
	var dressed := Image.create_empty(size.x * 8, size.y * 8, false, Image.FORMAT_RGBA8)
	var bare := dressed.duplicate()
	for index in 64:
		var lower: Dictionary = scene.rig.views[index / 2]
		var upper: Dictionary = scene.rig.views[(index / 2 + 1) % 32]
		var angle: float = lower["angle"]
		if index % 2:
			angle += fposmod(float(upper["angle"]) - angle, TAU) * 0.5
		_set_heading(angle)
		var panel := Vector2i(index % 8, index / 8) * size
		scene.set_bandana(true)
		await _render()
		dressed.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), panel)
		scene.set_bandana(false)
		await _render()
		bare.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), panel)
		atlas_states.append(await _pixels())
	_check(dressed.save_png(MASTER_OUTPUT + "native-dressed-v18.png") == OK, "save dressed directions")
	_check(bare.save_png(MASTER_OUTPUT + "native-bare-v18.png") == OK, "save bare directions")


func _routes() -> void:
	var size := Vector2i(144, 144)
	scene.set_feeding(true)
	for route in 3:
		scene.select_route(route)
		var duration: float = scene.motion.duration
		var sheet := Image.create_empty(size.x * 8, size.y * 8, false, Image.FORMAT_RGBA8)
		for index in 32:
			scene.seek_motion(duration * float(index) / 31.0)
			var panel := Vector2i(index % 8, index / 8)
			scene.set_bandana(true)
			await _render()
			sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), panel * size)
			scene.set_bandana(false)
			await _render()
			sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), (panel + Vector2i(0, 4)) * size)
			var check := await _pixels()
			check["route"] = route
			check["seconds"] = scene.motion.elapsed
			turn_states.append(check)
		_check(sheet.save_png(MASTER_OUTPUT + "route-%d-paired-v18.png" % route) == OK, "save curved dressed/bare pairs")
	for count in [1, 2, 6]:
		scene.set_length(count)
		for route in 3:
			scene.select_route(route)
			for phase in [0.23, 0.47, 0.71]:
				scene.seek_motion(scene.motion.maximum_travel / scene.motion.speed * float(phase))
				var check := await _pixels()
				check["length"] = count
				check["route"] = route
				turn_states.append(check)
	scene.set_length(3)


func _pixels() -> Dictionary:
	scene.set_bandana(false)
	await _render()
	var bare: Image = scene.snake_view.get_texture().get_image()
	var contact := await _contact_pixels()
	_check(contact["shared_pixels"] >= 4, "bare neck and skull share opaque pixels · " + scene.rig.view_key)
	scene.set_bandana(true)
	await _render()
	var dressed: Image = scene.snake_view.get_texture().get_image()
	var head: Vector2 = scene.rig.head_position
	var heading: Vector2 = scene.rig.heading
	var visible_cloth := 0
	var face := 0
	var changed_face := 0
	for y in range(floori(head.y) - 80, ceili(head.y) + 81):
		for x in range(floori(head.x) - 80, ceili(head.x) + 81):
			var pixel := Vector2i(x, y)
			if not Rect2i(Vector2i.ZERO, bare.get_size()).has_point(pixel):
				continue
			var changed := dressed.get_pixelv(pixel) != bare.get_pixelv(pixel)
			visible_cloth += int(changed)
			var local := (Vector2(pixel) + Vector2.ONE * 0.5 - head).rotated(-heading.angle())
			if local.x > -10.0 and bare.get_pixelv(pixel).a > 0.98:
				face += 1
				changed_face += int(changed)
	_check(visible_cloth >= 20, "shared canvas contains visible cloth at " + scene.rig.view_key)
	_check(face >= 20 and changed_face == 0, "cloth preserves the face and muzzle at " + scene.rig.view_key)
	scene.set_bandana(false)
	scene.rig.head_mesh.hide()
	await _render()
	var body: Image = scene.snake_view.get_texture().get_image()
	scene.rig.head_mesh.show()
	scene.rig.body_strip.hide()
	scene.rig.tail_strip.hide()
	await _render()
	var skull: Image = scene.snake_view.get_texture().get_image()
	scene.rig.body_strip.show()
	scene.rig.tail_strip.show()
	var surface := _surface_record(skull, body, bare, head, heading, scene.rig.body_socket)
	return {"direction": scene.rig.view_key, "angle": heading.angle(), "visible_cloth_pixels": visible_cloth, "protected_face_pixels": face, "changed_face_pixels": changed_face, "bare_join": contact, "surface": surface}
