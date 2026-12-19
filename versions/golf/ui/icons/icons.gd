extends RefCounted
## Lucide 0.468.0. Indices follow the rows of controls.svg.
const SHEET := preload("res://ui/icons/controls.svg")
enum {
	RETRY, LEVELS, PAUSE, HOME, LANGUAGE,
	DOWN, UP, LEFT, RIGHT, ENTER,
	CHECK, CROSS, CIRCLE, SOUND, HAPTICS,
	PLAY, BACK, MODES, APPLE, MOTION,
	CAMERA,
}
const DIRECTIONS := {Vector2.DOWN: DOWN, Vector2.UP: UP, Vector2.LEFT: LEFT, Vector2.RIGHT: RIGHT}

static func draw(canvas: CanvasItem, id: int, center: Vector2, size: float, tint: Color) -> void:
	var cell := Vector2(id % 5, floori(id / 5.0))
	# Each 24-unit icon has a four-unit gutter and is imported at 4x.
	var source := Rect2(cell * 128 + Vector2(16,16),Vector2(96,96))
	var extent := Vector2.ONE * size
	canvas.draw_texture_rect_region(SHEET,Rect2(center - extent * .5,extent),source,tint)
