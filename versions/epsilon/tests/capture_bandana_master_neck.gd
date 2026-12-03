extends "res://tests/capture_snake_head_only.gd"
## Bare neck readback: inspect source material and native rear/profile joins.

const NECK_OUTPUT := "res://art/previews/round-33-bandana-master/"
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")

class BareRig extends "res://presentation/snake_rig.gd":
	func _load_bandana_views() -> void:
		var blank := ImageTexture.create_from_image(Image.create_empty(160, 160, false, Image.FORMAT_RGBA8))
		for entry: Dictionary in views:
			entry["cloth_texture"] = blank


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(NECK_OUTPUT)
	var source := Image.load_from_file("res://art/exports/arena-review-v4/charlie-east-finish-v1.png")
	var textures := EastArt.prepare(source, Vector2(393, 30))
	var body: Image = textures.body.get_image()
	var enlarged := body.duplicate()
	enlarged.resize(body.get_width() * 4, body.get_height() * 4, Image.INTERPOLATE_NEAREST)
	_check(enlarged.save_png(NECK_OUTPUT + "neck-source-body-v14.png") == OK, "save body material source")
	for row in [8, 12, 16, 20, 24, 28, 30, 34, 38, 42, 46]:
		var samples := []
		for x in [32, 48, 64, 80, 96]:
			samples.append(body.get_pixel(x, row).to_html())
		print("row %d: %s" % [row, samples])
	var head_source := Image.load_from_file("res://art/exports/snake-rig-v7/e-closed.png")
	for column in [50, 55, 59, 63, 67, 71, 75, 80]:
		var cream := []
		for row in head_source.get_height():
			var paint := head_source.get_pixel(column, row)
			if paint.a > 0.7 and paint.r > 0.33 and paint.r - paint.g > 0.025 and paint.r - paint.g < 0.2 and paint.g - paint.b > 0.035 and paint.g - paint.b < 0.2:
				cream.append(row)
		print("head cream x%d: %s" % [column, cream])
	if OS.get_cmdline_user_args().has("--source-only"):
		quit()
		return
	root.size = Vector2i(512, 512)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var motion := Motion.new()
	motion.configure(Routes.cells(0))
	var rig := BareRig.new()
	viewport.add_child(rig)
	rig.show_bandana = false
	rig.configure(motion)
	if not rig.issues.is_empty():
		push_error(str(rig.issues))
		quit(1)
		return
	var suffix := "after-v14" if OS.get_cmdline_user_args().has("--after") else "before-v14"
	if not OS.get_environment("SINAPS_NECK_CAPTURE_REVISION").is_empty():
		suffix = OS.get_environment("SINAPS_NECK_CAPTURE_REVISION")
	var size := Vector2i(128, 128)
	var sheet := Image.create_empty(size.x * 8, size.y * 4, false, Image.FORMAT_RGBA8)
	for index in rig.views.size():
		var angle := float(rig.views[index]["angle"])
		var forward := Vector2.from_angle(angle)
		var center := Vector2(256, 256)
		var curve := Curve2D.new()
		curve.bake_interval = 0.5
		curve.add_point(center - forward * motion.initial_length)
		curve.add_point(center + forward * 100.0)
		motion.curve = curve
		rig.refresh()
		await _render()
		var pose: Dictionary = rig.head_pose_report()
		var crop: Image = viewport.get_texture().get_image().get_region(Rect2i(Vector2i(center) - size / 2, size))
		sheet.blit_rect(crop, Rect2i(Vector2i.ZERO, size), Vector2i(index % 8, index / 8) * size)
		atlas_states.append({"direction": rig.view_key, "head": center, "socket": pose["socket"]})
		if index in [0, 16, 24]:
			rig.head_mesh.hide()
			await _render()
			var body_pixels: Image = viewport.get_texture().get_image().get_region(Rect2i(Vector2i(center) - size / 2, size))
			body_pixels.save_png(NECK_OUTPUT + "neck-body-%d-" % index + suffix + ".png")
			rig.head_mesh.show()
			rig.body_strip.hide()
			rig.tail_strip.hide()
			await _render()
			var head_pixels: Image = viewport.get_texture().get_image().get_region(Rect2i(Vector2i(center) - size / 2, size))
			head_pixels.save_png(NECK_OUTPUT + "neck-head-%d-" % index + suffix + ".png")
			if index in [0, 16]:
				var socket: Vector2 = rig.body_socket - center + Vector2(size / 2)
				var body_cream := _cream_bounds(body_pixels, roundi((socket - forward * 2.0).x))
				var head_cream := _cream_bounds(head_pixels, roundi((socket + forward * 5.0).x))
				var body_mid := float(body_cream.x + body_cream.y) * 0.5
				var head_mid := float(head_cream.x + head_cream.y) * 0.5
				var alignment := {"direction": rig.view_key, "body_cream": [body_cream.x, body_cream.y], "throat_cream": [head_cream.x, head_cream.y], "cream_center_delta": body_mid - head_mid}
				atlas_states[-1]["ventral_alignment"] = alignment
				print("ventral alignment: ", alignment)
				_check(body_cream.y >= body_cream.x and head_cream.y >= head_cream.x, "native ventral bands exist in both profile layers")
				_check(absi(body_cream.x - head_cream.x) <= 2 and absi(body_cream.y - head_cream.y) <= 2 and absf(body_mid - head_mid) <= 2.0,
					"native belly/throat upper edge, lower edge and center align within two pixels · " + rig.view_key)
			rig.body_strip.show()
			rig.tail_strip.show()
	_check(sheet.save_png(NECK_OUTPUT + "neck-directions-" + suffix + ".png") == OK, "save bare neck directions")
	var file := FileAccess.open(NECK_OUTPUT + "neck-checks-" + suffix + ".json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"directions": atlas_states, "failures": Array(failures)}, "\t") + "\n")
	print("%s bare neck capture · 32 headings" % ["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)


func _cream_bounds(image: Image, column: int) -> Vector2i:
	var low := image.get_height()
	var high := -1
	for row in range(64, 87):
		var paint := image.get_pixel(column, row)
		if paint.a > 0.9 and paint.r > 0.35 and paint.r - paint.g > 0.025 and paint.r - paint.g < 0.25 and paint.g - paint.b > 0.005 and paint.g - paint.b < 0.25:
			low = mini(low, row)
			high = maxi(high, row)
	return Vector2i(low, high)
