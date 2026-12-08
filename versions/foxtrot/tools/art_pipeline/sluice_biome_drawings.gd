extends RefCounted
## Draw four silhouettes around the registered v2 aperture.

const SIZE := Vector2i(186, 142)
const CORE_ORIGIN := Vector2i(25, 26)
const APERTURE := [62, 132, 62, 86, 64, 74, 69, 65, 77, 58, 85, 54,
	100, 54, 108, 58, 116, 65, 121, 74, 123, 86, 123, 132]
const SIGILS := [
	[".....##....", "....###....", "...#####...", "..#####....", ".#####.....", "..###......", ".##........"],
	[],
	[".....#.....", "..#..#..#..", "...#.#.#...", ".#########.", "...#.#.#...", "..#..#..#..", ".....#....."],
	[".....#.....", ".....##....", "..#..###...", "..##.###...", "..######...", "...####....", "....##....."],
	["....###....", "...#####...", "..##.#.##..", "..#..#..#..", "..##.#.##..", "...#####...", "....###...."],
	[".....#.....", "...##.##...", "..#.#.#.#..", "..#.#.#.#..", "...#.#.#...", "....###....", ".....#....."],
	[".......##..", ".....####..", "...#####...", "..#####....", "..####.....", "...#.......", "..#........"],
	[".....#.....", "....#.#....", "...#.###...", "..#.#.#.#..", "...###.#...", "....#.#....", ".....#....."],
]
const SIGIL_TOP := [24, 0, 28, 26, 21, 20, 22, 20]
const ACCENTS := [Color("#b6cb73"), Color("#ffdf92"), Color("#beeef6"), Color("#ff995c"),
	Color("#dca36b"), Color("#d6c9a8"), Color("#b4cc6c"), Color("#90ba9a")]
const DESERT_CAPSTONE_BEVEL := Rect2i(69, 13, 47, 2)
const DESERT_INLAY := [
	Rect2i(76, 16, 34, 4),
	Rect2i(56, 24, 74, 4),
	Rect2i(35, 33, 16, 5), Rect2i(51, 36, 15, 4), Rect2i(66, 33, 16, 5),
	Rect2i(82, 36, 22, 4),
	Rect2i(104, 33, 16, 5), Rect2i(120, 36, 15, 4), Rect2i(135, 33, 16, 5),
]

const PANEL_CEL := Vector2i(136, 144)
const PANEL_OFFSETS := [
	Vector2i.ZERO, Vector2i(-2, 0), Vector2i(2, -1), Vector2i(-1, 0), Vector2i.ZERO,
	Vector2i(0, -2), Vector2i(0, -6), Vector2i(0, -13), Vector2i(0, -21), Vector2i(0, -29),
	Vector2i(0, -38), Vector2i(0, -47), Vector2i(0, -55), Vector2i(0, -61),
	Vector2i(0, -66), Vector2i(0, -70),
]
const PANEL_COLORS := [
	[Color("#433022"), Color("#815536"), Color("#a67b50"), Color("#abb173")],
	[Color("#653b30"), Color("#b97653"), Color("#d49a67"), Color("#f4d2a1")],
	[Color("#39556b"), Color("#7097b0"), Color("#a9d0dc"), Color("#d3eef1")],
	[Color("#2e2530"), Color("#635358"), Color("#92726f"), Color("#df8460")],
	[Color("#332a2c"), Color("#655252"), Color("#957160"), Color("#dba06d")],
	[Color("#333238"), Color("#70655b"), Color("#9a8b78"), Color("#b7c9bb")],
	[Color("#2f382b"), Color("#5d6842"), Color("#818d50"), Color("#b6c56b")],
	[Color("#3d3c3b"), Color("#867c65"), Color("#b5a48b"), Color("#91b397")],
]


static func draw(biome: int, core: Image) -> Array[Image]:
	var frame := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	match biome:
		0: _forest(frame)
		1: _desert(frame)
		2: _snow(frame)
		3: _volcanic(frame)
	return register_frame(frame, core, biome)


static func register_frame(frame: Image, core: Image, biome: int) -> Array[Image]:
	var glow := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var sigil: Array = SIGILS[biome]
	for y in sigil.size():
		for x in sigil[y].length():
			if sigil[y][x] == "#":
				var rect := Rect2i(82 + x * 2, SIGIL_TOP[biome] + y * 2, 2, 2)
				if biome < 4 or frame.get_pixelv(rect.get_center()).a > 0.5:
					frame.fill_rect(rect, ACCENTS[biome])
					glow.fill_rect(rect, Color(1, 1, 1, 0.85))
	if biome == 1:
		for band in DESERT_INLAY:
			glow.fill_rect(band, Color(1, 1, 1, 0.85))
	var shadow := frame.duplicate() as Image
	shadow.blit_rect_mask(core, core, Rect2i(Vector2i.ZERO, core.get_size()), CORE_ORIGIN)
	_poly(shadow, Color.TRANSPARENT, APERTURE)
	_poly(frame, Color.TRANSPARENT, APERTURE)
	for y in SIZE.y:
		for x in SIZE.x:
			shadow.set_pixel(x, y, Color(1, 1, 1, shadow.get_pixel(x, y).a))
	return [frame, shadow, glow]


static func _forest(img: Image) -> void:
	# A split timber lintel, curved roots, and a low roof of interlocking leaves.
	_poly(img, Color("#292820"), [16, 126, 25, 108, 31, 83, 34, 45, 27, 35, 36, 22,
		57, 20, 67, 11, 88, 14, 108, 8, 125, 18, 148, 17, 161, 33, 150, 46,
		151, 77, 158, 112, 174, 125, 166, 130, 122, 129, 104, 97, 78, 98, 61, 130])
	_sides(img, Color("#77563a"), [22, 124, 35, 106, 40, 79, 42, 39, 64, 38, 61, 72,
		56, 105, 65, 127, 47, 126, 42, 119, 36, 126])
	_sides(img, Color("#aa7850"), [35, 121, 43, 101, 45, 69, 49, 41, 56, 40,
		52, 71, 51, 100, 45, 116])
	_sides(img, Color("#4e3a2b"), [50, 127, 54, 104, 57, 88, 58, 106, 60, 126])
	_poly(img, Color("#9c7048"), [37, 33, 56, 26, 128, 24, 152, 34, 147, 48,
		116, 46, 99, 53, 72, 51, 59, 46, 38, 47])
	_poly(img, Color("#464e30"), [27, 35, 37, 24, 57, 23, 68, 13, 86, 17, 106, 11,
		120, 20, 144, 19, 156, 31, 152, 37, 135, 34, 125, 39, 112, 34, 99, 40,
		81, 34, 71, 40, 54, 33, 43, 40])
	_poly(img, Color("#6f7e45"), [36, 30, 55, 26, 69, 17, 86, 21, 106, 14, 119, 24,
		142, 22, 151, 29, 135, 28, 124, 34, 102, 26, 86, 32, 69, 27, 53, 31])
	_sides(img, Color("#606b3a"), [44, 47, 49, 52, 45, 66, 42, 78, 39, 84, 39, 68, 44, 58])
	_sides(img, Color("#839652"), [35, 63, 42, 63, 43, 67, 36, 70, 32, 68])
	_sides(img, Color("#819653"), [32, 117, 38, 111, 50, 110, 47, 116, 39, 121])


static func _desert(img: Image) -> void:
	# A stepped sandstone gate with broad piers and painted courses.
	_poly(img, Color("#39261f"), [9, 130, 9, 115, 20, 115, 20, 100, 26, 100, 26, 53,
		18, 53, 18, 40, 26, 40, 26, 29, 43, 29, 43, 19, 64, 19, 64, 10,
		121, 10, 121, 19, 143, 19, 143, 29, 160, 29, 160, 40, 168, 40, 168, 53,
		160, 53, 160, 100, 166, 100, 166, 115, 177, 115, 177, 130])
	_sides(img, Color("#b17956"), [12, 127, 12, 118, 24, 118, 24, 102, 29, 102,
		29, 49, 64, 49, 64, 127])
	_sides(img, Color("#e0ad79"), [15, 118, 27, 118, 27, 105, 34, 105, 34, 50,
		45, 50, 45, 108, 37, 108, 37, 122, 15, 122])
	_sides(img, Color("#875338"), [47, 54, 60, 54, 60, 122, 44, 122, 44, 117, 47, 117])
	for y in [58, 75, 92, 112]:
		_sides(img, Color("#825942"), [29, y, 62, y, 62, y + 2, 29, y + 2])
	_flat(img, Color("#d79867"), 21, 42, 144, 8)
	_flat(img, Color("#edb982"), 29, 31, 128, 11)
	_flat(img, Color("#d79867"), 46, 22, 94, 9)
	_flat(img, Color("#edb982"), 67, 13, 51, 9)
	img.fill_rect(DESERT_CAPSTONE_BEVEL, Color("#f5c798"))
	_flat(img, Color("#ad6d4b"), 67, 20, 51, 2)
	# A stepped inlay follows the stone courses and carries the exit signal.
	for band in DESERT_INLAY:
		img.fill_rect(band, Color("#945e4b"))
		_flat(img, Color("#b9805e"), band.position.x, band.end.y - 1, band.size.x, 1)


static func _snow(img: Image) -> void:
	# Crystal buttresses frame the ice crown. Shorter shards break up the footing.
	_poly(img, Color("#243948"), [8, 125, 18, 103, 23, 105, 25, 73, 33, 56, 37, 21,
		50, 36, 57, 27, 66, 5, 76, 26, 91, 9, 99, 18, 111, 25, 122, 4, 133, 29,
		142, 33, 152, 19, 156, 63, 166, 75, 166, 102, 175, 109, 180, 127, 159, 131, 25, 130])
	_poly(img, Color("#6796b0"), [13, 124, 21, 108, 29, 115, 29, 78, 38, 57, 40, 27,
		50, 43, 57, 32, 66, 10, 75, 32, 91, 14, 99, 24, 112, 30, 122, 10, 129, 33,
		142, 39, 150, 25, 153, 64, 162, 77, 163, 107, 173, 112, 176, 125, 154, 128, 28, 126])
	_sides(img, Color("#a5cede"), [41, 34, 49, 48, 47, 69, 55, 85, 56, 113, 53, 124,
		30, 124, 36, 110, 32, 81, 40, 59])
	_sides(img, Color("#dceff0"), [42, 37, 46, 52, 41, 76, 40, 96, 34, 84, 35, 73])
	_sides(img, Color("#46758e"), [52, 51, 62, 63, 59, 85, 65, 124, 54, 119, 52, 85, 46, 70])
	_poly(img, Color("#c2e3e8"), [61, 29, 66, 13, 75, 34, 91, 17, 98, 27, 112, 33, 122, 13,
		127, 34, 115, 45, 106, 44, 98, 53, 87, 50, 76, 45, 62, 47])
	_poly(img, Color("#588ca6"), [78, 31, 91, 22, 107, 33, 107, 43, 94, 51, 79, 42])
	_sides(img, Color("#e3f5f2"), [15, 124, 24, 118, 32, 119, 37, 115, 50, 119, 60, 125, 48, 128, 20, 128])


static func _volcanic(img: Image) -> void:
	# Broken black rock, inward-pointing ribs, and thin seams of hot glass.
	_poly(img, Color("#1d1721"), [6, 129, 16, 115, 23, 87, 18, 70, 30, 57, 33, 34, 55, 28,
		60, 16, 74, 18, 92, 7, 113, 19, 125, 16, 132, 31, 153, 34, 158, 57, 171, 67,
		166, 84, 173, 111, 182, 125, 178, 130])
	_poly(img, Color("#51404d"), [11, 126, 20, 115, 31, 86, 23, 71, 43, 57, 37, 37,
		58, 32, 62, 21, 75, 23, 92, 12, 111, 24, 123, 21, 129, 34, 150, 38, 151, 62,
		166, 68, 160, 84, 170, 114, 177, 124, 172, 127])
	_sides(img, Color("#302735"), [22, 124, 31, 114, 38, 90, 33, 75, 49, 65, 49, 47,
		67, 41, 74, 45, 61, 68, 60, 99, 69, 127])
	_sides(img, Color("#675460"), [29, 76, 40, 68, 45, 60, 44, 42, 56, 38, 55, 55, 50, 70, 42, 79])
	_sides(img, Color("#b95239"), [38, 124, 43, 109, 42, 99, 49, 88, 45, 78, 52, 73, 51, 63,
		57, 53, 56, 65, 56, 75, 48, 79, 52, 88, 46, 100, 47, 108, 41, 124])
	_sides(img, Color("#ed8b53"), [40, 121, 44, 109, 44, 102, 48, 97, 46, 106, 46, 111, 42, 121])
	_poly(img, Color("#372934"), [71, 28, 92, 16, 114, 29, 109, 48, 93, 54, 76, 45])
	_poly(img, Color("#94515a"), [74, 27, 92, 19, 113, 30, 108, 31, 92, 23, 77, 30])


static func _sides(img: Image, color: Color, coords: Array) -> void:
	_poly(img, color, coords)
	var mirrored := coords.duplicate()
	for i in range(0, coords.size(), 2):
		mirrored[i] = SIZE.x - 1 - coords[i]
	_poly(img, color, mirrored)


static func _flat(img: Image, color: Color, x: int, y: int, w: int, h: int) -> void:
	img.fill_rect(Rect2i(x, y, w, h), color)


static func _poly(img: Image, color: Color, coords: Array) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	var bounds := Rect2(points[0], Vector2.ZERO)
	for p in points:
		bounds = bounds.expand(p)
	for y in range(int(bounds.position.y), int(bounds.end.y) + 1):
		for x in range(int(bounds.position.x), int(bounds.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				img.set_pixel(x, y, color)


static func draw_surround(biome: int) -> Image:
	var size := 4 * 62
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 711 + biome
	var placements: Array[Vector2i] = []
	for attempt in 64:
		var origin := Vector2i(random.randi_range(3, size - 37), random.randi_range(3, size - 37))
		if placements.any(func(p: Vector2i) -> bool: return p.distance_squared_to(origin) < 36 * 36):
			continue
		placements.append(origin)
		var stamp := Image.create_empty(31, 31, false, Image.FORMAT_RGBA8)
		_ground_detail(stamp, biome, random.randi_range(0, 2))
		var width := random.randi_range(24, 34)
		stamp.resize(width, width, Image.INTERPOLATE_NEAREST)
		if random.randi_range(0, 1) == 0:
			stamp.flip_x()
		image.blit_rect_mask(stamp, stamp, Rect2i(Vector2i.ZERO, stamp.get_size()), origin)
	return image


static func _ground_detail(img: Image, biome: int, variation: int) -> void:
	match biome:
		0:
			var leaf := Color("#778548") if variation == 0 else Color("#566a3b")
			_poly(img, Color("#283627"), [1, 20, 2, 11, 8, 10, 9, 3, 16, 6, 21, 3, 27, 9,
				26, 14, 29, 19, 23, 26, 14, 24, 7, 27])
			_poly(img, leaf, [4, 18, 6, 12, 12, 14, 10, 6, 16, 9, 22, 6, 25, 10, 20, 14,
				26, 18, 23, 22, 16, 18, 13, 22, 7, 23])
			_poly(img, leaf.lightened(0.12), [9, 19, 14, 12, 23, 10, 20, 13, 15, 15, 12, 21])
		1:
			if variation == 0:
				_poly(img, Color("#535439"), [3, 25, 6, 20, 12, 20, 12, 13, 6, 13, 4, 10, 4, 6, 8, 6,
					9, 10, 12, 10, 12, 3, 17, 2, 20, 5, 20, 14, 24, 14, 24, 9, 28, 9, 28, 15,
					25, 19, 20, 19, 20, 24, 25, 25, 24, 28, 7, 28])
				_flat(img, Color("#8d8b58"), 14, 5, 3, 19)
			else:
				_poly(img, Color("#7d533b"), [3, 21, 8, 14, 16, 12, 21, 17, 26, 16, 29, 22, 24, 25, 7, 25])
				_poly(img, Color("#d09c62"), [5, 21, 10, 15, 16, 14, 20, 17, 15, 20, 7, 22])
		2:
			_poly(img, Color("#4d687d"), [2, 24, 7, 17, 11, 16, 15, 3, 20, 10, 20, 18, 24, 13,
				28, 15, 29, 24, 25, 27, 8, 27])
			_poly(img, Color("#a5c6d2"), [4, 24, 10, 19, 13, 19, 16, 6, 18, 11, 17, 22, 23, 20, 25, 16, 26, 22, 23, 25])
			_poly(img, Color("#d3e5e5"), [11, 22, 14, 17, 16, 8, 16, 17, 14, 22])
		3:
			_poly(img, Color("#25202a"), [2, 25, 7, 17, 9, 10, 16, 7, 20, 9, 22, 16, 26, 15,
				29, 21, 27, 25, 19, 28, 8, 28])
			_poly(img, Color("#665361"), [7, 20, 10, 12, 16, 9, 19, 11, 17, 15, 12, 17, 12, 23])
			_poly(img, Color("#a75047"), [12, 25, 14, 20, 21, 18, 22, 19, 17, 22, 15, 26])


static func paint_shutter(sheet: Image, mask: Image, biome: int, keyed: bool, socket: Image = null) -> Image:
	var result := sheet.duplicate() as Image
	var palette: Array = PANEL_COLORS[biome]
	var socket_bounds := Rect2i(Vector2i.ZERO, socket.get_size()) if socket != null else Rect2i()
	for frame in PANEL_OFFSETS.size():
		var origin := Vector2i(frame % 8, frame >> 3) * PANEL_CEL
		for y in range(12, 96):
			for x in range(25, 112):
				var p := origin + Vector2i(x, y)
				var source := sheet.get_pixelv(p)
				if source.a == 0.0:
					continue
				if mask.get_pixelv(p).a > 0.5:
					var local: Vector2i = Vector2i(x, y) - PANEL_OFFSETS[frame] - Vector2i(68, 66)
					if keyed and socket == null and local.abs().x <= 7 and local.abs().y <= 7:
						continue
					var panel := _paint_panel(local, palette, biome)
					var fitting_pixel := local + Vector2i(10, 10)
					if socket_bounds.has_point(fitting_pixel):
						panel = panel.blend(socket.get_pixelv(fitting_pixel))
					result.set_pixelv(p, panel)
				elif not (x >= 37 and x <= 98 and y >= 89):
					# Dress the stone lip and recess while preserving its painted highlights.
					var shade := clampf((source.get_luminance() - 0.04) / 0.50, 0.0, 1.0)
					var arch: Color = palette[0].lerp(palette[2], shade)
					result.set_pixelv(p, Color(arch, source.a))
	return result


static func _paint_panel(p: Vector2i, palette: Array, biome: int) -> Color:
	var tone := 1
	match biome:
		0:
			# Vertical timber boards with horizontal strap hinges.
			var grain := posmod(p.x + floori(p.y * 0.035), 12)
			tone = 0 if grain < 2 else (2 if grain >= 10 else 1)
			if p.y in [-16, -15, 12, 13]:
				tone = 0
			elif p.y in [-17, 11]:
				tone = 3 if posmod(p.x, 17) < 2 else 2
		1:
			# Red sandstone with a carved diamond frieze and masonry joints.
			var course := posmod(p.y + 5, 16)
			tone = 0 if course == 0 else (2 if course < 3 else 1)
			if abs(p.y + 16) + abs(posmod(p.x + 9, 18) - 9) in [5, 6]:
				tone = 3
		2:
			# A sheet of ice divided into slanted polished facets.
			var facet := posmod(p.x + floori(p.y * 0.65), 19)
			tone = 2 if facet < 4 else (0 if facet > 15 else 1)
			if abs(p.x) + abs(p.y + 17) in [8, 9]:
				tone = 3
		3:
			# Slabs of black iron bound by a chevron of ember-lit rivets.
			var row := p.y + floori(abs(p.x) * 0.38)
			tone = 0 if posmod(row, 16) < 4 else (2 if posmod(row, 16) < 6 else 1)
			if abs(row + 16) <= 1 and posmod(p.x, 7) <= 1:
				tone = 3
		4: # Riveted metal panels.
			var joint := posmod(p.x + 8, 19)
			tone = 0 if joint < 2 else (2 if joint < 4 else 1)
			if p.y in [-17, -16, 12, 13]:
				tone = 3 if posmod(p.x, 12) < 2 else 0
		5: # Salt-worn planks and iron straps.
			var plank := posmod(p.y + 5, 11)
			tone = 0 if plank == 0 else (2 if plank < 3 else 1)
			if abs(p.x) in [16, 17]:
				tone = 3 if plank == 5 else 0
		6: # Staggered jungle slats bound at the edges.
			var strip := posmod(p.x + floori(p.y * 0.22), 11)
			tone = 0 if strip < 2 else (2 if strip < 4 else 1)
			if abs(p.x) in [20, 21] and posmod(p.y, 9) < 2:
				tone = 3
		7: # Limestone courses around a stepped jade diamond.
			var course := posmod(p.y + 4, 14)
			tone = 0 if course == 0 else (2 if course < 3 else 1)
			if abs(p.x) + abs(p.y + 17) in [11, 12]:
				tone = 3
	return palette[tone]
