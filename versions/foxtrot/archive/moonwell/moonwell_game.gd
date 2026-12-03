extends Node2D

const CELL := 24.0
const BOARD_ORIGIN := Vector2(96, 42)
const BOARD_SIZE := Vector2i(12, 9)
const STEP_TIME := 0.28
const BITE_START := 0.09
const BITE_LOW := 0.26
const BITE_HOLD := 0.045
const BITE_RECOVERY := 0.21
const ARC_SAMPLES := 16
const RENDER_SPACING := 2.0
const START_BODY := [
	Vector2i(4, 6), Vector2i(3, 6), Vector2i(2, 6), Vector2i(2, 5), Vector2i(2, 4)
]
const REPLAY_TURNS := [
	Vector3i(1, 0, 4), Vector3i(0, -1, 4), Vector3i(-1, 0, 5), Vector3i(0, 1, 2),
	Vector3i(1, 0, 2), Vector3i(0, 1, 3), Vector3i(1, 0, 5), Vector3i(0, -1, 6),
	Vector3i(-1, 0, 9), Vector3i(0, 1, 6), Vector3i(1, 0, 3), Vector3i(0, -1, 1)
]
const REPLAY_FOOD := [
	Vector2i(7, 6), Vector2i(8, 3), Vector2i(5, 2), Vector2i(3, 4), Vector2i(5, 7),
	Vector2i(10, 4), Vector2i(7, 1), Vector2i(1, 5)
]
const INITIAL_FOOD := Vector2i(7, 6)
const NO_FOOD := Vector2i(-1, -1)

@onready var arena = $Arena
@onready var snake_renderer = $SnakeRenderer
@onready var hud: Node2D = $HUD

var body: Array[Vector2i] = []
var score := 0
var demo := true
var paused := false
var dressed := true
var lost := false
var won := false
var fruit := NO_FOOD
var visual_head := Vector2.ZERO
var visual_heading := Vector2.RIGHT
var bite_amount := 0.0
var bite_target := Vector2.ZERO

var _direction := Vector2i.RIGHT
var _pending_direction := Vector2i.ZERO
var _next_direction := Vector2i.RIGHT
var _next_cell := Vector2i.ZERO
var _segment_blocked := false
var _segment_start := 0.0
var _segment_end := 0.0
var _elapsed := 0.0
var _head_distance := 0.0
var _tail_distance := 0.0
var _rail := PackedVector2Array()
var _distances := PackedFloat64Array()
var _replay_index := 0
var _replay_steps := 0
var _rng := RandomNumberGenerator.new()
var _touch_index := -1
var _touch_start := Vector2.ZERO
var _last_bite_target := Vector2.ZERO
var _bite_recovery_elapsed := BITE_RECOVERY


func _ready() -> void:
	get_window().content_scale_size = Vector2i(480, 300)
	restart(true)


func _process(delta: float) -> void:
	step(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_LEFT, KEY_A:
				steer(Vector2i.LEFT)
			KEY_RIGHT, KEY_D:
				steer(Vector2i.RIGHT)
			KEY_UP, KEY_W:
				steer(Vector2i.UP)
			KEY_DOWN, KEY_S:
				steer(Vector2i.DOWN)
			KEY_R:
				restart(false)
			KEY_T:
				restart(true)
			KEY_SPACE, KEY_P:
				toggle_pause()
			KEY_B:
				toggle_bandana()
			_:
				return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_touch_start = event.position
		elif not event.pressed and event.index == _touch_index:
			_swipe(event.position)
			_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _touch_index:
		if _swipe(event.position):
			_touch_index = -1


func restart(as_demo: bool, first_direction: Vector2i = Vector2i.ZERO) -> void:
	demo = as_demo
	paused = false
	lost = false
	won = false
	score = 0
	_direction = Vector2i.RIGHT
	_pending_direction = first_direction if first_direction != Vector2i.LEFT else Vector2i.ZERO
	_replay_index = 0
	_replay_steps = 0
	_rng.seed = 8277
	_last_bite_target = Vector2.ZERO
	_bite_recovery_elapsed = BITE_RECOVERY
	fruit = INITIAL_FOOD
	body.assign(START_BODY)
	_rail.clear()
	_distances.clear()
	_seed_rail()
	_head_distance = _distances[-1]
	_tail_distance = maxf(0.0, _head_distance - _body_length())
	_prepare_segment()
	_render_pose()


func steer(direction: Vector2i) -> void:
	if abs(direction.x) + abs(direction.y) != 1:
		return
	if demo:
		restart(false, direction)
		return
	if not lost and not won and direction != -_next_direction:
		_pending_direction = direction


func toggle_bandana() -> void:
	dressed = not dressed
	_render_pose()


func toggle_pause() -> void:
	if not lost and not won:
		paused = not paused
		hud.queue_redraw()


func step(delta: float) -> void:
	if paused or lost or delta <= 0.0 or (won and bite_amount <= 0.0):
		return
	while delta > 0.000000001 and not lost and not won:
		var advance := minf(delta, STEP_TIME - _elapsed)
		_elapsed += advance
		_bite_recovery_elapsed = minf(BITE_RECOVERY, _bite_recovery_elapsed + advance)
		delta -= advance
		_head_distance = lerpf(_segment_start, _segment_end, _elapsed / STEP_TIME)
		_tail_distance = maxf(_tail_distance, _head_distance - _body_length())
		if _elapsed >= STEP_TIME - 0.000000001:
			_finish_segment()
	if won:
		_bite_recovery_elapsed = minf(BITE_RECOVERY, _bite_recovery_elapsed + delta)
	_render_pose()


func _swipe(position: Vector2) -> bool:
	var offset := position - _touch_start
	if offset.length_squared() < 14.0 * 14.0:
		return false
	if absf(offset.x) > absf(offset.y):
		steer(Vector2i.RIGHT if offset.x > 0.0 else Vector2i.LEFT)
	else:
		steer(Vector2i.DOWN if offset.y > 0.0 else Vector2i.UP)
	return true


func _center(cell: Vector2i) -> Vector2:
	return BOARD_ORIGIN + Vector2(cell) * CELL + Vector2.ONE * (CELL * 0.5)


func _body_length() -> float:
	return float(body.size() - 1) * CELL


func _append_point(point: Vector2) -> void:
	if _rail.is_empty():
		_rail.append(point)
		_distances.append(0.0)
		return
	var distance := _rail[-1].distance_to(point)
	if distance > 0.00001:
		_rail.append(point)
		_distances.append(_distances[-1] + distance)


func _append_center_arc(center: Vector2, exit: Vector2) -> void:
	var start := _rail[-1]
	for index in range(1, ARC_SAMPLES + 1):
		var fraction := float(index) / ARC_SAMPLES
		_append_point(start.lerp(center, fraction).lerp(center.lerp(exit, fraction), fraction))


func _seed_rail() -> void:
	var tip_center := _center(body[-1])
	var tip_direction := Vector2(body[-2] - body[-1])
	_append_point(tip_center - tip_direction * (CELL * 0.5))
	_append_center_arc(tip_center, tip_center + tip_direction * (CELL * 0.5))
	for index in range(body.size() - 2, 0, -1):
		var center := _center(body[index])
		_append_center_arc(center, center + Vector2(body[index - 1] - body[index]) * (CELL * 0.5))


func _prepare_segment() -> void:
	_elapsed = 0.0
	_segment_start = _distances[-1]
	if demo:
		var turn: Vector3i = REPLAY_TURNS[_replay_index]
		_next_direction = Vector2i(turn.x, turn.y)
	else:
		_next_direction = _direction if _pending_direction == Vector2i.ZERO else _pending_direction
	_pending_direction = Vector2i.ZERO
	_next_cell = body[0] + _next_direction
	var eating := _next_cell == fruit
	var blocking_index := body.find(_next_cell)
	_segment_blocked = not Rect2i(Vector2i.ZERO, BOARD_SIZE).has_point(_next_cell) or (
		blocking_index >= 0 and (eating or blocking_index != body.size() - 1)
	)
	var center := _center(body[0])
	if _segment_blocked:
		_append_point(center)
	else:
		_append_center_arc(center, center + Vector2(_next_direction) * (CELL * 0.5))
	_segment_end = _distances[-1]


func _finish_segment() -> void:
	if _segment_blocked:
		lost = true
		return
	body.push_front(_next_cell)
	_direction = _next_direction
	if _next_cell == fruit:
		_last_bite_target = _center(fruit)
		_bite_recovery_elapsed = 0.0
		score += 1
		_place_fruit()
	else:
		body.pop_back()
	if demo:
		_replay_steps += 1
		var turn: Vector3i = REPLAY_TURNS[_replay_index]
		if _replay_steps == turn.z:
			_replay_steps = 0
			_replay_index = (_replay_index + 1) % REPLAY_TURNS.size()
	if not won:
		_trim_rail()
		_prepare_segment()


func _place_fruit() -> void:
	if demo:
		fruit = REPLAY_FOOD[score] if score < REPLAY_FOOD.size() else NO_FOOD
		return
	var available: Array[Vector2i] = []
	for y in range(BOARD_SIZE.y):
		for x in range(BOARD_SIZE.x):
			var cell := Vector2i(x, y)
			if not body.has(cell):
				available.append(cell)
	won = available.is_empty()
	fruit = NO_FOOD if won else available[_rng.randi_range(0, available.size() - 1)]


func _trim_rail() -> void:
	var keep_from := _tail_distance - CELL * 2.0
	if _distances[0] >= keep_from:
		return
	var first_kept := maxi(0, _distances.bsearch(keep_from) - 1)
	_distances = _distances.slice(first_kept)
	_rail = _rail.slice(first_kept)


func _point_on_rail(distance: float) -> Vector2:
	var after := clampi(_distances.bsearch(distance), 1, _distances.size() - 1)
	var fraction := inverse_lerp(_distances[after - 1], _distances[after], distance)
	return _rail[after - 1].lerp(_rail[after], clampf(fraction, 0.0, 1.0))


func _update_bite_pose() -> void:
	bite_amount = 0.0
	bite_target = Vector2.ZERO
	var approaching_fruit := not won and not _segment_blocked and _next_cell == fruit
	# Consecutive meals use a shorter return so the neck can release the old
	# target before plunging toward the next one.
	var recovery_end := BITE_START if approaching_fruit else BITE_RECOVERY
	if _bite_recovery_elapsed < recovery_end:
		bite_amount = 1.0 - smoothstep(BITE_HOLD, recovery_end, _bite_recovery_elapsed)
		bite_target = _last_bite_target
	elif approaching_fruit and _elapsed > BITE_START:
		bite_amount = smoothstep(BITE_START, BITE_LOW, _elapsed)
		bite_target = _center(fruit)


func _render_pose() -> void:
	var length := _head_distance - _tail_distance
	var point_count := maxi(1, ceili(length / RENDER_SPACING))
	var points := PackedVector2Array()
	points.resize(point_count + 1)
	for index in range(point_count + 1):
		var distance := _tail_distance + length * float(index) / point_count
		points[index] = _point_on_rail(distance)
	visual_head = points[-1]
	var ahead := _point_on_rail(_head_distance + 0.6)
	var behind := _point_on_rail(_head_distance - 0.6)
	visual_heading = (ahead - behind).normalized()
	_update_bite_pose()
	snake_renderer.update_pose(points, visual_heading, _head_distance, dressed, bite_amount, bite_target)
	arena.set_fruit(_center(fruit), fruit != NO_FOOD)
	hud.queue_redraw()
