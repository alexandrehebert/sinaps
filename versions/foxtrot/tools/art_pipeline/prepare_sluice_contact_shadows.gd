extends SceneTree
## Register the source-painted contact shadows at the live head sockets.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const WEST := "res://art/review/sluice-b-two-turns-v2/target-vs-godot.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-contact-shadows-v1.png"
const CELL := Vector2i(112, 104)
const BELLY_WIDTH := 495
const BELLY_ROWS := 8
const SOCKETS := [
	Vector2i(310, 265), Vector2i(341, 265), Vector2i(341, 265),
	Vector2i(362, 316), Vector2i(362, 380), Vector2i(362, 444), Vector2i(702, 322),
]
# The windows exclude the belly strip, scarf outline and nearby floor joints.
const WINDOWS := [
	Rect2i(-15, 7, 76, 19), Rect2i(-15, 6, 76, 20), Rect2i(-13, 9, 75, 28),
	Rect2i(-25, 50, 52, 33), Rect2i(-25, 51, 52, 32), Rect2i(-25, 50, 52, 32),
	Rect2i(-32, 13, 49, 10),
]
const BELLY_SPANS := [
	Vector2i(133, 293), Vector2i(133, 321), Vector2i(133, 321),
	Vector2i(182, 333), Vector2i(246, 333), Vector2i(289, 337), Vector2i(732, 875),
]
const CLEAN_BELLY_X := [167, 167, 167, 210, 275, 303, 771]
const ORIGIN := Vector2i(-44, -8)

func _initialize() -> void:
	var source := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	var west := Image.load_from_file(ProjectSettings.globalize_path(WEST))
	if source == null or west == null:
		printerr("Could not read the contact shadow artwork.")
		quit(1)
		return
	var atlas := Image.create_empty(CELL.x * SOCKETS.size(),
		CELL.y + BELLY_ROWS * SOCKETS.size(), false, Image.FORMAT_RGBA8)
	for key in range(SOCKETS.size()):
		var is_west := key == SOCKETS.size() - 1
		var image := west if is_west else source
		var panel := Vector2i.ZERO if is_west else Vector2i(key % 3, key / 3) * 512 - Vector2i(8, 30)
		var socket: Vector2i = SOCKETS[key] + panel
		var window: Rect2i = WINDOWS[key]
		var matte := Image.create_empty(CELL.x, CELL.y, false, Image.FORMAT_RGBA8)
		var retained := 0
		for y in range(window.position.y, window.end.y):
			var span := _shadow_span(image, socket, window, y)
			for x in range(span.x, span.y):
				var paint := image.get_pixelv(socket + Vector2i(x, y))
				if _is_shadow(paint) or _is_dark_pavement(paint):
					matte.set_pixelv(Vector2i(x, y) - ORIGIN, paint)
					retained += 1
				else:
					# The cloth sometimes cuts across a shadow row. Extend the
					# nearest exposed paint behind it to keep the matte joined.
					matte.set_pixelv(Vector2i(x, y) - ORIGIN,
						_nearest_shadow(image, socket, span, x, y))
		if retained < 300:
			printerr("Expected shadow paint in key %d, got %d pixels." % [key, retained])
			quit(1)
			return
		_encode_contour(atlas, key, matte)
		_copy_belly(atlas, key, image, panel, is_west)
		print("Shadow key %d retained %d original pixels." % [key + 1, retained])
	var result := atlas.save_png(OUTPUT)
	quit(0 if result == OK else 1)

func _copy_belly(atlas: Image, key: int, image: Image, panel: Vector2i, is_west: bool) -> void:
	var belly_y := 337 if is_west else (282 if key < 3 else 281)
	var painted_rows := 8 if is_west else (7 if key < 3 else 5)
	var span: Vector2i = BELLY_SPANS[key]
	for y in range(BELLY_ROWS):
		var source_y := belly_y + mini(y, painted_rows - 1)
		for x in range(BELLY_WIDTH):
			var source_x := x + (511 if is_west else 16)
			var paint := image.get_pixelv(panel + Vector2i(source_x, source_y))
			# Outside the authored straight span, extend with clean paint
			# from the same key so no grout line repeats along the live belly.
			if source_x < span.x or source_x >= span.y or paint.r > 0.72:
				var clean_x: int = CLEAN_BELLY_X[key] + x % 24
				paint = image.get_pixelv(panel + Vector2i(clean_x, source_y))
			atlas.set_pixel(x, CELL.y + key * BELLY_ROWS + y, paint)

func _shadow_span(image: Image, socket: Vector2i, window: Rect2i, y: int) -> Vector2i:
	var first := window.end.x
	var last := first
	# Ignore isolated flecks outside the cast shadow. Keep the actual artwork
	# inside each run, including darker grout across the middle of a footprint.
	for x in range(window.position.x, window.end.x - 2):
		if _is_shadow(image.get_pixelv(socket + Vector2i(x, y))) \
				and _is_shadow(image.get_pixelv(socket + Vector2i(x + 1, y))) \
				and _is_shadow(image.get_pixelv(socket + Vector2i(x + 2, y))):
			first = mini(first, x)
			last = x + 3
	return Vector2i(first, last)

func _is_shadow(pixel: Color) -> bool:
	return pixel.r >= 0.38 and pixel.r <= 0.66 and pixel.g < pixel.r * 0.73 \
		and pixel.b > pixel.g * 0.58

func _is_dark_pavement(pixel: Color) -> bool:
	return pixel.r >= 0.30 and pixel.r < 0.66 and pixel.g < pixel.r * 0.75 \
		and pixel.b > pixel.g * 0.52

func _nearest_shadow(image: Image, socket: Vector2i, span: Vector2i, x: int, y: int) -> Color:
	for distance in range(1, span.y - span.x):
		for column in [x - distance, x + distance]:
			if column >= span.x and column < span.y:
				var paint := image.get_pixelv(socket + Vector2i(column, y))
				if _is_shadow(paint):
					return paint
	return Color.TRANSPARENT

func _encode_contour(atlas: Image, key: int, matte: Image) -> void:
	# RGB carries the original, unblended source pixels. Alpha stores a signed
	# distance so neighboring keys interpolate as one hard-edged footprint.
	const REACH := 10
	for y in range(CELL.y):
		for x in range(CELL.x):
			var point := Vector2i(x, y)
			var paint := matte.get_pixelv(point)
			var inside := paint.a > 0.5
			var distance := float(REACH)
			for row in range(maxi(0, y - REACH), mini(CELL.y, y + REACH + 1)):
				for column in range(maxi(0, x - REACH), mini(CELL.x, x + REACH + 1)):
					var sample := Vector2i(column, row)
					if (matte.get_pixelv(sample).a > 0.5) != inside:
						distance = minf(distance, Vector2(sample - point).length())
			paint.a = 0.5 + distance / (2.0 * REACH) * (1.0 if inside else -1.0)
			atlas.set_pixel(key * CELL.x + x, y, paint)
