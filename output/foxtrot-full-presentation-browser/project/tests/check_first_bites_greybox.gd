extends SceneTree

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Greybox := preload("res://debug/sluice/sluice_first_bites_greybox.gd")
const FIRST_BITES := preload("res://game/sluice/play/sluice_first_bites.tscn")
const PREVIEW := preload("res://debug/sluice/sluice_first_bites_greybox.tscn")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(42)
	var normal: Game = FIRST_BITES.instantiate()
	root.add_child(normal)
	normal.set_physics_process(false)
	seed(42)
	var preview := PREVIEW.instantiate()
	root.add_child(preview)
	var game: Game = preview.get_node("Game")
	var greybox: Greybox = preview.get_node("Greybox")
	game.set_physics_process(false)
	var food := [Vector2i(3, 3), Vector2i(6, 5), Vector2i(9, 2)]
	for session: Session in [normal.session, game.session]:
		session.placed_forage.clear()
		for index in food.size():
			session.placed_forage[food[index]] = Session.FIRST_BITES_FOOD[index]
		session.forage_altars.assign(session.placed_forage)
	_check(greybox.visible and greybox.game == game and greybox.board.modulate.a == 0.0,
		"Preview uses the actual session and hides the original board.")
	_compare(normal.session, game.session, "initial state")

	var event := InputEventKey.new()
	event.physical_keycode = KEY_G
	event.pressed = true
	greybox._unhandled_key_input(event)
	_check(not greybox.visible and greybox.board.modulate.a == 1.0,
		"G switches to the original artwork.")
	_compare(normal.session, game.session, "switch to artwork")
	greybox._unhandled_key_input(event)
	_check(greybox.visible and greybox.board.modulate.a == 0.0,
		"G switches back to the greybox.")

	for cell: Vector2i in food:
		_move(normal, game, Vector2i.RIGHT, cell.x - game.session.cells[0].x)
		var vertical := cell.y - game.session.cells[0].y
		_move(normal, game, Vector2i(0, signi(vertical)), absi(vertical))
		_check(game.session.cells[0] == cell, "Reached the same forage cell in both presentations.")
		greybox.set_greybox_enabled(not greybox.visible)
		_compare(normal.session, game.session, "switch after pickup")
	_check(game.session.score == 3 and game.session.placed_forage.is_empty(),
		"Collected all three forage items.")
	_move(normal, game, Vector2i.RIGHT, game.session.board_size.x - 1 - game.session.cells[0].x)
	_move(normal, game, Vector2i.UP, game.session.cells[0].y)
	_move(normal, game, Vector2i.LEFT, game.session.cells[0].x - game.session.door_cell.x)
	_move(normal, game, Vector2i.UP, 1)
	normal.step(Session.DOOR_EXIT_SECONDS + Session.DOOR_OPEN_SECONDS)
	game.step(Session.DOOR_EXIT_SECONDS + Session.DOOR_OPEN_SECONDS)
	_compare(normal.session, game.session, "exit")
	_check(game.session.phase == Session.Phase.WON, "Both presentations complete the same route.")
	greybox.set_greybox_enabled(true)
	game._restart()
	_check(greybox.visible and greybox.board.modulate.a == 0.0
		and game.session.phase == Session.Phase.READY and game.session.score == 0
		and game.session.placed_forage.size() == 3,
		"Restart retains the selected presentation and creates a fresh run.")
	normal.queue_free()
	preview.queue_free()
	if not failed:
		print("PASS: First Bites greybox switches presentation without changing the winning route.")
	quit(int(failed))


func _move(normal: Game, preview: Game, direction: Vector2i, tiles: int) -> void:
	if tiles <= 0:
		return
	normal.session.steer(direction)
	preview.session.steer(direction)
	normal.step(STEP * tiles)
	preview.step(STEP * tiles)
	_compare(normal.session, preview.session, "movement")


func _compare(normal: Session, preview: Session, label: String) -> void:
	_check(normal.board_size == preview.board_size and normal.cells == preview.cells
		and normal.heading == preview.heading and normal.phase == preview.phase
		and normal.score == preview.score and normal.placed_forage == preview.placed_forage
		and normal.door_open == preview.door_open
		and is_equal_approx(normal.head_station(), preview.head_station())
		and is_equal_approx(normal.tail_station(), preview.tail_station()),
		"Gameplay differs after " + label + ".")


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
