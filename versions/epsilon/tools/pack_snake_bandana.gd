extends SceneTree
## Register the authored collar opening to the neck and export at arena scale.

const SOURCE := "res://art/source/round-28-bandana/turnaround-16-v1.png"
const OUTPUT := "res://art/exports/snake-bandana-v10/"
const PREVIEW := "res://art/previews/round-29-rear-join/"
const ANCHOR := Vector2(48, 48)
const TILE_SIZE := 320.0
const SIZE := 96
# Opening center and radii measured on each painted tile at 320 × 320.
const OPENINGS := [
	Vector4(176, 111, 57, 10), Vector4(167, 123, 47, 19),
	Vector4(158, 122, 48, 27), Vector4(153, 127, 47, 33),
	Vector4(163, 118, 46, 35), Vector4(158, 119, 49, 31),
	Vector4(141, 119, 49, 25), Vector4(124, 115, 56, 21),
	Vector4(138, 106, 57, 17), Vector4(131, 107, 54, 18),
	Vector4(127, 104, 44, 22), Vector4(132, 110, 42, 29),
	Vector4(155, 102, 45, 23), Vector4(142, 101, 48, 20),
	Vector4(151, 101, 55, 16), Vector4(144, 104, 59, 10),
]


func _initialize() -> void:
	var sheet := Image.load_from_file(SOURCE)
	if sheet == null or sheet.is_empty():
		push_error("The bandana turnaround sheet is missing")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	DirAccess.make_dir_recursive_absolute(PREVIEW)
	var views: Array[Dictionary] = []
	var preview := Image.create_empty(SIZE * 4, SIZE * 4, false, Image.FORMAT_RGBA8)
	preview.fill(Color("#47384f"))
	var failed := false
	for index in OPENINGS.size():
		var tile := Vector2i(index % 4, index / 4)
		var rect := _tile_rect(sheet.get_size(), tile)
		var angle := float(index) * TAU / float(OPENINGS.size())
		var sprite := _pack(sheet.get_region(rect), index, angle)
		var filename := "bandana-%02d.png" % index
		if sprite.get_used_rect().size.x < 18 or sprite.get_used_rect().size.y < 18 or sprite.save_png(OUTPUT + filename) != OK:
			failed = true
		preview.blend_rect(sprite, Rect2i(0, 0, SIZE, SIZE), tile * SIZE)
		views.append({"angle": angle, "image": filename, "anchor": [ANCHOR.x, ANCHOR.y], "source_tile": index})
	var manifest := FileAccess.open(OUTPUT + "manifest.json", FileAccess.WRITE)
	manifest.store_string(JSON.stringify({"views": views, "source": SOURCE, "directions": 16}, "\t") + "\n")
	manifest.close()
	preview.resize(SIZE * 8, SIZE * 8, Image.INTERPOLATE_NEAREST)
	if preview.save_png(PREVIEW + "bandana-directions-v10.png") != OK:
		failed = true
	print("%s bandana export · %d separately drawn directions" % ["FAIL" if failed else "PASS", views.size()])
	quit(1 if failed else 0)


func _tile_rect(size: Vector2i, tile: Vector2i) -> Rect2i:
	var start := size * tile / 4
	var end := size * (tile + Vector2i.ONE) / 4
	return Rect2i(start, end - start)


func _pack(tile: Image, index: int, angle: float) -> Image:
	var opening: Vector4 = OPENINGS[index]
	var center := Vector2(opening.x, opening.y)
	var radius := Vector2(opening.z, opening.w)
	var result := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var scale := Vector2(tile.get_size()) / TILE_SIZE
	var source_bounds := Rect2i(Vector2i.ZERO, tile.get_size())
	for y in SIZE:
		for x in SIZE:
			# Fit the transverse span of the collar to the neck. The fabric
			# falls backward, given by the longitudinal direction.
			var local := (Vector2(x, y) + Vector2.ONE * 0.5 - ANCHOR).rotated(-angle - PI * 0.5)
			var offset := local / Vector2(0.20, 0.16)
			var source := Vector2i(((center + offset) * scale).floor())
			if not source_bounds.has_point(source):
				continue
			var pixel := tile.get_pixelv(source)
			# Reveal neck skin through the painted opening, preserving its rim.
			var opening_weight := (offset / radius).length_squared()
			if pixel.a >= 0.55 and opening_weight >= 0.82:
				pixel.a *= smoothstep(0.82, 1.12, opening_weight)
				result.set_pixel(x, y, pixel)
	return result
