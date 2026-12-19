extends RefCounted
## Deterministic one-cell steps. Input buffering and clocks live outside the world.

const Layout = preload("res://simulation/layout.gd")
const ABSENT := Vector2i(-1, -1)

var level: Dictionary
var width: int
var height: int
var body: Array[Vector2i]
var dir: Vector2i
var tick := 0
var status := "playing"
var reason := ""
var impact := ABSENT
var boundary_hit := false
var patrol_hit := false
var events: Array[Dictionary] = []

var arrows := {}
var bridges: Dictionary
var collapsed := {}
var shields: Dictionary
var disarmed := false
var food: Dictionary
var keys: Dictionary
var walls: Dictionary
var plates: Dictionary
var doors: Dictionary
var switches: Dictionary
var traps: Dictionary
var boulders: Dictionary
var portals := {}
var exit_cell := ABSENT
var classic := false
var _rng: RandomNumberGenerator
var enemy := ABSENT

# breaks[i] is the mouth approached from segment i+1 to reach segment i.
# A coordinate gap alone cannot identify an adjacent portal crossing.
var breaks := {}
var switched := false
var door_open := false
var _latched := {}
var _patrol: Array


static func validate(definition: Dictionary) -> Array:
	return Layout.new(definition).errors


func _init(definition: Dictionary) -> void:
	var layout := Layout.new(definition)
	if not layout.errors.is_empty():
		status = "lost"
		reason = "\n".join(layout.errors)
		push_error(reason)
		return
	level = definition
	width = layout.width
	height = layout.height
	body = layout.chain
	dir = level.dir
	var cells := layout.cells
	walls = cells["#"]
	bridges = cells["~"]
	for symbol in Layout.ARROWS:
		for cell in cells[symbol]:
			arrows[cell] = Layout.ARROWS[symbol]
	shields = cells["!"]
	food = cells.f
	food.merge(shields)
	keys = cells.k
	plates = cells.P
	doors = cells.D
	switches = cells.S
	traps = cells.T
	boulders = cells.b
	classic = level.get("classic", false)
	if classic:
		_rng = RandomNumberGenerator.new()
		_rng.seed = level.get("seed", 0)
	else:
		exit_cell = cells.E.keys()[0]
	portals = layout.portals
	_patrol = level.get("patrol", [])
	if not _patrol.is_empty():
		enemy = _patrol[0]


func exit_open() -> bool:
	return not classic and keys.is_empty() and (not level.get("require_food", false) or food.is_empty())


func pressed(cell: Vector2i) -> bool:
	return _latched.has(cell) or (plates.has(cell) and (body.has(cell) or boulders.has(cell)))


func trap_phase() -> String:
	if disarmed:
		return "disabled"
	return ["safe", "safe", "warning", "warning", "active", "active"][tick % 6]


func trap_countdown() -> int:
	if disarmed:
		return 0
	var beat := tick % 6
	return 4 - beat if beat < 4 else 6 - beat


func step(intent: Vector2i = Vector2i.ZERO) -> void:
	if status != "playing":
		return
	events.clear()
	tick += 1
	# Even blocked moves advance the spike clock. Notify before any early return.
	if not disarmed and tick % 6 == 4:
		for trap in traps:
			_emit("spikes", trap)
	if intent in Layout.CARDINAL and intent != -dir:
		dir = intent

	var entry := body[0] + dir
	var target: Vector2i = portals.get(entry, entry)
	var growing := food.has(target)
	# Only a released tail is safe. Check both endpoints even on reciprocal use.
	if _solid(entry):
		_block("Wall", entry)
		return
	if arrows.has(entry) and arrows[entry] != dir:
		_block("Wrong way", entry)
		return
	# A bridge drops as the tail leaves, even when the head follows it.
	if collapsed.has(entry) or (bridges.has(entry) and body.has(entry)):
		_block("Broken bridge", entry)
		return
	if doors.has(entry) and not door_open:
		_block("Closed gate", entry)
		return
	# Raised spikes block entry. Spikes under the body still resolve after tail release.
	if traps.has(entry) and trap_phase() == "active":
		_block("Spikes", entry)
		return
	if entry == exit_cell and not exit_open():
		_block("Collect the key" if not keys.is_empty() else "Collect the food", entry)
		return
	for cell in [entry, target]:
		if _retained(cell, growing):
			# Only an occupied entrance shares an edge with the approaching head.
			if cell == entry:
				_block("Hit your body", cell)
			else:
				_lose("Hit your body", cell)
			return
	if boulders.has(entry) and not _can_push(entry + dir, growing):
		_block("Blocked boulder", entry)
		return

	var old_body := body.duplicate()
	var old_breaks := breaks
	var old_rocks := boulders.duplicate()
	if boulders.erase(entry):
		boulders[entry + dir] = true
		_emit("push", entry + dir)
	_advance(target, entry, growing)
	var tail: Vector2i = old_body.back()
	if not growing and bridges.erase(tail):
		collapsed[tail] = true
		_emit("collapse", tail)
	if shields.erase(target):
		disarmed = true
		# The pickup cancels this tick's strike before it reaches the body.
		events = events.filter(func(event): return event.type != "spikes")
		_emit("shield", target)
	if food.erase(target):
		_emit("eat", target)
	if classic:
		if growing:
			_respawn_fruit()
		return
	if keys.erase(target):
		_emit("key", target)
	_update_circuit(target, old_body, old_rocks)
	_check_hazards(old_body, old_breaks, entry)
	if status == "playing" and target == exit_cell:
		status = "won"
		_emit("win", target)


func _respawn_fruit() -> void:
	if body.size() == width * height:
		status = "won"
		_emit("win", body.front())
		return
	# Sample empty cells directly, even when the snake leaves only one gap.
	var occupied := {}
	for segment in body:
		occupied[segment] = true
	var free: Array[Vector2i] = []
	for y in height:
		for x in width:
			var cell := Vector2i(x, y)
			if not occupied.has(cell):
				free.append(cell)
	food[free[_rng.randi_range(0, free.size() - 1)]] = true


func _solid(cell: Vector2i) -> bool:
	return walls.has(cell) or not Rect2i(0, 0, width, height).has_point(cell)


func _retained(cell: Vector2i, growing: bool) -> bool:
	return body.has(cell) and (growing or cell != body.back())


func _can_push(cell: Vector2i, growing: bool) -> bool:
	# The track must stay clear for the patrol, even between visits.
	return not (_solid(cell) or _retained(cell, growing) or cell == exit_cell \
			or boulders.has(cell) or portals.has(cell) or doors.has(cell) \
			or switches.has(cell) or traps.has(cell) or keys.has(cell) \
			or bridges.has(cell) or collapsed.has(cell) or arrows.has(cell) \
			or food.has(cell) or _patrol.has(cell))


func _advance(target: Vector2i, entry: Vector2i, growing: bool) -> void:
	body.push_front(target)
	if not growing:
		body.pop_back()
	var moved := {}
	for i in breaks:
		if i + 2 < body.size():
			moved[i + 1] = breaks[i]
	if target != entry:
		if body.size() > 1:
			moved[0] = entry
		_emit("portal", target)
	breaks = moved


func _update_circuit(head: Vector2i, old_body: Array, old_rocks: Dictionary) -> void:
	if doors.is_empty():
		return
	if switches.has(head) and not _latched.has(head):
		_latched[head] = true
		switched = _latched.size() == switches.size()
		_emit("switch", head)
	var powered := switches.is_empty() or switched
	for cell in plates:
		var before := old_body.has(cell) or old_rocks.has(cell)
		if pressed(cell) != before:
			_emit("plate", cell)
		if not pressed(cell):
			powered = false
	# Power controls head entry. A body segment already inside can always leave.
	if door_open != powered:
		door_open = powered
		for door in doors:
			_emit("door", door)


func _check_hazards(old_body: Array, old_breaks: Dictionary, entry: Vector2i) -> void:
	if not _patrol.is_empty():
		var previous := enemy
		enemy = _patrol[tick % _patrol.size()]
		if body.has(enemy):
			_patrol_hit("Patrol")
			return
		# A patrol can swap with the departing tail without sharing its final cell.
		# At a path break the segment only traverses the local edge to the mouth.
		for i in old_body.size():
			var local: Vector2i = entry if i == 0 else old_breaks.get(i - 1, body[i])
			if local == enemy:
				_patrol_hit("Patrol")
				return
			if old_body[i] == enemy and local == previous:
				_patrol_hit("Patrol crossing")
				return
	if trap_phase() == "active":
		for cell in body:
			if traps.has(cell):
				_lose("Spikes", cell)
				return


func _patrol_hit(cause: String) -> void:
	patrol_hit = true
	_lose(cause, enemy)


func _block(cause: String, cell: Vector2i) -> void:
	boundary_hit = true
	_lose(cause, cell)


func _lose(cause: String, cell: Vector2i) -> void:
	status = "lost"
	reason = cause
	impact = cell
	_emit("loss", cell)


func _emit(kind: String, cell: Vector2i) -> void:
	events.append({"type": kind, "cell": cell})
