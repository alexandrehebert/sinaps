extends SceneTree
## Bake the campaign floors and biome exits at the registered v2 art pitch.

const OUTPUT := "res://game/sluice/art/biomes/"
const Drawings := preload("res://tools/art_pipeline/sluice_biome_drawings.gd")
const DOOR_ART := "res://game/sluice/art/key-exit-v2/"
const PAINTED_FACES := "res://art/source/campaign-shutters-v1/"
const FOREST_FACES := "res://art/source/first-bites-root-door-v3/forest-registered-faces.png"
const BASALT_KEYHOLE := "res://art/source/campaign-keyholes-v1/volcanic-registered-keyhole.png"
const PERIOD := 8 * 62
const STONE_SIZE := 31
const BIOMES := ["forest", "desert", "snow", "volcanic"]
const PAINTED_CAMPAIGN_DOORS := ["desert", "snow"]
const MAP_ART_DOORS := ["forest", "volcanic", "urban", "sea", "tropical", "temple"]
const EXPANSION := ["urban", "sea", "tropical", "temple"]
const GROUND := [
	[Color("#40583c"), Color("#526b48"), Color("#738354")],
	[Color("#9d6444"), Color("#c48d57"), Color("#e2b879")],
	[Color("#9fb7c6"), Color("#c1d3de"), Color("#e8eef0")],
	[Color("#29232b"), Color("#544853"), Color("#89717a")],
]


func _initialize() -> void:
	var keyed := _read_door("door-opening.png")
	var keyless := _read_door("door-keyless-opening.png")
	var shutter_mask := _read_door("door-shutter-shadow.png")
	var sheet_size := Drawings.PANEL_CEL * Vector2i(8, 2)
	if keyed.get_size() != sheet_size \
			or keyless.get_size() != sheet_size or shutter_mask.get_size() != sheet_size:
		push_error("Expected the registered v2 door cels and shutter mask.")
		quit(1)
		return
	var broad := _noise(810, 0.023)
	var calm := _noise(138, 0.014)
	var detail := _noise(279, 0.16)
	var expansion := "--expansion" in OS.get_cmdline_user_args()
	var campaign_doors_only := "--campaign-doors" in OS.get_cmdline_user_args()
	var map_doors_only := "--map-doors" in OS.get_cmdline_user_args()
	var all_biomes := BIOMES + EXPANSION
	var names := MAP_ART_DOORS if map_doors_only else (EXPANSION if expansion else BIOMES)
	if map_doors_only and "--forest" in OS.get_cmdline_user_args():
		names = ["forest"]
	for name: String in names:
		var biome := all_biomes.find(name)
		var painted_face := name in PAINTED_CAMPAIGN_DOORS
		if campaign_doors_only and not painted_face and name != "volcanic":
			continue
		var prefix := OUTPUT + name
		if not (campaign_doors_only or map_doors_only or expansion):
			var ground_noise := calm if biome in [0, 2] else broad
			if not (_save(_floor(biome, ground_noise, detail), prefix + "-floor.png")
					and _save(Drawings.draw_surround(biome), prefix + "-surround.png")):
				quit(1)
				return
		if name in MAP_ART_DOORS:
			if not _bake_map_shutters(name, biome, shutter_mask, keyed, keyless):
				quit(1)
				return
			continue
		var shutter: Image
		var keyless_shutter: Image
		var first_cel := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
		if painted_face:
			var recess := Image.new()
			var load_error := recess.load_png_from_buffer(FileAccess.get_file_as_bytes(prefix + "-open.png"))
			if load_error != OK or recess.get_size() != Drawings.PANEL_CEL:
				push_error("Run prepare_campaign_doors.py before baking the painted shutters for " + name)
				quit(1)
				return
			var faces := Image.new()
			var faces_path := PAINTED_FACES + name + "-registered-faces.png"
			var face_error := faces.load_png_from_buffer(FileAccess.get_file_as_bytes(faces_path))
			if face_error != OK or faces.get_size() != Drawings.PANEL_CEL * Vector2i(2, 1):
				push_error("Run prepare_campaign_doors.py to register the shutter artwork for " + name)
				quit(1)
				return
			shutter = _fit_painted_shutter(shutter_mask, recess, faces.get_region(first_cel))
			var keyless_face := Rect2i(Vector2i(Drawings.PANEL_CEL.x, 0), Drawings.PANEL_CEL)
			keyless_shutter = _fit_painted_shutter(shutter_mask, recess, faces.get_region(keyless_face))
		if not (_save(shutter, prefix + "-shutter.png")
				and _save(keyless_shutter, prefix + "-keyless-shutter.png")
				and _save(shutter.get_region(first_cel), prefix + "-locked.png")
				and _save(keyless_shutter.get_region(first_cel), prefix + "-keyless.png")):
			quit(1)
			return
	quit()


func _bake_map_shutters(name: String, biome: int, mask: Image, keyed: Image, keyless: Image) -> bool:
	var prefix := OUTPUT + name
	var recess := Image.new()
	var recess_error := recess.load_png_from_buffer(FileAccess.get_file_as_bytes(prefix + "-open.png"))
	if recess_error != OK or recess.get_size() != Drawings.PANEL_CEL:
		push_error("Bake the full-map doorway for " + name + " before preparing its shutters.")
		return false
	var socket: Image
	if name == "volcanic":
		socket = Image.new()
		var socket_error := socket.load_png_from_buffer(FileAccess.get_file_as_bytes(BASALT_KEYHOLE))
		if socket_error != OK or socket.get_size() != Vector2i(21, 21):
			push_error("Run prepare_campaign_doors.py to register the basalt keyhole.")
			return false
	if name == "forest":
		return _bake_forest_doors(prefix, recess)
	var first := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
	var shutter := _fit_painted_shutter(mask, recess, Drawings.paint_shutter(keyed, mask, biome, true, socket), true)
	var keyless_shutter := _fit_painted_shutter(mask, recess, Drawings.paint_shutter(keyless, mask, biome, false), true)
	return (_save(shutter, prefix + "-shutter.png")
			and _save(keyless_shutter, prefix + "-keyless-shutter.png")
			and _save(shutter.get_region(first), prefix + "-locked.png")
			and _save(keyless_shutter.get_region(first), prefix + "-keyless.png"))


func _bake_forest_doors(prefix: String, recess: Image) -> bool:
	var faces := Image.new()
	var cel := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
	if faces.load_png_from_buffer(FileAccess.get_file_as_bytes(FOREST_FACES)) != OK \
			or faces.get_size() != cel.size * Vector2i(2, 1):
		push_error("Bake the Forest full-map closed gate before preparing its doors.")
		return false
	var keyed := faces.get_region(cel)
	var keyless := faces.get_region(Rect2i(Vector2i(cel.size.x, 0), cel.size))
	var shadow := Image.create_empty(cel.size.x * 8, cel.size.y * 2, false, Image.FORMAT_RGBA8)
	var keyed_swing := _swing_forest_leaves(recess, keyed, shadow)
	var keyless_swing := _swing_forest_leaves(recess, keyless)
	return (_save(keyed_swing, prefix + "-shutter.png")
			and _save(keyless_swing, prefix + "-keyless-shutter.png")
			and _save(shadow, prefix + "-door-swing-shadow.png")
			and _save(keyed, prefix + "-locked.png")
			and _save(keyless, prefix + "-keyless.png"))


func _swing_forest_leaves(recess: Image, face: Image, shadow: Image = null) -> Image:
	var cel := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
	var result := Image.create_empty(cel.size.x * 8, cel.size.y * 2, false, Image.FORMAT_RGBA8)
	var passage := recess.get_used_rect()
	var seam := cel.size.x / 2.0
	var last_frame := Drawings.PANEL_OFFSETS.size() - 1
	for frame in range(last_frame + 1):
		var origin := Vector2i(frame % 8, frame >> 3) * cel.size
		result.blit_rect(recess, cel, origin)
		if frame == last_frame:
			continue
		var angle := smoothstep(4.0, float(last_frame), float(frame)) * PI * 0.5
		var depth := sin(angle)
		var width := cos(angle)
		for x in range(passage.position.x, passage.end.x):
			var left := x < seam
			var hinge := passage.position.x if left else passage.end.x - 1
			var side := signf(seam - hinge)
			var leaf_tip := seam - 1.0 if left else seam
			var inside_edge := absf(leaf_tip - hinge)
			var distance := absf(x - hinge)
			var across := distance / width
			var edge := across > inside_edge
			if distance > inside_edge * width + roundf(depth * 2.0):
				continue
			var source_x := roundi(hinge + side * minf(across, inside_edge))
			# The latch side recedes into the doorway as each leaf turns on its jamb.
			var rise := roundi(absf(source_x - hinge) * depth * 0.30)
			for y in range(passage.position.y, passage.end.y - rise):
				var pixel := Vector2i(x, y)
				var paint := face.get_pixel(source_x, y + rise)
				if paint.a <= 0.5 or recess.get_pixelv(pixel).a <= 0.5:
					continue
				result.set_pixelv(origin + pixel, paint.darkened(0.42 if edge else depth * 0.12))
				if shadow != null:
					shadow.set_pixelv(origin + pixel, Color.WHITE)
	return result


func _fit_painted_shutter(mask: Image, recess: Image, face: Image, animated_face := false) -> Image:
	var result := Image.create_empty(mask.get_width(), mask.get_height(), false, Image.FORMAT_RGBA8)
	var passage := recess.get_used_rect()
	var cel := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
	for frame in Drawings.PANEL_OFFSETS.size():
		var origin := Vector2i(frame % 8, frame >> 3) * Drawings.PANEL_CEL
		var offset: Vector2i = Drawings.PANEL_OFFSETS[frame]
		result.blit_rect(recess, cel, origin)
		for y in range(passage.position.y, passage.end.y):
			for x in range(passage.position.x, passage.end.x):
				var local := Vector2i(x, y)
				var pixel := origin + local
				if recess.get_pixelv(local).a > 0.5 and mask.get_pixelv(pixel).a > 0.5:
					var paint_pixel := pixel if animated_face else local - offset
					result.set_pixelv(pixel, face.get_pixelv(paint_pixel))
	return result


func _read_door(file: String) -> Image:
	var image := Image.new()
	var result := image.load_png_from_buffer(FileAccess.get_file_as_bytes(DOOR_ART + file))
	if result != OK:
		push_error("Could not read " + file)
	return image


func _noise(noise_seed: int, frequency: float) -> Image:
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = frequency
	return noise.get_seamless_image(PERIOD, PERIOD)


func _floor(biome: int, broad: Image, detail: Image) -> Image:
	var image := Image.create_empty(PERIOD, PERIOD, false, Image.FORMAT_RGB8)
	var palette: Array = GROUND[biome]
	for y in range(0, PERIOD, 2):
		for x in range(0, PERIOD, 2):
			var patch := broad.get_pixel(x, y).r
			var grit := detail.get_pixel(x, y).r
			var value: float
			match biome:
				0: # Moss gathers in patches around grass tufts and leaf litter.
					value = 0.24 + 0.48 * smoothstep(0.22, 0.77, patch) + 0.10 * (grit - 0.5)
				1: # Break wind ripples into short ridges where the dunes overlap.
					var phase := TAU * (y * 23.0 + x * 3.0) / PERIOD + patch * 7.0
					var ridge := smoothstep(0.55, 0.94, sin(phase))
					value = 0.33 + 0.36 * patch + 0.25 * ridge + 0.16 * (grit - 0.5)
				2: # Low, broken crests pick out the windward edge of the drifts.
					var phase := TAU * (y * 3.0 + x) / PERIOD + patch * 3.6
					var wave := sin(phase)
					var drift := smoothstep(-0.35, 0.85, wave)
					var crest := 1.0 - smoothstep(0.03, 0.38, absf(wave - 0.47))
					crest *= smoothstep(0.15, 0.65, cos(phase)) * smoothstep(0.30, 0.67, patch)
					value = 0.52 + 0.32 * drift + 0.20 * (patch - 0.5) + 0.09 * crest + 0.025 * (grit - 0.5)
				_: # Staggered basalt plates with small exposed embers.
					var row := (y + 7) / float(STONE_SIZE)
					var joint := (x + floorf(row) * STONE_SIZE * 0.5 + patch * 14.0) / STONE_SIZE
					var seam_x := absf(fposmod(joint, 1.0) - 0.5)
					var seam_y := absf(fposmod(row + (patch - 0.5) * 0.44, 1.0) - 0.5)
					var seam := maxf(seam_x, seam_y)
					if seam > 0.46:
						var ember := smoothstep(0.64, 0.82, patch) * grit
						image.fill_rect(Rect2i(x, y, 2, 2), palette[0].lerp(Color("#c86c49"), ember))
						continue
					value = 0.26 + 0.42 * patch + 0.24 * (grit - 0.5) + 0.13 * smoothstep(0.0, 0.46, seam)
			var color := _ramp(palette, floorf(value * 16.0) / 16.0)
			image.fill_rect(Rect2i(x, y, 2, 2), color)
	_scatter(image, biome, broad)
	return image


func _scatter(image: Image, biome: int, broad: Image) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 430 + biome
	var counts := [96, 340, 68, 340]
	for i in counts[biome]:
		var p := Vector2i(random.randi_range(0, PERIOD - 1), random.randi_range(0, PERIOD - 1))
		var ground := image.get_pixelv(p)
		var patch := broad.get_pixelv(p).r
		match biome:
			0:
				if patch > 0.56 and i % 2 == 0:
					_grass_tuft(image, p, ground)
					continue
				# Broken leaves retain a darker contact edge.
				var bend := -1 if i % 2 == 0 else 1
				var leaf := Color("#aa804b") if patch < 0.48 else Color("#acb66b")
				_mark(image, p + Vector2i(1, bend), ground.darkened(0.14), 4)
				_mark(image, p, ground.lerp(leaf, 0.43), 4)
				_mark(image, p + Vector2i(2, -bend), ground.lerp(leaf, 0.32), 4)
			1:
				_mark(image, p, ground.darkened(0.13), 2)
				_mark(image, p + Vector2i(2, 1), ground.lightened(0.12), 3)
			2:
				if patch > 0.44:
					_mark(image, p, ground.darkened(0.10), 5)
					_mark(image, p + Vector2i(1, -1), ground.lightened(0.22), 3)
					_mark(image, p + Vector2i(6, 0), ground.lightened(0.16), 2)
			3:
				_mark(image, p, ground.lightened(0.08), 3)


func _grass_tuft(image: Image, p: Vector2i, ground: Color) -> void:
	var root := ground.darkened(0.17)
	var blade := ground.lerp(Color("#a1a36a"), 0.54)
	_mark(image, p + Vector2i(0, 1), root, 8)
	_mark(image, p + Vector2i(1, -2), blade, 2)
	_mark(image, p + Vector2i(2, -1), blade, 2)
	_mark(image, p + Vector2i(3, -5), blade, 1)
	_mark(image, p + Vector2i(4, -4), blade, 1)
	_mark(image, p + Vector2i(4, -3), blade, 1)
	_mark(image, p + Vector2i(6, -3), blade, 2)
	_mark(image, p + Vector2i(5, -2), blade, 2)
	_mark(image, p + Vector2i(2, 0), blade, 4)


func _mark(image: Image, p: Vector2i, color: Color, width: int) -> void:
	for x in width:
		image.set_pixel(posmod(p.x + x, PERIOD), posmod(p.y, PERIOD), color)


func _ramp(colors: Array, value: float) -> Color:
	var index := 0 if value < 0.5 else 1
	return colors[index].lerp(colors[index + 1], clampf(value * 2.0 - index, 0.0, 1.0))


func _save(image: Image, path: String) -> bool:
	var result := image.save_png(path)
	if result != OK:
		push_error("Could not save %s (%s)." % [path, error_string(result)])
	return result == OK
