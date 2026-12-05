extends SceneTree
## Bake the campaign floors and biome exits at the registered v2 art pitch.

const OUTPUT := "res://game/sluice/art/biomes/"
const Drawings := preload("res://tools/art_pipeline/sluice_biome_drawings.gd")
const DOOR_ART := "res://game/sluice/art/key-exit-v2/"
const PERIOD := 8 * 62
const STONE_SIZE := 31
const BIOMES := ["forest", "desert", "snow", "volcanic"]
const GROUND := [
	[Color("#40583c"), Color("#526b48"), Color("#738354")],
	[Color("#9d6444"), Color("#c48d57"), Color("#e2b879")],
	[Color("#9fb7c6"), Color("#c1d3de"), Color("#e8eef0")],
	[Color("#29232b"), Color("#544853"), Color("#89717a")],
]


func _initialize() -> void:
	var core := _read_door("door-open.png")
	var keyed := _read_door("door-opening.png")
	var keyless := _read_door("door-keyless-opening.png")
	var shutter_mask := _read_door("door-shutter-shadow.png")
	var sheet_size := Drawings.PANEL_CEL * Vector2i(8, 2)
	if core.get_size() != Drawings.PANEL_CEL or keyed.get_size() != sheet_size \
			or keyless.get_size() != sheet_size or shutter_mask.get_size() != sheet_size:
		push_error("Expected the registered v2 door cels and shutter mask.")
		quit(1)
		return
	var broad := _noise(810, 0.023)
	var calm := _noise(138, 0.014)
	var detail := _noise(279, 0.16)
	for biome in BIOMES.size():
		var prefix: String = OUTPUT + BIOMES[biome]
		var exit := Drawings.draw(biome, core)
		var shutter := Drawings.paint_shutter(keyed, shutter_mask, biome, true)
		var keyless_shutter := Drawings.paint_shutter(keyless, shutter_mask, biome, false)
		var first_cel := Rect2i(Vector2i.ZERO, Drawings.PANEL_CEL)
		var last_cel := Rect2i(sheet_size - Drawings.PANEL_CEL, Drawings.PANEL_CEL)
		var ground_noise := calm if biome in [0, 2] else broad
		if not (_save(_floor(biome, ground_noise, detail), prefix + "-floor.png")
				and _save(Drawings.draw_surround(biome), prefix + "-surround.png")
				and _save(exit[0], prefix + "-exit.png")
				and _save(exit[1], prefix + "-exit-shadow.png")
				and _save(exit[2], prefix + "-exit-glow.png")
				and _save(shutter, prefix + "-shutter.png")
				and _save(keyless_shutter, prefix + "-keyless-shutter.png")
				and _save(shutter.get_region(first_cel), prefix + "-locked.png")
				and _save(keyless_shutter.get_region(first_cel), prefix + "-keyless.png")
				and _save(shutter.get_region(last_cel), prefix + "-open.png")):
			quit(1)
			return
	quit()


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
