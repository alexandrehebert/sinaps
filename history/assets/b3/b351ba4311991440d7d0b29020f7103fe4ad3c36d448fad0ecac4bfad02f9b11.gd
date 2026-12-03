extends SceneTree
## Native shader/repeat probe, separate from route/geometry regression.
const Rig := preload("res://presentation/charlie2d/perspective_rig_2d.gd")
const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const OUTPUT := "res://art/previews/round-42-charlie-2d-perspective/"
var view: SubViewport
var rig: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var revision := "v2"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="):
			revision = argument.trim_prefix("--revision=")
	root.size = Vector2i(744, 256)
	view = SubViewport.new()
	view.size = Vector2i(744, 256)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	var background := ColorRect.new()
	background.size = Vector2(744, 256)
	background.color = Color("28232e")
	view.add_child(background)
	var motion := Motion.new()
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(13, 0)]
	motion.configure(cells, 480.0)
	rig = Rig.new()
	view.add_child(rig)
	rig.configure(motion)
	rig.set_pose_override(0.0, 480.0, Vector2(600, 128))
	for i in 2:
		await process_frame
		RenderingServer.force_draw(false)
	var actual := view.get_texture().get_image()
	var source := Image.new()
	source.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/exports/arena-review-v4/charlie-east-finish-v1.png"))
	var samples := 0
	var repeated_samples := 0
	var failures := 0
	var max_error := 0.0
	var worst: Dictionary = {}
	for y in [122, 128, 134]:
		for x in range(164, 580, 3):
			var uv := _uv_at(Vector2(x + 0.5, y + 0.5))
			if not uv.is_finite():
				failures += 1
				continue
			var texel := Vector2i(floori(fposmod(uv.x, 1.0) * 249.0) + 66, floori(16.5 + clampf(uv.y, 0.0, 1.0) * 17.0))
			var expected := source.get_pixelv(texel)
			var result := actual.get_pixel(x, y)
			var error := maxf(absf(expected.r - result.r), maxf(absf(expected.g - result.g), absf(expected.b - result.b)))
			samples += 1
			repeated_samples += int(uv.x > 1.0)
			if error > max_error:
				max_error = error
				worst = {"screen": [x, y], "actual_rgb": [result.r, result.g, result.b], "source_rgb": [expected.r, expected.g, expected.b], "uv": [uv.x, uv.y], "source_texel": [texel.x, texel.y]}
			failures += int(error > 2.0 / 255.0)
	var success: bool = samples > 400 and repeated_samples > 150 and failures == 0 and rig.issues.is_empty()
	var image_path := OUTPUT + "independent-native-body-" + revision + ".png"
	var report_path := OUTPUT + "independent-native-body-" + revision + ".json"
	if FileAccess.file_exists(image_path) or FileAccess.file_exists(report_path):
		push_error("Refusing to replace native independent readback")
		quit(1)
		return
	actual.save_png(image_path)
	var report := FileAccess.open(report_path, FileAccess.WRITE)
	report.store_string(JSON.stringify({"samples": samples, "samples_beyond_first_texture_repeat": repeated_samples, "failures": failures,
		"maximum_rgb_error": max_error, "tolerance": 2.0 / 255.0, "worst_sample": worst, "native_canvas": [744, 256],
		"scope": "Actual long horizontal body shader RGB compared to approved source texels, with independently interpolated UVs; source-repeat check, not art approval."}, "\t") + "\n")
	print("%s independent native body · %d samples, %d beyond first repeat, %d failures, max RGB error %.6f" % ["PASS" if success else "FAIL", samples, repeated_samples, failures, max_error])
	quit(0 if success else 1)


func _uv_at(point: Vector2) -> Vector2:
	var arrays: Array = rig.body_strip.mesh.surface_get_arrays(0)
	var positions: Variant = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for t in range(0, indices.size(), 3):
		var av: Variant = positions[indices[t]]
		var bv: Variant = positions[indices[t + 1]]
		var cv: Variant = positions[indices[t + 2]]
		var a := Vector2(av.x, av.y)
		var ab := Vector2(bv.x, bv.y) - a
		var ac := Vector2(cv.x, cv.y) - a
		var determinant := ab.cross(ac)
		if absf(determinant) < 0.00001:
			continue
		var relative := point - a
		var wb := relative.cross(ac) / determinant
		var wc := ab.cross(relative) / determinant
		var wa := 1.0 - wb - wc
		if minf(wa, minf(wb, wc)) >= -0.0001:
			return uv[indices[t]] * wa + uv[indices[t + 1]] * wb + uv[indices[t + 2]] * wc
	return Vector2(INF, INF)
