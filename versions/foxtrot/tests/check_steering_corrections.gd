extends SceneTree
## Run headless in the Foxtrot project or from its player pack.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if change_scene_to_file(SceneFlow.PLAYER_SCENE) != OK:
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

	if not _failed:
		print("PASS: Foxtrot Game keyboard steering corrections.")
	quit(int(_failed))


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
