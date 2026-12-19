extends Node2D
## The parent positions this board in cells. The drawing plane matches the
## populated vector designs, including the 100-unit square of each glyph.

const Snake = preload("res://presentation/snake.gd")
const Marks = preload("res://presentation/marks.svg")
const Biomes = preload("res://presentation/biomes.gd")
enum { WALL, FOOD, KEY, LOCK, EXIT, PLATE, PRESSED, SWITCH, LATCHED,
	GATE, ROCK, SAFE, WARNING, ACTIVE, PATROL, SOCKET,
	EXIT_UP, EXIT_DOWN, EXIT_LEFT, GATE_VERTICAL, PATROL_ARROW }
const EXIT_MARKS := {Vector2i.RIGHT: EXIT, Vector2i.UP: EXIT_UP,
	Vector2i.DOWN: EXIT_DOWN, Vector2i.LEFT: EXIT_LEFT}
const PORTAL_PAIRS := "ABCF"
const MINT := Snake.MINT
const GOLDEN := Color("ffaf43")
const DANGER := Color("ff5871")
const LILAC := Biomes.POWER_COLOR
const INK := Color("0b1424")
const UNIT := Vector2.ONE * 0.01

var world
var snapshot := {}
var previous := {}
var t := 1.0
var reduced := false
var clock := 0.0
var effects: Array[Dictionary] = []
var pending_win := false
var pending_contact := false
var contact_fraction := 1.0
var contact_point := Vector2.ZERO
var boxes := {}
var biome_id := "default"
var biome: Dictionary = Biomes.DATA.default
var wall_texture: Texture2D
var fruit_marks := {}
var _next_fruit := {}
var terrain := Node2D.new()


func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(terrain)
	terrain.show_behind_parent = true
	terrain.draw.connect(_draw_terrain)


func _assign_fruit(state) -> void:
	fruit_marks.clear()
	if state.food.is_empty():
		return
	var fruits: Array = biome.fruits
	var title: String = state.level.get("title", "")
	var rotation := [biome_id, title]
	var index: int = _next_fruit.get(rotation, state.level.get("fruit_start", 0))
	# Assign once in layout order so eating one fruit never changes another.
	for cell in state.food:
		if state.shields.has(cell):
			fruit_marks[cell] = Biomes.SHIELD
			continue
		fruit_marks[cell] = fruits[index % fruits.size()]
		index += 1
	_next_fruit[rotation] = index % fruits.size()


func sync(state, fraction: float, low_motion: bool, classic_biome := "default"):
	reduced = low_motion
	var fresh: bool = state != world
	var id: String = classic_biome if state.classic else state.level.get("biome", "default")
	if fresh or id != biome_id:
		biome_id = id
		biome = Biomes.DATA.get(id, Biomes.DATA.default)
		wall_texture = _wall_layer(state)
		_assign_fruit(state)
		terrain.queue_redraw()
	if fresh:
		world = state
		pending_contact = false
		contact_fraction = 1.0
		pending_win = false
		effects.clear()
		clock = 0
	if reduced:
		pending_contact = false
		effects.clear()
		pending_win = false
	if fresh or state.tick != snapshot.tick:
		if state.classic and not fresh and state.events.any(func(e): return e.type == "eat"):
			_assign_fruit(state)
		var body: Array = state.body
		previous = snapshot
		snapshot = {
			"tick": state.tick, "trap_phase": state.trap_phase(), "head": body.front(), "dir": state.dir, "tail": body.back(),
			"tail_mouth": state.breaks.get(body.size() - 2), "enemy": state.enemy,
			"rocks": state.boulders.duplicate(), "open": state.door_open,
			"pressed": state.plates.keys().filter(state.pressed),
		}
		if fresh or previous.tick + 1 != state.tick:
			previous = snapshot
		if state.status == "lost":
			_set_contact()
		if not fresh and not reduced:
			for e in state.events:
				if e.type == "loss":
					pending_contact = true
					continue
				if e.type == "win":
					pending_win = true
					continue
				effects.append({"type": e.type, "pos": Snake.center(e.cell), "start": clock})
	t = clampf(fraction, 0, contact_fraction)
	if pending_contact and t >= contact_fraction:
		effects.append({"type":"loss", "pos":contact_point, "start":clock})
		pending_contact = false
	if pending_win and t == 1.0:
		effects.append({"type":"win", "pos":Snake.center(state.body.front()), "start":clock})
		pending_win = false
	if not reduced:
		clock += get_process_delta_time()
	while not effects.is_empty() and clock - effects.front().start > 0.65:
		effects.pop_front()
	queue_redraw()


func _set_contact() -> void:
	# All losses stop at the start of the fatal step unless the actors
	# still need to move towards each other. Never force a completed step.
	contact_fraction = 0.0
	var target := Snake.center(world.impact)
	contact_point = target
	if world.boundary_hit:
		contact_point = target.lerp(Snake.center(world.body.front()), 0.5)
	if not world.patrol_hit:
		return
	# A retained segment already occupies the patrol's target. For simultaneous
	# head entry, both centers converge on that cell at the same tick rate.
	var patrol := Snake.center(previous.enemy)
	var snake := target
	if previous.head + world.dir == world.impact:
		snake = Snake.center(previous.head)
	var separation := snake.distance_to(patrol)
	# Stop one cell apart, just as for a wall. Adjacent swaps stop immediately.
	contact_fraction = 1.0 - 100.0 / maxf(100.0, separation)
	contact_point = snake.lerp(patrol, 0.5).lerp(target, contact_fraction)


func gate_axis(cell: Vector2i) -> Vector2:
	var left_blocked: bool = cell.x == 0 or world.walls.has(cell + Vector2i.LEFT)
	var right_blocked: bool = cell.x == world.width - 1 or world.walls.has(cell + Vector2i.RIGHT)
	if left_blocked and right_blocked:
		return Vector2.DOWN
	return Vector2.RIGHT


func impact_position() -> Vector2:
	return contact_point


func _panel(rect: Rect2, color: Color, radius: int):
	if not boxes.has(color):
		var box := StyleBoxFlat.new()
		box.bg_color = color
		box.set_corner_radius_all(radius)
		box.corner_detail = 10
		boxes[color] = box
	terrain.draw_style_box(boxes[color], rect)


# Layout inserts walls in row order. Match the exact footprint so that edited
# levels and custom boards never inherit a different puzzle's baked artwork.
func _wall_layer(state) -> Texture2D:
	if state.walls.is_empty():
		return null
	var cells := PackedStringArray()
	for p in state.walls:
		cells.append(str(p.y * state.width + p.x))
	var key := "%s/%d/%d/%s" % [biome_id, state.width, state.height, ",".join(cells)]
	return load(Biomes.TERRAIN[key]) if Biomes.TERRAIN.has(key) else null


func _draw_terrain():
	if not world:
		return
	terrain.draw_set_transform(Vector2.ZERO, 0, UNIT)
	var rect := Rect2(Vector2.ZERO, Vector2(world.width, world.height) * 100)
	_panel(Rect2(rect.position + Biomes.DROP, rect.size).grow(17), Biomes.SHADOW, 38)
	_panel(rect.grow(14), biome.rim, 35)
	_panel(rect.grow(10), biome.inset, 31)
	_panel(rect, biome.floor, 24)
	for x in range(1, world.width):
		for y in range(1, world.height):
			terrain.draw_circle(Vector2(x, y) * 100, 3, biome.grid, true, -1, true)
	if wall_texture:
		terrain.draw_texture_rect(wall_texture, rect, false)
	else:
		var walls: Array = biome.walls
		for p in world.walls:
			var wall: int = walls[(p.x * 7 + p.y * 11) % walls.size()]
			terrain.draw_texture_rect_region(Marks, Rect2(Vector2(p)*100, Vector2(100,100)), _region(wall))
	var patrol: Array = world.level.get("patrol", [])
	for i in patrol.size():
		var a := Snake.center(patrol[i])
		var b := Snake.center(patrol[(i+1) % patrol.size()])
		terrain.draw_dashed_line(a, b, Color("824458"), 4, 10)
		terrain.draw_circle(a, 5, Color("bf6474"))


func _region(id: int) -> Rect2:
	id = biome.devices.get(id,id)
	return Rect2(Vector2(id % Biomes.COLUMNS, floori(float(id) / Biomes.COLUMNS)) * 128 + Vector2(14,14), Vector2.ONE * 100)


func _mark(id: int, p: Vector2, extent := 100.0, angle := 0.0, tint := Color.WHITE):
	draw_set_transform(p * UNIT, angle, UNIT)
	draw_texture_rect_region(Marks, Rect2(-Vector2.ONE * extent * 0.5, Vector2.ONE * extent), _region(id), tint)
	draw_set_transform(Vector2.ZERO, 0, UNIT)


static func rim_angle(index: int, time: float) -> float:
	return time * (-0.82 if index % 2 == 0 else 0.82)


# Read the interpolated head, never a line across the gap between portals.
# Occupancy keeps both irises open until the tail leaves the far mouth.
func aperture(p: Vector2i) -> float:
	var partner: Vector2i = world.portals[p]
	if world.body.has(p) or world.body.has(partner):
		return 1.0
	var head := Vector2(previous.head).lerp(Vector2(world.body.front()), t)
	var distance := minf(head.distance_to(Vector2(p)), head.distance_to(Vector2(partner)))
	var opening := 1.0 - smoothstep(1.0, 2.6, distance)
	if previous.tail == p or previous.tail == partner:
		return lerpf(1.0, opening, smoothstep(0.0, 1.0, t))
	return opening


func _portal(p: Vector2i, time: float) -> void:
	var letter: String = world.level.rows[p.y][p.x]
	var index := PORTAL_PAIRS.find(letter)
	var pos := Snake.center(p)
	var opening := aperture(p)
	var angle := rim_angle(index, time)
	_mark(biome.portals[index], pos)
	var count: int = biome.blade_counts[index]
	var travel := 19.0 if count == 4 else 24.0
	for i in count:
		var turn := angle + TAU * i / count
		var offset := Vector2.UP.rotated(turn) * (travel * opening)
		_mark(biome.blades[index], pos + offset, 100.0 - 74.0 * opening, turn)


func plate_depth(cell: Vector2i) -> float:
	var down := 1.0 if world.pressed(cell) else 0.0
	if reduced:
		return down
	var start := 1.0 if cell in previous.pressed else 0.0
	return lerpf(start, down, smoothstep(0.12, 0.68, t))


# A moving stone settles into its recess during the last part of a push.
func seated_fraction(cell: Vector2i) -> float:
	var on_plate: bool = world.plates.has(cell)
	if reduced or previous.rocks.has(cell):
		return 1.0 if on_plate else 0.0
	var from_plate: bool = world.plates.has(cell - world.dir)
	var leaving := 1.0 - smoothstep(0.0, 0.25, t) if from_plate else 0.0
	var arriving := smoothstep(0.75, 1.0, t) if on_plate else 0.0
	return maxf(leaving, arriving)


func eye_state() -> Snake.Eyes:
	if world.status == "lost" and t >= contact_fraction:
		return Snake.Eyes.CROSSED
	if not reduced and fmod(clock, 4.8) > 4.68:
		return Snake.Eyes.BLINK
	return Snake.Eyes.OPEN


func _draw():
	if not world:
		return
	draw_set_transform(Vector2.ZERO, 0, UNIT)
	var time := 0.0 if reduced else clock
	for p in world.arrows:
		_mark(Biomes.CURRENT, Snake.center(p), 100, Vector2(world.arrows[p]).angle())
	for p in world.bridges:
		_mark(Biomes.BRIDGE, Snake.center(p))
	for p in world.collapsed:
		_mark(Biomes.PIT, Snake.center(p))
	for p in world.portals:
		_portal(p, time)
	for p in world.plates:
		var pos := Snake.center(p)
		_mark(SOCKET, pos)
		var depth := plate_depth(p)
		if depth < 1.0:
			_mark(PLATE, pos)
		if depth > 0.0:
			_mark(PRESSED, pos, 100.0, 0.0, Color(Color.WHITE, depth))
	for p in world.switches:
		_mark(LATCHED if world.pressed(p) else SWITCH, Snake.center(p))
	for p in world.doors:
		var pos := Snake.center(p)
		var pending: bool = not world.door_open and world.body.has(p)
		var open: float = 1.0 if world.door_open or pending else 0.0
		if not reduced and world.door_open != previous.open and not pending:
			open = lerpf(1 - open, open, smoothstep(0, 0.65, t))
		var axis := gate_axis(p)
		if open > 0:
			for side in [-1, 1]:
				var rail: Vector2 = pos + axis.orthogonal() * (42 * side)
				draw_line(rail - axis * 36, rail + axis * 36, GOLDEN if pending else MINT, Biomes.RIM, true)
		if open < 1:
			_mark(GATE_VERTICAL if axis == Vector2.DOWN else GATE, pos, 100 * (1-open))
	for p in world.traps:
		var phase: String = world.trap_phase()
		var glyph: int = {"safe": SAFE, "warning": WARNING, "active": ACTIVE, "disabled": Biomes.DISABLED}[phase]
		_mark(glyph, Snake.center(p))
		var color: Color = {"safe": MINT, "warning": GOLDEN, "active": DANGER, "disabled": MINT}[phase]
		var remaining: int = world.trap_countdown()
		for i in remaining:
			var offset := Vector2(16 * i - 8 * (remaining - 1), -34)
			draw_circle(Snake.center(p) + offset, 5, color, true, -1, true)
	for p in world.boulders:
		var pos := Snake.center(p)
		if not reduced and not previous.rocks.has(p):
			pos -= Vector2(world.dir) * (1 - t) * 100
		var seated := seated_fraction(p)
		if seated < 1.0:
			_mark(ROCK, pos, 100.0, 0.0, Color(Color.WHITE, 1.0 - seated))
		if seated > 0.0:
			_mark(Biomes.SEATED, pos, 100.0, 0.0, Color(Color.WHITE, seated))
	for p in world.food:
		_mark(fruit_marks[p], Snake.center(p), 100 + 4*sin(3*time))
	for p in world.keys:
		_mark(KEY, Snake.center(p) + Vector2(0, 4*sin(3*time)))
	if not world.classic:
		var exit_mark: int = EXIT_MARKS[world.level.get("exit_dir", Vector2i.RIGHT)] if world.exit_open() else LOCK
		_mark(exit_mark, Snake.center(world.exit_cell))
	Snake.paint(self, world, previous, t, eye_state(), biome)
	if world.enemy.x >= 0:
		var patrol: Array = world.level.patrol
		var heading: Vector2i = patrol[(world.tick+1) % patrol.size()] - world.enemy
		var pos := Snake.center(previous.enemy).lerp(Snake.center(world.enemy), t)
		_mark(PATROL, pos)
		_mark(PATROL_ARROW, pos, 100, Vector2(heading).angle())
	for fx in effects:
		if fx.type == "spikes" and snapshot.trap_phase != "active":
			continue
		_effect(fx.type, fx.pos, (clock - fx.start) / 0.65)
	if world.status == "lost" and t >= contact_fraction:
		var hit := impact_position()
		draw_circle(hit, 43, DANGER, false, 7, true)
		for sign_y in [-1, 1]:
			var d := Vector2(14, sign_y*14)
			draw_line(hit - d, hit + d, DANGER, 7, true)


func _effect(kind: String, pos: Vector2, phase: float):
	var tint := MINT
	match kind:
		"eat": tint = GOLDEN
		"key": tint = Biomes.KEY_COLOR
		"switch", "plate", "door": tint = LILAC
		"spikes", "loss", "collapse": tint = DANGER
		"portal": tint = Color("73dbff")
	var radius := 25 + 47 * phase
	if kind == "spikes":
		# Start outside the countdown dots so the red pulse cannot hide them.
		radius = 46 + 26 * phase
	elif kind == "win":
		radius = phase * Vector2(world.width, world.height).length() * 100
	draw_circle(pos, radius, Color(tint, 1.0-phase), false, 5, true)
	if kind in ["eat", "push", "loss", "win"]:
		for i in 8:
			var dest := pos + Vector2.from_angle(TAU*i/8 + phase) * (24 + 64 * phase)
			draw_circle(dest, 5 * (1-phase), tint)
	if kind == "shield":
		for p in world.traps:
			_pulse(pos, Snake.center(p), phase, tint)
	elif kind == "key":
		_pulse(pos, Snake.center(world.exit_cell), phase, tint)
	elif kind in ["switch", "plate"]:
		for p in world.doors:
			_pulse(pos, Snake.center(p), phase, tint)


func _pulse(a: Vector2, b: Vector2, phase: float, tint: Color):
	draw_dashed_line(a, b, Color(tint, 0.4*(1-phase)), 3, 12)
	draw_circle(a.lerp(b, phase), 8, tint)
