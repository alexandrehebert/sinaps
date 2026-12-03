extends SceneTree
## Register the four sequential drawings at constant proportions on the neck socket.

const BASE := preload("res://archive/art/runtime/sluice-b-east-09-11-v2.png")
const POINTS = preload("res://archive/art/runtime/sluice-b-east-09-11-v2.landmarks.tres")
const SOURCE := "res://art/source/sluice-b-east-07-10-drawings-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-east-07-10-v1"
const CEL := Vector2i(144, 152)
const SCALE := [76.0 / 425.0, 76.0 / 428.0, 76.0 / 435.0, 76.0 / 434.0]
const SOURCE_ANCHORS := [Vector2(302, 133), Vector2(844, 130), Vector2(1385, 128), Vector2(1926, 129)]
const TARGET_ANCHORS := [Vector2(66, 23), Vector2(63, 23), Vector2(60, 23), Vector2(58, 23)]
const CUTS := [0, 540, 1080, 1620, 2172]
const PAINTED_POINTS := [
	[Vector2(248,137), Vector2(355,139), Vector2(421,190), Vector2(489,345),
		Vector2(463,394), Vector2(397,409), Vector2(247,367), Vector2(168,276),
		Vector2(328,294), Vector2(479,302), Vector2(78,239), Vector2(146,285),
		Vector2(68,370), Vector2(161,316), Vector2(252,463), Vector2(274,547),
		Vector2(353,438), Vector2(200,415)],
	[Vector2(786,134), Vector2(897,136), Vector2(970,190), Vector2(1023,342),
		Vector2(991,404), Vector2(930,412), Vector2(768,365), Vector2(705,270),
		Vector2(849,294), Vector2(1002,300), Vector2(622,239), Vector2(694,283),
		Vector2(614,374), Vector2(704,316), Vector2(798,461), Vector2(820,548),
		Vector2(896,436), Vector2(748,418)],
	[Vector2(1326,133), Vector2(1432,134), Vector2(1511,189), Vector2(1551,340),
		Vector2(1516,410), Vector2(1454,420), Vector2(1310,370), Vector2(1244,270),
		Vector2(1348,303), Vector2(1507,299), Vector2(1163,242), Vector2(1231,287),
		Vector2(1155,378), Vector2(1245,320), Vector2(1343,467), Vector2(1365,551),
		Vector2(1440,443), Vector2(1294,425)],
	[Vector2(1872,134), Vector2(1980,135), Vector2(2053,185), Vector2(2087,335),
		Vector2(2034,416), Vector2(1963,427), Vector2(1844,377), Vector2(1784,271),
		Vector2(1864,303), Vector2(2025,301), Vector2(1710,243), Vector2(1778,286),
		Vector2(1703,381), Vector2(1790,322), Vector2(1880,466), Vector2(1902,552),
		Vector2(1976,448), Vector2(1830,427)],
]

func _initialize() -> void:
	var artwork := Image.load_from_file(SOURCE)
	if artwork == null or artwork.get_width() != CUTS[-1]:
		quit(1)
		return
	var atlas := BASE.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var landmarks := POINTS.duplicate(true)
	for index in range(SCALE.size()):
		var cel := Image.create_empty(CEL.x, CEL.y, false, Image.FORMAT_RGBA8)
		var raw: Vector2 = SOURCE_ANCHORS[index]
		var target: Vector2 = TARGET_ANCHORS[index]
		var scale: float = SCALE[index]
		for y in range(CEL.y):
			for x in range(CEL.x):
				var point := Vector2i((raw + (Vector2(x + 0.5, y + 0.5) - target) / scale).floor())
				if point.x < CUTS[index] or point.x >= CUTS[index + 1] or point.y < 0 or point.y >= artwork.get_height():
					continue
				var paint := artwork.get_pixelv(point)
				if paint.a >= 0.8:
					paint.a = 1.0
					cel.set_pixel(x, y, paint)
		var slot := index + 6
		atlas.blit_rect(cel, Rect2i(Vector2i.ZERO, CEL), Vector2i(slot * CEL.x, 0))
		var points := PackedVector2Array()
		for point: Vector2 in PAINTED_POINTS[index]:
			points.append(target + (point - raw) * scale)
		for seam in [4, 5, 16]:
			points[seam] = POINTS.poses[slot][seam].lerp(points[seam], 0.35)
		landmarks.poses[slot] = points
	var texture_result := atlas.save_png(OUTPUT + ".png")
	var landmark_result := ResourceSaver.save(landmarks, OUTPUT + ".landmarks.tres")
	quit(0 if texture_result == OK and landmark_result == OK else 1)
