extends Node2D
## The parent positions this board in cells. The drawing plane matches the
## populated vector designs, including the 100-unit square of each glyph.

const Motion = preload("res://presentation/motion.gd")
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
var colorblind := false
var clock := 0.0
var effects: Array[Dictionary] = []
var pending_win := false
var dive := 0.0
var pickup := -1
var collected := false
var pending_contact := false
var contact_fraction := 1.0
var contact_point := Vector2.ZERO
var boxes := {}
var biome_id := "default"
var biome: Dictionary = Biomes.DATA.default
var wall_texture: Texture2D
var fruit_marks := {}
var _next_fruit := {}
var extended := false
var terrain := Node2D.new()
var pools := Sprite2D.new()
var _cooled := 0
var molten := ShaderMaterial.new()


func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(terrain)
	terrain.show_behind_parent = true
	terrain.draw.connect(_draw_terrain)
	molten.shader = preload("res://presentation/molten.gdshader")
	pools.material = molten
	pools.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pools.centered = false
	pools.position = -Vector2.ONE
	pools.show_behind_parent = true
	add_child(pools)


func _build_pools(state) -> void:
	_cooled = state.basalt.size()
	pools.visible = not state.lava.is_empty()
	if not pools.visible:
		pools.texture = null
		return
	# Pad the mask with one dry cell so border lookups never wrap or clamp to lava.
	var mask := Image.create(state.width + 2, state.height + 2, false, Image.FORMAT_R8)
	mask.fill(Color.BLACK)
	for cell in state.lava:
		mask.set_pixelv(cell + Vector2i.ONE, Color.WHITE)
	pools.texture = ImageTexture.create_from_image(mask)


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


func sync(state, fraction: float, low_motion: bool, classic_biome := "default", delta := 0.0):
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
		dive = 0.0
		world = state
		_build_pools(state)
		pending_contact = false
		contact_fraction = 1.0
		pending_win = false
		effects.clear()
		clock = 0
	if reduced:
		dive = 0.0
		pickup = -1
		pending_contact = false
		effects.clear()
		pending_win = false
	if fresh or state.tick != snapshot.tick:
		collected = false
		# Capture the consumed sprite before Classic assigns the next fruit.
		pickup = -1
		if not fresh and not reduced:
			for event in state.events:
				if event.type == "eat":
					pickup = fruit_marks.get(event.cell,Biomes.SHRINK)
				elif event.type == "key":
					pickup = KEY
		if state.classic and not fresh and state.events.any(func(e): return e.type == "eat"):
			_assign_fruit(state)
		var body: Array = state.body
		previous = snapshot
		snapshot = {
			"tick": state.tick, "trap_phase": state.trap_phase(), "head": body.front(), "dir": state.dir, "tail": body.back(),
			"tail_mouth": state.breaks.get(body.size() - 2), "enemy": state.enemy,
			"handles": state.handles.duplicate(), "body": body.duplicate(), "breaks": state.breaks,
			"rocks": state.boulders.duplicate(), "open": state.door_open,
			"pressed": state.plates.keys().filter(state.pressed),
			"latched": state.switches.keys().filter(state.pressed),
		}
		if fresh or previous.tick + 1 != state.tick:
			previous = snapshot
		if body.size() < previous.body.size():
			previous.tail = previous.body[body.size()-1]
			previous.tail_mouth = previous.breaks.get(body.size()-2)
		if state.status == "lost":
			_set_contact()
		if not fresh and not reduced:
			for e in state.events:
				if e.type == "push" and state.cooling == e.cell:
					continue
				if e.type == "loss":
					pending_contact = true
					continue
				if e.type == "win":
					pending_win = true
					continue
				if e.type in ["key","eat"]:
					continue
				effects.append({"type": e.type, "pos": Snake.center(e.cell), "start": clock})
	t = clampf(fraction, 0, contact_fraction)
	if pickup >= 0 and not collected and t >= .45:
		collected = true
		effects.append({"type":"key" if pickup == KEY else "eat","pos":Snake.center(snapshot.head),"start":clock})
	# Keep the molten surface under the moving stone until it lands.
	if state.basalt.size() != _cooled and (reduced or t >= .65 or state.cooling == state.ABSENT):
		_build_pools(state)
	if pending_contact and t >= contact_fraction:
		effects.append({"type":"loss", "pos":contact_point, "start":clock})
		pending_contact = false
	if pending_win and t == 1.0:
		effects.append({"type":"win", "pos":Snake.center(state.body.front()), "start":clock})
		pending_win = false
	if not reduced:
		clock += delta
	if pools.visible:
		molten.set_shader_parameter("seconds", 0.0 if reduced else clock)
	while not effects.is_empty() and clock - effects.front().start >= Motion.EFFECT:
		effects.pop_front()
	queue_redraw()


func _set_contact() -> void:
	# All losses stop at the start of the fatal step unless the actors
	# still need to move towards each other. Never force a completed step.
	contact_fraction = 1.0 if world.reason in ["Rockfall","Eruption","Electric barrier"] else 0.0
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
	if world.level.get("vertical_gate", false):
		return Vector2.DOWN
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
	if not extended:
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
	const count := 6
	for i in count:
		var turn := angle + TAU * i / count
		var offset := Vector2.UP.rotated(turn) * (24.0 * opening)
		_mark(biome.blades[index], pos + offset, 100.0 - 74.0 * opening, turn)
	# Keep the aperture clear while the snake passes through.
	if colorblind and world.portals.size() > 2:
		var dots := 1 if index < 2 else 2
		for i in dots:
			var center := pos + Vector2((i - (dots - 1) * .5) * 23, -42)
			draw_circle(center, 11, Color("141326"), true, -1, true)
			draw_circle(center, 7, Color.WHITE, true, -1, true)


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
	var from_plate: bool = not world.slide.is_empty() and world.plates.has(world.slide.front())
	var leaving := 1.0 - smoothstep(0.0, 0.25, t) if from_plate else 0.0
	var arriving := smoothstep(0.75, 1.0, t) if on_plate else 0.0
	return maxf(leaving, arriving)


func blink_amount(time: float) -> float:
	if reduced:
		return 0.0
	return Motion.blink(time,4.8,4.67)


func eye_state() -> Snake.Eyes:
	if world.status == "lost" and t >= contact_fraction:
		return Snake.Eyes.CROSSED
	if blink_amount(clock) > 0.0:
		return Snake.Eyes.BLINK
	return Snake.Eyes.OPEN


func _check_mark(pos: Vector2, radius: float) -> void:
	draw_circle(pos, radius, INK, true, -1, true)
	draw_arc(pos, radius - 2, 0, TAU, 28, Color.WHITE, 4, true)
	var tick := PackedVector2Array([pos + Vector2(-.5, 0) * radius,
		pos + Vector2(-.13, .36) * radius, pos + Vector2(.53, -.36) * radius])
	draw_polyline(tick, Color.WHITE, radius * .28, true)


func _warning_sign(pos: Vector2) -> void:
	# Leave the countdown above the triangle visible.
	var corners := PackedVector2Array([pos + Vector2(0,-29), pos + Vector2(33,26), pos + Vector2(-33,26)])
	draw_colored_polygon(corners, Color.WHITE)
	corners.append(corners[0])
	draw_polyline(corners, INK, 5, true)
	draw_line(pos + Vector2(0,-8), pos + Vector2(0,7), INK, 7, true)
	draw_circle(pos + Vector2(0,15), 3.8, INK, true, -1, true)


func _target_ring(pos: Vector2) -> void:
	for i in 8:
		var start := TAU * i / 8
		draw_arc(pos, 33, start, start + .52, 6, INK, 14, true)
		draw_arc(pos, 33, start, start + .52, 6, Color.WHITE, 8, true)


func _countdown(cell: Vector2i, moves: int, color: Color, timed := false) -> void:
	var pos := Snake.center(cell)
	var urgent := colorblind and timed and moves <= 2
	draw_circle(pos, 32, INK, true, -1, true)
	draw_arc(pos, 30, 0, TAU, 28, color, 5, true)
	if urgent:
		draw_string_outline(ThemeDB.fallback_font, pos + Vector2(-40,17), str(moves), HORIZONTAL_ALIGNMENT_CENTER, 80, 48, 2, Color.WHITE)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-40,17 if urgent else 15), str(moves),
		HORIZONTAL_ALIGNMENT_CENTER, 80, 48 if urgent else 41, Color.WHITE if urgent else color)


func _stone_position() -> Vector2:
	var path: Array = world.slide
	var phase := t * (path.size()-1)
	# A push resolves in one move. Spend less of that move on each water tile.
	for i in range(1,path.size()):
		var duration: float = 1.0 / world.FLOW_SPEED if world.flows.has(path[i]) else 1.0
		if phase < duration:
			return Snake.center(path[i-1]).lerp(Snake.center(path[i]),phase/duration)
		phase -= duration
	return Snake.center(path.back())


# A stream spans a whole straight run. Its particles enter and leave at
# zero opacity, including on single tiles and either side of a bend.
static func flow_alpha(distance: float, span: float) -> float:
	return smoothstep(5.0, 24.0, minf(distance, span-distance))


func _current_stream(cell: Vector2i, time: float) -> void:
	var direction: Vector2i = world.flows[cell]
	if world.flows.get(cell-direction) == direction:
		return
	var count := 1
	while world.flows.get(cell+direction*count) == direction:
		count += 1
	var span := 100.0 * count
	var axis := Vector2(direction)
	var start := Snake.center(cell) - axis * 50.0
	var seed := cell.x * 37 + cell.y * 61
	for side in [1, -1]:
		var lead: bool = side == 1
		var spacing := 103.0 if lead else 137.0
		var speed := spacing/(2.0 if lead else 3.2)
		var lane: Vector2 = start + axis.orthogonal() * (33.0 * side)
		var distance := fposmod(time*speed + seed*side, spacing)
		while distance < span:
			var alpha := flow_alpha(distance,span) * (1.0 if lead else .65)
			draw_circle(lane + axis*distance, 4.0 if lead else 2.8, Color(MINT,alpha), true, -1, true)
			distance += spacing


func _devices(time: float) -> void:
	for cell in world.basalt:
		var arriving: bool = not reduced and world.cooling == cell
		var amount := smoothstep(.5,.8,t) if arriving else 1.0
		_mark(Biomes.CROSSING, Snake.center(cell),100,Vector2(world.basalt[cell]).angle(),Color(Color.WHITE,amount))
	if not reduced and world.cooling != world.ABSENT and t < 1:
		_mark(ROCK, _stone_position(), 100 * (1.0 - smoothstep(.55,1.0,t)))
	for p in world.ice:
		_mark(Biomes.FROST, Snake.center(p))
	for p in world.flows:
		var flow := Vector2(world.flows[p])
		_mark(Biomes.FLOW, Snake.center(p), 100, flow.angle())
	if not reduced:
		for p in world.flows:
			_current_stream(p,time)
	for p in world.berries:
		_mark(Biomes.SHRINK, Snake.center(p), 100 + 4*sin(TAU*time/Motion.FLOAT))
	for p in world.timer_pads:
		_mark(Biomes.TIMER, Snake.center(p))
	for p in world.emitters:
		var pos := Snake.center(p)
		_mark(Biomes.EMITTER, pos, 100, Vector2(world.emitters[p]).angle())
		if world.level.get("pulse",false) and not world.switched:
			for i in 4 - world.tick % 4:
				var dot := pos + Vector2(i*16-24,-37)
				var active: bool = world.tick % 8 < 4
				if colorblind:
					draw_circle(dot, 8, INK, true, -1, true)
					draw_circle(dot, 6, Color.WHITE, true, -1, true)
					if not active:
						draw_circle(dot, 3.5, INK, true, -1, true)
				else:
					draw_circle(dot, 6, DANGER if active else MINT)
	for p in world.beam:
		var pos := Snake.center(p)
		var half := Vector2(world.beam[p]) * 50
		draw_line(pos-half,pos+half,Color(DANGER,.3),32)
		draw_line(pos-half,pos+half,DANGER,14)
		draw_line(pos-half,pos+half,Color.WHITE,5)
	for p in world.vents:
		var pos := Snake.center(p)
		_mark(Biomes.VENT, pos)
		if world.erupting():
			_mark(Biomes.MAGMA, pos, 94)
		else:
			var moves: int = 6 - world.tick % 8
			for i in moves:
				draw_circle(pos + Vector2((i-(moves-1)*.5)*14,-37), 5, DANGER if moves <= 2 else GOLDEN)
			if colorblind and moves <= 2:
				_warning_sign(pos + Vector2(0,5))
	for p in world.notches:
		if not colorblind:
			_mark(Biomes.NOTCH, Snake.center(p))
		elif not world.handles.values().has(p):
			_target_ring(Snake.center(p))
	for pivot in world.handles:
		var pos := Snake.center(pivot)
		var arm := Vector2(world.handles[pivot] - pivot)
		if not reduced:
			arm = Vector2(previous.handles[pivot] - pivot).slerp(arm,smoothstep(.04,.84,t))
		var end := pos + arm * 100
		draw_line(pos, end, INK, 29, true)
		draw_line(pos, end, GOLDEN, 14, true)
		_mark(Biomes.WHEEL, pos)
		_mark(Biomes.KNOB, end)
		if world.notches.has(world.handles[pivot]):
			if not colorblind:
				draw_arc(end,36,0,TAU,32,MINT,7,true)
			elif reduced or t >= .75 or previous.handles[pivot] == world.handles[pivot]:
				_check_mark(end, 30)
			else:
				_target_ring(Snake.center(world.handles[pivot]))
	for source in world.lanes:
		var center := Snake.center(source)
		for y in world.height:
			var pos: Vector2 = center + Vector2.DOWN * y * 100
			draw_rect(Rect2(pos-Vector2(42,50),Vector2(84,100)),Color(DANGER,.13))
			if colorblind:
				for side in [-1, 1]:
					var edge := pos + Vector2(side * 42, 0)
					draw_line(edge - Vector2(0,50), edge + Vector2(0,50), INK, 9)
					for y_offset in [-36, -3, 30]:
						var stripe := edge + Vector2(0, y_offset)
						draw_line(stripe - Vector2(0,8), stripe + Vector2(0,8), Color.WHITE, 6)
			draw_polyline(PackedVector2Array([pos+Vector2(-23,-10),pos+Vector2(0,7),pos+Vector2(23,-10)]),Color(DANGER,.65),8,true)


func rock_marker() -> Vector2i:
	for source in world.lanes:
		var row: int = world.rock_row(source,world.tick)
		if row >= 0 and row < world.height:
			return source + Vector2i.DOWN * row
	return world.lanes.keys().front()


func _rockfalls() -> void:
	for source in world.lanes:
		var row: int = world.rock_row(source,world.tick)
		var y := float(row)
		if not reduced and world.tick > 0:
			y -= 1.0 - t
		if row < 0:
			_countdown(source, -row, DANGER)
		elif y < world.height:
			var alpha := smoothstep(-1.0,0.0,y) * (1.0-smoothstep(world.height-1.0,world.height,y))
			if y < -.5:
				_countdown(source, 1, DANGER)
			_mark(Biomes.ROLLER, Snake.center(source)+Vector2.DOWN*y*100, 100, y*1.8, Color(Color.WHITE,alpha))


func _pickup() -> float:
	if pickup < 0 or reduced:
		return 0.0
	var pull := smoothstep(.08,.58,t)
	if pull < 1:
		var pos := Snake.center(snapshot.head).lerp(Snake.center(previous.head),pull*.22)
		var tilt := -.48*pull if pickup == KEY else .24*pull
		var bob := 4*sin(TAU*clock/Motion.FLOAT)
		if pickup == KEY:
			pos.y += bob*(1-pull)
		var extent := 100.0 if pickup == KEY else 100.0+bob
		_mark(pickup,pos,extent*(1.0-pull)+12*sin(PI*pull),tilt)
	if pickup == KEY or world.status == "lost":
		return 0.0
	return smoothstep(.32,.61,t)*(1.0-smoothstep(.61,1.0,t))


func _gate(pos: Vector2, axis: Vector2, open: float, pending: bool) -> void:
	var vertical := axis == Vector2.DOWN
	var glyph := GATE_VERTICAL if vertical else GATE
	if open <= 0:
		_mark(glyph,pos)
		return
	for side in [-1,1]:
		var rail: Vector2 = pos + axis.orthogonal() * (42 * side)
		draw_line(rail-axis*36*open,rail+axis*36*open,GOLDEN if pending else MINT,Biomes.RIM,true)
		if open >= 1:
			continue
		# Slide each half under the frame, clipping to its original tile.
		var across := axis.orthogonal().abs()
		var size := axis.abs()*100 + across*50*(1-open)
		var src := _region(glyph)
		var shift: Vector2 = across*(50*open*side)
		var corner := pos-Vector2.ONE*50
		if side > 0:
			corner += across*(100-size.dot(across))
		src.position += corner-pos+Vector2.ONE*50-shift
		src.size = size
		draw_texture_rect_region(Marks,Rect2(corner,size),src)


func _draw():
	if not world:
		return
	draw_set_transform(Vector2.ZERO, 0, UNIT)
	var time := 0.0 if reduced else clock
	_devices(time)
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
		var latched: bool = world.pressed(p)
		var press := 1.0 if latched else 0.0
		if latched and not reduced and p not in previous.latched:
			press = smoothstep(.12,.68,t)
		if press < 1:
			_mark(SWITCH,Snake.center(p),100-14*press)
		if press > 0:
			_mark(LATCHED,Snake.center(p),86+14*press,0,Color(Color.WHITE,press))
		if colorblind and press >= .5:
			_check_mark(Snake.center(p) + Vector2(0,-3), 31)
	for p in world.doors:
		var pos := Snake.center(p)
		var pending: bool = not world.door_open and world.body.has(p)
		var open: float = 1.0 if world.door_open or pending else 0.0
		if not reduced and world.door_open != previous.open and not pending:
			open = lerpf(1 - open, open, smoothstep(.06, .82, t))
		_gate(pos,gate_axis(p),open,pending)
	for p in world.traps:
		var phase: String = world.trap_phase()
		var glyph: int = {"safe": SAFE, "warning": WARNING, "active": ACTIVE, "disabled": Biomes.DISABLED}[phase]
		_mark(glyph, Snake.center(p))
		if colorblind and phase == "warning":
			_warning_sign(Snake.center(p) + Vector2(0,6))
		var color: Color = {"safe": MINT, "warning": GOLDEN, "active": DANGER, "disabled": MINT}[phase]
		var remaining: int = world.trap_countdown()
		for i in remaining:
			var offset := Vector2(16 * i - 8 * (remaining - 1), -34)
			draw_circle(Snake.center(p) + offset, 5, color, true, -1, true)
	for p in world.boulders:
		var pos := Snake.center(p)
		if not reduced and not previous.rocks.has(p) and world.slide.size() >= 2:
			pos = _stone_position()
		var seated := seated_fraction(p)
		if seated < 1.0:
			_mark(ROCK, pos, 100.0, 0.0, Color(Color.WHITE, 1.0 - seated))
		if seated > 0.0:
			_mark(Biomes.SEATED, pos, 100.0, 0.0, Color(Color.WHITE, seated))
	for p in world.food:
		_mark(fruit_marks[p], Snake.center(p), 100 + 4*sin(TAU*time/Motion.FLOAT))
	for p in world.keys:
		_mark(KEY, Snake.center(p) + Vector2(0, 4*sin(TAU*time/Motion.FLOAT)))
	if not world.classic:
		var exit_mark: int = EXIT_MARKS[world.level.get("exit_dir", Vector2i.RIGHT)] if world.exit_open() else LOCK
		var exit_pos := Snake.center(world.exit_cell)
		if pickup == KEY and world.exit_open() and t < .94:
			var unlock := smoothstep(.45,.94,t)
			_mark(LOCK,exit_pos,100*(1-unlock),-.38*unlock)
			if unlock > 0:
				_mark(exit_mark,exit_pos,100*unlock)
		else:
			_mark(exit_mark,exit_pos)
		if dive > 0 and dive < 1:
			draw_circle(exit_pos,42*sin(PI*dive),Color(biome.snake,.36),true,-1,true)
			draw_arc(exit_pos,44+10*sin(PI*dive),0,TAU,48,Color(biome.snake,sin(PI*dive)),5,true)
	var swallow := _pickup()
	Snake.paint(self, world, previous, t, eye_state(), biome, blink_amount(clock),swallow,dive)
	# A tail or seated stone covers the plate, so mark its exposed corner last.
	if colorblind:
		for p in world.plates:
			if plate_depth(p) > .5:
				_check_mark(Snake.center(p) + Vector2(29,-29), 20)
	_rockfalls()
	if world.remaining > 0:
		for p in world.doors:
			# The pad already shows the time. Reveal the second count as the panels part.
			if not world.body.has(p) and world.door_open and (reduced or previous.open or t >= .44):
				_countdown(p,world.remaining,DANGER if world.remaining <= 2 else MINT,true)
		for p in world.timer_pads:
			if not world.body.has(p):
				_countdown(p,world.remaining,GOLDEN,true)
	if world.enemy.x >= 0:
		var patrol: Array = world.level.patrol
		var heading: Vector2i = patrol[(world.tick+1) % patrol.size()] - world.enemy
		var pos := Snake.center(previous.enemy).lerp(Snake.center(world.enemy), t)
		_mark(PATROL, pos)
		_mark(PATROL_ARROW, pos, 100, Vector2(heading).angle())
	for fx in effects:
		if fx.type == "spikes" and snapshot.trap_phase != "active":
			continue
		var lifetime := Motion.RESULT if fx.type in ["loss","win"] else Motion.EFFECT
		var phase: float = (clock-fx.start)/lifetime
		if phase < 1.0:
			_effect(fx.type,fx.pos,phase)
	if world.status == "lost" and t >= contact_fraction:
		var hit := impact_position()
		draw_circle(hit, 43, INK, false, 12, true)
		draw_circle(hit, 43, DANGER, false, 7, true)
		for sign_y in [-1, 1]:
			var d := Vector2(14, sign_y*14)
			draw_line(hit - d, hit + d, INK, 12, true)
			draw_line(hit - d, hit + d, DANGER, 7, true)


func _effect(kind: String, pos: Vector2, phase: float):
	if kind == "loss":
		# Brackets converge on the precise contact, including tail impacts.
		var ease := Motion.settle(phase*2.0)
		for i in 4:
			var dir := Vector2.from_angle(PI*.25+i*PI*.5)
			var tip := pos+dir*lerpf(93,52,ease)
			var arm := dir.orthogonal()*11
			var color := Color(DANGER,1.0-smoothstep(.48,1.0,phase))
			draw_polyline(PackedVector2Array([tip+dir*13-arm,tip,tip+dir*13+arm]),color,5,true)
		return
	if kind == "cool":
		# Float the steam above the crossing, leaving the next move visible.
		var u := smoothstep(.25,1.0,phase)
		if u > 0:
			for i in 3:
				var offset := Vector2((i-1)*(16+u*12),-u*68-12*(i%2))
				draw_circle(pos+offset, 9+u*16, Color(Color("ffecdd"),.72*(1-u)),true,-1,true)
			for i in 6:
				var spark := Vector2.from_angle(TAU*i/6.0+.3)*(24+u*43)
				draw_circle(pos+spark,5*(1-u),Color(GOLDEN,Motion.fade(u)),true,-1,true)
		return
	var tint := MINT
	match kind:
		"eat": tint = GOLDEN
		"key": tint = Biomes.KEY_COLOR
		"switch", "plate", "door": tint = LILAC
		"spikes", "collapse": tint = DANGER
		"portal": tint = Color("73dbff")
	var opacity := Motion.fade(phase)
	var travel := Motion.settle(phase)
	var radius := 25 + 47 * travel
	if kind == "spikes":
		# Start outside the countdown dots so the red pulse cannot hide them.
		radius = 46 + 26 * travel
	elif kind == "win":
		tint = biome.snake
		radius = 30+120*smoothstep(.12,.75,phase)
	draw_circle(pos, radius, Color(tint,opacity), false, 5, true)
	if kind in ["eat", "push", "key", "win"]:
		for i in 8:
			var dest := pos + Vector2.from_angle(TAU*i/8 + phase) * (24 + 64 * travel)
			draw_circle(dest,5*(1-phase),Color(tint,opacity),true,-1,true)
	if kind == "shield":
		for p in world.traps:
			_pulse(pos, Snake.center(p), phase, tint)
	elif kind == "key":
		_pulse(pos, Snake.center(world.exit_cell), phase, tint)
	elif kind in ["switch", "plate"]:
		for p in world.doors:
			_pulse(pos, Snake.center(p), phase, tint)


func _pulse(a: Vector2, b: Vector2, phase: float, tint: Color):
	draw_dashed_line(a, b, Color(tint,.4*Motion.fade(phase)), 3, 12)
	draw_circle(a.lerp(b,smoothstep(0,.88,phase)),8,Color(tint,1.0-smoothstep(.78,1.0,phase)),true,-1,true)
