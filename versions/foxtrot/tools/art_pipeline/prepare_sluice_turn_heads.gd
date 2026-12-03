extends SceneTree
## Bake the approved profile, three-quarter and front head paint at native tile pitch.

const OldHead = preload("res://archive/art/runtime/sluice_b_head.gd")
const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-sequential-heads-v1.png"
const CELL_SIZE := Vector2i(40, 32)
const PIVOT := Vector2i(20, 16)
const SOURCE_PER_NATIVE_PIXEL := 63.0 / 24.0

# Coordinates are relative to each source crop. Contact with the garment is
# traced along the green and white head edge so only the skin art is mirrored.
const EAST_ORIGIN := Vector2i(262, 147)
const EAST_ANCHOR := Vector2i(65, 54)
const EAST := [
	Vector2(34, 50), Vector2(35, 42), Vector2(39, 33), Vector2(46, 25),
	Vector2(54, 19), Vector2(60, 16), Vector2(84, 16), Vector2(92, 18),
	Vector2(98, 27), Vector2(104, 33), Vector2(113, 37), Vector2(113, 47),
	Vector2(111, 54), Vector2(104, 60), Vector2(96, 63), Vector2(71, 63),
	Vector2(67, 66), Vector2(50, 66), Vector2(43, 64), Vector2(37, 58),
]
const SOUTHEAST_ORIGIN := Vector2i(1307, 163)
const SOUTHEAST_ANCHOR := Vector2i(72, 55)
const SOUTHEAST := [
	Vector2(44, 39), Vector2(45, 32), Vector2(51, 24), Vector2(62, 19),
	Vector2(73, 16), Vector2(85, 16), Vector2(95, 20), Vector2(102, 27),
	Vector2(108, 35), Vector2(114, 53), Vector2(119, 61), Vector2(119, 68),
	Vector2(115, 74), Vector2(104, 78), Vector2(92, 77), Vector2(80, 73),
	Vector2(68, 67), Vector2(55, 60), Vector2(49, 54), Vector2(45, 48),
]
const SOUTH_ORIGIN := Vector2i(804, 835)
const SOUTH_ANCHOR := Vector2i(64, 60)
const SOUTH := [
	Vector2(37, 43), Vector2(43, 34), Vector2(51, 28), Vector2(59, 24),
	Vector2(71, 24), Vector2(81, 29), Vector2(87, 37), Vector2(90, 45),
	Vector2(92, 53), Vector2(91, 62), Vector2(87, 70), Vector2(82, 77),
	Vector2(74, 85), Vector2(65, 87), Vector2(57, 87), Vector2(49, 81),
	Vector2(43, 73), Vector2(39, 64), Vector2(37, 55),
]

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if source == null or source.get_size() != Vector2i(1536, 1024):
		printerr("Expected the approved six-pose source screenshot.")
		quit(1)
		return

	var east := _sample_head(source, EAST_ORIGIN, EAST_ANCHOR, EAST)
	var southeast := _sample_head(source, SOUTHEAST_ORIGIN, SOUTHEAST_ANCHOR, SOUTHEAST)
	var south := _sample_head(source, SOUTH_ORIGIN, SOUTH_ANCHOR, SOUTH)
	var northeast := _derive_rear_view(source, OldHead._northeast())
	var north := _derive_rear_view(source, OldHead._north())
	var views: Array[Image] = [east, southeast, south, _mirror(southeast), _mirror(east),
		_mirror(northeast), north, northeast]
	var atlas := Image.create_empty(8 * CELL_SIZE.x, CELL_SIZE.y, false, Image.FORMAT_RGBA8)
	var counts := PackedInt32Array()
	for view in range(views.size()):
		var count := _paint_count(views[view])
		if count < 200 or not views[view].get_used_rect().encloses(Rect2i(PIVOT, Vector2i.ONE)):
			printerr("Heading %d lost the neck join or painted silhouette." % view)
			quit(1)
			return
		counts.append(count)
		atlas.blit_rect(views[view], Rect2i(Vector2i.ZERO, CELL_SIZE), Vector2i(view * CELL_SIZE.x, 0))
	if atlas.save_png(OUTPUT) != OK:
		printerr("Could not export the source-derived head atlas.")
		quit(1)
		return
	var roundtrip := Image.load_from_file(OUTPUT)
	if roundtrip == null or roundtrip.get_data() != atlas.get_data():
		printerr("Exported atlas does not preserve its RGB and alpha values.")
		quit(1)
		return
	print("PASS: eight registered 40 × 32 heads. Opaque pixels by heading %s." % [Array(counts)])
	quit()

func _sample_head(source: Image, origin: Vector2i, anchor: Vector2i, outline: Array) -> Image:
	var frame := Image.create_empty(CELL_SIZE.x, CELL_SIZE.y, false, Image.FORMAT_RGBA8)
	var matte := PackedVector2Array(outline)
	for y in range(CELL_SIZE.y):
		for x in range(CELL_SIZE.x):
			var pixel := Vector2i(x, y)
			var sample := Vector2(anchor) + (Vector2(pixel - PIVOT) + Vector2(0.5, 0.5)) * SOURCE_PER_NATIVE_PIXEL
			if Geometry2D.is_point_in_polygon(sample, matte):
				frame.set_pixelv(pixel, source.get_pixelv(origin + Vector2i(sample.floor())))
	return frame

func _derive_rear_view(source: Image, shape: Image) -> Image:
	# The screenshot does not show the rear. Use the back-of-head yaw silhouette
	# and fill it with approved crown paint, keeping the eye and jaw off the back.
	var result := Image.create_empty(CELL_SIZE.x, CELL_SIZE.y, false, Image.FORMAT_RGBA8)
	for y in range(CELL_SIZE.y):
		for x in range(CELL_SIZE.x):
			var mask := shape.get_pixel(x, y)
			if mask.a == 0.0:
				continue
			var crown_x := clampi(44 + x, 54, 73)
			var sample := SOUTH_ORIGIN + Vector2i(crown_x, clampi(29 + y, 31, 44))
			if mask.is_equal_approx(OldHead.INK):
				sample = EAST_ORIGIN + Vector2i(66, 16)
			elif mask.is_equal_approx(OldHead.DARK) or mask.is_equal_approx(OldHead.EYE):
				sample = EAST_ORIGIN + Vector2i(47, 49)
			elif mask.is_equal_approx(OldHead.LIGHT):
				sample = SOUTH_ORIGIN + Vector2i(crown_x, 36)
			elif mask.is_equal_approx(OldHead.GOLD) or mask.is_equal_approx(OldHead.SPOT) \
					or mask.is_equal_approx(OldHead.IRIS):
				sample = EAST_ORIGIN + Vector2i(46, 36)
			elif mask.is_equal_approx(OldHead.JAW_SHADE) or mask.is_equal_approx(OldHead.JAW):
				sample = EAST_ORIGIN + Vector2i(69, 57)
			result.set_pixel(x, y, source.get_pixelv(sample))
	return result

func _mirror(image: Image) -> Image:
	var result: Image = image.duplicate()
	result.flip_x()
	return result

func _paint_count(image: Image) -> int:
	var count := 0
	var bytes := image.get_data()
	for alpha in range(3, bytes.size(), 4):
		if bytes[alpha] == 255:
			count += 1
	return count
