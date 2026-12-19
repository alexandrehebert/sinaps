extends RefCounted

const Motion = preload("res://presentation/motion.gd")
const KEYS = {
	KEY_LEFT:Vector2i.LEFT, KEY_A:Vector2i.LEFT, KEY_RIGHT:Vector2i.RIGHT, KEY_D:Vector2i.RIGHT,
	KEY_UP:Vector2i.UP, KEY_W:Vector2i.UP, KEY_DOWN:Vector2i.DOWN, KEY_S:Vector2i.DOWN
}

const MOUSE_POINTER := -2
const RADIUS := 54.0
const DEAD_ZONE := 10.0

var owner := -1
var anchor := Vector2.ZERO
var direction := Vector2i.ZERO
# Key feedback is independent of pointer ownership and the simulation queue.
var key_direction := Vector2i.ZERO
var _held: Array[int] = []
var _flash := 0.0
var _press := Vector2.ZERO
var _offset := Vector2.ZERO
var _threshold := DEAD_ZONE

func press_key(code: int) -> void:
	_held.erase(code)
	_held.append(code)
	key_direction = KEYS[code]
	_flash = Motion.FEEDBACK

func release_key(code: int) -> void:
	_held.erase(code)
	if not _held.is_empty():
		key_direction = KEYS[_held.back()]
	elif _flash <= 0:
		key_direction = Vector2i.ZERO

func advance_feedback(delta: float) -> bool:
	if _flash <= 0:
		return false
	_flash -= delta
	if _flash <= 0 and _held.is_empty():
		key_direction = Vector2i.ZERO
		return true
	return false

# Positions and radius are viewport pixels. Only the artwork snaps to the hint.
func begin(id: int, position: Vector2, hint_center := Vector2.INF, radius := RADIUS) -> void:
	if owner != -1:
		return
	owner = id
	_press = position
	_threshold = DEAD_ZONE * radius / RADIUS
	anchor = hint_center if position.distance_to(hint_center) <= radius else position

# Measure each leg from the last accepted stroke, so a corner needs no lift.
func swipe(id: int, position: Vector2) -> Vector2i:
	if owner == -1 or owner != id:
		return Vector2i.ZERO
	var delta := position - _press
	var longest := maxf(absf(delta.x),absf(delta.y))
	if longest < _threshold * 1.4:
		return Vector2i.ZERO
	if absf(absf(delta.x)-absf(delta.y)) < longest*.18:
		return Vector2i.ZERO
	_press = position
	var next := Vector2i(int(signf(delta.x)),0) if absf(delta.x) > absf(delta.y) else Vector2i(0,int(signf(delta.y)))
	return select_direction(next)

func drag(id: int, position: Vector2) -> Vector2i:
	if owner == -1 or owner != id:
		return Vector2i.ZERO
	_offset = position - _press
	var next := Vector2i.ZERO
	if _offset.length_squared() >= _threshold * _threshold:
		if absf(_offset.x) > absf(_offset.y):
			next.x = int(signf(_offset.x))
		else:
			next.y = int(signf(_offset.y))
	return select_direction(next)

func select_direction(next: Vector2i) -> Vector2i:
	if direction == next:
		return Vector2i.ZERO
	direction = next
	return direction

func grip(radius: float) -> Vector2:
	return _offset.limit_length(radius * .62)

func release(id: int) -> void:
	if owner == id:
		owner = -1
		_offset = Vector2.ZERO
		direction = Vector2i.ZERO

func reset() -> void:
	release(owner)
	_held.clear()
	key_direction = Vector2i.ZERO
	_flash = 0.0
