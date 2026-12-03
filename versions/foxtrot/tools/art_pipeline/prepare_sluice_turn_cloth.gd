extends SceneTree
## Extract source paint from the approved east profile at its original pixel pitch.
## Each piece is cut independently so its neck attachment can be projected in depth.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-sequential-cloth-v1.png"
const CELL := 64
const ANCHOR := Vector2i(32, 24)
const PROFILE_ORIGIN := Vector2i(225, 160)
const ROOTS: Array[Vector2i] = [Vector2i(79, 53), Vector2i(70, 45)]
const MATTES := [
	# The folded cloth starts where the jaw covers it, then tapers under the neck.
	[Vector2(73, 41), Vector2(77, 46), Vector2(85, 49), Vector2(95, 53),
		Vector2(105, 53), Vector2(109, 51), Vector2(109, 60), Vector2(106, 69),
		Vector2(101, 78), Vector2(92, 89), Vector2(89, 89), Vector2(84, 82),
		Vector2(79, 74), Vector2(74, 66), Vector2(70, 58), Vector2(69, 50)],
	# Both tied ends and the tied center are one connected piece.
	[Vector2(41, 48), Vector2(48, 43), Vector2(51, 40), Vector2(46, 37),
		Vector2(43, 33), Vector2(43, 26), Vector2(46, 22), Vector2(55, 22),
		Vector2(62, 24), Vector2(69, 29), Vector2(73, 36), Vector2(75, 43),
		Vector2(74, 50), Vector2(70, 55), Vector2(63, 59), Vector2(51, 64),
		Vector2(44, 62), Vector2(41, 58)],
]

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if source == null or source.get_size() != Vector2i(1536, 1024):
		printerr("Expected the approved 1536 × 1024 Sluice pose sheet.")
		quit(1)
		return
	var atlas := Image.create_empty(CELL * MATTES.size(), CELL, false, Image.FORMAT_RGBA8)
	var retained := PackedInt32Array()
	for index in MATTES.size():
		var polygon := PackedVector2Array(MATTES[index])
		var count := 0
		for y in CELL:
			for x in CELL:
				var local := Vector2i(x, y) - ANCHOR + ROOTS[index]
				if Geometry2D.is_point_in_polygon(Vector2(local) + Vector2(0.5, 0.5), polygon):
					atlas.set_pixel(x + index * CELL, y, source.get_pixelv(PROFILE_ORIGIN + local))
					count += 1
		retained.append(count)
	if atlas.save_png(OUTPUT) != OK:
		printerr("Could not export the source-painted cuff and knot atlas.")
		quit(1)
		return
	var saved := Image.load_from_file(OUTPUT)
	if saved == null or saved.get_data() != atlas.get_data():
		printerr("The source-painted bandana changed during PNG encoding.")
		quit(1)
		return
	print("PASS: preserved %d flap pixels and %d knot pixels at source resolution."
		% [retained[0], retained[1]])
	quit()
