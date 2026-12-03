extends SceneTree
## Register the next painted views to the same socket and pixel scale as the first corner.

const CEL := Vector2i(144, 152)
const SOCKET := Vector2(82, 83)
const APPROVED_SHIFT := Vector2i(28, 0)
const SCALE := 0.31
const ANCHORS := [Vector2(685, 385), Vector2(1112, 385), Vector2(1524, 393),
	Vector2(1974, 393)]
const VIEW_BORDERS := [475, 865, 1275, 1690, 2172]
const GREEN_LIFT := [
	Color(0.008, 0.063, 0.018, 0.0),
	Color(0.009, 0.064, 0.018, 0.0),
	Color(0.016, 0.070, 0.018, 0.0),
	Color(0.012, 0.064, 0.017, 0.0),
]
const APPROVED := "res://archive/art/runtime/sluice-b-coherent-head-turn-v2.png"
const SOURCE := "res://art/source/sluice-b-south-west-head-turn-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-south-west-turn-v2.png"

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	var approved := Image.load_from_file(APPROVED)
	if source == null or approved == null or source.get_size() != Vector2i(2172, 724):
		printerr("Could not load the approved south pose and the new turn sheet.")
		quit(1)
		return
	var sheet := Image.create_empty(CEL.x * 6, CEL.y, false, Image.FORMAT_RGBA8)
	var south := approved.get_region(Rect2i(Vector2i(CEL.x * 4, 0), CEL))
	sheet.blit_rect(south, Rect2i(Vector2i.ZERO, CEL - Vector2i(28, 0)), APPROVED_SHIFT)
	# Hold the outer loops on their own layer as they move behind the jaw.
	for y in range(39, 76):
		var edge := 24 if y < 61 else 22
		for x in range(edge):
			var pixel := Vector2i(x, y) + APPROVED_SHIFT
			sheet.set_pixelv(pixel + Vector2i(CEL.x * 5, 0), sheet.get_pixelv(pixel))
			sheet.set_pixelv(pixel, Color(0, 0, 0, 0))
	for index in range(ANCHORS.size()):
		var anchor: Vector2 = ANCHORS[index]
		for y in range(CEL.y):
			for x in range(CEL.x):
				var point := Vector2i((anchor + (Vector2(x + 0.5, y + 0.5) - SOCKET) / SCALE).floor())
				if point.x < VIEW_BORDERS[index] or point.x >= VIEW_BORDERS[index + 1]:
					continue
				var paint := source.get_pixelv(point)
				if paint.a >= 0.7:
					paint = _match_green(paint, GREEN_LIFT[index])
					paint.a = 1.0
					sheet.set_pixel((index + 1) * CEL.x + x, y, paint)
	quit(0 if sheet.save_png(OUTPUT) == OK else 1)


func _match_green(paint: Color, lift: Color) -> Color:
	# Match the approved head's olive mids. Keep the dark ink, warm accents,
	# cream jaw and gold cloth in their original palette.
	var green := smoothstep(0.0, 0.04, paint.g - paint.r)
	var midtone := smoothstep(0.16, 0.28, paint.g)
	return paint + lift * (green * midtone)
