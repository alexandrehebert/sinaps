extends SceneTree
## Register the new drawings between each pair of unchanged end poses.

const CEL := Vector2i(144, 152)
const EAST := {
	"side": "east", "approved": "sluice-b-coherent-head-turn-v2", "socket": Vector2(54, 83),
	"anchors": [Vector2(271, 399), Vector2(766, 393), Vector2(1285, 392), Vector2(1780, 391)],
	"cuts": [0, 580, 1075, 1565, 2170], "scale": 0.30,
}
const WEST := {
	"side": "west", "approved": "sluice-b-south-west-turn-v2", "socket": Vector2(82, 83),
	"anchors": [Vector2(335, 440), Vector2(852, 440), Vector2(1398, 440), Vector2(1949, 440)],
	"cuts": [0, 540, 1085, 1625, 2170], "scale": 0.26,
}
const GREEN := Color(0.009, 0.063, 0.018, 0.0)

func _initialize() -> void:
	var east := _register(EAST, false)
	var west := _register(WEST, true)
	quit(0 if east and west else 1)

func _register(spec: Dictionary, has_knot: bool) -> bool:
	var side: String = spec.side
	var source := Image.load_from_file("res://art/source/sluice-b-%s-six-pose-drawings-v1.png" % side)
	var approved := Image.load_from_file("res://archive/art/runtime/%s.png" % spec.approved)
	if source == null or approved == null:
		return false
	var sheet := Image.create_empty(CEL.x * (7 if has_knot else 6), CEL.y, false, Image.FORMAT_RGBA8)
	sheet.blit_rect(approved, Rect2i(Vector2i.ZERO, CEL), Vector2i.ZERO)
	sheet.blit_rect(approved, Rect2i(Vector2i(CEL.x * 4, 0), CEL), Vector2i(CEL.x * 5, 0))
	if has_knot:
		sheet.blit_rect(approved, Rect2i(Vector2i(CEL.x * 5, 0), CEL), Vector2i(CEL.x * 6, 0))
	for index in range(4):
		var anchor: Vector2 = spec.anchors[index]
		for y in range(CEL.y):
			for x in range(CEL.x):
				var point := Vector2i((anchor + (Vector2(x + 0.5, y + 0.5) - spec.socket) / spec.scale).floor())
				if point.x < spec.cuts[index] or point.x >= spec.cuts[index + 1]:
					continue
				var paint := source.get_pixelv(point)
				if paint.a >= 0.75:
					var green := smoothstep(0.0, 0.04, paint.g - paint.r)
					paint += GREEN * green * smoothstep(0.16, 0.28, paint.g)
					paint.a = 1.0
					sheet.set_pixel((index + 1) * CEL.x + x, y, paint)
	return sheet.save_png("res://archive/art/runtime/sluice-b-%s-six-poses-v1.png" % side) == OK
