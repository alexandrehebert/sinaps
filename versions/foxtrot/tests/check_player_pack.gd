extends SceneTree
## Run outside the checkout with --main-pack and an absolute path to this script.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main_scene: String = ProjectSettings.get_setting_with_override("application/run/main_scene")
	_check(main_scene == SceneFlow.PLAYER_SCENE, "The player pack must boot into the continuous game.")
	_check(not SceneFlow.supports_debug(), "The player pack must omit Debug.")
	for path in SceneFlow.DEMO_SCENES.values():
		_check(not ResourceLoader.exists(path), "The player pack must omit turn demos.")
	for directory in ["archive", "art", "debug", "tools", "tests", "animation"]:
		_check(not DirAccess.dir_exists_absolute("res://" + directory), "Unexpected packed directory: " + directory)
	if _failed or change_scene_to_file(main_scene) != OK:
		quit(1)
		return
	await scene_changed
	var game := current_scene as Game
	if game == null:
		_check(false, "Player scene did not instantiate the game.")
		quit(1)
		return

	game.set_physics_process(false)
	var session := game.session
	var snake := game.snake
	var initial_cells := session.cells.duplicate()
	_press(KEY_F1)
	_press(KEY_7)
	await process_frame
	_check(current_scene == game and session.phase == Session.Phase.READY, "Dev keys must leave the game alone.")
	var short_pattern := await _body_diamonds(game)
	_check(short_pattern.size() == 2 and short_pattern[-1] - short_pattern[0] == 49,
		"The straight body must repeat its painted diamonds every 49 native pixels.")

	_press(KEY_D)
	game.step(STEP)
	_check(session.cells[0] == Vector2i(4, 5), "WASD must start play on the same board.")
	var tail_before_food := session.tail_station()
	game.step(STEP)
	_check(session.cells[0] == Vector2i(5, 5) and session.score == 1, "The first fruit must score.")
	_check(session.cells.size() == initial_cells.size() + 1 and is_equal_approx(session.tail_station(), tail_before_food),
		"The tail must stay put during growth.")
	_check(not session.cells.has(session.fruit), "New fruit must spawn in a free cell.")
	var grown_pattern := await _body_diamonds(game)
	_check(grown_pattern == short_pattern, "Growing must preserve the rendered diamond spacing and phase.")

	# Fix the next fruit away from the test path after checking random placement.
	session.fruit = Vector2i(6, 2)
	_press(KEY_UP)
	_press(KEY_LEFT)
	game.step(STEP * 0.5)
	_check(session.direction_at(session.head_station()).is_equal_approx(Vector2(1, -1).normalized()),
		"The head must follow the arc through the first corner.")
	var midway := session.head_station()
	_press(KEY_SPACE)
	game.step(STEP)
	_check(session.phase == Session.Phase.PAUSED and session.head_station() == midway,
		"Pause must freeze the snake inside the corner.")
	_press(KEY_SPACE)
	game.step(STEP * 1.5)
	_check(session.cells[0] == Vector2i(4, 4) and session.heading == Vector2i.LEFT,
		"The second queued turn must follow the first without a scene change.")
	_check(current_scene == game and game.session == session and game.snake == snake,
		"The scene, session, and snake must keep their identity through both turns.")
	_check(snake.pose.centerline.size() > 0 and snake.pose.tail.distance_to(snake.pose.ground) > 30.0,
		"The body must still have a rendered trail behind the head.")
	await process_frame
	await RenderingServer.frame_post_draw
	var args := OS.get_cmdline_user_args()
	if args.size() == 1:
		_check(root.get_texture().get_image().save_png(args[0]) == OK, "Could not save the verification screenshot.")

	_press(KEY_DOWN)
	game.step(STEP)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.TAIL,
		"Driving into a body cell must end the run.")
	_press(KEY_R)
	_check(session.phase == Session.Phase.READY and session.score == 0 and session.cells == initial_cells,
		"Restart must reset the run in place.")
	session.fruit = Session.NO_FRUIT
	_press(KEY_LEFT)
	_check(session.phase == Session.Phase.READY, "A reverse key must not start the snake in the wrong direction.")
	_press(KEY_RIGHT)
	_press(KEY_LEFT)
	game.step(STEP)
	_check(session.heading == Vector2i.RIGHT and session.cells[0] == Vector2i(4, 5),
		"Immediate reversal must leave the initial heading intact.")
	game.step(STEP * 5.0)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL,
		"Crossing the board boundary must end the run.")
	_check(current_scene == game and game.snake == snake, "Restart and collisions must not reload the scene.")

	_press(KEY_R)
	_press(KEY_S)
	game.set_physics_process(true)
	for tick in range(5):
		await physics_frame
	_check(session.head_station() > 0.0 and session.phase == Session.Phase.RUNNING,
		"Normal physics processing must advance the game after a steering key.")
	game.set_physics_process(false)
	_press(KEY_R)
	_press(KEY_D)
	game.step(STEP * 2.0)
	# Put the second pickup on the remaining straightaway to reach the scarab.
	session.fruit = Vector2i(6, 5)
	game.step(STEP)
	_check(session.score == 2 and session.cells.size() == initial_cells.size() + 2,
		"Collecting the second food must still score and grow the snake.")
	_check(game._forage_frame() == Vector2i(0, 3), "The scarab must spawn in its resting pose.")
	# Keep the test pickup away from the snake so only its poses change the crop.
	session.fruit = Vector2i(4, 2)
	game.queue_redraw()
	var resting := await _pickup_pixels(game)
	game.step(game.INSECT_POSE_SECONDS * 2.1)
	var walking := await _pickup_pixels(game)
	_check(game._forage_frame() == Vector2i(1, 3) and walking.get_data() != resting.get_data(),
		"The packaged scarab must draw a different sprite in its first stride.")
	_press(KEY_SPACE)
	game.step(game.INSECT_POSE_SECONDS * 4.0)
	var paused := await _pickup_pixels(game)
	_check(paused.get_data() == walking.get_data(), "Pause must hold the current insect pose.")
	_press(KEY_R)
	_check(game._forage_frame() == Vector2i.ZERO, "Restart must bring back the first apple.")
	session.score = 7
	session.fruit = Vector2i.ZERO
	game._forage_time = game.INSECT_POSE_SECONDS * 2.1
	game.queue_redraw()
	var with_moth := await _pickup_pixels(game)
	session.fruit = Session.NO_FRUIT
	game.queue_redraw()
	var without_moth := await _viewport_pixels()
	var board := game.get_node("Board") as Control
	var board_origin := Vector2i(board.position)
	var cell_center := board_origin + Vector2i(Session.cell_center(Vector2i.ZERO).round())
	var plain_cel := without_moth.get_region(Rect2i(cell_center - game.FORAGE_CEL / 2, game.FORAGE_CEL))
	var margin := Rect2i(0, 0, game.FORAGE_CEL.x / 2 - (cell_center.x - board_origin.x), game.FORAGE_CEL.y)
	_check(with_moth.get_data() != plain_cel.get_data(), "The open moth must remain visible at the edge.")
	_check(with_moth.get_region(margin).get_data() == plain_cel.get_region(margin).get_data(),
		"An oversized pickup must stay inside the outer board edge.")
	if not _failed:
		print("PASS: player pack verified turns, growth, collisions, restart, and animated forage.")
	quit(int(_failed))


func _pickup_pixels(game: Game) -> Image:
	var board := game.get_node("Board") as Control
	var at := Vector2i((board.position + Session.cell_center(game.session.fruit)).round())
	var image := await _viewport_pixels()
	return image.get_region(Rect2i(at - game.FORAGE_CEL / 2, game.FORAGE_CEL))


func _viewport_pixels() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _body_diamonds(game: Game) -> Array[int]:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var board := game.get_node("Board") as Control
	var tail: Vector2 = board.position + game.snake.pose.tail
	var y := floori(tail.y) - 3
	var starts: Array[int] = []
	var was_gold := false
	# Sample the middle of the straight flank, beyond the tail taper and before the collar.
	for offset in range(55, 141):
		var pixel := image.get_pixel(floori(tail.x) + offset, y)
		var is_gold := pixel.r8 >= 135 and pixel.r8 > pixel.g8 + 13 and pixel.r8 > pixel.b8 + 40
		if is_gold and not was_gold:
			starts.append(offset)
		was_gold = is_gold
	return starts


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
