extends "res://tests/capture_snake_head_only.gd"
## Native full-width body/jaw surface readback, without modifying historical captures.

const DEST := "res://art/previews/round-37-belly-jaw/"
const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")
const Rig := preload("res://presentation/snake_rig.gd")
const TILE := Vector2i(128, 128)
var revision := "v18"


func _run() -> void:
	if not OS.get_environment("SINAPS_BELLY_CAPTURE_REVISION").is_empty():
		revision = OS.get_environment("SINAPS_BELLY_CAPTURE_REVISION")
	DirAccess.make_dir_recursive_absolute(DEST)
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
	rig.configure(motion)
	if not rig.issues.is_empty():
		push_error(str(rig.issues))
		quit(1)
		return
	var sheets := {}
	for layer in ["bare", "dressed", "body", "head"]:
		sheets[layer] = Image.create_empty(TILE.x * 8, TILE.y * 8, false, Image.FORMAT_RGBA8)
	var records: Array[Dictionary] = []
	for index in 64:
		var lower: Dictionary = rig.views[index / 2]
		var upper: Dictionary = rig.views[(index / 2 + 1) % 32]
		var angle := float(lower["angle"])
		if index % 2:
			angle += fposmod(float(upper["angle"]) - angle, TAU) * 0.5
		var axis := Vector2.from_angle(angle)
		var center := Vector2(256, 256)
		var curve := Curve2D.new()
		curve.bake_interval = 0.5
		curve.add_point(center - axis * motion.initial_length)
		curve.add_point(center + axis * 100.0)
		motion.curve = curve
		rig.show_bandana = false
		rig.refresh()
		await _render()
		var bare: Image = viewport.get_texture().get_image()
		rig.show_bandana = true
		rig.refresh()
		await _render()
		var dressed: Image = viewport.get_texture().get_image()
		rig.show_bandana = false
		rig.refresh()
		rig.head_mesh.hide()
		await _render()
		var body: Image = viewport.get_texture().get_image()
		rig.head_mesh.show()
		rig.body_strip.hide()
		rig.tail_strip.hide()
		await _render()
		var head: Image = viewport.get_texture().get_image()
		rig.body_strip.show()
		rig.tail_strip.show()
		var images := {"bare": bare, "dressed": dressed, "body": body, "head": head}
		var crop := Rect2i(Vector2i(center) - TILE / 2, TILE)
		var panel := Vector2i(index % 8, index / 8) * TILE
		for layer: String in images:
			sheets[layer].blit_rect(images[layer], crop, panel)
		var record := _surface_record(head, body, bare, center, axis, rig.body_socket)
		record["index"] = index
		record["view"] = rig.view_key
		record["degrees"] = rad_to_deg(fposmod(angle, TAU))
		records.append(record)
	for layer: String in sheets:
		_check(sheets[layer].save_png(DEST + layer + "-" + revision + ".png") == OK, "save " + layer)
	# User-facing close-up: same three troublesome headings, bare above dressed.
	var detail := Image.create_empty(TILE.x * 3, TILE.y * 2, false, Image.FORMAT_RGBA8)
	var selected := [54, 58, 62] # 300, 315, 345 degrees.
	for column in selected.size():
		var index: int = selected[column]
		var rect := Rect2i(Vector2i(index % 8, index / 8) * TILE, TILE)
		for row in 2:
			detail.blit_rect(sheets["bare" if row == 0 else "dressed"], rect, Vector2i(column, row) * TILE)
	detail.resize(detail.get_width() * 3, detail.get_height() * 3, Image.INTERPOLATE_NEAREST)
	_check(detail.save_png(DEST + "right-turn-" + revision + ".png") == OK, "save right turn close-up")
	var file := FileAccess.open(DEST + "surface-" + revision + ".json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"revision": revision, "method": "Cream classification uses opaque warm-neutral pixels (r-g .025..25, g-b .005..25). Sections are measured relative to the posterior-most cream pixel in the isolated painted head, not the calibrated socket. This is diagnostic evidence, not artistic approval.", "poses": records, "failures": Array(failures)}, "\t") + "\n")
	print("%s belly/jaw native layers · 64 authored/midpoint headings" % ["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)


func _cream(color: Color) -> bool:
	return color.a > 0.9 and color.r > 0.35 and color.r - color.g > 0.025 and color.r - color.g < 0.25 and color.g - color.b > 0.005 and color.g - color.b < 0.25


func _surface_record(head: Image, body: Image, combined: Image, center: Vector2, axis: Vector2, socket: Vector2) -> Dictionary:
	var normal := Vector2(-axis.y, axis.x)
	var posterior := INF
	var cream_count := 0
	for y in range(maxi(0, floori(center.y) - 76), mini(head.get_height(), ceili(center.y) + 77)):
		for x in range(maxi(0, floori(center.x) - 76), mini(head.get_width(), ceili(center.x) + 77)):
			if _cream(head.get_pixel(x, y)):
				posterior = minf(posterior, (Vector2(x + 0.5, y + 0.5) - center).dot(axis))
				cream_count += 1
	var samples: Array[Dictionary] = []
	if is_finite(posterior):
		for distance in [-12.0, -8.0, -4.0, -2.0, 0.0, 2.0, 4.0, 8.0]:
			var at: Vector2 = center + axis * (posterior + float(distance))
			samples.append({"from_painted_throat_start": distance, "body_cream": _band(body, at, normal, true), "head_cream": _band(head, at, normal, true), "combined_cream": _band(combined, at, normal, true), "body_opaque": _band(body, at, normal, false)})
	var overlap := 0
	for y in range(roundi(socket.y) - 18, roundi(socket.y) + 19):
		for x in range(roundi(socket.x) - 18, roundi(socket.x) + 19):
			if not Rect2i(Vector2i.ZERO, head.get_size()).has_point(Vector2i(x, y)):
				continue
			if head.get_pixel(x, y).a > 0.9 and body.get_pixel(x, y).a > 0.9:
				overlap += 1
	_check(overlap >= 4, "body overlaps head at angle %.2f" % rad_to_deg(axis.angle()))
	return {"painted_cream_pixels": cream_count, "painted_throat_posterior": posterior if is_finite(posterior) else null, "opaque_overlap": overlap, "sections": samples, "cream_connection": _cream_connection(head, body, combined, center, axis, posterior, socket)}


func _cream_connection(head: Image, body: Image, combined: Image, center: Vector2, axis: Vector2, posterior: float, socket: Vector2 = Vector2.INF) -> Dictionary:
	# Connect classified cream with one-pixel shadow/outline tolerance. Report
	# exposed body cream connected to actual painted-jaw cream, not mere overlap.
	var mask := {}
	var reached := {}
	var queue: Array[Vector2i] = []
	for y in range(maxi(0, floori(center.y) - 76), mini(head.get_height(), ceili(center.y) + 77)):
		for x in range(maxi(0, floori(center.x) - 76), mini(head.get_width(), ceili(center.x) + 77)):
			var pixel := Vector2i(x, y)
			if _cream(combined.get_pixelv(pixel)):
				mask[pixel] = true
				var along := (Vector2(pixel) + Vector2.ONE * 0.5 - center).dot(axis)
				if _cream(head.get_pixelv(pixel)) and along >= posterior + 12.0:
					reached[pixel] = true
					queue.append(pixel)
	var cursor := 0
	while cursor < queue.size():
		var pixel: Vector2i = queue[cursor]
		cursor += 1
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				var next := pixel + Vector2i(dx, dy)
				if mask.has(next) and not reached.has(next):
					reached[next] = true
					queue.append(next)
	var exposed := 0
	var connected := 0
	var reach := 0.0
	var contact_cream := 0
	var contact_connected := 0
	for pixel: Vector2i in mask:
		var position := Vector2(pixel) + Vector2.ONE * 0.5
		var along := (position - center).dot(axis)
		if socket.is_finite() and position.distance_to(socket) <= 24.0 and head.get_pixelv(pixel).a < 0.1 and _cream(body.get_pixelv(pixel)):
			contact_cream += 1
			contact_connected += int(reached.has(pixel))
		if along < posterior and along >= posterior - 24.0 and head.get_pixelv(pixel).a < 0.1 and _cream(body.get_pixelv(pixel)):
			exposed += 1
			if reached.has(pixel):
				connected += 1
				reach = maxf(reach, posterior - along)
	return {"exposed_body_cream_pixels_in_rear_24px": exposed, "connected_to_painted_jaw": connected, "connected_rear_reach_px": reach, "max_shadow_gap_tolerance_px": 1, "jaw_seed_min_forward_from_posterior_px": 12, "contact_radius_px": 24, "exposed_body_cream_near_socket": contact_cream, "connected_body_cream_near_socket": contact_connected}


func _band(image: Image, center: Vector2, normal: Vector2, cream: bool) -> Variant:
	var low := INF
	var high := -INF
	for index in 161:
		var across := -40.0 + float(index) * 0.5
		var pixel := Vector2i((center + normal * across).floor())
		if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel):
			continue
		var color := image.get_pixelv(pixel)
		if _cream(color) if cream else color.a > 0.9:
			low = minf(low, across)
			high = maxf(high, across)
	return [low, high] if is_finite(low) else null
