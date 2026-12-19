extends RefCounted
## Deterministic one-cell steps. Input buffering and clocks live outside the world.

const Layout = preload("res://simulation/layout.gd")
const FLOW_SPEED := 1.5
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

var timer_pads: Dictionary
var remaining := 0
var berries: Dictionary
var ice: Dictionary
var flows := {}
var emitters := {}
var beam := {}
var lava: Dictionary
var cooling := ABSENT
var basalt := {} # cooled cell -> direction the stone entered
var vents: Dictionary
var lanes: Dictionary
var handles := {} # pivot -> current handle cell
var notches: Dictionary
var slide: Array[Vector2i] = []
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
	timer_pads = cells.t
	berries = cells["-"]
	ice = cells.i
	for symbol in Layout.FLOW:
		for cell in cells[symbol]:
			flows[cell] = Layout.FLOW[symbol]
	for cell in cells.X:
		emitters[cell] = Vector2i.RIGHT
	for cell in cells.Y:
		emitters[cell] = Vector2i.DOWN
	lava = cells.L
	vents = cells.V
	lanes = cells.O
	notches = cells["+"]
	for pivot in cells["@"]:
		for offset in Layout.CARDINAL:
			if cells.h.has(pivot + offset):
				handles[pivot] = pivot + offset
	shields = cells["!"]
	food = cells.f
	food.merge(shields)
	keys = cells.k
	plates = cells.P
	doors = cells.D
	switches = cells.S
	traps = cells.T
	boulders = cells.b
	_trace_beams()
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


func _trace_beams() -> void:
	beam.clear()
	if switched or (level.get("pulse",false) and tick % 8 >= 4):
		return
	for source in emitters:
		var ray: Vector2i = emitters[source]
		var p: Vector2i = source + ray
		while not _solid(p) and not boulders.has(p):
			beam[p] = ray
			p += ray

func erupting() -> bool:
	return tick % 8 >= 6

func rock_row(source: Vector2i, at_tick: int) -> int:
	# Offset a second chute so adjacent lanes don't form a solid wall.
	return (at_tick + int(level.get("rock_offset",0)) + lanes.keys().find(source)*4) % (height+5) - 3

# Distinguish the tutorial targets when a board has both plates and lava.
func stone_beside(targets: Dictionary) -> Vector2i:
	for p in boulders:
		for d in Layout.CARDINAL:
			if targets.has(p + d):
				return p
	return ABSENT


func forced_direction() -> Vector2i:
	var head := body.front() as Vector2i
	return flows.get(head, dir if ice.has(head) else Vector2i.ZERO)

func _rotate(pivot: Vector2i, entry: Vector2i) -> bool:
	var next := pivot + dir
	if Vector2(entry - pivot).dot(Vector2(dir)) != 0 or not _can_push(next,false) or ice.has(next) or flows.has(next) or lava.has(next):
		return false
	handles[pivot] = next
	_emit("switch",next)
	return true

func step(intent: Vector2i = Vector2i.ZERO) -> void:
	if status != "playing":
		return
	events.clear()
	slide.clear()
	cooling = ABSENT
	tick += 1
	# Even blocked moves advance the spike clock. Notify before any early return.
	if not disarmed and tick % 6 == 4:
		for trap in traps:
			_emit("spikes", trap)
	var forced := forced_direction()
	if forced != Vector2i.ZERO:
		dir = forced
	elif intent in Layout.CARDINAL and intent != -dir:
		dir = intent

	var entry := body[0] + dir
	var target: Vector2i = portals.get(entry, entry)
	var growing := food.has(target)
	# Only a released tail is safe. Check both endpoints even on reciprocal use.
	if lava.has(entry):
		_block("Lava",entry)
		return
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
	if handles.values().has(entry) and not _rotate(handles.find_key(entry),entry):
		_block("Rotary lever",entry)
		return
	if boulders.has(entry) and not _can_push(entry + dir, growing):
		_block("Blocked boulder", entry)
		return

	var old_body := body.duplicate()
	var old_breaks := breaks
	var old_rocks := boulders.duplicate()
	if boulders.erase(entry):
		# Follow a channel through bends. Stop on the last free tile if blocked.
		slide.append(entry)
		var dest := entry + dir
		while ice.has(dest) or flows.has(dest):
			slide.append(dest)
			var next: Vector2i = dest + flows.get(dest,dir)
			if slide.has(next) or not _can_push(next,growing):
				break
			dest = next
		if slide.back() != dest:
			slide.append(dest)
		_emit("push",dest)
		if lava.erase(dest):
			cooling = dest
			basalt[dest] = dest - slide[-2]
			_emit("cool",dest)
		else:
			boulders[dest] = true
	_advance(target, entry, growing)
	if berries.erase(target):
		body.resize(maxi(2,body.size()-2) if body.size() > 2 else body.size())
		for i in breaks.keys():
			if i+1 >= body.size():
				breaks.erase(i)
		_emit("eat",target)
	for i in range(body.size()-1,old_body.size()):
		var tail: Vector2i = old_body[i]
		if bridges.erase(tail):
			collapsed[tail] = true
			_emit("collapse",tail)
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
	return walls.has(cell) or emitters.has(cell) or handles.has(cell) or not Rect2i(0, 0, width, height).has_point(cell)


func _retained(cell: Vector2i, growing: bool) -> bool:
	return body.has(cell) and (growing or cell != body.back())


func _can_push(cell: Vector2i, growing: bool) -> bool:
	# The track must stay clear for the patrol, even between visits.
	return not (_solid(cell) or _retained(cell, growing) or cell == exit_cell \
			or boulders.has(cell) or portals.has(cell) or doors.has(cell) \
			or switches.has(cell) or traps.has(cell) or keys.has(cell) \
			or bridges.has(cell) or collapsed.has(cell) or arrows.has(cell) \
			or food.has(cell) or _patrol.has(cell) or timer_pads.has(cell) \
			or handles.values().has(cell) or berries.has(cell) or vents.has(cell))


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
	if switches.has(head) and not _latched.has(head):
		_latched[head] = true
		switched = _latched.size() == switches.size()
		_emit("switch", head)
	_trace_beams()
	if doors.is_empty():
		return
	var powered := switches.is_empty() or switched
	if not timer_pads.is_empty():
		# Entry was tested before decrementing, so the last displayed move counts.
		remaining = maxi(0,remaining-1)
		if timer_pads.has(head):
			remaining = level.get("timer_moves",8)
			_emit("switch",head)
		powered = powered and remaining > 0
	for cell in handles.values():
		if not notches.has(cell):
			powered = false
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
		for i in mini(old_body.size(),body.size()):
			var local: Vector2i = entry if i == 0 else old_breaks.get(i - 1, body[i])
			if local == enemy:
				_patrol_hit("Patrol")
				return
			if old_body[i] == enemy and local == previous:
				_patrol_hit("Patrol crossing")
				return
	for source in lanes:
		var rock := Vector2i(source.x,rock_row(source,tick))
		if body.has(rock):
			_lose("Rockfall",rock)
			return
		for i in mini(old_body.size(),body.size()):
			if old_body[i] == rock and body[i] == rock + Vector2i.UP:
				_lose("Rockfall",rock)
				return
	for cell in body:
		if beam.has(cell):
			_lose("Electric barrier",cell)
			return
		if vents.has(cell) and erupting():
			_lose("Eruption",cell)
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
