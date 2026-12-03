extends SceneTree
## Sample the dorsal paint and white scutes from the straight part of pose 1.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-body-paint-v1.png"
const DORSAL := Rect2i(137, 223, 119, 22)
const SCUTES := Rect2i(137, 245, 119, 5)
const ATLAS_WIDTH := 46
const DORSAL_ROWS := 9
const SCUTE_ROWS := 2

func _initialize() -> void:
	var reference := Image.load_from_file(SOURCE)
	if reference == null or reference.get_size() != Vector2i(1536, 1024):
		printerr("The approved six-pose source must be 1536×1024.")
		quit(1)
		return
	reference.convert(Image.FORMAT_RGB8)
	var back := reference.get_region(DORSAL)
	var scutes := reference.get_region(SCUTES)
	back.resize(ATLAS_WIDTH, DORSAL_ROWS, Image.INTERPOLATE_LANCZOS)
	scutes.resize(ATLAS_WIDTH, SCUTE_ROWS, Image.INTERPOLATE_LANCZOS)
	var atlas := Image.create_empty(ATLAS_WIDTH, DORSAL_ROWS + SCUTE_ROWS, false, Image.FORMAT_RGB8)
	atlas.blit_rect(back, Rect2i(Vector2i.ZERO, back.get_size()), Vector2i.ZERO)
	atlas.blit_rect(scutes, Rect2i(Vector2i.ZERO, scutes.get_size()), Vector2i(0, DORSAL_ROWS))
	var result := atlas.save_png(OUTPUT)
	if result != OK:
		printerr("Could not write the painted skin strip: %s" % error_string(result))
	quit(0 if result == OK else 1)
