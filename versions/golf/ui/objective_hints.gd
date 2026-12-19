extends Node2D
## Choose goals independently of the camera and the recorded solution.
const Marker = preload("res://ui/exit_hint.gd")
const Layout = preload("res://simulation/layout.gd")
var board
var goals := {}
var groups := []
var _world
var _biome_id := ""
var _tick := -1
var _exit_side := {}
var _cooled := 0
var _occupied := {}
var _view := Vector2.ZERO
var _camera := Transform2D.IDENTITY

# Once the head crosses a gate, releasing a plate behind it must not
# send the player back. Cache the area connected to the exit with gates shut.
func _exit_region(w) -> Dictionary:
	var region := {}
	if w.doors.is_empty():
		return region
	var bounds := Rect2i(0,0,w.width,w.height)
	var pending := [w.exit_cell]
	while not pending.is_empty():
		var cell: Vector2i = pending.pop_back()
		if region.has(cell) or not bounds.has_point(cell) or w.walls.has(cell) or w.lava.has(cell) or w.handles.has(cell) or w.emitters.has(cell):
			continue
		region[cell] = true
		if w.doors.has(cell):
			continue
		for offset in Layout.CARDINAL:
			pending.append(cell + offset)
		if w.portals.has(cell):
			pending.append(w.portals[cell])
	return region

func _select(w) -> void:
	goals.clear()
	_occupied.clear()
	if w.status != "playing":
		return
	for cell in w.keys:
		goals[cell] = "key"
	var growth: bool = w.level.get("growth_food",false) and not _exit_side.has(w.body.front())
	if w.classic or growth or w.level.get("require_food",false):
		for cell in w.food:
			goals[cell] = "fruit"
	if not _exit_side.has(w.body.front()) and not w.door_open:
		for cell in w.handles.values():
			if not w.notches.has(cell):
				goals[cell] = "lever"
		if w.remaining == 0:
			for cell in w.timer_pads:
				goals[cell] = "timer"
		for cell in w.switches:
			if not w.pressed(cell):
				goals[cell] = "switch"
		if not growth or w.food.is_empty():
			for cell in w.plates:
				if not w.pressed(cell):
					goals[cell] = "plate"
	if not w.classic and goals.is_empty() and w.exit_open():
		goals[w.exit_cell] = "exit"
	# Reserve gameplay cells, including both ends of moving objects.
	for items in [w.berries,w.ice,w.flows,w.timer_pads,w.beam,w.emitters,w.handles,w.notches,w.vents,
			w.arrows,w.bridges,w.collapsed,w.keys,w.food,w.switches,w.plates,w.doors,w.boulders,w.traps,w.portals,board.previous.rocks]:
		_occupied.merge(items)
	for cell in w.handles.values():
		_occupied[cell] = true
	for source in w.lanes:
		_occupied[source + Vector2i.DOWN*w.rock_row(source,w.tick)] = true
	for cell in w.body:
		_occupied[cell] = true
	_occupied[w.exit_cell] = true
	_occupied[board.previous.tail] = true
	if w.enemy.x >= 0:
		_occupied[w.enemy] = true
		_occupied[board.previous.enemy] = true

func sync(view: Vector2) -> void:
	var w = board.world
	if w != _world or _biome_id != board.biome_id or _cooled != w.basalt.size():
		_cooled = w.basalt.size()
		_biome_id = board.biome_id
		_world = w
		_tick = -1
		_exit_side = _exit_region(w)
	if _tick != w.tick:
		_tick = w.tick
		_select(w)
	elif _camera == board.transform and _view == view:
		return
	_camera = board.transform
	_view = view
	var unit: float = board.scale.x
	groups.clear()
	var edges := {}
	for cell in goals:
		var target: Vector2 = _camera * (Vector2(cell) + Vector2(.5,.5))
		var delta := target - target.clamp(Vector2.ZERO,view)
		if delta == Vector2.ZERO:
			continue
		var edge := Vector2(signf(delta.x),0) if absf(delta.x) >= absf(delta.y) else Vector2(0,signf(delta.y))
		if not edges.has(edge):
			edges[edge] = {}
		var kind: String = goals[cell]
		var bins: Dictionary = edges[edge]
		if not bins.has(kind):
			if bins.size() >= 2:
				continue
			bins[kind] = {"kind":kind,"edge":edge,"cell":cell,"sum":Vector2.ZERO,"count":0,"fade":0.0}
		var group: Dictionary = bins[kind]
		group.sum += target
		group.count += 1
		group.fade = maxf(group.fade,smoothstep(0.0,unit*.48,delta.length()))
	for bins in edges.values():
		for group in bins.values():
			group.target = group.sum / group.count
			var point := _place(group,unit)
			if point == Vector2.INF:
				continue
			group.point = point
			if get_child_count() == groups.size():
				add_child(Marker.new())
			get_child(groups.size()).display(board,group,unit)
			groups.append(group)
	for i in range(groups.size(),get_child_count()):
		get_child(i).hide()
	visible = not groups.is_empty()

func _place(group: Dictionary, unit: float) -> Vector2:
	var inset := Vector2.ONE * unit * .5632
	var anchor: Vector2 = group.target.clamp(inset,_view-inset)
	var tangent: Vector2 = group.edge.orthogonal()
	# Try the exact row/column first, then nearby clear slots on the same edge.
	for depth in [0.0,unit*.5,unit,unit*1.5]:
		for i in 41:
			var offset := ceilf(i*.5) * unit*.5 * (1 if i%2 else -1)
			var point: Vector2 = anchor + tangent * offset - Vector2(group.edge) * depth
			if point != point.clamp(inset,_view-inset):
				continue
			if groups.any(func(other): return point.distance_to(other.point) < unit):
				continue
			var center := (point-_camera.origin)/unit - Vector2(.5,.5)
			var clear := true
			for cell in _occupied:
				if cell != group.cell and center.distance_squared_to(Vector2(cell)) < .83*.83:
					clear = false
					break
			if clear:
				return point
	return Vector2.INF
