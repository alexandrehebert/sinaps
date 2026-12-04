extends RefCounted
## One grid run and the continuous path left behind by its head.

signal forage_collected(cell: Vector2i, direction: Vector2i, pickup_index: int)

const Motion := preload("res://game/sluice/sluice_movement.gd")
const BOARD_SIZE := Vector2i(8, 8)
const LARGE_BOARD_SIZE := Vector2i(11, 8)
const LARGE_KEY := Vector2i(9, 4)
const LARGE_DOOR := Vector2i(9, 0)
const CELL_SIZE := Motion.CELL_SIZE
const STEPS_PER_SECOND := 2.2
const NO_FRUIT := Vector2i(-1, -1)
const START_CELLS: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5)]
const FIRST_FRUIT := Vector2i(5, 5)
const BLUE_POOL := Vector2i(1, 2)
const AMBER_POOL := Vector2i(6, 2)
const LARGE_BLUE_POOL := Vector2i(6, 2)
const LARGE_AMBER_POOL := Vector2i(9, 2)
const PORTAL_STEP_SCALE := 1.7
const PORTAL_TETHER_REACH := CELL_SIZE * 1.30
const UPRIGHT_STEP_SCALE := 2.6
const UPRIGHT_DEPTH := 64.0
const UPRIGHT_MOUTH_DEPTH := 56.0
const MAX_BUFFERED_TURNS := 2
# Leave room for the inside edge of the body on a late bend.
const MIN_TURN_RADIUS := 18.0
const LATEST_TURN_PROGRESS := 0.5 - MIN_TURN_RADIUS / CELL_SIZE

enum Phase { READY, RUNNING, PAUSED, LOST, WON }
enum Collision { NONE, WALL, TAIL, LOCKED_EXIT }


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


class PortalRail extends RailSegment:
	var destination: Vector2i
	var entrance_is_blue: bool
	var upright: bool

	func _init(entrance: Vector2i, exit_cell: Vector2i, entry: Vector2i, exit: Vector2i,
			blue: Vector2i, stands_upright: bool) -> void:
		super((Vector2(entrance) + Vector2(0.5, 0.5)) * CELL_SIZE, entry, exit)
		destination = exit_cell
		entrance_is_blue = entrance == blue
		upright = stands_upright

	func point_at(fraction: float) -> Vector2:
		if upright:
			if fraction < 0.5 and not is_zero_approx(_entry.x):
				# Continue from the side of the tile, then curve up into the arch.
				var pull := fraction * 2.0
				var sideways := -_entry.x * CELL_SIZE * 0.5 * (1.0 - pull) * (1.0 - pull)
				return _center + Vector2(sideways, -UPRIGHT_DEPTH * pull * pull)
			var end := _center if fraction < 0.5 else (Vector2(destination) + Vector2(0.5, 0.5)) * CELL_SIZE
			var depth := lerpf(-UPRIGHT_DEPTH, CELL_SIZE * 0.5, absf(2.0 * fraction - 1.0))
			return end + Vector2(0, depth)
		if fraction < 0.5:
			return _center + _entry * (CELL_SIZE * (fraction - 0.5))
		return (Vector2(destination) + Vector2(0.5, 0.5)) * CELL_SIZE \
			+ _exit * (CELL_SIZE * (fraction - 0.5))

	func direction_at(fraction: float) -> Vector2:
		if upright and fraction < 0.5 and not is_zero_approx(_entry.x):
			var pull := fraction * 2.0
			return Vector2(_entry.x * CELL_SIZE * (1.0 - pull), -2.0 * UPRIGHT_DEPTH * pull).normalized()
		return _entry if fraction < 0.5 else _exit


	func draw_point_at(fraction: float) -> Vector2:
		var point := point_at(fraction)
		if upright:
			return point
		var center := _center if fraction < 0.5 else (Vector2(destination) + Vector2(0.5, 0.5)) * CELL_SIZE
		var depth := 1.0 - absf(fraction * 2.0 - 1.0)
		var sweep := -2.4 if fraction < 0.5 else 0.78
		return center + (point - center).rotated(sweep * pow(depth, 1.4))

	func draw_direction_at(fraction: float) -> Vector2:
		var direction := direction_at(fraction)
		if upright:
			return direction
		var depth := 1.0 - absf(fraction * 2.0 - 1.0)
		var sweep := -2.4 if fraction < 0.5 else 0.78
		var radial := direction.rotated(sweep * pow(depth, 1.4))
		var tangent := (1.0 - depth) * sweep * 1.4 * pow(depth, 0.4)
		return (radial - radial.orthogonal() * tangent).normalized()


var upright_portals: bool
var board_size: Vector2i
var blue_pool: Vector2i
var amber_pool: Vector2i
var key_cell: Vector2i
var door_cell: Vector2i
var has_key := false
var cells: Array[Vector2i]
var heading := Vector2i.RIGHT
var phase := Phase.READY
var collision := Collision.NONE
var fruit := NO_FRUIT
var score := 0

var _turns: Array[Vector2i] = []
var _forage_stations := PackedFloat64Array()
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
var _portal_breaks := PackedFloat64Array()


func _init(large_map := false, stands_upright := false) -> void:
	upright_portals = stands_upright
	board_size = LARGE_BOARD_SIZE if large_map else BOARD_SIZE
	blue_pool = LARGE_BLUE_POOL if large_map else BLUE_POOL
	amber_pool = LARGE_AMBER_POOL if large_map else AMBER_POOL
	key_cell = LARGE_KEY if large_map else NO_FRUIT
	door_cell = LARGE_DOOR if large_map else NO_FRUIT
	reset()


func reset() -> void:
	cells.assign(START_CELLS)
	heading = Vector2i.RIGHT
	_next_heading = heading
	fruit = FIRST_FRUIT
	has_key = false
	score = 0
	collision = Collision.NONE
	phase = Phase.READY
	_turns.clear()
	_forage_stations.clear()
	_portal_breaks.clear()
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
	if not upright_portals:
		var crossing := _rail.back() as PortalRail if _segment_active else null
		if crossing != null and (_segment_progress < 0.5
				or is_zero_approx(portal_opacity(portal_sink_at(head_station())))):
			if request == _next_heading:
				return false
			crossing._exit = Vector2(request)
			_turns.clear()
			_plan_landing(crossing.destination, request, true)
			return true
		# Once the entrance is committed, the next key chooses the exit.
		if (not _segment_active and _is_pool(cells[0])) or (
				_segment_active and crossing == null and _segment_progress > LATEST_TURN_PROGRESS
				and _next_collision == Collision.NONE and _is_pool(_next_cell)):
			_turns.assign([request])
			return true
	var previous := _next_heading if _segment_active else heading
	if _segment_active and not (_rail.back() is PortalRail) and _turns.is_empty() \
			and request != previous and request != -heading \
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
		if _rail.back() is PortalRail:
			return Vector2i.ZERO
		if _next_collision in [Collision.TAIL, Collision.LOCKED_EXIT]:
			return Vector2i.ZERO
		if _next_heading != heading:
			return _next_heading
	if _turns.is_empty() or _can_enter(cells[0], heading):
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
		var through_portal := _rail.back() is PortalRail
		var duration := (UPRIGHT_STEP_SCALE if upright_portals else PORTAL_STEP_SCALE) if through_portal else 1.0
		var step := minf(remaining, (1.0 - _segment_elapsed) * duration)
		_segment_elapsed = minf(1.0, _segment_elapsed + step / duration)
		# Both ends of the snake share the same clock. The portal gives each
		# side of the crossing equal time for the dissolve and return.
		# Each rail segment runs from the entry edge to the exit edge.
		var end := 0.5 if _next_collision in [Collision.TAIL, Collision.LOCKED_EXIT] and not through_portal else 1.0
		var movement := Motion.Mode.SMOOTH if through_portal else Motion.Mode.QUICK
		var progress := minf(Motion.fraction_at(_segment_elapsed, movement), end)
		_tail_progress += (progress - _segment_progress) * _tail_speed
		_segment_progress = progress
		remaining -= step
		if is_equal_approx(_segment_progress, end):
			_finish_step()


func head_station() -> float:
	return (_segment_index + _segment_progress) * CELL_SIZE


## Elapsed fraction of the current step when it leads to a valid pickup.
func forage_approach() -> float:
	if not _segment_active or not _eating or _next_collision != Collision.NONE:
		return 0.0
	return _segment_elapsed


func distance_to_forage_pickup(station: float) -> float:
	if _forage_stations.is_empty():
		return INF
	var next := _forage_stations.bsearch(station)
	var before := _forage_stations[maxi(0, next - 1)]
	var after := _forage_stations[mini(next, _forage_stations.size() - 1)]
	return minf(absf(station - before), absf(station - after))


func tail_station() -> float:
	return _tail_progress * CELL_SIZE


func portal_break_between(from: float, to: float) -> bool:
	for crossing in _portal_breaks:
		if from < crossing and crossing <= to:
			return true
	return false


## Suction creeps in on the tile before the entrance and releases during the dive.
func portal_approach_pull() -> float:
	if upright_portals or phase in [Phase.LOST, Phase.WON]:
		return 0.0
	if _segment_active:
		if _rail.back() is PortalRail:
			return 1.0 - smoothstep(0.0, 0.26, _segment_progress)
		if _next_collision != Collision.NONE:
			return 0.0
		if _is_pool(_next_cell):
			var starting_pull := 0.42 if _next_heading == heading else 0.0
			return lerpf(starting_pull, 1.0, smoothstep(0.0, 1.0, _segment_progress))
		if _turns.is_empty() and _is_pool(_next_cell + _next_heading):
			return 0.42 * smoothstep(0.08, 1.0, _segment_progress)
		return 0.0
	if _is_pool(cells[0]):
		return 1.0
	return 0.42 if _turns.is_empty() and _is_pool(cells[0] + heading) else 0.0


## The same pull that stretches Charlie widens the entrance ahead of him.
func portal_approach_field() -> Vector2:
	var pull := portal_approach_pull()
	if pull <= 0.0:
		return Vector2.ZERO
	var entrance := cells[0]
	if _segment_active and not (_rail.back() is PortalRail):
		entrance = _next_cell if _is_pool(_next_cell) else _next_cell + _next_heading
	elif not _segment_active and not _is_pool(entrance):
		entrance += heading
	return Vector2(pull, 0.0) if entrance == blue_pool else Vector2(0.0, pull)


## Signed rail distance from the nearest throat. The two sides have separate floor positions.
func portal_distance_at(station: float) -> float:
	if upright_portals or _portal_breaks.is_empty():
		return INF
	var index := _portal_breaks.bsearch(station)
	var before := station - _portal_breaks[maxi(0, index - 1)]
	var after := station - _portal_breaks[mini(index, _portal_breaks.size() - 1)]
	return before if absf(before) < absf(after) else after


## The snake contracts toward the center of each pool on the same rail as its tail.
func portal_sink_at(station: float) -> float:
	return 1.0 - smoothstep(0.0, CELL_SIZE * 0.5, absf(portal_distance_at(station)))


func portal_body_pull(station: float, distance: float) -> float:
	var spread := 1.0 - smoothstep(CELL_SIZE * 0.50, PORTAL_TETHER_REACH, absf(distance))
	if distance < 0.0:
		var head_distance := head_station() - station + distance
		spread *= smoothstep(-CELL_SIZE * 0.50, -CELL_SIZE * 0.15, head_distance)
	return spread


static func portal_opacity(sink: float) -> float:
	return 1.0 - smoothstep(0.02, 0.83, sink)


func portal_contacts() -> Vector2:
	var contacts := Vector2.ZERO
	for crossing in _portal_breaks:
		var rail := _rail[_segment_at(crossing / CELL_SIZE)] as PortalRail
		var arrival := smoothstep(crossing - CELL_SIZE * 0.85, crossing, head_station())
		var departure := smoothstep(crossing - CELL_SIZE * 0.16, crossing + CELL_SIZE * 0.25, head_station())
		var entrance := arrival * (1.0 - smoothstep(crossing - CELL_SIZE * 0.42, crossing, tail_station()))
		var exit := departure * (1.0 - smoothstep(crossing, crossing + CELL_SIZE * 0.55, tail_station()))
		var pair := Vector2(entrance, exit)
		contacts = contacts.max(pair if rail.entrance_is_blue else Vector2(pair.y, pair.x))
	if _segment_active and _next_collision == Collision.NONE and _can_enter(_next_cell, _next_heading):
		var approach := 0.35 * smoothstep(0.0, 1.0, _segment_progress)
		if _next_cell == blue_pool:
			contacts.x = maxf(contacts.x, approach)
		else:
			contacts.y = maxf(contacts.y, approach)
	return contacts


func portal_crossing_pending() -> bool:
	return not _portal_breaks.is_empty() or _can_enter(cells[0], heading) \
		or (_segment_active and _next_collision == Collision.NONE and _can_enter(_next_cell, _next_heading))


func upright_crossing_pulse() -> Vector2:
	if _portal_breaks.is_empty():
		return Vector2.ZERO
	var distance := (head_station() - _portal_breaks[-1]) / CELL_SIZE
	# Follow the crossing rail so the two pulses stay in sync with Charlie.
	return Vector2(clampf(inverse_lerp(-0.50, 0.07, distance), 0.0, 1.0),
		clampf(inverse_lerp(-0.10, 0.72, distance), 0.0, 1.0))


func upright_floor(station: float) -> float:
	if upright_portals and not _portal_breaks.is_empty() and _rail[_segment_at(station / CELL_SIZE)] is PortalRail:
		return cell_center(blue_pool).y - UPRIGHT_MOUTH_DEPTH
	return -INF


func upright_inlet_reflection() -> float:
	if not upright_portals:
		return 0.0
	if _segment_active:
		var crossing := _rail.back() as PortalRail
		if crossing != null:
			return 1.0 - smoothstep(0.06, 0.48, _segment_progress) if crossing._entry == Vector2.UP else 0.0
		if _next_collision == Collision.NONE and _next_cell == blue_pool and _next_heading == Vector2i.UP:
			return smoothstep(0.22, 0.98, _segment_progress)
	return 1.0 if cells[0] == blue_pool and heading == Vector2i.UP else 0.0


func upright_head_threshold() -> float:
	if upright_portals:
		if _segment_active and _next_collision == Collision.NONE and _can_enter(_next_cell, _next_heading):
			return cell_center(blue_pool).y
		if not _portal_breaks.is_empty() and head_station() <= _portal_breaks[-1] + CELL_SIZE * 1.5:
			return cell_center(blue_pool).y
	return -INF


## Progress through a horizontal intake. Zero also covers the approach, and -1 means no side intake.
func upright_side_intake() -> float:
	if not upright_portals:
		return -1.0
	if _segment_active:
		var crossing := _rail.back() as PortalRail
		if crossing != null:
			return _segment_progress * 2.0 if crossing._entry.x != 0.0 and _segment_progress < 0.5 else -1.0
		if _next_collision == Collision.NONE and _next_cell == blue_pool and _next_heading.x != 0:
			return 0.0
	return 0.0 if cells[0] == blue_pool and heading.x != 0 else -1.0


static func upright_pull(distance: float) -> float:
	return smoothstep(-49.0, -22.0, distance) * (1.0 - smoothstep(14.0, 86.0, distance))


func collision_point() -> Vector2:
	# The struck cell's near edge is also the board edge for a wall hit.
	return cell_center(_next_cell) - collision_direction() * CELL_SIZE * 0.5


func collision_direction() -> Vector2:
	return Vector2(_next_heading)


func point_at(station: float, draw_portal := false) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	var fraction := clampf(progress - (_rail_start + index), 0.0, 1.0)
	var rail := _rail[index]
	if draw_portal and rail is PortalRail:
		return rail.draw_point_at(fraction)
	return rail.point_at(fraction)


func direction_at(station: float, draw_portal := false) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	var fraction := clampf(progress - (_rail_start + index), 0.0, 1.0)
	var rail := _rail[index]
	if draw_portal and rail is PortalRail:
		return rail.draw_direction_at(fraction)
	return rail.direction_at(fraction)


static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE


func _segment_at(progress: float) -> int:
	return clampi(floori(progress) - _rail_start, 0, _rail.size() - 1)


func _prepare_step() -> void:
	if _can_enter(cells[0], heading):
		var exit := heading
		if not upright_portals and not _turns.is_empty():
			exit = _turns.pop_front()
		_plan_step(exit, true)
	else:
		_plan_step(heading if _turns.is_empty() else _turns.pop_front())
	_segment_active = true


func _is_pool(cell: Vector2i) -> bool:
	return cell == blue_pool or cell == amber_pool


func _can_enter(cell: Vector2i, direction: Vector2i) -> bool:
	return cell == blue_pool and direction != Vector2i.DOWN if upright_portals else _is_pool(cell)


func _plan_step(direction: Vector2i, through_portal := false) -> void:
	var destination := amber_pool if cells[0] == blue_pool else blue_pool
	var exit := Vector2i.DOWN if through_portal and upright_portals else direction
	_plan_landing(destination if through_portal else cells[0], exit, through_portal)
	if through_portal:
		_rail.append(PortalRail.new(cells[0], destination, heading, exit, blue_pool, upright_portals))
		_portal_breaks.append((_segment_index + 0.5) * CELL_SIZE)
	else:
		var travel := heading if _next_collision == Collision.TAIL else _next_heading
		_rail.append(RailSegment.new(cell_center(cells[0]), heading, travel, _segment_progress))


func _plan_landing(origin: Vector2i, direction: Vector2i, through_portal: bool) -> void:
	_next_heading = direction
	_next_cell = origin + direction
	_eating = _next_cell == fruit
	_next_collision = Collision.NONE
	if not Rect2i(Vector2i.ZERO, board_size).has_point(_next_cell):
		_next_collision = Collision.WALL
	elif _next_cell == door_cell and not has_key:
		_next_collision = Collision.LOCKED_EXIT
	elif _hits_body(_next_cell) or (through_portal and _hits_body(origin, true)):
		_next_collision = Collision.TAIL
	# Keep tail motion continuous if a late turn changes the predicted pickup.
	# If it already advanced toward newly chosen food, hold it until it can
	# catch up to the new length without moving backward.
	var tail_end := float(_segment_index + 2 - cells.size() - int(_eating))
	_tail_speed = maxf(0.0, tail_end - _tail_progress) / (1.0 - _segment_progress)


func _hits_body(cell: Vector2i, ignore_current_crossing := false) -> bool:
	var occupied := cells.find(cell)
	if occupied >= 0 and (cell == fruit or occupied != cells.size() - 1):
		return true
	if _is_pool(cell):
		# The destination is crossed inside the transit segment rather than added to cells.
		for crossing in _portal_breaks:
			if ignore_current_crossing and crossing == (_segment_index + 0.5) * CELL_SIZE:
				continue
			if head_station() >= crossing and tail_station() < crossing + CELL_SIZE * 0.5:
				var rail := _rail[_segment_at(crossing / CELL_SIZE)] as PortalRail
				if cell == rail.destination:
					return true
	return false


func _finish_step() -> void:
	if _next_collision != Collision.NONE:
		collision = _next_collision
		phase = Phase.LOST
		return

	cells.push_front(_next_cell)
	heading = _next_heading
	if upright_portals and _rail.back() is PortalRail and not _turns.is_empty() and _turns.front() == -heading:
		_turns.pop_front()
	if _next_cell == key_cell:
		has_key = true
	if _next_cell == door_cell:
		phase = Phase.WON
	if _eating:
		_forage_stations.append(head_station())
		score += 1
		forage_collected.emit(_next_cell, heading, score - 1)
		_place_fruit()
	else:
		cells.pop_back()

	_segment_index += 1
	_segment_elapsed = 0.0
	_segment_progress = 0.0
	_segment_active = false
	# Keep a floor crossing until the tail leaves its wider stretch zone.
	# Its rail still lies within the one segment retained behind the tail.
	var portal_reach := CELL_SIZE if upright_portals else PORTAL_TETHER_REACH
	while not _portal_breaks.is_empty() and tail_station() >= _portal_breaks[0] + portal_reach:
		_portal_breaks.remove_at(0)
	# Keep the segment just behind the tail for interpolation at a boundary.
	var remove := maxi(0, floori(_tail_progress) - 1 - _rail_start)
	if remove > 0:
		_rail = _rail.slice(remove)
		_rail_start += remove


func _place_fruit() -> void:
	var open_cells: Array[Vector2i] = []
	for y in range(board_size.y):
		for x in range(board_size.x):
			var cell := Vector2i(x, y)
			if not _is_pool(cell) and cell != door_cell and (has_key or cell != key_cell) and not cells.has(cell):
				open_cells.append(cell)
	if open_cells.is_empty():
		if door_cell == NO_FRUIT:
			phase = Phase.WON
		fruit = NO_FRUIT
	else:
		fruit = open_cells[_rng.randi_range(0, open_cells.size() - 1)]
