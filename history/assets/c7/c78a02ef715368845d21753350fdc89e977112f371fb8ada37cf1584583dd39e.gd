extends "res://tests/capture_snake_head_only.gd"
## Independent v15 diagnosis: static shoulder coverage and curve differential.

const DIAG_OUTPUT := "res://art/previews/round-34-neck-shoulder/"
const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")
const Rig := preload("res://presentation/snake_rig.gd")


func _run() -> void:
	var revision := OS.get_environment("SINAPS_SHOULDER_REVISION")
	if revision.is_empty():
		revision = "v15"
	DirAccess.make_dir_recursive_absolute(DIAG_OUTPUT)
	root.size = Vector2i(512, 512)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var motion := Motion.new()
	motion.configure(Routes.cells(0))
	var rig := Rig.new()
	viewport.add_child(rig)
	rig.show_bandana = false
	rig.configure(motion)
	if not rig.issues.is_empty():
		push_error(str(rig.issues))
		quit(1)
		return
	var size := Vector2i(128, 128)
	var sheet := Image.create_empty(size.x * 8, size.y * 4, false, Image.FORMAT_RGBA8)
	var bodies := sheet.duplicate()
	var heads := sheet.duplicate()
	var report: Array[Dictionary] = []
	for index in rig.views.size():
		var angle := float(rig.views[index]["angle"])
		var axis := Vector2.from_angle(angle)
		var center := Vector2(256, 256)
		var curve := Curve2D.new()
		curve.bake_interval = 0.5
		curve.add_point(center - axis * motion.initial_length)
		curve.add_point(center + axis * 100.0)
		motion.curve = curve
		rig.refresh()
		await _render()
		var crop_rect := Rect2i(Vector2i(center) - size / 2, size)
		var panel := Vector2i(index % 8, index / 8) * size
		sheet.blit_rect(viewport.get_texture().get_image().get_region(crop_rect), Rect2i(Vector2i.ZERO, size), panel)
		rig.head_mesh.hide()
		await _render()
		var body: Image = viewport.get_texture().get_image()
		bodies.blit_rect(body.get_region(crop_rect), Rect2i(Vector2i.ZERO, size), panel)
		rig.head_mesh.show()
		rig.body_strip.hide()
		rig.tail_strip.hide()
		await _render()
		var head: Image = viewport.get_texture().get_image()
		heads.blit_rect(head.get_region(crop_rect), Rect2i(Vector2i.ZERO, size), panel)
		var normal := Vector2(-axis.y, axis.x)
		var sections_data: Array[Dictionary] = []
		for along in [-12.0, -8.0, -4.0, 0.0, 2.0, 4.0, 6.0]:
			var at: Vector2 = rig.body_socket + axis * along
			sections_data.append({"along_from_socket": along, "body": _section(body, at, normal), "head": _section(head, at, normal)})
		var exposed := 0
		var exposed_below := 0
		var authored_exposed := 0
		var entry: Dictionary = rig.art[rig.view_key]
		var authored: Vector2 = rig.map_head_point(Rig.point(entry.get("authored_socket", entry["socket"])), entry)
		for y in range(180, 333):
			for x in range(180, 333):
				var point := Vector2(x + 0.5, y + 0.5)
				var delta: Vector2 = point - rig.body_socket
				var along := delta.dot(axis)
				if body.get_pixel(x, y).a > 0.9 and head.get_pixel(x, y).a < 0.1:
					if along >= 0.0 and along <= Rig.NECK_OVERLAP:
						exposed += 1
						exposed_below += int(delta.y > 0.0)
					var authored_along := (point - authored).dot(axis)
					if authored_along >= 0.0 and authored_along <= Rig.NECK_OVERLAP:
						authored_exposed += 1
		report.append({"id": rig.view_key, "angle": angle, "socket_local": [rig.skull_socket.x, rig.skull_socket.y], "head_overlap_exposed_body_pixels": exposed, "authored_overlap_exposed_body_pixels": authored_exposed, "head_overlap_exposed_below_socket_pixels": exposed_below, "sections": sections_data})
		rig.body_strip.show()
		rig.tail_strip.show()
	sheet.save_png(DIAG_OUTPUT + "diagnosis-bare-" + revision + ".png")
	bodies.save_png(DIAG_OUTPUT + "diagnosis-body-" + revision + ".png")
	heads.save_png(DIAG_OUTPUT + "diagnosis-head-" + revision + ".png")
	var curve_report := _curve_differential(motion, rig)
	var file := FileAccess.open(DIAG_OUTPUT + "diagnosis-sections-" + revision + ".json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"static_sections": report, "curve_differential": curve_report}, "\t") + "\n")
	print("PASS diagnostic readback · 32 static shoulder sections; max centerline/normal tangent disagreement %.3f degrees" % curve_report["max_tangent_error_degrees"])
	quit()


func _section(image: Image, center: Vector2, normal: Vector2) -> Array:
	var low := 31.0
	var high := -31.0
	for index in 121:
		var across := -30.0 + float(index) * 0.5
		var pixel := Vector2i((center + normal * across).floor())
		if image.get_pixelv(pixel).a > 0.9:
			low = minf(low, across)
			high = maxf(high, across)
	return [low, high]


func _curve_differential(motion: RefCounted, rig: Node2D) -> Dictionary:
	var worst := 0.0
	var state: Dictionary = {}
	for route in 3:
		motion.configure(Routes.cells(route))
		for index in 151:
			motion.seek(motion.duration * float(index) / 150.0)
			rig.refresh()
			for offset in range(0, 24, 2):
				var along: float = rig.head_distance + rig.skull_socket.x - float(offset)
				var before: Vector2 = rig._neck_path(along - 0.05)["position"]
				var after: Vector2 = rig._neck_path(along + 0.05)["position"]
				var measured := (after - before).normalized()
				var claimed: Vector2 = rig._neck_path(along)["tangent"]
				var error := absf(rad_to_deg(measured.angle_to(claimed)))
				if error > worst:
					worst = error
					state = {"route": route, "seconds": motion.elapsed, "behind_socket": offset, "measured": [measured.x, measured.y], "claimed": [claimed.x, claimed.y]}
	return {"max_tangent_error_degrees": worst, "worst_state": state}
