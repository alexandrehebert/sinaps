extends SceneTree
## Sample empty flagstone from the approved six-pose art into a 24 px tile atlas.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const ATLAS := "res://archive/art/runtime/sluice-b-floor-v1.png"
const TILE := 24
const SAMPLES: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0), Vector2i(6, 0),
	Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5),
	Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5),
	Vector2i(1, 6), Vector2i(3, 6), Vector2i(5, 6), Vector2i(7, 6),
]

func _initialize() -> void:
	var reference := Image.load_from_file(SOURCE)
	if reference == null or reference.get_size() != Vector2i(1536, 1024):
		printerr("The approved six-pose source must be 1536×1024.")
		quit(1)
		return
	reference.convert(Image.FORMAT_RGB8)
	var atlas := Image.create_empty(TILE * SAMPLES.size(), TILE, false, Image.FORMAT_RGB8)
	for index in range(SAMPLES.size()):
		var cell := SAMPLES[index]
		var origin := Vector2i(roundi(9.0 + cell.x * 62.5), roundi(8.0 + cell.y * 63.5)) + Vector2i(3, 3)
		var tile := reference.get_region(Rect2i(origin, Vector2i(56, 57)))
		tile.resize(TILE, TILE, Image.INTERPOLATE_LANCZOS)
		atlas.blit_rect(tile, Rect2i(0, 0, TILE, TILE), Vector2i(index * TILE, 0))
	var result := atlas.save_png(ATLAS)
	if result != OK:
		printerr("Could not write the flagstone atlas: %s" % error_string(result))
	quit(0 if result == OK else 1)
