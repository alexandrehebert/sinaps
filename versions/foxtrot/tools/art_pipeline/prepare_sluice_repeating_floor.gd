extends SceneTree
## Bake the painted paving at gameplay pitch for both Game and Debug.

const SOURCE := "res://game/sluice/art/board.png"
const OUTPUT := "res://game/sluice/art/board-repeat.png"
const CELL_SIZE := 62
const PERIOD := 14
const SEAMS_X := [0.0, 59.5, 122.0, 185.5, 248.5, 311.5, 375.0, 439.5, 495.0]
const SEAMS_Y := [0.0, 61.5, 127.0, 191.0, 254.5, 319.5, 381.5, 442.5, 495.0]


func _initialize() -> void:
	var paint := Image.new()
	if (paint.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE)) != OK
			or paint.get_size() != Vector2i(495, 495)):
		push_error("Expected the 495 × 495 painted Sluice board.")
		quit(1)
		return
	var size := PERIOD * CELL_SIZE
	var paving := Image.create_empty(size, size, false, Image.FORMAT_RGB8)
	var columns := PackedInt32Array()
	for x in size:
		columns.append(_source_pixel(x, SEAMS_X))
	for y in size:
		var source_y := _source_pixel(y, SEAMS_Y)
		for x in size:
			paving.set_pixel(x, y, paint.get_pixel(columns[x], source_y))
	var error := paving.save_png(OUTPUT)
	if error != OK:
		push_error("Could not save %s (%s)." % [OUTPUT, error_string(error)])
	quit(0 if error == OK else 1)


func _source_pixel(pixel: int, seams: Array) -> int:
	var tile := (pixel + 0.5) / CELL_SIZE
	# Reflect through the outer stone centers and retain every painted join.
	var source_tile := 7.5 - absf(fposmod(tile - 0.5, PERIOD) - 7.0)
	var cell := floori(source_tile)
	return floori(lerpf(seams[cell], seams[cell + 1], source_tile - cell))
