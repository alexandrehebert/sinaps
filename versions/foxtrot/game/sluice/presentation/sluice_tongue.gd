extends Sprite2D
## A short forked tongue flick registered to the tip of each visible muzzle.

const FIRST_FLICK := 2.2
const CEL_SECONDS := 0.045
const RESTING_CEL := 0
const LENGTHS := [10.0, 20.0, 30.0, 22.0, 12.0]
const TIP_LIFT := [0.0, -1.0, -2.0, 1.0, 1.0]
const PAINT := Color("cd758b")
const LIGHT := Color("e9a2a3")
const SIZE := Vector2i(69, 69)
const ROOT := Vector2i(34, 34)

# The root tucks behind the painted lip. The second vector projects the
# tongue along the muzzle in each drawing, including the turn inbetweens.
const MUZZLES := {
	"left": [Vector2(8, 58), Vector2(-1.0, 0.42)],
	"right": [Vector2(137, 57), Vector2(1.0, 0.42)],
	"down-left": [Vector2(15, 70), Vector2(-1.0, 1.12)],
	"down-right": [Vector2(138, 69), Vector2(1.0, 1.12)],
	"down": [Vector2(54, 92), Vector2.DOWN],
	"left-down-early": [Vector2(25, 60), Vector2(-1.0, 0.60)],
	"right-down-early": [Vector2(135, 60), Vector2(1.0, 0.60)],
	"left-down-late": [Vector2(33, 74), Vector2(-0.45, 1.0)],
	"right-down-late": [Vector2(127, 74), Vector2(0.45, 1.0)],
	"left-up-early": [Vector2(51, 68), Vector2(-1.0, 0.12)],
	"right-up-early": [Vector2(129, 68), Vector2(1.0, 0.12)],
}

var _time := -FIRST_FLICK
var _frame := -1
var _facing := ""
var _cels: Dictionary = {}

@onready var _outline: CanvasGroup = get_parent()
@onready var _outline_material: Material = _outline.material


func _init() -> void:
	centered = false
	hide()


func align_to(head_position: Vector2, facing: String) -> void:
	if facing != _facing:
		_facing = facing
		_show_cel()
	position = head_position


func reset() -> void:
	_time = -FIRST_FLICK
	_frame = -1
	hide()


func show_resting_at(head_position: Vector2, facing: String, muzzle: Vector2) -> void:
	visible = MUZZLES.has(facing)
	if visible:
		position = head_position
		_set_cel(muzzle, MUZZLES[facing][1], RESTING_CEL)


func set_outline_visible(active: bool) -> void:
	_outline.material = _outline_material if active else null


func advance(delta: float) -> void:
	_time += delta
	if _time >= LENGTHS.size() * CEL_SECONDS:
		_time = -randf_range(3.4, 5.0)
	var frame := floori(_time / CEL_SECONDS) if _time >= 0.0 else -1
	if _frame != frame:
		_frame = frame
		_show_cel()


func _show_cel() -> void:
	visible = _frame >= 0 and MUZZLES.has(_facing)
	if not visible:
		return
	var muzzle: Array = MUZZLES[_facing]
	_set_cel(muzzle[0], muzzle[1], _frame)


func _set_cel(anchor: Vector2, direction: Vector2, frame_index: int) -> void:
	if not _cels.has(direction):
		var textures: Array[ImageTexture] = []
		for frame in LENGTHS.size():
			textures.append(_paint_cel(direction.normalized(), frame))
		_cels[direction] = textures
	texture = _cels[direction][frame_index]
	offset = anchor - Vector2(ROOT)


func _paint_cel(direction: Vector2, frame: int) -> ImageTexture:
	var paint := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var side := direction.orthogonal()
	var length: float = LENGTHS[frame]
	var lift_direction := -side if direction.x < 0.0 else side
	var lift: Vector2 = lift_direction * TIP_LIFT[frame]
	var root := Vector2(ROOT)
	var fork := root + direction * (length * 0.58) + lift
	var tip := root + direction * length + lift
	var spread := side * (length * 0.24)
	_stroke(paint, root, fork, 3, PAINT)
	_stroke(paint, fork, tip - spread, 2, PAINT)
	_stroke(paint, fork, tip + spread, 2, LIGHT)
	return ImageTexture.create_from_image(paint)


func _stroke(image: Image, from: Vector2, to: Vector2, width: int, color: Color) -> void:
	var steps := ceili(from.distance_to(to))
	var radius := floori(width * 0.5)
	for step in range(steps + 1):
		var pixel := Vector2i(from.lerp(to, float(step) / steps).round())
		image.fill_rect(Rect2i(pixel - Vector2i.ONE * radius, Vector2i.ONE * width), color)
