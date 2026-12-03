extends SceneTree
## Sample a single five-view sheet at one pixel scale and a shared neck socket.

const CEL := Vector2i(144, 152)
const SOCKET := Vector2(54, 83)
const SCALE := 0.31
const ANCHORS := [Vector2(154, 430), Vector2(608, 430), Vector2(1065, 430),
	Vector2(1520, 430), Vector2(1970, 430)]
const VIEW_BORDERS := [0, 456, 889, 1306, 1729, 2172]
const SOURCE := "res://art/source/sluice-b-coherent-head-turn-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-coherent-head-turn-v2.png"
const STUMP_LEFT := [130, 561, 997, 1425, 1867]
const STUMP_TOP := [394, 394, 394, 394, 399]
const STUMP_END := 448
const CUFF_INK_WIDTH := 6

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if source == null or source.get_size() != Vector2i(2172, 724):
		printerr("Expected the original five-view turn sheet.")
		quit(1)
		return
	var sheet := Image.create_empty(CEL.x * ANCHORS.size(), CEL.y, false, Image.FORMAT_RGBA8)
	for index in range(ANCHORS.size()):
		var anchor: Vector2 = ANCHORS[index]
		var cuts := _neck_cuts(source, index)
		for y in range(CEL.y):
			for x in range(CEL.x):
				var point := Vector2i((anchor + (Vector2(x + 0.5, y + 0.5) - SOCKET) / SCALE).floor())
				if point.x < VIEW_BORDERS[index] or point.x >= VIEW_BORDERS[index + 1]:
					continue
				if point.y >= STUMP_TOP[index] and point.y < STUMP_END 						and point.x >= STUMP_LEFT[index] and point.x < cuts[point.y - STUMP_TOP[index]]:
					continue
				var paint := source.get_pixelv(point)
				if paint.a >= 0.7:
					paint.a = 1.0
					sheet.set_pixel(index * CEL.x + x, y, paint)
	var result := sheet.save_png(OUTPUT)
	if result != OK:
		printerr("Could not save the registered turn sheet.")
	quit(0 if result == OK else 1)


func _neck_cuts(source: Image, index: int) -> PackedInt32Array:
	# The source shows a pale piece of neck left of the cuff. At each row,
	# keep the outer ink just before the saffron and clear the redundant stub.
	var left: int = STUMP_LEFT[index]
	var cuts := PackedInt32Array()
	for y in range(STUMP_TOP[index], STUMP_END):
		var boundary := left
		for x in range(left + 14, left + 86):
			var paint := source.get_pixel(x, y)
			if paint.a >= 0.7 and paint.r > 0.4 and paint.r > paint.g * 1.21 and paint.b < paint.g * 0.56:
				boundary = x - CUFF_INK_WIDTH
				break
		cuts.append(boundary)
	return cuts
