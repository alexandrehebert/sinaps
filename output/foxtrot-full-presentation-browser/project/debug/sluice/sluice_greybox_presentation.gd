extends Node2D
## Development-only world presentation. The game retains input, HUD and session ownership.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const BACKGROUND := Color("#20252b")
const FLOOR := Color("#626970")
const GRID := Color("#818990")
const ALTAR := Color("#b4b8bb")
const FOOD := Color("#f0b858")
const SNAKE := Color("#81dfb1")
const HEAD := Color("#d0ffe5")
const KEY := Color("#ffe08c")
const BLUE := Color("#8bd5ff")
const AMBER := Color("#ffac72")
const PLATE := Color("#d0bcff")
const CLOSED := Color("#dc7777")
const OPEN := Color("#80dca0")
const SAMPLE_SPACING := 8.0

var game: Game
var enabled := false


func setup(target: Game) -> void:
	game = target
	z_index = 0
	set_enabled(true)


func set_enabled(value: bool) -> void:
	enabled = value
	visible = value
	game.set_world_art_enabled(not value)
	queue_redraw()


func _process(_delta: float) -> void:
	if enabled:
		queue_redraw()


func _draw() -> void:
	if game == null:
		return
	var session := game.session
	var origin := game._board.position
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), BACKGROUND)
	for y in session.board_size.y:
		for x in session.board_size.x:
			var cell := Vector2i(x, y)
			if session.is_walkable(cell):
				var rect := Rect2(origin + Vector2(cell) * Session.CELL_SIZE,
					Vector2.ONE * Session.CELL_SIZE)
				draw_rect(rect, FLOOR)
				draw_rect(rect, GRID, false, 1.0)
	for cell: Vector2i in session.forage_altars:
		draw_circle(origin + Session.cell_center(cell), 17.0, ALTAR)
	for cell: Vector2i in session.pressure_plates:
		var center := origin + Session.cell_center(cell)
		draw_rect(Rect2(center - Vector2.ONE * 17.0, Vector2.ONE * 34.0),
			OPEN if session.is_pressure_plate_pressed(cell) else PLATE)
	if session.has_floor_vortices:
		_draw_portal(origin + Session.cell_center(session.blue_vortex), BLUE, game._vortex_visuals.entry_aperture)
		_draw_portal(origin + Session.cell_center(session.amber_vortex), AMBER, game._vortex_visuals.exit_aperture)
	if session.upright_portals and session.has_portals:
		_draw_portal(origin + Session.cell_center(session.blue_pool), BLUE, 1.0)
		_draw_portal(origin + Session.cell_center(session.amber_pool), AMBER, 1.0)
	if session.uses_placed_food():
		for cell: Vector2i in session.placed_forage:
			draw_circle(origin + Session.cell_center(cell), 10.0, FOOD)
	elif session.allows_forage(session.fruit):
		draw_circle(origin + Session.cell_center(session.fruit), 10.0, FOOD)
	if session.has_ground_key():
		_draw_key(origin + Session.cell_center(session.key_cell))
	if session.door_cell != Session.NO_FRUIT:
		var exit_center := origin + Session.cell_center(session.door_cell)
		draw_rect(Rect2(exit_center - Vector2(26, 20), Vector2(52, 40)),
			OPEN if session.door_open or session.is_door_opening() else CLOSED)
	if session.phase != Session.Phase.WON:
		_draw_snake(session, origin)


func _draw_portal(center: Vector2, color: Color, aperture: float) -> void:
	draw_circle(center, 16.0 * aperture, Color(color, 0.35))
	draw_circle(center, 23.0, color, false, 5.0, true)


func _draw_key(center: Vector2) -> void:
	draw_circle(center + Vector2.LEFT * 7.0, 7.0, KEY, false, 4.0, true)
	draw_line(center, center + Vector2.RIGHT * 15.0, KEY, 4.0, true)
	draw_line(center + Vector2.RIGHT * 15.0, center + Vector2(15, 7), KEY, 4.0, true)


func _draw_snake(session: Session, origin: Vector2) -> void:
	var head := session.head_station()
	for path in trail_paths(session):
		if path.size() > 1:
			draw_polyline(path, SNAKE, 30.0, true)
		for point in [path[0], path[-1]]:
			draw_circle(point, 15.0, SNAKE)
	var center := origin + session.point_at(head)
	if PortalPose.opacity(session.portal_sink_at(head)) > 0.0:
		draw_circle(center, 19.0, HEAD)
		if session.has_key:
			_draw_key(center + Vector2(18, -16))


func trail_paths(session: Session) -> Array[PackedVector2Array]:
	var origin := game._board.position
	var tail := session.tail_station()
	var head := session.head_station()
	var count := maxi(1, ceili((head - tail) / SAMPLE_SPACING))
	var previous := tail
	var path := PackedVector2Array([origin + session.point_at(tail)])
	var paths: Array[PackedVector2Array] = []
	for index in range(1, count + 1):
		var station := lerpf(tail, head, float(index) / count)
		if session.portal_break_between(previous, station):
			paths.append(path)
			path = PackedVector2Array()
		path.append(origin + session.point_at(station))
		previous = station
	paths.append(path)
	return paths
