extends SceneTree
## Run headless in the Foxtrot project or from its player pack.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if change_scene_to_file("res://game/sluice/play/sluice_board.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	var session := game.session

	# Correct a queued turn just before crossing into the next cell.
	_press(KEY_RIGHT)
	game.step(STEP * 0.5)
	_press(KEY_UP)
	game.step(STEP * 0.49)
	_press(KEY_DOWN)
	game.step(STEP * 1.01)
	_check(session.cells[0] == Vector2i(4, 6), "Down must replace queued Up at the next corner.")

	_press(KEY_R)
	_press(KEY_RIGHT)
	game.step(STEP * 0.99)
	_press(KEY_UP)
	_press(KEY_RIGHT)
	_press(KEY_DOWN) # The two slots are full.
	game.step(STEP * 1.01)
	_check(session.cells[0] == Vector2i(4, 4), "The first queued turn must survive the follow-up and extra key.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(5, 4), "The original heading must remain queued as the second turn.")

	_press(KEY_R)
	_press(KEY_RIGHT)
	game.step(STEP * 0.12)
	var station := session.head_station()
	var ground := session.point_at(station)
	var tail := session.tail_station()
	_press(KEY_UP)
	_press(KEY_DOWN)
	_check(session.point_at(station).is_equal_approx(ground) and session.tail_station() == tail,
		"Replacing a late turn before the bend must preserve head and tail position.")
	game.step(STEP * 0.88)
	_check(session.cells[0] == Vector2i(3, 6), "A lone late Up must still be correctable to Down.")

	_press(KEY_R)
	_press(KEY_RIGHT)
	game.step(STEP * 0.12)
	_press(KEY_UP)
	_press(KEY_LEFT)
	_press(KEY_DOWN)
	game.step(STEP * 0.88)
	_check(session.cells[0] == Vector2i(3, 4), "A third key must preserve an upcoming bend with a follow-up.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(2, 4), "The buffered Left must survive the third key.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(2, 5), "Down must execute after both earlier turns when there is room.")

	_press(KEY_R)
	_press(KEY_UP)
	game.step(STEP * 0.4)
	_press(KEY_DOWN)
	_press(KEY_LEFT)
	game.step(STEP * 1.6)
	_check(session.cells[0] == Vector2i(2, 4), "A committed bend must finish before the next turn.")

	_check_wall_steering(game)
	_check_portal_redirect_window()
	_check_slow_entry_preview(game)

	if not _failed:
		print("PASS: Foxtrot Game keyboard steering corrections and late wall turns.")
	quit(int(_failed))


func _check_wall_steering(game: Game) -> void:
	var session := game.session
	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.5) # Quick glide has passed the middle of the last tile.
	var station := session.head_station()
	var ground := session.point_at(station)
	var tail := session.tail_station()
	_press(KEY_UP)
	_check(session.upcoming_turn() == Vector2i.UP
		and session.point_at(station).is_equal_approx(ground)
		and session.direction_at(station).is_equal_approx(Vector2.RIGHT)
		and session.tail_station() == tail,
		"A last-tile turn must commit without jumping the head or tail.")
	_press(KEY_LEFT)
	game.step(STEP * 0.3)
	_check(game.snake._facing == "up", "Charlie must face the escape direction as the bend rejoins the lane.")
	game.step(STEP * 0.2)
	var exit_edge := Session.cell_center(Vector2i(7, 4)) + Vector2.DOWN * Session.CELL_SIZE * 0.5
	_check(session.phase == Session.Phase.RUNNING and session.cells[0] == Vector2i(7, 4)
		and session.point_at(session.head_station()).is_equal_approx(exit_edge)
		and session.direction_at(session.head_station()).is_equal_approx(Vector2.UP),
		"The last-tile turn must leave through the side edge and join the next tile.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(6, 4), "The turn after a wall escape must stay buffered.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.9)
	_press(KEY_UP)
	_check(session.upcoming_turn() == Vector2i.ZERO and game.snake._facing == "right",
		"A press after the wall-turn deadline must keep the impact facing.")
	game.step(STEP * 0.1)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL,
		"Missing the wall-turn deadline must still cause a wall collision.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.0)
	_press(KEY_DOWN)
	game.step(STEP * 2.5)
	_press(KEY_RIGHT)
	_check(session.upcoming_turn() == Vector2i.ZERO, "A last-tile turn into another wall must be rejected.")
	_press(KEY_LEFT)
	game.step(STEP * 0.5)
	_check(session.phase == Session.Phase.RUNNING and session.cells[0] == Vector2i(6, 7),
		"An invalid attempt must leave time for the open turn at a corner.")


func _check_portal_redirect_window() -> void:
	for sample in [0.49, 0.55, 0.60]:
		var session := Session.new(false, false, false, false, false, Session.IntroLevel.PORTAL)
		session.steer(Vector2i.RIGHT)
		session.advance(STEP * 2.0)
		session.advance(STEP * 0.01)
		var crossing := session._rail.back() as Session.PortalRail
		if crossing == null:
			_check(false, "The portal redirect fixture must enter the floor crossing.")
			continue
		session._segment_progress = sample
		session.steer(Vector2i.UP)
		var expected := Vector2.UP if sample < 0.60 else Vector2.RIGHT
		_check(crossing._exit == expected,
			"Portal steering keeps its existing dive and resurfacing window at %s." % sample)


func _check_slow_entry_preview(game: Game) -> void:
	var session := game.session
	_check(not session.slow_entry_preview and not session.disable_wall_escape,
		"The player game retains original movement and wall steering by default.")
	var epsilon := 0.001
	var entry_speed: float = Session.Motion.slow_entry_fraction_at(epsilon) / epsilon
	var exit_speed: float = (1.0 - Session.Motion.slow_entry_fraction_at(1.0 - epsilon)) / epsilon
	_check(is_equal_approx(Session.Motion.slow_entry_fraction_at(1.0), 1.0)
		and absf(entry_speed - 0.5) < 0.001 and absf(exit_speed - entry_speed) < 0.001,
		"Slow-entry cells must finish on time with matching entry and exit speeds.")
	session.slow_entry_preview = true
	session.disable_wall_escape = true
	for elapsed_seconds in [0.130, 0.132]:
		_press(KEY_R)
		session.fruit = Session.NO_FRUIT
		_press(KEY_RIGHT)
		game.step(elapsed_seconds)
		var station := session.head_station()
		var head := session.point_at(station)
		var tail := session.tail_station()
		_press(KEY_DOWN)
		_check(session.point_at(station).is_equal_approx(head) and session.tail_station() == tail,
			"Steering must not jump the head or tail.")
		game.step(STEP - elapsed_seconds)
		var expected := Vector2i(3, 6) if elapsed_seconds < 0.131 else Vector2i(4, 5)
		_check(session.cells[0] == expected,
			"The slow-entry turn window must end between 130 and 132 ms.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 0.75)
	var before := session.head_station()
	session.slow_entry_preview = false
	game.step(STEP * 0.05)
	_check(session.head_station() > before
		and is_equal_approx(session.segment_progress, Session.Motion.slow_entry_fraction_at(0.8)),
		"Switching modes mid-cell must finish the current glide without jumping.")
	game.step(STEP * 0.45)
	_check(is_equal_approx(session.segment_progress, Session.Motion.fraction_at(0.25, Session.Motion.Mode.QUICK)),
		"The new glide must begin at the next cell.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 0.5)
	before = session.head_station()
	session.slow_entry_preview = true
	game.step(STEP * 0.05)
	_check(session.head_station() > before
		and is_equal_approx(session.segment_progress, Session.Motion.fraction_at(0.55, Session.Motion.Mode.QUICK)),
		"Switching to slow-entry mid-cell must not move the head backward.")
	game.step(STEP * 0.70)
	_check(is_equal_approx(session.segment_progress, Session.Motion.slow_entry_fraction_at(0.25)),
		"Slow-entry glide must begin at the next cell.")

	session.slow_entry_preview = true
	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.4)
	_press(KEY_UP)
	_check(session.next_heading == Vector2i.RIGHT and not (session._rail.back() is Session.WallTurnRail),
		"The slow-entry preview must not use the late wall escape.")
	game.step(STEP * 0.6)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL,
		"Missing the normal turn window at a wall must cause a collision.")
	session.slow_entry_preview = false
	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.5)
	_press(KEY_UP)
	game.step(STEP * 0.5)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL,
		"The wall escape must stay disabled when the original glide is selected.")
	session.disable_wall_escape = false


func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
