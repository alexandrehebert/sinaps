extends SceneTree
## Register and key the accepted Foxtrot turnaround into runtime sprite layers.

const GUIDE := "res://art/source/charlie-turnaround-guide-v1.png"
const CONCEPT := "res://art/source/charlie-moonwell-concept-v1.png"
const OUTPUT := "res://archive/art/runtime/charlie-painted-"
const PREVIEW := "res://art/review/charlie-painted-source-v1.png"
const CELL := 64
const JOIN := Vector2(32, 34)
const SCALE := 0.168
# Each source neckline is traced across the top fold of the painted cloth.
# Muzzle landmarks point to the mouth where it meets fruit, above any tongue.
const VIEWS := [
	["e", Vector2(194, 250), Vector2(372, 193), Vector2(186, 275),
		[[0, 236], [146, 235], [172, 251], [208, 269], [229, 269], [442, 304]], [94, 382, 95, 366]],
	["se", Vector2(1511, 674), Vector2(1627, 668), Vector2(1506, 703),
		[[1329, 651], [1450, 647], [1481, 674], [1512, 695], [1540, 695], [1773, 726]], [1391, 1652, 498, 789]],
	["s", Vector2(1110, 682), Vector2(1110, 657), Vector2(1107, 719),
		[[886, 671], [1060, 668], [1080, 693], [1101, 703], [1140, 698], [1158, 675], [1328, 660]], [998, 1193, 493, 797]],
	["sw", Vector2(710, 671), Vector2(577, 665), Vector2(712, 716),
		[[443, 724], [656, 702], [686, 703], [724, 686], [758, 653], [787, 645], [885, 650]], [557, 827, 505, 793]],
	["w", Vector2(287, 681), Vector2(114, 622), Vector2(282, 717),
		[[0, 733], [239, 697], [267, 700], [295, 691], [328, 673], [344, 654], [442, 650]], [105, 403, 521, 784]],
	["nw", Vector2(1535, 259), Vector2(1438, 145), Vector2(1541, 293),
		[[1329, 305], [1488, 278], [1519, 279], [1551, 273], [1576, 265], [1615, 252], [1773, 263]], [1432, 1643, 77, 369]],
	["n", Vector2(1114, 254), Vector2(1118, 113), Vector2(1110, 288),
		[[886, 256], [1060, 262], [1083, 270], [1111, 277], [1144, 274], [1166, 267], [1328, 263]], [1014, 1197, 53, 370]],
	["ne", Vector2(661, 249), Vector2(793, 147), Vector2(651, 280),
		[[443, 236], [585, 235], [623, 251], [648, 262], [676, 266], [701, 264], [885, 312]], [531, 806, 76, 367]],
]


func _initialize() -> void:
	var guide := Image.load_from_file(ProjectSettings.globalize_path(GUIDE))
	var concept := Image.load_from_file(ProjectSettings.globalize_path(CONCEPT))
	if guide == null or guide.get_size() != Vector2i(1774, 887) or concept == null \
			or concept.get_size() != Vector2i(1672, 941):
		printerr("The accepted original Foxtrot source dimensions are missing.")
		quit(1)
		return
	var heads := Image.create_empty(CELL * VIEWS.size(), CELL, false, Image.FORMAT_RGBA8)
	var cloth := Image.create_empty(CELL * VIEWS.size(), CELL, false, Image.FORMAT_RGBA8)
	var landmarks := []
	for index in range(VIEWS.size()):
		var view: Array = VIEWS[index]
		var counts := cook_view(guide, heads, cloth, index, view)
		if counts.x < 300 or counts.y < 90:
			printerr("Too little artwork retained for ", view[0], ": ", counts)
			quit(1)
			return
		var mouth: Vector2 = JOIN + (view[2] - view[1]) * SCALE
		var wrap: Vector2 = JOIN + (view[3] - view[1]) * SCALE
		if heads.get_pixelv(Vector2i(index * CELL, 0) + Vector2i(JOIN)).a == 0.0:
			printerr("The join falls outside the painted neck for ", view[0])
			quit(1)
			return
		landmarks.append({"direction": view[0], "join": pair(JOIN), "muzzle": pair(mouth), "cloth": pair(wrap)})
		print("PASS: ", view[0], " retains ", counts.x, " head and ", counts.y, " bandana and neck pixels")
	var scales := cook_scales(concept)
	if not save_png(heads, OUTPUT + "heads-v1.png") or not save_png(cloth, OUTPUT + "cloth-v1.png") \
			or not save_png(scales, OUTPUT + "scales-v1.png") \
			or not save_png(preview_layers(heads, cloth, scales), PREVIEW):
		quit(1)
		return
	var metadata := FileAccess.open(OUTPUT + "landmarks-v1.json", FileAccess.WRITE)
	if metadata == null:
		printerr("Unable to write Foxtrot registration metadata.")
		quit(1)
		return
	metadata.store_string(JSON.stringify({"cell_size": CELL, "views": landmarks}, "\t") + "\n")
	quit()


func cook_view(guide: Image, heads: Image, cloth: Image, index: int, view: Array) -> Vector2i:
	var pivot: Vector2 = view[1]
	var neckline: Array = view[4]
	var bounds: Array = view[5]
	var counts := Vector2i.ZERO
	for y in range(CELL):
		for x in range(CELL):
			var source := Vector2i((Vector2(x + 0.5, y + 0.5) - JOIN) / SCALE + pivot)
			if source.x < bounds[0] or source.x > bounds[1] or source.y < bounds[2] or source.y > bounds[3]:
				continue
			var paint := guide.get_pixelv(source)
			if is_backdrop(paint):
				continue
			var pixel := Vector2i(x + index * CELL, y)
			var fold := trace_height(source.x, neckline)
			if float(source.y) <= fold and not is_coral_cloth(view[0], source, paint, fold):
				heads.set_pixelv(pixel, paint)
				counts.x += 1
			else:
				# The exact cloth and the small visible section below it share
				# one layer. Turning the garment off exposes the simulated neck.
				cloth.set_pixelv(pixel, paint)
				counts.y += 1
	var detached := move_detached_paint(heads, cloth, index)
	return counts + Vector2i(-detached, detached)


func is_backdrop(paint: Color) -> bool:
	return paint.b > paint.g + 0.055 and paint.b > paint.r + 0.045 \
		and paint.g < 0.22 and paint.r < 0.23


func is_coral_cloth(direction: String, source: Vector2i, paint: Color, neckline: float) -> bool:
	var saturated_coral := paint.r - paint.g > 0.18 and paint.r - paint.b > 0.14 and paint.g <= paint.b * 1.57
	if not saturated_coral:
		return false
	if float(source.y) > neckline - 15.0:
		return true
	match direction:
		"e": return source.x < 146 and source.y > 166
		"se": return source.x < 1450 and source.y > 594
		"s": return source.x < 1066 and source.y > 639
		"sw": return source.x > 762 and source.y > 584
		"w": return source.x > 335 and source.y > 590
		"nw": return source.x > 1566 and source.y > 235
		"n": return source.x < 1096 and source.y > 225
		"ne": return source.x < 591 and source.y > 180
	return false


func move_detached_paint(heads: Image, cloth: Image, index: int) -> int:
	# Border antialiasing can leave knot ink isolated above the traced fold.
	# Keep the skull's connected paint group and preserve that ink in the garment.
	var origin := Vector2i(index * CELL, 0)
	var seen := {}
	var main: Array[Vector2i] = []
	var secondary: Array[Vector2i] = []
	for y in range(CELL):
		for x in range(CELL):
			var start := Vector2i(x, y)
			if seen.has(start) or heads.get_pixelv(origin + start).a == 0.0:
				continue
			var group: Array[Vector2i] = [start]
			seen[start] = true
			var cursor := 0
			while cursor < group.size():
				var current := group[cursor]
				cursor += 1
				for down in range(-1, 2):
					for across in range(-1, 2):
						var point := current + Vector2i(across, down)
						if not Rect2i(0, 0, CELL, CELL).has_point(point) or seen.has(point):
							continue
						if heads.get_pixelv(origin + point).a > 0.0:
							seen[point] = true
							group.append(point)
			if group.size() > main.size():
				secondary.append_array(main)
				main = group
			else:
				secondary.append_array(group)
	for point in secondary:
		var pixel := origin + point
		cloth.set_pixelv(pixel, heads.get_pixelv(pixel))
		heads.set_pixelv(pixel, Color.TRANSPARENT)
	return secondary.size()


func trace_height(x: float, trace: Array) -> float:
	for i in range(1, trace.size()):
		var a: Array = trace[i - 1]
		var b: Array = trace[i]
		if x <= b[0]:
			return remap(x, a[0], b[0], a[1], b[1])
	return trace[-1][1]


func cook_scales(concept: Image) -> Image:
	# Sample the flattest run immediately before the raised neck. The source rails
	# follow the bend; flattening them keeps the painted green scales and scutes.
	const WIDTH := 48
	const HEIGHT := 18
	var tile := Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	var crown := [[833, 468], [856, 477], [878, 481], [915, 479], [942, 473], [953, 470]]
	var belly := [[833, 521], [856, 534], [878, 535], [915, 535], [942, 529], [953, 524]]
	for x in range(WIDTH):
		var mirrored := mini(x, WIDTH - x - 1)
		var sx := lerpf(836.0, 948.0, (mirrored + 0.5) / float(WIDTH / 2))
		var top := trace_height(sx, crown)
		var bottom := trace_height(sx, belly)
		for y in range(HEIGHT):
			var sy := lerpf(top, bottom, (y + 0.5) / HEIGHT)
			tile.set_pixel(x, y, concept.get_pixel(floori(sx), floori(sy)))
	return tile


func pair(point: Vector2) -> Array:
	return [snappedf(point.x, 0.01), snappedf(point.y, 0.01)]


func preview_layers(heads: Image, cloth: Image, scales: Image) -> Image:
	var out := Image.create_empty(heads.get_width(), CELL * 2 + 24, false, Image.FORMAT_RGBA8)
	out.fill(Color("41636d"))
	var row := Rect2i(Vector2i.ZERO, heads.get_size())
	out.blend_rect(cloth, row, Vector2i.ZERO)
	out.blend_rect(heads, row, Vector2i.ZERO)
	out.blend_rect(heads, row, Vector2i(0, CELL))
	out.blit_rect(scales, Rect2i(Vector2i.ZERO, scales.get_size()), Vector2i(6, CELL * 2 + 3))
	out.resize(out.get_width() * 3, out.get_height() * 3, Image.INTERPOLATE_NEAREST)
	return out


func save_png(image: Image, path: String) -> bool:
	var result := image.save_png(ProjectSettings.globalize_path(path))
	if result != OK:
		printerr("Unable to write ", path, ": ", result)
	return result == OK
