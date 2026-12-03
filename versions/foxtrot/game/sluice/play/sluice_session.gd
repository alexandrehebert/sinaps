extends RefCounted
## One grid run and the continuous path left behind by its head.

const BOARD_SIZE := Vector2i(8, 8)
const CELL_SIZE := 62.0
const STEPS_PER_SECOND := 2.2
const NO_FRUIT := Vector2i(-1, -1)
const START_CELLS: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5)]
const FIRST_FRUIT := Vector2i(5, 5)
const MAX_BUFFERED_TURNS := 2

enum Phase { READY, RUNNING, PAUSED, LOST, WON }
enum Collision { NONE, WALL, TAIL }


class RailSegment:
	var _center: Vector2
	var _entry: Vector2
	var _exit: Vector2
	var _angle: float

	func _init(center: Vector2, entry: Vector2i, exit: Vector2i) -> void:
		_center = center
		_entry = Vector2(entry)
		_exit = Vector2(exit)
		_angle = _entry.cross(_exit) * PI * 0.5

	func point_at(fraction: float) -> Vector2:
		var radius := CELL_SIZE * 0.5
		var start := _center - _entry * radius
		if is_zero_approx(_angle):
			return start + _entry * (CELL_SIZE * fraction)
		return start + (_exit - _exit.rotated(_angle * fraction)) * radius

	func direction_at(fraction: float) -> Vector2:
		return _entry.rotated(_angle * fraction)


var cells: Array[Vector2i]
var heading := Vector2i.RIGHT
var phase := Phase.READY
var collision := Collision.NONE
var fruit := NO_FRUIT
var score := 0

var _turns: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()
var _rail: Array[RailSegment] = []
var _rail_start := 0
var _segment_index := 0
var _segment_progress := 0.0
var _tail_progress := 0.0
var _segment_active := false
var _next_cell := Vector2i.ZERO
var _next_heading := Vector2i.RIGHT
var _next_collision := Collision.NONE
var _eating := false


func _init() -> void:
	reset()


func reset() -> void:
	cells.assign(START_CELLS)
	heading = Vector2i.RIGHT
	_next_heading = heading
	fruit = FIRST_FRUIT
	score = 0
	collision = Collision.NONE
	phase = Phase.READY
	_turns.clear()
	_rail.clear()
	_segment_index = 0
	_segment_progress = 0.0
	_segment_active = false
	_rail_start = 1 - cells.size()
	_tail_progress = float(_rail_start)
	for index in range(cells.size() - 1, 0, -1):
		_rail.append(RailSegment.new(cell_center(cells[index]), heading, heading))


func steer(request: Vector2i) -> void:
	if request.length_squared() != 1 or phase in [Phase.LOST, Phase.WON, Phase.PAUSED]:
		return
	if phase == Phase.READY:
		if request == -heading:
			return
		phase = Phase.RUNNING
	var previous := _next_heading if _segment_active else heading
	if not _turns.is_empty():
		previous = _turns.back()
	if request != previous and request != -previous and _turns.size() < MAX_BUFFERED_TURNS:
		_turns.append(request)


func toggle_pause() -> void:
	if phase == Phase.RUNNING:
		phase = Phase.PAUSED
	elif phase == Phase.PAUSED:
		phase = Phase.RUNNING


func advance(delta: float) -> void:
	var remaining := delta * STEPS_PER_SECOND
	while remaining > 0.000001 and phase == Phase.RUNNING:
		if not _segment_active:
			_prepare_step()
		var end := 1.0 if _next_collision == Collision.NONE else 0.5
		var step := minf(remaining, end - _segment_progress)
		_segment_progress += step
		if not _eating:
			_tail_progress += step
		remaining -= step
		if is_equal_approx(_segment_progress, end):
			_finish_step()


func head_station() -> float:
	return (_segment_index + _segment_progress) * CELL_SIZE


func tail_station() -> float:
	return _tail_progress * CELL_SIZE


func point_at(station: float) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	return _rail[index].point_at(clampf(progress - (_rail_start + index), 0.0, 1.0))


func direction_at(station: float) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	return _rail[index].direction_at(clampf(progress - (_rail_start + index), 0.0, 1.0))


static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE - Vector2(0.5, 0.5)


func _segment_at(progress: float) -> int:
	return clampi(floori(progress) - _rail_start, 0, _rail.size() - 1)


func _prepare_step() -> void:
	_next_heading = heading if _turns.is_empty() else _turns.pop_front()
	_next_cell = cells[0] + _next_heading
	_eating = _next_cell == fruit
	_next_collision = Collision.NONE
	if not Rect2i(Vector2i.ZERO, BOARD_SIZE).has_point(_next_cell):
		_next_collision = Collision.WALL
	else:
		var occupied := cells.find(_next_cell)
		if occupied >= 0 and (_eating or occupied != cells.size() - 1):
			_next_collision = Collision.TAIL
	var travel := _next_heading if _next_collision == Collision.NONE else heading
	_rail.append(RailSegment.new(cell_center(cells[0]), heading, travel))
	_segment_active = true


func _finish_step() -> void:
	if _next_collision != Collision.NONE:
		collision = _next_collision
		phase = Phase.LOST
		return

	cells.push_front(_next_cell)
	heading = _next_heading
	if _eating:
		score += 1
		_place_fruit()
	else:
		cells.pop_back()

	_segment_index += 1
	_segment_progress = 0.0
	_segment_active = false
	# Keep the segment just behind the tail for interpolation at a boundary.
	var remove := maxi(0, floori(_tail_progress) - 1 - _rail_start)
	if remove > 0:
		_rail = _rail.slice(remove)
		_rail_start += remove


func _place_fruit() -> void:
	var open_cells: Array[Vector2i] = []
	for y in range(BOARD_SIZE.y):
		for x in range(BOARD_SIZE.x):
			var cell := Vector2i(x, y)
			if not cells.has(cell):
				open_cells.append(cell)
	if open_cells.is_empty():
		phase = Phase.WON
		fruit = NO_FRUIT
	else:
		fruit = open_cells[_rng.randi_range(0, open_cells.size() - 1)]
