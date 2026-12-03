extends RefCounted
## The registered 495-pixel tile board shared by the Sluice scenes.

const ART: Texture2D = preload("res://archive/art/runtime/sluice-b-exact-floor-v2.png")
const SIZE := Vector2i(495, 495)
const TILE_ROWS := [0, 62, 127, 189, 253, 317, 380, 442, 495]


static func clean() -> ImageTexture:
	var source := ART.get_image().get_region(Rect2i(Vector2i.ZERO, SIZE))
	var board: Image = source.duplicate()
	for row in range(TILE_ROWS.size() - 4):
		var y_min: int = TILE_ROWS[row]
		var y_end: int = TILE_ROWS[row + 1]
		for y in range(y_min, y_end):
			var position := inverse_lerp(y_min, y_end, y)
			var clear_y := floori(lerpf(TILE_ROWS[row + 3], TILE_ROWS[row + 4], position))
			for x in range(SIZE.x):
				if source.get_pixel(x, y).a < 0.5:
					board.set_pixel(x, y, source.get_pixel(x, clear_y))
	# The small '1' in the approved sheet labels the drawing, not the floor.
	for y in range(447, 485):
		for x in range(9, 36):
			board.set_pixel(x, y, source.get_pixel(x + 63, y))
	return ImageTexture.create_from_image(board)
