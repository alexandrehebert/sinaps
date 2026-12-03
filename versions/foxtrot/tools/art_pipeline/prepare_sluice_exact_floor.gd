extends SceneTree
## Preserve each pose's original floor pixels in the complementary atlas.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const POSES := "res://archive/art/runtime/sluice-b-exact-poses-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-exact-floor-v2.png"
const EDGE := 495
const PANEL_STRIDE := 512
const INSET := Vector2i(8, 8)

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	var atlas := Image.load_from_file(POSES)
	if source == null or source.get_size() != Vector2i(1536, 1024) \
			or atlas == null or atlas.get_size() != Vector2i(3 * EDGE, 2 * EDGE):
		printerr("Expected the approved six-frame screenshot and the exact pose atlas.")
		quit(1)
		return
	source.convert(Image.FORMAT_RGBA8)
	var floor_image := Image.create_empty(3 * EDGE, 2 * EDGE, false, Image.FORMAT_RGBA8)
	for index in range(6):
		var slot := Vector2i(index % 3, floori(index / 3.0))
		var origin := slot * PANEL_STRIDE + INSET
		var destination := slot * EDGE
		for y in range(EDGE):
			for x in range(EDGE):
				var point := Vector2i(x, y)
				var atlas_point := destination + point
				if atlas.get_pixelv(atlas_point).a == 0.0:
					floor_image.set_pixelv(atlas_point, source.get_pixelv(origin + point))
	var result := floor_image.save_png(OUTPUT)
	if result == OK:
		print("PASS: all six source floors copied at 1×, with the pose pixels reserved for their sprite.")
	else:
		printerr("Could not save the flagstone floor: %s" % error_string(result))
	quit(0 if result == OK else 1)
