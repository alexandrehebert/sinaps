extends SceneTree
## Run graphically with the Foxtrot launcher. The Debug exports require a real renderer.

const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const WASD := {"left": KEY_A, "down": KEY_S, "up": KEY_W, "right": KEY_D}

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var debug_path := String(ProjectSettings.get_setting("application/run/main_scene"))
	change_scene_to_file(debug_path)
	for route in Routes.ROUTES:
		var turn: Dictionary = Routes.ROUTES[route]
		if not await _wait_for_scene(debug_path):
			return
		_press(SceneFlow.SHORTCUTS[route])
		if not await _wait_for_debug_export(Vector2i(495, 495)):
			return
		if route == Routes.Id.DOWN_LEFT:
			if not await _check_layers():
				return
			_press(KEY_R)
		_press(KEY_BRACKETRIGHT)
		_require(current_scene.get("_play_frame") == 1, "Debug must step a frame.")
		for key in [KEY_1, KEY_3, KEY_2]:
			_press(key)
			if not await _wait_for_debug_export(Vector2i(990, 990)):
				return
		_press(KEY_P)
		if not await _wait_for_debug_export(Vector2i(495, 495)):
			return
		SceneFlow.open_demo(self, route)
		if not await _wait_for_scene(SceneFlow.DEMO_SCENES[route]):
			return
		_require(current_scene.route == route, "Open the selected turn demo.")
		_check_steering(current_scene, turn)
		_press(KEY_F1)
		if not await _wait_for_scene(debug_path):
			return
		_require(current_scene.get("_route") == route, "F1 must restore the selected Debug route.")
		if not _failed:
			print("PASS: Debug demo %s playback, scrub, comparison exports, and F1." % turn.name)
	var game_button := _find_button(current_scene, "Game")
	if game_button == null:
		_fail("Debug Game button is missing.")
		return
	game_button.pressed.emit()
	if not await _wait_for_scene(SceneFlow.PLAYER_SCENE):
		return
	_press(KEY_RIGHT)
	_require(current_scene.session.phase == current_scene.session.Phase.RUNNING, "Game must start continuous steering.")
	_press(KEY_F1)
	if not await _wait_for_scene(debug_path):
		return
	_require(current_scene.get("_route") == Routes.Id.UP_RIGHT, "F1 from Game must restore the last demo.")
	if not await _wait_for_debug_export(Vector2i(495, 495)):
		return
	if not _failed:
		print("PASS: Debug Game button opens continuous Game and F1 restores the selected demo.")
	quit(1 if _failed else 0)


func _check_steering(game: Node, turn: Dictionary) -> void:
	game.set_physics_process(false)
	_press(KEY_R)
	_press(Steering.DIRECTION_KEYS[turn.facings[0]])
	for tick in range(60):
		game.advance(1.0 / 60.0)
	_require(is_zero_approx(game.station()) and not game.turn_queued, "The entry must wait for steering.")
	_press(WASD[turn.facings[2]])
	var cels: Array[int] = [game.renderer.head_cel]
	for tick in range(300):
		game.advance(1.0 / 60.0)
		if game.renderer.head_cel != cels.back():
			cels.append(game.renderer.head_cel)
		if game.has_finished():
			break
	_require(cels == [0, 1, 2] and game.tail_clear, "Steering must show each head cel and clear the tail.")
	game.seek_frame(40)
	_require(game.current_frame() == 40 and game.renderer.head_cel == 1 and not game.moving, "Seeking must pause on the diagonal.")


func _check_layers() -> bool:
	var timeline: HSlider = current_scene.find_child("PlaybackFrame", true, false) as HSlider
	if timeline == null:
		_fail("Debug timeline is missing.")
		return false
	timeline.value = timeline.max_value
	if not await _wait_for_debug_export(Vector2i(495, 495)):
		return false
	var intact: Image = current_scene.export_image()
	for layer in ["Guides", "Bandana", "Shadow", "Outline", "Cream"]:
		var toggle := _find_button(current_scene, layer)
		if toggle == null:
			_fail("Missing Debug layer toggle: " + layer)
			return false
		toggle.button_pressed = false
		await process_frame
		await RenderingServer.frame_post_draw
		var filtered: Image = current_scene.export_image()
		_require(filtered.get_data() != intact.get_data(), "The %s toggle must affect the export." % layer)
		toggle.button_pressed = true
		await process_frame
		await RenderingServer.frame_post_draw
	var restored: Image = current_scene.export_image()
	_require(restored.get_data() == intact.get_data(), "Restoring the layers must restore the original image.")
	return true


func _wait_for_scene(path: String) -> bool:
	for attempt in range(120):
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path:
			return true
	_fail("Scene did not open: " + path)
	return false


func _wait_for_debug_export(dimensions: Vector2i) -> bool:
	for attempt in range(120):
		await process_frame
		if not current_scene.get("_ready_to_render"):
			continue
		await RenderingServer.frame_post_draw
		var image: Image = current_scene.export_image()
		_require(image.get_size() == dimensions, "Unexpected export dimensions.")
		_require(not image.is_invisible(), "Debug export must contain rendered pixels.")
		return true
	_fail("Debug preview did not finish rendering.")
	return false


func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)


func _find_button(node: Node, label: String) -> Button:
	if node is Button and node.text == label:
		return node
	for child in node.get_children():
		var match_button := _find_button(child, label)
		if match_button != null:
			return match_button
	return null


func _require(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed = true


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
