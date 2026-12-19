extends SceneTree
## Render the original vector at launcher resolution, including opaque backgrounds.

func _initialize() -> void:
	var svg := FileAccess.get_file_as_string("res://ui/brand/snake.svg")
	for size in [180, 192, 512]:
		var name := "index.apple-touch-icon" if size == 180 else "index.app-%d" % size
		if not render(svg, name, size, size):
			quit(1)
			return
	# Keep the entire snake inside the central 80% circle for adaptive masks.
	quit(0 if render(svg, "index.maskable", 512, 384) else 1)

func render(svg: String, name: String, size: int, mark_size: int) -> bool:
	var mark := Image.new()
	if mark.load_svg_from_string(svg, mark_size / 256.0) != OK:
		return false
	var icon := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	icon.fill(Color("#222320"))
	icon.blend_rect(mark, Rect2i(Vector2i.ZERO,mark.get_size()),Vector2i.ONE * ((size-mark_size) >> 1))
	return icon.save_png("res://build/export/%s.png" % name) == OK
