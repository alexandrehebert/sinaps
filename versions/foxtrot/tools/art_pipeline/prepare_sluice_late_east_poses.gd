extends SceneTree
## Scale and place the three guided drawings without changing their proportions.

const BASE := preload("res://archive/art/runtime/sluice-b-east-grid-registered-v1.png")
const POINTS = preload("res://archive/art/runtime/sluice-b-east-grid-registered-v1.landmarks.tres")
const SOURCE := "res://art/source/sluice-b-east-09-11-drawings-v1.png"
const NINE := "res://art/source/sluice-b-east-09-drawing-v2.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-east-09-11-v2"
const CEL := Vector2i(144, 152)
const SCALE := [76.0 / 707.0, 76.0 / 343.0, 76.0 / 359.0]
const SOURCE_ANCHORS := [Vector2(934, 222), Vector2(1189, 200), Vector2(1833, 198)]
const TARGET_ANCHORS := [Vector2(77, 23), Vector2(72, 23), Vector2(60, 23)]
const PAINTED_POINTS := [
	[Vector2(621,226), Vector2(797,234), Vector2(918,302), Vector2(979,600),
		Vector2(956,665), Vector2(875,696), Vector2(597,597), Vector2(474,452),
		Vector2(765,495), Vector2(974,505), Vector2(342,414), Vector2(440,492),
		Vector2(325,613), Vector2(458,526), Vector2(561,775), Vector2(614,913),
		Vector2(729,746), Vector2(503,698)],
	[Vector2(1049,189), Vector2(1146,190), Vector2(1205,229), Vector2(1248,349),
		Vector2(1210,410), Vector2(1142,423), Vector2(1032,387), Vector2(994,316),
		Vector2(1106,328), Vector2(1224,333), Vector2(911,280), Vector2(959,318),
		Vector2(898,390), Vector2(976,350), Vector2(1055,461), Vector2(1063,537),
		Vector2(1138,432), Vector2(1010,436)],
	[Vector2(1761,187), Vector2(1857,187), Vector2(1914,231), Vector2(1946,347),
		Vector2(1910,409), Vector2(1841,442), Vector2(1728,400), Vector2(1693,324),
		Vector2(1755,342), Vector2(1894,341), Vector2(1622,285), Vector2(1671,324),
		Vector2(1608,390), Vector2(1684,351), Vector2(1762,475), Vector2(1786,551),
		Vector2(1859,454), Vector2(1723,443)],
]

func _initialize() -> void:
	var sprite_art := Image.load_from_file(SOURCE)
	var pose_nine := Image.load_from_file(NINE)
	if sprite_art == null or pose_nine == null:
		quit(1)
		return
	var atlas := BASE.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var landmark_data := POINTS.duplicate(true)
	for index in range(3):
		var art := pose_nine if index == 0 else sprite_art
		var cel := Image.create_empty(CEL.x, CEL.y, false, Image.FORMAT_RGBA8)
		var bounds := Rect2i(Vector2i.ZERO, art.get_size())
		var anchor: Vector2 = SOURCE_ANCHORS[index]
		var socket: Vector2 = TARGET_ANCHORS[index]
		var scale: float = SCALE[index]
		for y in range(CEL.y):
			for x in range(CEL.x):
				var point := Vector2i((anchor + (Vector2(x + 0.5, y + 0.5) - socket) / scale).floor())
				if index > 0 and (point.x < index * 715 or point.x >= (index + 1) * 720):
					continue
				if not bounds.has_point(point):
					continue
				var paint := art.get_pixelv(point)
				if paint.a < 0.80:
					continue
				paint.a = 1.0
				cel.set_pixel(x, y, paint)
		var slot := index + 8
		atlas.blit_rect(cel, Rect2i(Vector2i.ZERO, CEL), Vector2i(slot * CEL.x, 0))
		var points := PackedVector2Array()
		for raw: Vector2 in PAINTED_POINTS[index]:
			points.append(socket + (raw - anchor) * scale)
		# The jaw and drape share a short edge. Keep those controls within
		# the established seam so the interpolation mesh cannot turn inside out.
		for feature in [4, 5, 16]:
			points[feature] = POINTS.poses[slot][feature].lerp(points[feature], 0.35)
		landmark_data.poses[slot] = points
	var png := atlas.save_png(OUTPUT + ".png")
	var tres := ResourceSaver.save(landmark_data, OUTPUT + ".landmarks.tres")
	quit(0 if png == OK and tres == OK else 1)
