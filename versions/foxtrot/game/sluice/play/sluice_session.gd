extends RefCounted
## One grid run and the continuous path left behind by its head.

signal forage_collected(cell: Vector2i, direction: Vector2i, forage_type: int)
signal forage_disturbed(cell: Vector2i, direction: Vector2i, forage_type: int)

const Motion := preload("res://game/sluice/sluice_movement.gd")
const BOARD_SIZE := Vector2i(8, 8)
const SLUICE_BOARD_SIZE := Vector2i(11, 11)
# Centered rectangles in tiles whose union forms the stepped arena.
const SLUICE_ARENA_SPANS := [Vector2(3, 11), Vector2(7, 9), Vector2(9, 7), Vector2(11, 3)]
const SLUICE_BLUE := Vector2i(1, 5)
const SLUICE_AMBER := Vector2i(9, 5)
const SLUICE_KEY := Vector2i(5, 9)
const SLUICE_DOOR := Vector2i(5, 1)
const PLAYTEST_BOARD_SIZE := Vector2i(19, 17)
const PLAYTEST_ARENA_SPANS := [Vector2(9, 17), Vector2(13, 15), Vector2(17, 11), Vector2(19, 7)]
const PLAYTEST_BLUE_VORTEX := Vector2i(4, 5)
const PLAYTEST_AMBER_VORTEX := Vector2i(14, 11)
const LARGE_BOARD_SIZE := Vector2i(11, 8)
const LARGE_KEY := Vector2i(9, 4)
const LARGE_DOOR := Vector2i(9, 0)
const VORTEX_BOARD_SIZE := Vector2i(36, 7)
const CHASM_START := 16
const CHASM_END := 20
const VORTEX_BLUE := Vector2i(13, 3)
const VORTEX_AMBER := Vector2i(22, 3)
const VORTEX_KEY := Vector2i(27, 5)
const VORTEX_DOOR := Vector2i(33, 1)
const VORTEX_ROCK_FOOTPRINT := [Rect2i(28, 0, 8, 1), Rect2i(29, 1, 4, 1)]
const INTRO_BOARD_SIZE := Vector2i(9, 8)
const FIRST_BITES_BOARD_SIZE := Vector2i(13, 9)
const FORAGE_ALTAR_RISE := 8.0
const PORTAL_BOARD_SIZE := Vector2i(15, 7)
const PORTAL_GAP := Vector2i(6, 8)
const Forage := preload("res://game/sluice/play/sluice_forage_catalog.gd")
const FIRST_BITES_FOOD := [Forage.Item.BERRIES, Forage.Item.CRABAPPLE, Forage.Item.PEAR]
const MAP_FOOD := [Forage.Item.BERRIES, Forage.Item.CRABAPPLE, Forage.Item.PEAR,
	Forage.Item.FIG, Forage.Item.CHERRIES]
const INSECT_FIRST := Forage.Item.SCARAB
const FORAGE_TYPE_COUNT := Forage.Item.COUNT
const CELL_SIZE := Motion.CELL_SIZE
const STEPS_PER_SECOND := 2.2
const NO_FRUIT := Vector2i(-1, -1)
const START_CELLS: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5)]
const TURNED_START_OFFSETS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(-2, 0), Vector2i(-2, 1)]
const FIRST_FRUIT := Vector2i(5, 5)
const BLUE_POOL := Vector2i(1, 2)
const AMBER_POOL := Vector2i(6, 2)
const LARGE_BLUE_POOL := Vector2i(6, 2)
const LARGE_AMBER_POOL := Vector2i(9, 2)
const PORTAL_STEP_SCALE := 3.2
const HEAD_INTAKE_AT_LIP := 0.50
const PORTAL_STRETCH_REACH := CELL_SIZE * 1.60
const PORTAL_STRETCH_AMOUNT := 0.62
const PORTAL_INTAKE_REACH := CELL_SIZE * 1.10
const PORTAL_RETURN_REACH := PORTAL_INTAKE_REACH
const PORTAL_SWEEP := -TAU
const PORTAL_TETHER_REACH := CELL_SIZE * 1.30
const UPRIGHT_STEP_SCALE := 2.6
const UPRIGHT_DEPTH := 64.0
const UPRIGHT_MOUTH_DEPTH := 56.0
const MAX_BUFFERED_TURNS := 2
# The stone feet extend eight pixels below the door's ground anchor.
const DOOR_FLOOR_INSET := CELL_SIZE * 0.5 - 8.0
# Stop the key at the lowered lock before the final approach continues.
const DOOR_APPROACH_END := 0.42
const DOOR_ALIGN_SECONDS := 0.18
const DOOR_USE_SECONDS := 0.72
const DOOR_OPEN_SECONDS := 0.46
const DOOR_HOP_START := 0.26
const DOOR_HOP_CONTACT := 0.43
const DOOR_EXIT_SECONDS := 0.84
const DOOR_DARK_START := 22.0
const DOOR_DARK_END := 53.0
const DOOR_PULL_PIXELS := 11.0
const DOOR_STRETCH_DEPTH := 36.0
const DOOR_EXIT_DEPTH := 0.5 + (56.0 - DOOR_FLOOR_INSET) / CELL_SIZE
# Leave room for the inside edge of the body on a late bend.
const MIN_TURN_RADIUS := 18.0
const LATEST_TURN_PROGRESS := 0.5 - MIN_TURN_RADIUS / CELL_SIZE
# Keep enough room to bend away from the wall and meet the usual exit edge.
const LATEST_WALL_TURN_PROGRESS := 0.65

enum Phase { READY, RUNNING, PAUSED, LOST, WON, EXITING }
enum Collision { NONE, WALL, TAIL, LOCKED_EXIT, EXIT_FRAME }
enum IntroLevel { NONE, FORAGE, KEY, PORTAL }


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


class WallTurnRail extends RailSegment:
	var _start: Vector2
	var _start_control: Vector2
	var _end_control: Vector2
	var _end: Vector2

	func _init(center: Vector2, entry: Vector2i, exit: Vector2i, bend_start: float) -> void:
		super(center, entry, exit, bend_start)
		_start = center + _entry * (CELL_SIZE * (bend_start - 0.5))
		_end = center + _exit * (CELL_SIZE * 0.5)
		_start_control = _start + _entry * (CELL_SIZE * (1.0 - bend_start) / 3.0)
		_end_control = _end - _exit * (CELL_SIZE * 0.25)

	func point_at(fraction: float) -> Vector2:
		if fraction <= _bend_start:
			return _center + _entry * (CELL_SIZE * (fraction - 0.5))
		var weight := inverse_lerp(_bend_start, 1.0, fraction)
		return _start.bezier_interpolate(_start_control, _end_control, _end, weight)

	func direction_at(fraction: float) -> Vector2:
		if fraction <= _bend_start:
			return _entry
		var weight := inverse_lerp(_bend_start, 1.0, fraction)
		return _start.bezier_derivative(_start_control, _end_control, _end, weight).normalized()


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



var upright_portals: bool
var raised_floor_portals := false
var vortex_level: bool
var bidirectional_vortices: bool
var floor_exit_aperture := 1.0
var floor_entry_aperture := 1.0
var _floor_outflow_is_blue := false
var sluice_level := false
var intro_level: IntroLevel
var has_portals := true
var chasm := Vector2i.ZERO
var board_size: Vector2i
var blue_pool: Vector2i
var amber_pool: Vector2i
var blue_vortex := NO_FRUIT
var amber_vortex := NO_FRUIT
var has_floor_vortices: bool:
	get:
		return blue_vortex != NO_FRUIT
var arena_spans := SLUICE_ARENA_SPANS
var key_cell: Vector2i
var door_cell: Vector2i
var has_key := false
var door_open := false
var pressure_plates: Array[Vector2i] = []
var cells: Array[Vector2i]
var heading := Vector2i.RIGHT
var phase := Phase.READY
var collision := Collision.NONE
var fruit := NO_FRUIT
var placed_forage: Dictionary[Vector2i, int] = {}
var forage_altars: Dictionary[Vector2i, int] = {}
var forage_type := 0
var score := 0
var _forage_disturbances := 0
var _forage_habitat: Forage.Habitat
var _forage_bag: Array[int] = []
var _previous_forage := -1

var _turns: Array[Vector2i] = []
var _map_rows: PackedStringArray
var _map_forage: Dictionary[Vector2i, int] = {}
var _single_map_fruit: bool
var _remaining_map_forage: Dictionary[Vector2i, int] = {}
var _plates_unlocked := false
var _start_offset := Vector2i.ZERO
var _turned_start_head := NO_FRUIT
var _forage_stations := PackedFloat64Array()
var _rng := RandomNumberGenerator.new()
var _rail: Array[RailSegment] = []
var _rail_start := 0
var _segment_index := 0
var _segment_elapsed := 0.0
var _segment_progress := 0.0
var _door_use_elapsed := 0.0
var _door_align_elapsed := 0.0
var _door_open_elapsed := 0.0
var _door_exit_elapsed := 0.0
var _door_tail_start := 0.0
var _tail_progress := 0.0
var _tail_speed := 1.0
var _segment_active := false
var _next_cell := Vector2i.ZERO
var _next_heading := Vector2i.RIGHT
var _next_collision := Collision.NONE
var _eating := false
var _fruit_growth: int
var _pending_growth := 0
var _portal_breaks := PackedFloat64Array()


func _init(large_map := false, stands_upright := false, use_vortex_level := false,
		use_sluice_level := false, allow_reverse_vortex := false,
		intro := IntroLevel.NONE, expanded_court := false,
		habitat := Forage.Habitat.FOREST, map_rows := PackedStringArray(), fruit_growth := 1,
		single_map_fruit := false) -> void:
	_fruit_growth = maxi(1, fruit_growth)
	_single_map_fruit = single_map_fruit
	_forage_habitat = habitat
	intro_level = intro
	bidirectional_vortices = allow_reverse_vortex
	vortex_level = use_vortex_level
	upright_portals = stands_upright
	board_size = LARGE_BOARD_SIZE if large_map else BOARD_SIZE
	blue_pool = LARGE_BLUE_POOL if large_map else BLUE_POOL
	amber_pool = LARGE_AMBER_POOL if large_map else AMBER_POOL
	key_cell = LARGE_KEY if large_map else NO_FRUIT
	door_cell = LARGE_DOOR if large_map else NO_FRUIT
	if vortex_level:
		board_size = VORTEX_BOARD_SIZE
		chasm = Vector2i(CHASM_START, CHASM_END)
		blue_pool = VORTEX_BLUE
		amber_pool = VORTEX_AMBER
		key_cell = VORTEX_KEY
		door_cell = VORTEX_DOOR
		_start_offset = Vector2i(0, VORTEX_BLUE.y - START_CELLS[0].y)
		_turned_start_head = Vector2i(2, VORTEX_BLUE.y)
	elif use_sluice_level:
		sluice_level = true
		board_size = SLUICE_BOARD_SIZE
		blue_pool = SLUICE_BLUE
		amber_pool = SLUICE_AMBER
		key_cell = SLUICE_KEY
		door_cell = SLUICE_DOOR
		_start_offset = Vector2i(1, 2)
		if expanded_court:
			board_size = PLAYTEST_BOARD_SIZE
			arena_spans = PLAYTEST_ARENA_SPANS
			blue_pool = Vector2i(2, 8)
			amber_pool = Vector2i(16, 8)
			blue_vortex = PLAYTEST_BLUE_VORTEX
			amber_vortex = PLAYTEST_AMBER_VORTEX
			key_cell = Vector2i(9, 15)
			door_cell = Vector2i(9, 1)
			_start_offset = Vector2i(3, 6)
			_turned_start_head = Vector2i(6, 11)
	match intro_level:
		IntroLevel.FORAGE, IntroLevel.KEY:
			board_size = FIRST_BITES_BOARD_SIZE if intro_level == IntroLevel.FORAGE else INTRO_BOARD_SIZE
			has_portals = false
			@warning_ignore("integer_division")
			door_cell = Vector2i(board_size.x / 2, -1)
			if intro_level == IntroLevel.KEY:
				key_cell = Vector2i(5, 5)
				_turned_start_head = Vector2i(2, key_cell.y)
			else:
				_turned_start_head = Vector2i(2, board_size.y - 1)
		IntroLevel.PORTAL:
			board_size = PORTAL_BOARD_SIZE
			chasm = PORTAL_GAP
			blue_pool = Vector2i(4, 3)
			amber_pool = Vector2i(9, 3)
			key_cell = Vector2i(11, 3)
			@warning_ignore("integer_division")
			door_cell = Vector2i((chasm.y + board_size.x) / 2, -1)
			_turned_start_head = Vector2i(2, blue_pool.y)
	if not map_rows.is_empty():
		_map_rows = map_rows
		board_size = Vector2i(_map_rows[0].length(), _map_rows.size())
		_start_offset = _map_anchor("S") - START_CELLS[0]
		key_cell = _map_anchor("K")
		door_cell = _map_anchor("E")
		blue_pool = _map_anchor("B")
		amber_pool = _map_anchor("A")
		has_portals = blue_pool != NO_FRUIT and amber_pool != NO_FRUIT
		for y in _map_rows.size():
			for x in _map_rows[y].length():
				if _map_rows[y][x] == "P":
					pressure_plates.append(Vector2i(x, y))
		for index in MAP_FOOD.size():
			var cell := _map_anchor(str(index + 1))
			if cell != NO_FRUIT:
				_map_forage[cell] = MAP_FOOD[index]
	if has_portals and not upright_portals:
		blue_vortex = blue_pool
		amber_vortex = amber_pool
	reset()


func _map_anchor(marker: String) -> Vector2i:
	for y in _map_rows.size():
		var x := _map_rows[y].find(marker)
		if x >= 0:
			return Vector2i(x, y)
	return NO_FRUIT


func reset() -> void:
	floor_exit_aperture = 1.0
	floor_entry_aperture = 1.0
	_floor_outflow_is_blue = false
	if _turned_start_head == NO_FRUIT:
		cells.assign(START_CELLS)
		for index in cells.size():
			cells[index] += _start_offset
	else:
		cells.assign(TURNED_START_OFFSETS)
		for index in cells.size():
			cells[index] += _turned_start_head
		if intro_level == IntroLevel.FORAGE:
			cells[-1] = cells[-2] + Vector2i.UP
	heading = cells[0] - cells[1]
	_next_heading = heading
	has_key = false
	door_open = false
	_plates_unlocked = false
	score = 0
	_forage_disturbances = 0
	collision = Collision.NONE
	phase = Phase.READY
	_turns.clear()
	_forage_stations.clear()
	_portal_breaks.clear()
	_rail.clear()
	_segment_index = 0
	_segment_elapsed = 0.0
	_segment_progress = 0.0
	_door_use_elapsed = 0.0
	_door_align_elapsed = 0.0
	_door_open_elapsed = 0.0
	_door_exit_elapsed = 0.0
	_segment_active = false
	_eating = false
	_pending_growth = 0
	_rail_start = 1 - cells.size()
	_tail_progress = float(_rail_start)
	var entry := cells[-2] - cells[-1]
	var bend_start := 0.1 if intro_level == IntroLevel.FORAGE else 0.0
	for index in range(cells.size() - 1, 0, -1):
		var exit := cells[index - 1] - cells[index]
		_rail.append(RailSegment.new(cell_center(cells[index]), entry, exit, bend_start))
		entry = exit
	var first_fruit := FIRST_FRUIT + _start_offset
	if intro_level == IntroLevel.FORAGE:
		_place_first_bites_food()
		# The fruit disappears when eaten, but its stone stays for the run.
		forage_altars.assign(placed_forage)
		fruit = NO_FRUIT
	elif not _map_forage.is_empty():
		if _single_map_fruit:
			_remaining_map_forage.assign(_map_forage)
			_place_map_fruit()
		else:
			placed_forage.assign(_map_forage)
			fruit = NO_FRUIT
	elif intro_level == IntroLevel.NONE and allows_forage(first_fruit) \
			and first_fruit != key_cell and not cells.has(first_fruit):
		_spawn_forage(first_fruit)
	else:
		_place_fruit()


func steer(request: Vector2i) -> bool:
	if request.length_squared() != 1 or phase in [Phase.LOST, Phase.WON, Phase.PAUSED, Phase.EXITING]:
		return false
	if phase == Phase.READY:
		if request == -heading:
			return false
		phase = Phase.RUNNING
	if has_floor_vortices:
		var crossing := _rail.back() as PortalRail if _segment_active else null
		if crossing != null and not crossing.upright and (_segment_progress < 0.5
				or is_zero_approx(portal_opacity(portal_sink_at(head_station())))):
			if request == _next_heading:
				return false
			crossing._exit = Vector2(request)
			_turns.clear()
			_plan_landing(crossing.destination, request, true)
			return true
		# Once the entrance is committed, the next key chooses the exit.
		if (not _segment_active and _can_enter_vortex(cells[0])) or (
				_segment_active and crossing == null and _segment_progress > LATEST_TURN_PROGRESS
				and _next_collision == Collision.NONE and _can_enter_vortex(_next_cell)):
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
	if _segment_active and _next_collision == Collision.WALL and not (_rail.back() is PortalRail):
		if previous == heading and request != heading and request != -heading \
				and _segment_progress <= LATEST_WALL_TURN_PROGRESS:
			var destination := cells[0] + request
			if _can_step_to(destination, request) and not _hits_body(destination) \
					and _exit_collision(destination, request) == Collision.NONE:
				_rail.pop_back()
				_plan_landing(cells[0], request, false)
				_rail.append(WallTurnRail.new(cell_center(cells[0]), heading, request, _segment_progress))
				return true
		# There is no next tile on this route to buffer a turn for.
		return false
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
		if _next_collision in [Collision.TAIL, Collision.LOCKED_EXIT, Collision.EXIT_FRAME]:
			return Vector2i.ZERO
		if _next_heading != heading:
			return _next_heading
		if _next_collision == Collision.WALL:
			return Vector2i.ZERO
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
	while remaining > 0.000001 and phase in [Phase.RUNNING, Phase.EXITING]:
		if phase == Phase.EXITING:
			_advance_door_exit(remaining / STEPS_PER_SECOND)
			return
		if not _segment_active:
			_prepare_step()
		if is_door_opening() and (key_cell != NO_FRUIT or _next_cell == door_cell):
			var opening_seconds := minf(remaining / STEPS_PER_SECOND, DOOR_OPEN_SECONDS - _door_open_elapsed)
			_advance_door_opening(opening_seconds)
			remaining -= opening_seconds * STEPS_PER_SECOND
			continue
		var through_portal := _rail.back() is PortalRail
		var duration := portal_step_scale() if through_portal else 1.0
		var reaching_lock := has_key and _next_cell == door_cell and _next_collision == Collision.NONE
		if reaching_lock and is_equal_approx(_segment_elapsed, DOOR_APPROACH_END):
			if heading.x != 0 and _door_align_elapsed < DOOR_ALIGN_SECONDS:
				var align_seconds := minf(remaining / STEPS_PER_SECOND, DOOR_ALIGN_SECONDS - _door_align_elapsed)
				_door_align_elapsed = minf(DOOR_ALIGN_SECONDS, _door_align_elapsed + align_seconds)
				remaining -= align_seconds * STEPS_PER_SECOND
				continue
			# Hold both ends of the rail while Charlie works the lock.
			var use_seconds := minf(remaining / STEPS_PER_SECOND, DOOR_USE_SECONDS - _door_use_elapsed)
			_door_use_elapsed += use_seconds
			remaining -= use_seconds * STEPS_PER_SECOND
			if is_equal_approx(_door_use_elapsed, DOOR_USE_SECONDS):
				has_key = false
			continue
		var travel_limit := DOOR_APPROACH_END if reaching_lock else 1.0
		var step := minf(remaining, (travel_limit - _segment_elapsed) * duration)
		if is_door_opening():
			_advance_door_opening(step / STEPS_PER_SECOND)
		_segment_elapsed = minf(travel_limit, _segment_elapsed + step / duration)
		# Both ends of the snake share the same clock. The portal gives each
		# side of the crossing equal time for the dissolve and return.
		# Each rail segment runs from the entry edge to the exit edge.
		var contact := _next_collision in [Collision.TAIL, Collision.LOCKED_EXIT, Collision.EXIT_FRAME]
		var end := 0.5 if contact and not through_portal else 1.0
		var movement := Motion.Mode.SMOOTH if through_portal else Motion.Mode.QUICK
		var progress := minf(Motion.fraction_at(_segment_elapsed, movement), end)
		_tail_progress += (progress - _segment_progress) * _tail_speed
		_segment_progress = progress
		# Once steering can only choose the exit, commit the direction of the current too.
		if (not through_portal and progress > LATEST_TURN_PROGRESS
				and _next_collision == Collision.NONE and _can_enter_vortex(_next_cell)):
			_floor_outflow_is_blue = _next_cell == amber_vortex
		remaining -= step
		if is_equal_approx(_segment_progress, end):
			_finish_step()


func portal_step_scale() -> float:
	var crossing := _rail.back() as PortalRail if not _rail.is_empty() else null
	if crossing != null:
		return UPRIGHT_STEP_SCALE if crossing.upright else PORTAL_STEP_SCALE
	if upright_portals:
		return UPRIGHT_STEP_SCALE
	return PORTAL_STEP_SCALE


func head_station() -> float:
	return (_segment_index + _segment_progress) * CELL_SIZE


func opening_look_weight() -> float:
	if _turned_start_head == NO_FRUIT:
		return 0.0
	# Charlie looks toward the player while waiting, then follows the first move.
	return 1.0 - smoothstep(0.0, CELL_SIZE * 0.4, head_station())


func camera_focus() -> Vector2:
	var crossing := _rail.back() as PortalRail if _segment_active else null
	if crossing == null:
		return point_at(head_station())
	# Ease across the gap in the rail and rejoin head tracking at the exit edge.
	return crossing.point_at(0.0).lerp(crossing.point_at(1.0), smoothstep(0.0, 1.0, _segment_progress))


## Elapsed fraction of the current step when it leads to a valid pickup.
func forage_approach() -> float:
	if not _segment_active or not _eating or _next_collision != Collision.NONE:
		return 0.0
	return _segment_elapsed


func forage_index() -> int:
	return score + _forage_disturbances


func key_approach() -> float:
	if has_key or door_open or not _segment_active or _next_cell != key_cell or _next_collision != Collision.NONE:
		return 0.0
	return _segment_elapsed


func door_use_progress() -> float:
	return _door_use_elapsed / DOOR_USE_SECONDS if has_key else 0.0


func locked_door_approach() -> float:
	if key_cell == NO_FRUIT or door_cell == NO_FRUIT or door_open or is_door_opening():
		return 0.0
	if phase == Phase.LOST:
		return 1.0 if collision == Collision.LOCKED_EXIT else 0.0
	var direction := _next_heading if _segment_active else heading
	if phase != Phase.RUNNING or direction != Vector2i.UP or cells[0].x != door_cell.x:
		return 0.0
	var distance := point_at(head_station()).y - door_ground().y
	return 1.0 - smoothstep(12.0, CELL_SIZE * 1.8, distance) if distance >= 0.0 else 0.0


func door_alignment() -> float:
	return smoothstep(0.0, DOOR_ALIGN_SECONDS, _door_align_elapsed) if _segment_active else 0.0


func door_approach_point() -> Vector2:
	var approach := cell_center(door_cell + Vector2i.DOWN)
	return approach + Vector2.UP * (CELL_SIZE * (_segment_progress - 0.5))


func is_door_opening() -> bool:
	if door_open:
		return false
	if not pressure_plates.is_empty():
		return _plates_unlocked
	if intro_level == IntroLevel.FORAGE:
		return placed_forage.is_empty()
	return not has_key and is_equal_approx(_door_use_elapsed, DOOR_USE_SECONDS)


func has_ground_key() -> bool:
	return key_cell != NO_FRUIT and not (has_key or door_open or is_door_opening())


func _advance_door_opening(delta: float) -> void:
	_door_open_elapsed = minf(DOOR_OPEN_SECONDS, _door_open_elapsed + delta)
	door_open = is_equal_approx(_door_open_elapsed, DOOR_OPEN_SECONDS)


func door_opening_progress() -> float:
	return _door_open_elapsed / DOOR_OPEN_SECONDS


func is_pressure_plate_pressed(cell: Vector2i) -> bool:
	var body_index := cells.find(cell)
	if body_index < 0 or phase == Phase.WON:
		return false
	# During the exit animation, the rail moves the tail beyond the last grid positions.
	return phase != Phase.EXITING or _tail_progress < _segment_index - body_index + 1


func door_reach_weight() -> float:
	if key_cell == NO_FRUIT:
		return 0.0
	if is_door_opening():
		return 1.0
	if door_open and _segment_active:
		# Let the rail catch up to the extended head as Charlie moves through.
		var stop := Motion.fraction_at(DOOR_APPROACH_END, Motion.Mode.QUICK)
		return 1.0 - inverse_lerp(stop, 1.0, _segment_progress)
	return smoothstep(DOOR_HOP_START, DOOR_HOP_CONTACT, door_use_progress())


func door_exit_progress() -> float:
	return _door_exit_elapsed / DOOR_EXIT_SECONDS


func door_ground() -> Vector2:
	return cell_center(door_cell) + Vector2.DOWN * DOOR_FLOOR_INSET


func door_entry_stretch(ground_y: float) -> float:
	const preparation := 0.27
	if intro_level == IntroLevel.FORAGE:
		if phase != Phase.EXITING and (not _segment_active or _next_cell != door_cell):
			return 0.0
		return smoothstep(0.0, 13.0, door_ground().y - ground_y) if door_open else 0.0
	if is_door_opening():
		return preparation * smoothstep(0.20, 1.0, door_opening_progress())
	if not door_open:
		return 0.0
	var stop := Motion.fraction_at(DOOR_APPROACH_END, Motion.Mode.QUICK)
	var start_depth := DOOR_FLOOR_INSET - (1.5 - stop) * CELL_SIZE
	var depth := door_ground().y - ground_y
	return lerpf(preparation, 1.0, smoothstep(start_depth, 13.0, depth))


func door_depth_at(station: float) -> float:
	# Measure from the registered artwork. The floor of the opening is brown
	# until the recessed space above it starts, about 20 pixels into the door.
	return smoothstep(DOOR_DARK_START, DOOR_DARK_END, _door_distance_inside(station))


func door_stretch_at(station: float) -> float:
	return smoothstep(0.0, DOOR_STRETCH_DEPTH, _door_distance_inside(station))


func door_opacity_at(station: float) -> float:
	var remaining := 1.0 - smoothstep(0.0, DOOR_DARK_END, _door_distance_inside(station))
	return remaining * remaining


func _door_distance_inside(station: float) -> float:
	if phase != Phase.EXITING or station < _segment_index * CELL_SIZE:
		return 0.0
	return door_ground().y - point_at(station).y


func _advance_door_exit(delta: float) -> void:
	_door_exit_elapsed = minf(DOOR_EXIT_SECONDS, _door_exit_elapsed + delta)
	var progress := door_exit_progress()
	_segment_progress = DOOR_EXIT_DEPTH * smoothstep(0.0, 0.64, progress)
	_tail_progress = lerpf(_door_tail_start, _segment_index + DOOR_EXIT_DEPTH,
		smoothstep(0.0, 1.0, progress))
	if is_equal_approx(progress, 1.0):
		phase = Phase.WON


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
	if not has_floor_vortices or phase in [Phase.LOST, Phase.WON, Phase.EXITING]:
		return 0.0
	if _segment_active:
		var crossing := _rail.back() as PortalRail
		if crossing != null:
			return 0.0 if crossing.upright else 1.0 - smoothstep(0.0, 0.26, _segment_progress)
		if _next_collision != Collision.NONE:
			return 0.0
		if _can_enter_vortex(_next_cell):
			var starting_pull := 0.42 if _next_heading == heading else 0.0
			return lerpf(starting_pull, 1.0, smoothstep(0.0, 1.0, _segment_progress))
		if _turns.is_empty() and _can_enter_vortex(_next_cell + _next_heading):
			return 0.42 * smoothstep(0.08, 1.0, _segment_progress)
		return 0.0
	if _can_enter_vortex(cells[0]):
		return 1.0
	return 0.42 if _turns.is_empty() and _can_enter_vortex(cells[0] + heading) else 0.0


## The same pull that stretches Charlie widens the entrance ahead of him.
func portal_approach_field() -> Vector2:
	var pull := portal_approach_pull()
	if pull <= 0.0:
		return Vector2.ZERO
	return Vector2(pull, 0.0) if _portal_approach_cell() == blue_vortex else Vector2(0.0, pull)


func portal_outflow_is_blue() -> bool:
	return _floor_outflow_is_blue


func _portal_approach_cell() -> Vector2i:
	if _segment_active:
		if _rail.back() is PortalRail:
			return cells[0]
		return _next_cell if _can_enter_vortex(_next_cell) else _next_cell + _next_heading
	return cells[0] if _can_enter_vortex(cells[0]) else cells[0] + heading

## Signed rail distance from the nearest throat. The two sides have separate floor positions.
func portal_distance_at(station: float) -> float:
	if not has_floor_vortices:
		return INF
	var nearest := INF
	for crossing in _portal_breaks:
		var distance := station - crossing
		if absf(distance) <= absf(nearest) and not _crossing_rail(crossing).upright:
			nearest = distance
	return nearest


## The snake contracts toward the center of each pool on the same rail as its tail.
func portal_sink_at(station: float) -> float:
	return 1.0 - smoothstep(0.0, CELL_SIZE * 0.5, absf(portal_distance_at(station)))


func portal_head_target() -> Vector2i:
	if portal_distance_at(head_station()) < 0.0:
		return cells[0]
	return _portal_approach_cell() if portal_approach_pull() > 0.0 else NO_FRUIT


func portal_entry_direction() -> Vector2:
	if _segment_active and not (_rail.back() is PortalRail):
		return Vector2(_next_heading)
	return Vector2(heading)


func portal_head_intake(target: Vector2i) -> float:
	var station := head_station()
	var distance := portal_distance_at(station)
	if distance < 0.0:
		var under := smoothstep(-CELL_SIZE * 0.50, -CELL_SIZE * 0.10, distance)
		return lerpf(HEAD_INTAKE_AT_LIP, 1.0, under)
	# Both sides of the approach-to-crossing seam use the same intake at the lip.
	var gap := point_at(station).distance_to(cell_center(target))
	return HEAD_INTAKE_AT_LIP * (1.0 - smoothstep(CELL_SIZE * 0.50, CELL_SIZE * 1.10, gap))

func portal_body_pull(station: float, distance: float) -> float:
	var gap := absf(distance)
	if gap >= PORTAL_TETHER_REACH:
		return 0.0
	var spread := 1.0 - smoothstep(CELL_SIZE * 0.50, PORTAL_TETHER_REACH, gap)
	if distance < 0.0:
		var head_distance := head_station() - station + distance
		spread *= smoothstep(-CELL_SIZE * 0.50, -CELL_SIZE * 0.15, head_distance)
	return spread


static func portal_opacity(sink: float) -> float:
	# Keep the coil visible until it reaches the opening at the center.
	return 1.0 - smoothstep(0.05, 0.86, sink * sink * sink)


func portal_contacts(standing := false) -> Vector2:
	var contacts := Vector2.ZERO
	for crossing in _portal_breaks:
		var rail := _crossing_rail(crossing)
		if rail.upright != standing:
			continue
		var arrival := smoothstep(crossing - CELL_SIZE * 0.85, crossing, head_station())
		var departure := smoothstep(crossing - CELL_SIZE * 0.16, crossing + CELL_SIZE * 0.25, head_station())
		var entrance := arrival * (1.0 - smoothstep(crossing - CELL_SIZE * 0.42, crossing, tail_station()))
		var exit := departure * (1.0 - smoothstep(crossing, crossing + CELL_SIZE * 0.55, tail_station()))
		var pair := Vector2(entrance, exit)
		contacts = contacts.max(pair if rail.entrance_is_blue else Vector2(pair.y, pair.x))
	if _segment_active and _next_collision == Collision.NONE and _can_enter_kind(_next_cell, _next_heading, standing):
		var approach := 0.35 * smoothstep(0.0, 1.0, _segment_progress)
		if _next_cell == (blue_pool if standing else blue_vortex):
			contacts.x = maxf(contacts.x, approach)
		else:
			contacts.y = maxf(contacts.y, approach)
	return contacts


func portal_crossing_pending() -> bool:
	return not _portal_breaks.is_empty() or _can_enter(cells[0], heading) \
		or (_segment_active and _next_collision == Collision.NONE and _can_enter(_next_cell, _next_heading))


func crossing_pending(standing: bool) -> bool:
	if not (upright_portals if standing else has_floor_vortices):
		return false
	return is_finite(_latest_crossing(standing)) or _can_enter_kind(cells[0], heading, standing) \
		or (_segment_active and _next_collision == Collision.NONE \
			and _can_enter_kind(_next_cell, _next_heading, standing))


func _crossing_rail(station: float) -> PortalRail:
	return _rail[_segment_at(station / CELL_SIZE)] as PortalRail


func _latest_crossing(standing: bool) -> float:
	for index in range(_portal_breaks.size() - 1, -1, -1):
		var station := _portal_breaks[index]
		if _crossing_rail(station).upright == standing:
			return station
	return -INF


func upright_crossing_pulse() -> Vector2:
	var station := _latest_crossing(true)
	if not is_finite(station):
		return Vector2.ZERO
	var distance := (head_station() - station) / CELL_SIZE
	# Follow the crossing rail so the two pulses stay in sync with Charlie.
	return Vector2(clampf(inverse_lerp(-0.50, 0.07, distance), 0.0, 1.0),
		clampf(inverse_lerp(-0.10, 0.72, distance), 0.0, 1.0))


func upright_floor(station: float) -> float:
	if upright_portals and not _portal_breaks.is_empty():
		var crossing := _crossing_rail(station)
		if crossing != null and crossing.upright:
			return cell_center(blue_pool).y - UPRIGHT_MOUTH_DEPTH
	return -INF


func upright_reflection_progress() -> Vector2:
	if not upright_portals or not _segment_active:
		return Vector2.ZERO
	var crossing := _rail.back() as PortalRail
	if crossing == null or not crossing.upright or not crossing.entrance_is_blue:
		return Vector2.ZERO
	# Let blue finish fading while amber begins to appear.
	var inlet := maxf(0.0, inverse_lerp(0.14, 0.56, _segment_progress)) if _segment_progress < 0.56 else 0.0
	var outlet := maxf(0.0, inverse_lerp(0.49, 0.86, _segment_progress)) if _segment_progress < 0.86 else 0.0
	return Vector2(inlet, outlet)


func upright_head_threshold() -> float:
	if upright_portals:
		if _segment_active and _next_collision == Collision.NONE and _can_enter_kind(_next_cell, _next_heading, true):
			return cell_center(blue_pool).y
		if head_station() <= _latest_crossing(true) + CELL_SIZE * 1.5:
			return cell_center(blue_pool).y
	return -INF


## Progress through a horizontal intake. Zero also covers the approach, and -1 means no side intake.
func upright_side_intake() -> float:
	if not upright_portals:
		return -1.0
	if _segment_active:
		var crossing := _rail.back() as PortalRail
		if crossing != null:
			return _segment_progress * 2.0 if crossing.upright and crossing._entry.x != 0.0 \
				and _segment_progress < 0.5 else -1.0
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
	return _sample_rail(station, draw_portal, false)


func direction_at(station: float, draw_portal := false) -> Vector2:
	return _sample_rail(station, draw_portal, true)


func _sample_rail(station: float, draw_portal: bool, tangent: bool) -> Vector2:
	var progress := station / CELL_SIZE
	var index := _segment_at(progress)
	var fraction := clampf(progress - (_rail_start + index), 0.0, 1.0)
	var rail := _rail[index]
	var sample := rail.direction_at(fraction) if tangent else rail.point_at(fraction)
	if not draw_portal or not has_floor_vortices or raised_floor_portals:
		return sample
	var distance := portal_distance_at(station)
	var approach_distance := station - _approach_throat()
	var approaching := absf(approach_distance) < absf(distance)
	if approaching:
		distance = approach_distance
	var entering := distance < 0.0
	var reach := PORTAL_INTAKE_REACH if entering else PORTAL_RETURN_REACH
	if absf(distance) >= reach:
		return sample.normalized() if tangent else sample
	var crossing := station - distance
	var center: Vector2
	if approaching:
		center = cell_center(_portal_approach_cell())
	else:
		var throat := _rail[_segment_at(crossing / CELL_SIZE)] as PortalRail
		center = throat._center if entering else cell_center(throat.destination)
	var head_distance := head_station() - crossing
	var engagement := _intake_engagement(head_distance) if entering else 1.0
	# Depth rises on entry and falls on exit, so the two sweeps unwind in opposite directions.
	var sweep := PORTAL_SWEEP * engagement
	var depth := 1.0 - absf(distance) / reach
	var angle := sweep * depth * depth
	if not entering:
		# Keep the full coil behind the head while anchoring the leading end to the exit rail.
		var head_depth := clampf(1.0 - head_distance / reach, 0.0, 1.0)
		angle -= sweep * head_depth * head_depth
	if not tangent:
		return center + (sample - center).rotated(angle)

	# Different sections rotate by different angles. Include that change when
	# orienting the head and the painted cross-section of the body.
	var radius := rail.point_at(fraction) - center
	var turn_rate := -2.0 * signf(distance) * sweep * depth / reach
	return (sample + radius.orthogonal() * turn_rate).rotated(angle).normalized()


func portal_stretch(anchor: Vector2) -> Transform2D:
	if not has_floor_vortices or raised_floor_portals:
		return Transform2D.IDENTITY
	var blue := cell_center(blue_vortex) - anchor
	var amber := cell_center(amber_vortex) - anchor
	# Transform offsets around the anchor. The center of the object stays put.
	return _pool_stretch(blue, floor_entry_aperture) * _pool_stretch(amber, floor_exit_aperture)


func portal_stretch_about(anchor: Vector2) -> Transform2D:
	var stretch := portal_stretch(anchor)
	stretch.origin = anchor - stretch.basis_xform(anchor)
	return stretch


func nearest_pool_center(anchor: Vector2) -> Vector2:
	var blue := cell_center(blue_vortex)
	var amber := cell_center(amber_vortex)
	return blue if anchor.distance_squared_to(blue) < anchor.distance_squared_to(amber) else amber


func portal_flank_pull(anchor: Vector2) -> Vector2:
	if not has_floor_vortices or raised_floor_portals:
		return Vector2.ZERO
	var blue := cell_center(blue_vortex) - anchor
	var amber := cell_center(amber_vortex) - anchor
	var blue_gap := blue.length_squared()
	var amber_gap := amber.length_squared()
	var from_blue := blue_gap < amber_gap
	var gap := blue_gap if from_blue else amber_gap
	if gap >= PORTAL_STRETCH_REACH * PORTAL_STRETCH_REACH:
		return Vector2.ZERO
	var distance := sqrt(gap)
	var strength := _pool_pull_strength(distance)
	if strength == 0.0:
		return Vector2.ZERO
	var toward := blue if from_blue else amber
	var aperture := floor_entry_aperture if from_blue else floor_exit_aperture
	return (toward / distance) * strength * aperture


static func _pool_stretch(toward: Vector2, aperture := 1.0) -> Transform2D:
	var strength := _pool_pull_strength(toward.length()) * aperture
	if strength == 0.0:
		return Transform2D.IDENTITY
	var axis := toward.normalized()
	return Transform2D(Vector2.RIGHT + axis * (axis.x * strength),
		Vector2.DOWN + axis * (axis.y * strength), Vector2.ZERO)


static func _pool_pull_strength(distance: float) -> float:
	if distance >= PORTAL_STRETCH_REACH or distance <= CELL_SIZE * 0.20:
		return 0.0
	return (1.0 - smoothstep(CELL_SIZE * 0.50, PORTAL_STRETCH_REACH, distance)) \
		* smoothstep(CELL_SIZE * 0.20, CELL_SIZE * 0.65, distance) * PORTAL_STRETCH_AMOUNT


func portal_head_twirl() -> bool:
	if not has_floor_vortices:
		return false
	var station := head_station()
	var distance := portal_distance_at(station)
	return (distance > -PORTAL_INTAKE_REACH and distance < PORTAL_RETURN_REACH) \
		or _approach_throat() - station < PORTAL_INTAKE_REACH


func _approach_throat() -> float:
	# Continue the painted route into the next pool before its rail is committed.
	if _segment_active and not (_rail.back() is PortalRail) \
			and _next_collision == Collision.NONE and _can_enter_vortex(_next_cell):
		return (_segment_index + 1.5) * CELL_SIZE
	if not _segment_active and _can_enter_vortex(cells[0]):
		return (_segment_index + 0.5) * CELL_SIZE
	return INF


func has_floor_vortex_approach() -> bool:
	return has_floor_vortices and is_finite(_approach_throat())


func portal_visual_pull() -> float:
	var station := head_station()
	var distance := portal_distance_at(station)
	var approach_distance := station - _approach_throat()
	if absf(approach_distance) < absf(distance):
		distance = approach_distance
	var pull := portal_approach_pull()
	return pull * (1.0 - _intake_engagement(distance)) if distance < 0.0 else pull


static func _intake_engagement(distance: float) -> float:
	return smoothstep(-CELL_SIZE * 1.35, -CELL_SIZE * 0.45, distance)


static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE


func _segment_at(progress: float) -> int:
	return clampi(floori(progress) - _rail_start, 0, _rail.size() - 1)


func _prepare_step() -> void:
	if _can_enter(cells[0], heading):
		var exit := heading
		if _can_enter_vortex(cells[0]) and not _turns.is_empty():
			exit = _turns.pop_front()
		_plan_step(exit, true)
	else:
		_plan_step(heading if _turns.is_empty() else _turns.pop_front())
	_segment_active = true


func is_walkable(cell: Vector2i) -> bool:
	if not _map_rows.is_empty():
		return Rect2i(Vector2i.ZERO, board_size).has_point(cell) \
			and _map_rows[cell.y][cell.x] not in ["#", "E"]
	if sluice_level:
		var offset := (Vector2(cell * 2 + Vector2i.ONE - board_size)).abs()
		for span: Vector2 in arena_spans:
			if offset.x < span.x and offset.y < span.y:
				return true
		return false
	if vortex_level:
		for rock: Rect2i in VORTEX_ROCK_FOOTPRINT:
			if rock.has_point(cell):
				return false
	return Rect2i(Vector2i.ZERO, board_size).has_point(cell) \
		and (cell.x < chasm.x or cell.x >= chasm.y)


func _is_pool(cell: Vector2i) -> bool:
	return has_portals and (cell == blue_pool or cell == amber_pool \
		or (has_floor_vortices and (cell == blue_vortex or cell == amber_vortex)))


func _can_enter(cell: Vector2i, direction: Vector2i) -> bool:
	return _can_enter_kind(cell, direction, true) or _can_enter_vortex(cell)


func _can_enter_kind(cell: Vector2i, direction: Vector2i, standing: bool) -> bool:
	if standing:
		return has_portals and upright_portals and cell == blue_pool and direction != Vector2i.DOWN
	return _can_enter_vortex(cell)


func _can_enter_vortex(cell: Vector2i) -> bool:
	return has_floor_vortices and (cell == blue_vortex or (bidirectional_vortices and cell == amber_vortex))


func _plan_step(direction: Vector2i, through_portal := false) -> void:
	if through_portal:
		var standing := _can_enter_kind(cells[0], heading, true)
		var blue := blue_pool if standing else blue_vortex
		var amber := amber_pool if standing else amber_vortex
		var destination := amber if cells[0] == blue else blue
		var exit := Vector2i.DOWN if standing else direction
		_plan_landing(destination, exit, true)
		_rail.append(PortalRail.new(cells[0], destination, heading, exit, blue, standing))
		_portal_breaks.append((_segment_index + 0.5) * CELL_SIZE)
	else:
		_plan_landing(cells[0], direction, false)
		var travel := heading if _next_collision == Collision.TAIL else _next_heading
		_rail.append(RailSegment.new(cell_center(cells[0]), heading, travel, _segment_progress))


func _plan_landing(origin: Vector2i, direction: Vector2i, through_portal: bool) -> void:
	_next_heading = direction
	_next_cell = origin + direction
	_eating = _can_eat_at(_next_cell)
	_next_collision = _exit_collision(_next_cell, direction)
	if not _can_step_to(_next_cell, direction):
		_next_collision = Collision.WALL
	elif _next_collision == Collision.NONE and (_hits_body(_next_cell) or (through_portal and _hits_body(origin, true))):
		_next_collision = Collision.TAIL
	# Keep tail motion continuous if a late turn changes the predicted pickup.
	# If it already advanced toward newly chosen food, hold it until it can
	# catch up to the new length without moving backward.
	var grows_this_step := _eating or _pending_growth > 0
	var tail_end := float(_segment_index + 2 - cells.size() - int(grows_this_step))
	_tail_speed = maxf(0.0, tail_end - _tail_progress) / (1.0 - _segment_progress)


func _can_eat_at(cell: Vector2i) -> bool:
	return not has_key and (cell != key_cell or door_open) \
		and (cell == fruit or placed_forage.has(cell)) and allows_forage(cell)


func _is_exit_footprint(cell: Vector2i) -> bool:
	return door_cell != NO_FRUIT and cell.y == door_cell.y and absi(cell.x - door_cell.x) <= 1


func _can_step_to(cell: Vector2i, direction: Vector2i) -> bool:
	# These exits are outside the walkable floor. Northbound entry still checks the lock and frame.
	return is_walkable(cell) or ((intro_level != IntroLevel.NONE or not _map_rows.is_empty())
		and direction == Vector2i.UP
		and _is_exit_footprint(cell))


func _exit_collision(cell: Vector2i, direction: Vector2i) -> Collision:
	if not _is_exit_footprint(cell):
		return Collision.NONE
	if cell != door_cell or direction != Vector2i.UP:
		return Collision.EXIT_FRAME
	var opening_keyless := key_cell == NO_FRUIT and is_door_opening()
	return Collision.NONE if has_key or door_open or opening_keyless else Collision.LOCKED_EXIT


func _hits_body(cell: Vector2i, ignore_current_crossing := false) -> bool:
	var occupied := cells.find(cell)
	if occupied >= 0 and (occupied != cells.size() - 1 or _pending_growth > 0 or _can_eat_at(cell)):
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
	var crossing := _rail.back() as PortalRail
	if crossing != null and crossing.upright and not _turns.is_empty() and _turns.front() == -heading:
		_turns.pop_front()
	if _next_cell == key_cell and not door_open:
		has_key = true
	if _eating:
		_pending_growth += _fruit_growth - 1
		_forage_stations.append(head_station())
		score += 1
		if uses_placed_food():
			var item := placed_forage[_next_cell]
			placed_forage.erase(_next_cell)
			forage_collected.emit(_next_cell, heading, item)
		else:
			forage_collected.emit(_next_cell, heading, forage_type)
			_place_fruit()
	else:
		if _pending_growth > 0:
			_pending_growth -= 1
		else:
			cells.pop_back()
		if has_key and _next_cell == fruit and allows_forage(fruit):
			_forage_disturbances += 1
			forage_disturbed.emit(_next_cell, heading, forage_type)
			_place_fruit()
		elif vortex_level and _rail.back() is PortalRail:
			_place_fruit()
		elif _single_map_fruit and fruit == NO_FRUIT and not _map_forage.is_empty():
			_place_map_fruit()

	if not _plates_unlocked and not pressure_plates.is_empty():
		_plates_unlocked = pressure_plates.all(is_pressure_plate_pressed)

	_segment_index += 1
	_segment_elapsed = 0.0
	_segment_progress = 0.0
	_segment_active = false
	# Keep a floor crossing until the tail leaves its wider stretch zone.
	# Its rail still lies within the one segment retained behind the tail.
	var portal_reach := PORTAL_TETHER_REACH if has_floor_vortices else CELL_SIZE
	while not _portal_breaks.is_empty() and tail_station() >= _portal_breaks[0] + portal_reach:
		_portal_breaks.remove_at(0)
	# Keep the segment just behind the tail for interpolation at a boundary.
	var remove := maxi(0, floori(_tail_progress) - 1 - _rail_start)
	if remove > 0:
		_rail = _rail.slice(remove)
		_rail_start += remove
	if _next_cell == door_cell:
		# Continue the presentation rail beyond the threshold into the recess.
		# The logical board has already moved Charlie onto the door tile.
		_rail.append(RailSegment.new(cell_center(door_cell), heading, heading))
		_rail.append(RailSegment.new(cell_center(door_cell + heading), heading, heading))
		_door_tail_start = _tail_progress
		phase = Phase.EXITING


func allows_forage(cell: Vector2i) -> bool:
	return is_walkable(cell) and not _is_pool(cell) and not _is_exit_footprint(cell)


func uses_placed_food() -> bool:
	return intro_level == IntroLevel.FORAGE or (not _single_map_fruit and not _map_forage.is_empty())


func map_forage_count() -> int:
	return _map_forage.size()


func nearest_forage_cell(point: Vector2) -> Vector2i:
	if not uses_placed_food():
		return fruit
	var nearest := NO_FRUIT
	var distance := INF
	for cell: Vector2i in placed_forage:
		var distance_squared := point.distance_squared_to(cell_center(cell))
		if distance_squared < distance:
			nearest = cell
			distance = distance_squared
	return nearest


func _place_first_bites_food() -> void:
	placed_forage.clear()
	# Sample the left, middle and right of the clearing. Put the middle fruit
	# on the opposite side so the three pickups span both halves of the clearing.
	var outer_fruit_north := _rng.randi_range(0, 1) == 0
	for index in FIRST_BITES_FOOD.size():
		var north := outer_fruit_north != (index == 1)
		var column := 3 + index * 3
		var cell := Vector2i(
			_rng.randi_range(column, column + 1),
			_rng.randi_range(1, 3) if north else _rng.randi_range(5, 6))
		placed_forage[cell] = FIRST_BITES_FOOD[index]


func _place_fruit() -> void:
	if intro_level != IntroLevel.NONE:
		fruit = NO_FRUIT
		return
	if _single_map_fruit and not _map_forage.is_empty():
		_place_map_fruit()
		return
	var open_cells := _open_forage_cells()
	if open_cells.is_empty():
		if door_cell == NO_FRUIT:
			phase = Phase.WON
		fruit = NO_FRUIT
	else:
		_spawn_forage(open_cells[_rng.randi_range(0, open_cells.size() - 1)])


func _place_map_fruit() -> void:
	if _remaining_map_forage.is_empty():
		_remaining_map_forage.assign(_map_forage)
	var marker := NO_FRUIT
	var closest := INF
	for cell in _remaining_map_forage:
		var distance := float(cells[0].distance_squared_to(cell))
		if distance < closest and not cells.has(cell):
			closest = distance
			marker = cell
	if marker != NO_FRUIT:
		fruit = marker
	else:
		# The route can leave the next marker under the body. Use a free tile
		# so the next pickup is available immediately.
		var open_cells := _open_forage_cells()
		if open_cells.is_empty():
			fruit = NO_FRUIT
			return
		fruit = open_cells[_rng.randi_range(0, open_cells.size() - 1)]
		marker = _remaining_map_forage.keys()[0]
	forage_type = _remaining_map_forage[marker]
	_remaining_map_forage.erase(marker)


func _open_forage_cells() -> Array[Vector2i]:
	var open_cells: Array[Vector2i] = []
	for y in range(board_size.y):
		for x in range(board_size.x):
			var cell := Vector2i(x, y)
			if vortex_level and ((cell.x < CHASM_START) != (cells[0].x < CHASM_START)):
				continue
			if allows_forage(cell) and (has_key or door_open or cell != key_cell) and not cells.has(cell):
				open_cells.append(cell)
	return open_cells


func use_forage_habitat(habitat: Forage.Habitat) -> void:
	if _forage_habitat == habitat:
		return
	_forage_habitat = habitat
	_forage_bag.clear()
	if fruit != NO_FRUIT:
		_spawn_forage(fruit)


func _spawn_forage(cell: Vector2i) -> void:
	fruit = cell
	if _forage_bag.is_empty():
		_forage_bag.assign(Forage.POOLS[_forage_habitat])
	var previous_family := Forage.family(_previous_forage)
	var choices: Array[int] = []
	for index in _forage_bag.size():
		if Forage.family(_forage_bag[index]) != previous_family:
			choices.append(index)
	# Prefer a different family while the bag has one available.
	var selected := _rng.randi_range(0, _forage_bag.size() - 1) if choices.is_empty() \
		else choices[_rng.randi_range(0, choices.size() - 1)]
	forage_type = _forage_bag.pop_at(selected)
	_previous_forage = forage_type
