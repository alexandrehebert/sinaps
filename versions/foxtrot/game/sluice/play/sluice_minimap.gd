extends Control
## Screen-space overview of the board and the snake's ground path.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Glass := preload("res://game/sluice/play/hud_glass.gd")
const PADDING := 8.0
const CORNER_RADIUS := 9
const SAMPLE_SPACING := Session.CELL_SIZE / 4.0
const FOOD_COLOR := Color("#ffa3b7")
const KEY_COLOR := Color("#ffe08c")
const BLUE_PORTAL := Color("#8bd5ff")
const AMBER_PORTAL := Color("#ffac72")
const CLOSED_EXIT := Color("#ffd4ad")
const OPEN_EXIT := Color("#c5f49a")
const PLATE_COLOR := Color("#d0bcff")

var _session: Session
var _floor_spans: Array[Rect2] = []
var _world_size := Vector2.ZERO
var _map_scale := 1.0
var _camera_rect := Rect2()
@onready var _backing := Glass.new()
var _shadow: Color
var _floor: Color
var _visible_floor: Color
var _trail: Color
var _trail_rim: Color
var _head: Color


func _ready() -> void:
	add_child(_backing)


func setup(session: Session, body: Color, bandana: Color) -> void:
	_session = session
	_trail = body
	_head = bandana
	_world_size = Vector2(session.board_size) * Session.CELL_SIZE
	_floor_spans.clear()
	# Cache horizontal runs so drawing a solid floor needs one rectangle per row.
	for y in session.board_size.y:
		var start := -1
		for x in session.board_size.x + 1:
			if x < session.board_size.x and session.is_walkable(Vector2i(x, y)):
				if start < 0:
					start = x
			elif start >= 0:
				_floor_spans.append(Rect2(start, y, x - start, 1))
				start = -1


func set_palette(light: Color, shadow: Color) -> void:
	_shadow = Color("#24150f")
	_floor = Color(Color("#b18a69").lerp(shadow, 0.18), 0.22)
	_visible_floor = Color(Color("#ffe5bd").lerp(light, 0.12), 0.25)
	_trail_rim = Color("#ffebce")
	queue_redraw()


func fit(max_map_size: Vector2) -> void:
	_map_scale = minf(max_map_size.x / _world_size.x, max_map_size.y / _world_size.y)
	size = _world_size * _map_scale + Vector2.ONE * (2.0 * PADDING)
	_backing.fit(Rect2(Vector2.ZERO, size), CORNER_RADIUS)
	queue_redraw()


func set_camera_rect(board_view: Rect2) -> void:
	# The game redraws the camera and the trail together when it submits a pose.
	_camera_rect = board_view.intersection(Rect2(Vector2.ZERO, _world_size))


func _draw() -> void:
	if _session == null:
		return
	var cell_size := Session.CELL_SIZE * _map_scale
	var camera := Rect2(_map_point(_camera_rect.position), _camera_rect.size * _map_scale)
	var show_camera := _camera_rect.has_area() and not _camera_rect.size.is_equal_approx(_world_size)
	for span in _floor_spans:
		var terrain := _terrain_rect(span, cell_size)
		draw_rect(terrain, _floor)
		if show_camera:
			var visible_terrain := terrain.intersection(camera)
			if visible_terrain.has_area():
				draw_rect(visible_terrain, _visible_floor)

	_draw_objectives(cell_size)
	var width := maxf(3.2, cell_size * 0.57)
	var head_station := _session.head_station()
	for path in _trail_paths(_session.tail_station(), head_station):
		_draw_trail(path, _trail_rim, width + 2.2)
		_draw_trail(path, _trail, width)
	var head := _map_point(_session.point_at(head_station))
	draw_circle(head, width * 0.76 + 1.15, _shadow, true, -1.0, true)
	draw_circle(head, width * 0.76, _head, true, -1.0, true)


func _draw_objectives(cell_size: float) -> void:
	var radius := clampf(cell_size * 0.36, 3.25, 5.0)
	if _session.upright_portals:
		_draw_portal_pair(_session.blue_pool, _session.amber_pool, radius)
	if _session.has_floor_vortices:
		_draw_portal_pair(_session.blue_vortex, _session.amber_vortex, radius)
	for cell: Vector2i in _food_cells():
		var center := _cell_point(cell)
		var diamond := PackedVector2Array([center + Vector2.UP * radius, center + Vector2.RIGHT * radius,
			center + Vector2.DOWN * radius, center + Vector2.LEFT * radius])
		diamond.append(diamond[0])
		draw_polyline(diamond, _shadow, 2.0, true)
		diamond.resize(4)
		draw_colored_polygon(diamond, FOOD_COLOR)
	for cell in _session.pressure_plates:
		var extent := Vector2.ONE * radius
		var square := Rect2(_cell_point(cell) - extent, extent * 2.0)
		draw_rect(square, _shadow, false, 3.0)
		draw_rect(square, OPEN_EXIT if _session.is_pressure_plate_pressed(cell) else PLATE_COLOR, false, 1.5)
	if _session.has_ground_key():
		_draw_key(_cell_point(_session.key_cell), radius)
	if _session.door_cell != Session.NO_FRUIT:
		_draw_exit(radius)


func _food_cells() -> Array:
	if _session.uses_placed_food():
		return _session.placed_forage.keys()
	if _session.allows_forage(_session.fruit):
		return [_session.fruit]
	return []


func _draw_portal_pair(blue: Vector2i, amber: Vector2i, radius: float) -> void:
	_draw_ring(_cell_point(blue), radius, BLUE_PORTAL)
	_draw_ring(_cell_point(amber), radius, AMBER_PORTAL)


func _draw_ring(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center, radius + 1.25, _shadow, true, -1.0, true)
	draw_circle(center, radius, color, false, 1.5, true)


func _draw_key(center: Vector2, radius: float) -> void:
	var bow := center + Vector2.LEFT * radius * 0.5
	var tooth := center + Vector2.RIGHT * radius
	var shaft := PackedVector2Array([center, tooth, tooth + Vector2.DOWN * radius * 0.65])
	_draw_marker_line(shaft, KEY_COLOR)
	_draw_ring(bow, radius * 0.58, KEY_COLOR)


func _draw_exit(radius: float) -> void:
	var center := _cell_point(_session.door_cell)
	# Intro doors sit just beyond the north edge of the playable cells.
	center.y = maxf(center.y, radius + 2.0)
	var gate := PackedVector2Array([
		center + Vector2(-radius, radius), center + Vector2(-radius, 0),
		center + Vector2(0, -radius), center + Vector2(radius, 0), center + Vector2(radius, radius),
	])
	if not _session.door_open:
		gate.append(gate[0])
	_draw_marker_line(gate, OPEN_EXIT if _session.door_open else CLOSED_EXIT)


func _draw_marker_line(points: PackedVector2Array, color: Color) -> void:
	draw_polyline(points, _shadow, 3.0, true)
	draw_polyline(points, color, 1.5, true)


func _cell_point(cell: Vector2i) -> Vector2:
	return _map_point(Session.cell_center(cell))


func _draw_trail(path: PackedVector2Array, color: Color, width: float) -> void:
	if path.size() > 1:
		draw_polyline(path, color, width, true)
		draw_circle(path[-1], width * 0.5, color, true, -1.0, true)
	draw_circle(path[0], width * 0.5, color, true, -1.0, true)


func _terrain_rect(span: Rect2, cell_size: float) -> Rect2:
	return Rect2(Vector2.ONE * PADDING + span.position * cell_size, span.size * cell_size)


func _map_point(world_point: Vector2) -> Vector2:
	return Vector2.ONE * PADDING + world_point * _map_scale


func _trail_paths(tail: float, head: float) -> Array[PackedVector2Array]:
	var path := PackedVector2Array([_map_point(_session.point_at(tail))])
	var paths: Array[PackedVector2Array] = []
	var count := ceili((head - tail) / SAMPLE_SPACING)
	var previous := tail
	for index in range(1, count + 1):
		var station := lerpf(tail, head, float(index) / count)
		if _session.portal_break_between(previous, station):
			paths.append(path)
			path = PackedVector2Array()
		path.append(_map_point(_session.point_at(station)))
		previous = station
	paths.append(path)
	return paths
