extends SceneTree
## Full-bleed portrait for installed apps. Godot exports the vector favicon.

func _initialize() -> void:
	var portrait := Image.load_from_file("res://tools/web-shell/portrait.png")
	if not portrait or portrait.get_width() != portrait.get_height() or portrait.is_empty():
		printerr("Expected a square launcher portrait")
		quit(1)
		return
	portrait.convert(Image.FORMAT_RGB8)
	for size in [180, 192, 512]:
		var name := "index.apple-touch-icon" if size == 180 else "index.app-%d" % size
		var icon := portrait.duplicate() as Image
		icon.resize(size, size, Image.INTERPOLATE_LANCZOS)
		if icon.save_png("res://build/export/%s.png" % name) != OK:
			quit(1)
			return
	quit(maskable(portrait).save_png("res://build/export/index.maskable.png"))

func maskable(portrait: Image) -> Image:
	# Anchor the neck at bottom left and extend the olive backdrop above
	# and to the right, keeping both eyes inside Android's 80% safe circle.
	const SIZE := 512
	const SIDE := 428
	const PAD := SIZE - SIDE
	portrait.resize(SIDE, SIDE, Image.INTERPOLATE_LANCZOS)
	var icon := Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGB8)
	icon.blit_rect(portrait,Rect2i(0,0,SIDE,SIDE),Vector2i(0,PAD))
	var right := portrait.get_region(Rect2i(SIDE-8,0,8,SIDE))
	right.flip_x()
	right.resize(PAD,SIDE,Image.INTERPOLATE_BILINEAR)
	icon.blit_rect(right,Rect2i(0,0,PAD,SIDE),Vector2i(SIDE,PAD))
	var top := icon.get_region(Rect2i(0,PAD,SIZE,8))
	top.flip_y()
	top.resize(SIZE,PAD,Image.INTERPOLATE_BILINEAR)
	icon.blit_rect(top,Rect2i(0,0,SIZE,PAD),Vector2i.ZERO)
	return icon
