extends SceneTree
## Register the two source drawings at the live neck socket and original tile pitch.

const CEL_SIZE := Vector2i(144, 152)
const OUTPUT := "res://archive/art/runtime/sluice-b-extra-head-views-v1.png"
const SOURCES := ["res://art/source/sluice-b-head-225-v1.png", "res://art/source/sluice-b-head-675-v1.png"]
const CROPS := [Rect2i(476, 262, 548, 471), Rect2i(460, 229, 560, 538)]
const PLACEMENTS := [Rect2i(18, 18, 108, 82), Rect2i(13, 49, 91, 76)]

func _initialize() -> void:
	if "--steeper" in OS.get_cmdline_user_args():
		_bake(["res://art/source/sluice-b-head-675-v2.png"], [Rect2i(490, 231, 491, 555)],
			[Rect2i(13, 48, 88, 78)], "res://archive/art/runtime/sluice-b-steep-head-v2.png")
		return
	_bake(SOURCES, CROPS, PLACEMENTS, OUTPUT)

func _bake(sources: Array, crops: Array, placements: Array, output: String) -> void:
	var sheet := Image.create_empty(CEL_SIZE.x * sources.size(), CEL_SIZE.y, false, Image.FORMAT_RGBA8)
	for index in range(sources.size()):
		var source := Image.load_from_file(sources[index])
		if source == null or source.get_size() != Vector2i(1536, 1024):
			printerr("Could not load the original transparent head drawing.")
			quit(1)
			return
		var sprite := source.get_region(crops[index])
		var placement: Rect2i = placements[index]
		sprite.resize(placement.size.x, placement.size.y, Image.INTERPOLATE_NEAREST)
		for y in range(sprite.get_height()):
			for x in range(sprite.get_width()):
				var pixel := sprite.get_pixel(x, y)
				if pixel.a < 0.7:
					pixel = Color.TRANSPARENT
				else:
					pixel.a = 1.0
				sprite.set_pixel(x, y, pixel)
		sheet.blit_rect(sprite, Rect2i(Vector2i.ZERO, placement.size),
			placement.position + Vector2i(index * CEL_SIZE.x, 0))
	var result := sheet.save_png(output)
	if result != OK:
		printerr("Could not save the registered head sprites.")
	quit(0 if result == OK else 1)
