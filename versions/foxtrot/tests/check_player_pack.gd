extends SceneTree
## Run outside the checkout with --main-pack and an absolute path to this script.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main_scene: String = ProjectSettings.get_setting_with_override("application/run/main_scene")
	_check(main_scene == SceneFlow.GAME_SCENES[Routes.Id.DOWN_LEFT], "The player pack must boot into Game.")
	_check(not SceneFlow.supports_debug(), "The player pack must omit the Debug scene.")
	for directory in ["archive", "art", "debug", "tools", "tests", "animation"]:
		_check(not DirAccess.dir_exists_absolute("res://" + directory), "Unexpected packed directory: " + directory)
	if _failed:
		quit(1)
		return
	change_scene_to_file(main_scene)
	for route in Routes.ROUTES:
		var path: String = SceneFlow.GAME_SCENES[route]
		if route != Routes.Id.DOWN_LEFT:
			_press(SceneFlow.SHORTCUTS[route])
		if not await _wait_for_scene(path):
			quit(1)
			return
		var game := current_scene
		game.set_physics_process(false)
		_check(not game.guides_visible(), "The player must hide motion guides.")
		_press(KEY_F1)
		_press(KEY_1)
		await process_frame
		_check(current_scene == game and game.view == game.View.PLAY, "Dev hotkeys must leave the player in Game.")
		_press(Steering.DIRECTION_KEYS[Routes.ROUTES[route].facings[2]])
		var cels: Array[int] = [game.renderer.head_cel]
		for step in range(300):
			game.advance(1.0 / 60.0)
			if game.renderer.head_cel != cels.back():
				cels.append(game.renderer.head_cel)
			if game.has_finished():
				break
		await process_frame
		await RenderingServer.frame_post_draw
		_check(cels == [0, 1, 2] and game.tail_clear, "Every route must play all cels and clear the tail.")
		_check(game.renderer.head_image() != null, "Packed head artwork must load.")
		if not _failed:
			print("PASS: player pack ", Routes.ROUTES[route].name)
	quit(int(_failed))


func _wait_for_scene(path: String) -> bool:
	for frame in range(120):
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path:
			return true
	_check(false, "Player route did not open: " + path)
	return false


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
