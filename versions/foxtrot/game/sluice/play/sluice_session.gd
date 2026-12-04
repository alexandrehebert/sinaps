extends RefCounted
## One grid run and the continuous path left behind by its head.

signal forage_collected(cell: Vector2i, direction: Vector2i, pickup_index: int)

const Motion := preload("res://game/sluice/sluice_movement.gd")
const BOARD_SIZE := Vector2i(8, 8)
const CELL_SIZE := Motion.CELL_SIZE
const STEPS_PER_SECOND := 2.2
const NO_FRUIT := Vector2i(-1, -1)
const START_CELLS: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5)]
const FIRST_FRUIT := Vector2i(5, 5)
const MAX_BUFFERED_TURNS := 2
# Leave room for the inside edge of the body on a late bend.
const MIN_TURN_RADIUS := 18.0
const LATEST_TURN_PROGRESS := 0.5 - MIN_TURN_RADIUS / CELL_SIZE

enum Phase { READY, RUNNING, PAUSED, LOST, WON }
enum Collision { NONE, WALL, TAIL }


class RailSegment:
	var _center: Vector2
	var _entry: Vector2
	var _exit: Vector2
	var _angle: float
	var _bend_start: float
	var _bend_end: float

	func _init(center: Vector2, entry: Vector2i, exit: Vector2i, bend_start := 0.0) -> void:
		_center = center
		_entry = Vector2(entry)
		_exit = Vector2(exit)
		_angle = _entry.cross(_exit) * PI * 0.5
		_bend_start = bend_start
		_bend_end = 1.0 - bend_start

	func point_at(fraction: float) -> Vector2:
		if is_zero_approx(_angle) or fraction <= _bend_start:
			return _center + _entry * (CELL_SIZE * (fraction - 0.5))
		if fraction >= _bend_end:
			return _center + _exit * (CELL_SIZE * (fraction - 0.5))
		var radius := CELL_SIZE * (0.5 - _bend_start)
		return _center - _entry * radius + (_exit - _exit.rotated(_angle_at(fraction))) * radius

	func direction_at(fraction: float) -> Vector2:
		return _entry.rotated(_angle_at(fraction))

	func _angle_at(fraction: float) -> float:
		return _angle * clampf(inverse_lerp(_bend_start, _bend_end, fraction), 0.0, 1.0)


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
var _segment_elapsed := 0.0
var _segment_progress := 0.0
var _tail_progress := 0.0
var _tail_speed := 1.0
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
	_segment_elapsed = 0.0
	_segment_progress = 0.0
	_segment_active = false
	_rail_start = 1 - cells.size()
	_tail_progress = float(_rail_start)
	for index in range(cells.size() - 1, 0, -1):
		_rail.append(RailSegment.new(cell_center(cells[index]), heading, heading))


func steer(request: Vector2i) -> bool:
	if request.length_squared() != 1 or phase in [Phase.LOST, Phase.WON, Phase.PAUSED]:
		return false
	if phase == Phase.READY:
		if request == -heading:
			return false
		phase = Phase.RUNNING
	var previous := _next_heading if _segment_active else heading
	if _segment_active and _turns.is_empty() and request != previous and request != -heading \
			and _segment_progress <= LATEST_TURN_PROGRESS \
			and (previous == heading or (request == -previous and _segment_progress <= _rail.back()._bend_start)):
		# The traveled portion is still straight. Replace only the route ahead.
		_rail.pop_back()
		_plan_step(request)
		return true
	# Opposite arrows can correct a lone pending turn. Once a follow-up
	# is buffered, keep the sequence and validate against its last turn.
	if _turns.size() == 1 and request == -_turns.front():
		_turns[0] = request
		return true
	if not _turns.is_empty():
		previous = _turns.back()
	if request != previous and request != -previous and _turns.size() < MAX_BUFFERED_TURNS:
		_turns.append(request)
		return true
	return false


func upcoming_turn() -> Vector2i:
	if phase != Phase.RUNNING:
		return Vector2i.ZERO
	if _segment_active:
		if _next_collision == Collision.TAIL:
			return Vector2i.ZERO
		if _next_heading != heading:
			return _next_heading
	if _turns.is_empty():
		return Vector2i.ZERO
	var turn: Vector2i = _turns.front()
	if not _segment_active and _hits_body(cells[0] + turn):
		return Vector2i.ZERO
	return turn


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
		# The grid advances on a fixed clock. The head and tail share
		# the eased distance along the rail within each step.
		var step := minf(remaining, 1.0 - _segment_elapsed)
		_segment_elapsed += step
		# Each rail segment runs from the entry edge to the exit edge.
		var end := 0.5 if _next_collision == Collision.TAIL else 1.0
		var progress := minf(Motion.fraction_at(_segment_elapsed, Motion.Mode.QUICK), end)
		_tail_progress += (progress - _segment_progress) * _tail_speed
		_segment_progress = progress
		remaining -= step
		if is_equal_approx(_segment_progress, end):
			_finish_step()


func head_station() -> float:
	return (_segment_index + _segment_progress) * CELL_SIZE


func forage_approach() -> float:
	if not _segment_active or not _eating or _next_collision != Collision.NONE:
		return 0.0
	return smoothstep(0.80, 1.0, _segment_elapsed)


func tail_station() -> float:
	return _tail_progress * CELL_SIZE


func collision_point() -> Vector2:
	# The struck cell's near edge is also the board edge for a wall hit.
	return cell_center(_next_cell) - collision_direction() * CELL_SIZE * 0.5


func collision_direction() -> Vector2:
	return Vector2(_next_heading)


func point_at(station: float) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	return _rail[index].point_at(clampf(progress - (_rail_start + index), 0.0, 1.0))


func direction_at(station: float) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	return _rail[index].direction_at(clampf(progress - (_rail_start + index), 0.0, 1.0))


static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE


func _segment_at(progress: float) -> int:
	return clampi(floori(progress) - _rail_start, 0, _rail.size() - 1)


func _prepare_step() -> void:
	_plan_step(heading if _turns.is_empty() else _turns.pop_front())
	_segment_active = true


func _plan_step(exit: Vector2i) -> void:
	_next_heading = exit
	_next_cell = cells[0] + _next_heading
	_eating = _next_cell == fruit
	_next_collision = Collision.NONE
	if not Rect2i(Vector2i.ZERO, BOARD_SIZE).has_point(_next_cell):
		_next_collision = Collision.WALL
	elif _hits_body(_next_cell):
		_next_collision = Collision.TAIL
	var travel := heading if _next_collision == Collision.TAIL else _next_heading
	_rail.append(RailSegment.new(cell_center(cells[0]), heading, travel, _segment_progress))
	# Keep tail motion continuous if a late turn changes the predicted pickup.
	# If it already advanced toward newly chosen food, hold it until it can
	# catch up to the new length without moving backward.
	var tail_end := float(_segment_index + 2 - cells.size() - int(_eating))
	_tail_speed = maxf(0.0, tail_end - _tail_progress) / (1.0 - _segment_progress)


func _hits_body(cell: Vector2i) -> bool:
	var occupied := cells.find(cell)
	return occupied >= 0 and (cell == fruit or occupied != cells.size() - 1)


func _finish_step() -> void:
	if _next_collision != Collision.NONE:
		collision = _next_collision
		phase = Phase.LOST
		return

	cells.push_front(_next_cell)
	heading = _next_heading
	if _eating:
		score += 1
		forage_collected.emit(_next_cell, heading, score - 1)
		_place_fruit()
	else:
		cells.pop_back()

	_segment_index += 1
	_segment_elapsed = 0.0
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
