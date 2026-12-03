extends SceneTree

const SOURCE := "res://art/source/moonwell-plate-v1.png"
const OUTPUT := "res://archive/art/runtime/moonwell-plate-v1.png"
const SIZE := Vector2i(480, 300)
const DEST_X := Vector2i(96, 384)
const DEST_Y := Vector2i(42, 258)
# Measured straight floor edges on the preserved ImageGen plate.
const SOURCE_X := Vector2i(280, 1305)
const SOURCE_Y := Vector2i(174, 822)


func _initialize() -> void:
	var source := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	if source == null or source.get_size() != Vector2i(1586, 992):
		printerr("Expected the 1586 × 992 Moonwell source plate.")
		quit(1)
		return
	var plate := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8)
	for y in range(SIZE.y):
		var sy := coordinate(y, SIZE.y, DEST_Y, source.get_height(), SOURCE_Y)
		for x in range(SIZE.x):
			var sx := coordinate(x, SIZE.x, DEST_X, source.get_width(), SOURCE_X)
			var color := source.get_pixel(sx, sy)
			# Select small bands of amber spill inside the playfield. Sample their
			# positions on a 2 px lattice to keep the silhouette edges stepped.
			if x >= DEST_X.x and x < DEST_X.y and y >= DEST_Y.x and y < DEST_Y.y:
				var dx := float(mini(x - DEST_X.x, DEST_X.y - x) & ~1)
				var dy := float(mini(y - DEST_Y.x, DEST_Y.y - y) & ~1)
				var reach := Vector2(dx * 0.84, dy).length()
				var weight := 0.0
				if reach < 12.0:
					weight = 0.11
				elif reach < 23.0:
					weight = 0.075
				elif reach < 33.0:
					weight = 0.036
				color = color.lerp(Color("bc995c"), weight)
			plate.set_pixel(x, y, color)
	var result := plate.save_png(ProjectSettings.globalize_path(OUTPUT))
	if result != OK:
		printerr("Could not write the Moonwell runtime plate: ", result)
	else:
		print("PASS: registered 480 × 300 Moonwell plate")
	quit(result)


func coordinate(pixel: int, size: int, destination: Vector2i, source_size: int, source: Vector2i) -> int:
	var center := float(pixel) + 0.5
	if pixel < destination.x:
		return floori(center * source.x / destination.x)
	if pixel < destination.y:
		return floori(remap(center, destination.x, destination.y, source.x, source.y))
	return floori(remap(center, destination.y, size, source.y, source_size))
