extends SceneTree
## Register the approved painting without resampling its pixels. The surrounding
## canopy is a separate, uniformly scaled extension for oversize viewports.
const SOURCE := "res://art/source/full-maps/autumn-sanctuary-v1/maple-sanctuary-study/"
const OUTPUT := "res://art/source/full-maps/autumn-sanctuary-v1/maple-kit/previous/maple.png"
const OFFSET := Vector2i(282, 214)
const SILL := Vector2i(704, 280)

func _initialize() -> void:
	var painting := Image.load_from_file(SOURCE + "first-bites.png")
	var repair := Image.load_from_file(SOURCE + "underpaint.png")
	var canvas := Image.load_from_file(SOURCE + "outer-forest.png")
	if not painting or not repair or not canvas or painting.get_size() != Vector2i(1409,1117) \
			or repair.get_size() != painting.get_size() or canvas.get_size() != Vector2i(1408,1117):
		push_error("Check maple source registration before baking.")
		quit(1)
		return
	painting.convert(Image.FORMAT_RGBA8)
	repair.convert(Image.FORMAT_RGBA8)
	canvas.convert(Image.FORMAT_RGBA8)
	canvas.resize(1972, roundi(1117.0 * 1972 / 1408), Image.INTERPOLATE_NEAREST)
	# Only uncover the actors and their cast shadows. Keep the original stone faces.
	for rect in [Rect2i(295,704,188,145), Rect2i(455,364,92,84),
			Rect2i(858,365,80,82), Rect2i(670,612,85,80)]:
		_patch(painting, repair, rect, Vector2i.ZERO, 6)
	# Translate whole stone groups with their leaves and shadows. Use the local
	# soil around each as the seam, outside both the old and new silhouettes.
	var clean := painting.duplicate() as Image
	_patch(painting, clean, Rect2i(382,378,252,132), Vector2i(20,0), 14)
	_patch(painting, clean, Rect2i(784,389,249,117), Vector2i(-7,0), 12)
	_patch(painting, clean, Rect2i(580,634,275,118), Vector2i(0,3), 12)
	# Alpha is a data channel. Only maple leaves bend in the wind.
	for y in painting.get_height():
		for x in painting.get_width():
			var p := Vector2i(x,y)
			var out := p + OFFSET
			var color := painting.get_pixelv(p)
			var edge := mini(mini(x,1408-x),mini(y,1116-y))
			if edge < 20:
				var seam := 9.0 + 4.0*sin(x*0.13+y*0.08) + 2.0*sin(x*0.4-y*0.3)
				color = canvas.get_pixelv(out).lerp(color,smoothstep(seam-4,seam+4,edge))
			if x < 255 or x > 1150 or y > 902 or (y < 140 and abs(x-704)>170):
				var pigment := smoothstep(0.36,0.63,color.r-color.g) * smoothstep(0.36,0.72,color.r)
				color.a = 1.0 - pigment*0.7
			canvas.set_pixelv(out,color)
	if canvas.save_png(OUTPUT) != OK:
		quit(1)
		return
	print("Maple painting registered at ", SILL + OFFSET, " in ", canvas.get_size())
	quit()

func _patch(dst: Image, src: Image, rect: Rect2i, shift: Vector2i, feather: int) -> void:
	for y in rect.size.y:
		for x in rect.size.x:
			var edge := mini(mini(x,rect.size.x-1-x),mini(y,rect.size.y-1-y))
			var p := rect.position + Vector2i(x,y)
			dst.set_pixelv(p,dst.get_pixelv(p).lerp(src.get_pixelv(p-shift),smoothstep(0,feather,edge)))
