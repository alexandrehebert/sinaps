extends Node2D
## Diagnostic presentation over the actual First Bites game and session.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const BACKGROUND := Color("#20252b")
const FLOOR := Color("#626970")
const GRID := Color("#818990")
const ALTAR := Color("#b4b8bb")
const FOOD := Color("#f0b858")
const SNAKE := Color("#81dfb1")
const HEAD := Color("#d0ffe5")
const EXIT_CLOSED := Color("#dc7777")
const EXIT_OPEN := Color("#80dca0")

@onready var game: Game = $"../Game"
@onready var board: Control = game.get_node("Board")
var _board_modulate: Color


func _ready() -> void:
	_board_modulate = board.modulate
	set_greybox_enabled(true)


func set_greybox_enabled(enabled: bool) -> void:
	visible = enabled
	board.modulate = Color(_board_modulate, 0.0) if enabled else _board_modulate
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		set_greybox_enabled(not visible)
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	if not is_node_ready():
		return
	var session: Session = game.session
	var origin := board.position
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
	for cell: Vector2i in session.placed_forage:
		draw_circle(origin + Session.cell_center(cell), 10.0, FOOD)
	var exit_center := origin + Session.cell_center(session.door_cell)
	draw_rect(Rect2(exit_center - Vector2(26, 20), Vector2(52, 40)),
		EXIT_OPEN if session.door_open or session.is_door_opening() else EXIT_CLOSED)
	if session.phase != Session.Phase.WON:
		_draw_snake(session, origin)


func _draw_snake(session: Session, origin: Vector2) -> void:
	var points := PackedVector2Array()
	var tail := session.tail_station()
	var head := session.head_station()
	var samples := maxi(1, ceili((head - tail) / 8.0))
	for index in samples + 1:
		points.append(origin + session.point_at(lerpf(tail, head, float(index) / samples)))
	draw_polyline(points, SNAKE, 30.0)
	draw_circle(points[-1], 19.0, HEAD)
