extends SceneTree
## Pack the approved East face and drawn turnaround into registered skull-only sprites.

const SOURCE := "res://art/source/round-26-snake-heads/"
const PREVIOUS := "res://art/exports/snake-rig-v3/"
const OUTPUT := "res://art/exports/snake-rig-v7/"
const ANCHOR := Vector2(96, 80)
const CANVAS := Vector2i(160, 160)
const PREVIEW := "res://art/previews/round-26-snake-heads/"
# Use the painted eye visibility and snout direction to order poses whose
# delivered perspective differs from the requested sheet label.
const REASSIGNED_BASE_ANGLES := {3: 52.5, 4: 67.5, 19: 292.5, 20: 307.5}
const EXTRA_ANGLES := [45.0, 60.0, 97.5, 127.5, 300.0, 285.0, 247.5, 232.5]
var failed := false


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var turnaround := Image.load_from_file(SOURCE + "turnaround-24-v1.png")
	var extra := Image.load_from_file(SOURCE + "occlusion-8-v1.png")
	var views: Array[Dictionary] = [_approved_east()]
	for index in range(1, 24):
		views.append(_drawn_view(_cell(turnaround, index, 6, 4), float(REASSIGNED_BASE_ANGLES.get(index, index * 15.0)), "turnaround", index))
	for index in EXTRA_ANGLES.size():
		views.append(_drawn_view(_cell(extra, index, 4, 2), EXTRA_ANGLES[index], "occlusion", index))
	views.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["angle"] < b["angle"])
	var manifest := FileAccess.open(OUTPUT + "manifest.json", FileAccess.WRITE)
	manifest.store_string(JSON.stringify({"views": views, "approved_east_bounds_px": [64, 43],
		"source_sheets": ["turnaround-24-v1.png", "occlusion-8-v1.png"],
		"asset_notes": "Exact approved East head at native size plus 31 drawn head-only directions. Skull sockets are registered on opaque posterior scale pixels. Jaw inserts are produced from the visible cream lower jaw."}, "\t") + "\n")
	manifest.close()
	_save_preview(views)
	print("%s head-only export · %d directions" % ["FAIL" if failed else "PASS", views.size()])
	quit(1 if failed else 0)


func _cell(sheet: Image, index: int, columns: int, rows: int) -> Image:
	var col := index % columns
	var row := index / columns
	var size := sheet.get_size()
	var start := Vector2i(col * size.x / columns, row * size.y / rows)
	var end := Vector2i((col + 1) * size.x / columns, (row + 1) * size.y / rows)
	var crop := sheet.get_region(Rect2i(start, end - start))
	var lo := crop.get_size()
	var hi := Vector2i(-1, -1)
	for y in crop.get_height():
		for x in crop.get_width():
			if crop.get_pixel(x, y).a < 0.55:
				crop.set_pixel(x, y, Color.TRANSPARENT)
			else:
				var pixel := Vector2i(x, y)
				lo = lo.min(pixel)
				hi = hi.max(pixel)
	if hi.x < lo.x or hi.y < lo.y:
		failed = true
		return crop
	return crop.get_region(Rect2i(lo, hi - lo + Vector2i.ONE))


func _approved_east() -> Dictionary:
	var source := Image.load_from_file(PREVIOUS + "head-e-closed.png")
	var open_source := Image.load_from_file(PREVIOUS + "head-e-open.png")
	var mask := Image.load_from_file(PREVIOUS + "approved-face-mask.png")
	var closed := Image.create_empty(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	var opened := closed.duplicate()
	for y in CANVAS.y:
		for x in CANVAS.x:
			var pixel := Vector2i(x, y)
			if mask.get_pixelv(pixel).r > 0.5 or pixel in [Vector2i(114, 73), Vector2i(82, 90)]:
				closed.set_pixelv(pixel, source.get_pixelv(pixel))
			if x >= 69 and y >= 80:
				opened.set_pixelv(pixel, open_source.get_pixelv(pixel))
			else:
				opened.set_pixelv(pixel, closed.get_pixelv(pixel))
	if closed.get_used_rect().size != Vector2i(64, 43):
		failed = true
	return _save("e", 0.0, closed, opened, Vector2(59, 81), Vector2(111, 80), "approved East", 0)


func _drawn_view(crop: Image, degrees: float, sheet: String, frame: int) -> Dictionary:
	var angle := deg_to_rad(degrees)
	var forward := Vector2.from_angle(angle)
	# The approved 64 px side silhouette is the scale reference. The fixed
	# elevated camera shortens the projection when looking down the skull.
	var source_size := Vector2(crop.get_size())
	var size := (source_size * ((64.0 - 8.0 * absf(forward.y)) / maxf(source_size.x, source_size.y))).round()
	crop.resize(int(size.x), int(size.y), Image.INTERPOLATE_LANCZOS)
	var center := ANCHOR - forward * 13.0 - Vector2(0, 8)
	var position := Vector2i((center - size * 0.5).round())
	var closed := Image.create_empty(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	closed.blit_rect(crop, Rect2i(Vector2i.ZERO, crop.get_size()), position)
	var socket := _opaque_near(closed, center - forward * 21.0 + Vector2(0, 7))
	var mouth := _opaque_near(closed, center + forward * 18.0 + Vector2(0, 8))
	var opened := _open_jaw(closed, forward, socket, mouth)
	var id := "view-%03d" % roundi(degrees * 2.0)
	return _save(id, angle, closed, opened, socket, mouth, sheet, frame)


func _opaque_near(image: Image, target: Vector2) -> Vector2:
	var best := INF
	var result := target.round()
	var bounds := image.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var point := Vector2(x, y)
			var distance := point.distance_squared_to(target)
			if distance < best and image.get_pixel(x, y).a >= 0.94:
				result = point
				best = distance
	if not is_finite(best):
		failed = true
	return result


func _open_jaw(closed: Image, forward: Vector2, socket: Vector2, mouth: Vector2) -> Image:
	var opened := closed.duplicate()
	var visibility := smoothstep(-0.9, -0.22, forward.y)
	if visibility < 0.08:
		return opened
	var bounds := closed.get_used_rect()
	# Isolate the warm, pale lower-jaw pixels, retaining the original green snout
	# and eye. Repaint the opened cavity before placing the lowered cream rim.
	for x in range(bounds.position.x, bounds.end.x):
		var first := -1
		var last := -1
		for y in range(maxi(bounds.position.y, floori(mouth.y) - 2), bounds.end.y):
			var c := closed.get_pixel(x, y)
			var along := (Vector2(x, y) - socket).dot(forward)
			if c.a > 0.75 and _is_jaw(c) and along > 11.0:
				if first < 0:
					first = y
				last = y
		if first < 0:
			continue
		var leverage := smoothstep(10.0, maxf(22.0, (mouth - socket).dot(forward)), (Vector2(x, first) - socket).dot(forward))
		var drop := roundi(visibility * leverage * 6.0)
		if drop == 0:
			continue
		for y in range(first, first + drop):
			opened.set_pixel(x, y, Color("#492a2b") if y == first else Color("#79504a"))
		for y in range(first, last + 2):
			opened.set_pixel(x, y + drop, closed.get_pixel(x, y))
	return opened


func _is_jaw(color: Color) -> bool:
	var warm := color.r - color.g
	var cream := color.g - color.b
	return color.r > 0.33 and warm > 0.025 and warm < 0.20 and cream > 0.035 and cream < 0.20


func _save(id: String, angle: float, closed: Image, opened: Image, socket: Vector2, mouth: Vector2, sheet: String, frame: int) -> Dictionary:
	var closed_name := id + "-closed.png"
	var open_name := id + "-open.png"
	if closed.save_png(OUTPUT + closed_name) != OK:
		failed = true
	if opened.save_png(OUTPUT + open_name) != OK:
		failed = true
	return {"id": id, "angle": angle, "anchor": [ANCHOR.x, ANCHOR.y], "socket": [socket.x, socket.y],
		"mouth": [mouth.x, mouth.y], "closed": closed_name, "open": open_name, "source_sheet": sheet, "source_frame": frame}


func _save_preview(views: Array[Dictionary]) -> void:
	DirAccess.make_dir_recursive_absolute(PREVIEW)
	var tile := Vector2i(96, 96)
	var proof := Image.create_empty(tile.x * 8, tile.y * 4, false, Image.FORMAT_RGBA8)
	proof.fill(Color("#453951"))
	for index in views.size():
		var image := Image.load_from_file(OUTPUT + str(views[index]["closed"]))
		var at := Vector2i(index % 8, index / 8) * tile
		proof.blend_rect(image, Rect2i(Vector2i(48, 24), tile), at)
	proof.resize(proof.get_width() * 2, proof.get_height() * 2, Image.INTERPOLATE_NEAREST)
	if proof.save_png(PREVIEW + "head-directions-v7.png") != OK:
		failed = true
