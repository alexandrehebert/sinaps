extends SceneTree
## Run graphically with the Foxtrot launcher. The Debug exports require a real renderer.

const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const PLAYBACK_SIZE := Vector2i(687, 495)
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
		if not await _wait_for_debug_export(PLAYBACK_SIZE):
			return
		if route == Routes.Id.DOWN_LEFT:
			var portals := _find_button(current_scene, "Portals")
			if portals == null:
				_fail("Debug Portals toggle is missing.")
				return
			# Keep the pixel equality checks independent of the portal shader clock.
			portals.button_pressed = false
			await process_frame
			await RenderingServer.frame_post_draw
			await _check_prop_lane()
			if not await _check_layers():
				return
			_check_movement_picker()
			_check_wobble_picker()
			if not await _check_reload_art():
				return
			portals.button_pressed = true
			_press(KEY_R)
		_press(KEY_BRACKETRIGHT)
		_require(current_scene.get("_play_frame") == 1, "Debug must step a frame.")
		for key in [KEY_1, KEY_3, KEY_2]:
			_press(key)
			if not await _wait_for_debug_export(Vector2i(990, 990)):
				return
		_press(KEY_P)
		if not await _wait_for_debug_export(PLAYBACK_SIZE):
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
	if not await _wait_for_scene(SceneFlow.LANDING):
		return
	var next := _find_button(current_scene, "Next")
	if next == null:
		_fail("The bandana landing Next button is missing.")
		return
	next.pressed.emit()
	if not await _wait_for_scene(SceneFlow.LEVEL_SELECT):
		return
	var play := _find_button(current_scene, "Play")
	if play == null:
		_fail("The level selector Play button is missing.")
		return
	play.pressed.emit()
	if not await _wait_for_scene(SceneFlow.PLAYER_SCENE):
		return
	_require(current_scene.upright_portals and current_scene._upright_art.visible
		and not current_scene._portals.visible, "Level 1 must show the upright arches.")
	_require(current_scene.get_node_or_null("Movement") == null, "The smaller Game window must omit the Debug movement menu.")
	_press(KEY_RIGHT)
	_require(current_scene.session.phase == current_scene.session.Phase.RUNNING, "Game must start continuous steering.")
	_press(KEY_F1)
	if not await _wait_for_scene(debug_path):
		return
	_require(current_scene.get("_route") == Routes.Id.UP_RIGHT, "F1 from Game must restore the last demo.")
	if not await _wait_for_debug_export(PLAYBACK_SIZE):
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
	var expected := [Routes.Cel.ENTRY, Routes.Cel.EARLY, Routes.Cel.DIAGONAL, Routes.Cel.LATE, Routes.Cel.EXIT]
	_require(cels == expected and game.tail_clear, "Steering must show each head cel and clear the tail.")
	game.seek_frame(40)
	_require(game.current_frame() == 40 and game.renderer.head_cel == Routes.Cel.DIAGONAL and not game.moving, "Seeking must pause on the diagonal.")


func _check_movement_picker() -> void:
	var menu := current_scene.find_child("Movement", true, false) as OptionButton
	if menu == null or menu.item_count != 3:
		_fail("Debug playback must offer all three movement modes.")
		return
	var timeline := current_scene.find_child("PlaybackFrame", true, false) as HSlider
	var preview := current_scene.get_node("Preview")
	timeline.value = 0
	var start: Vector2 = preview.game.renderer.pose.ground
	timeline.value = 15
	var smooth: Vector2 = preview.game.renderer.pose.ground
	menu.select(1)
	menu.item_selected.emit(1)
	var quick: Vector2 = preview.game.renderer.pose.ground
	_require(quick.distance_to(start) > smooth.distance_to(start), "Quick glide must lead smooth glide.")
	timeline.value = 17
	var early_travel := quick.distance_to(preview.game.renderer.pose.ground)
	timeline.value = 28
	var near_end: Vector2 = preview.game.renderer.pose.ground
	timeline.value = 30
	var late: Vector2 = preview.game.renderer.pose.ground
	var late_travel := near_end.distance_to(late)
	_require(late_travel > 0.0 and late_travel < early_travel, "Quick glide must slow down while still moving.")
	menu.select(2)
	menu.item_selected.emit(2)
	_require(timeline.value == 30 and start.is_equal_approx(preview.game.renderer.pose.ground),
		"Hard snap must hold the pose without changing the current frame.")
	timeline.value = 32
	_require(start.distance_to(preview.game.renderer.pose.ground) > start.distance_to(late),
		"Hard snap must land at the next step.")
	menu.select(0)
	menu.item_selected.emit(0)


func _check_wobble_picker() -> void:
	var menu := current_scene.find_child("Wobble", true, false) as OptionButton
	if menu == null or menu.item_count != 3:
		_fail("Debug playback must offer Off, Smooth, and Retro wobble.")
		return
	var timeline := current_scene.find_child("PlaybackFrame", true, false) as HSlider
	var renderer: Node = current_scene.get_node("Preview").game.renderer
	timeline.value = 25
	var ground: Vector2 = renderer.pose.ground
	var retro: Vector2 = renderer.pose.tail
	var cloth: Vector2 = renderer._bandana_material.get_shader_parameter("cloth_flutter")
	menu.select(0)
	menu.item_selected.emit(0)
	var rail_tail: Vector2 = renderer.pose.tail
	_require(ground.is_equal_approx(renderer.pose.ground) and timeline.value == 25,
		"Changing wobble must preserve travel and the current frame.")
	_require(not retro.is_equal_approx(rail_tail) and not cloth.is_zero_approx(),
		"Retro must move the tail and the bandana.")
	menu.select(2)
	menu.item_selected.emit(2)
	timeline.value = 26
	var same_cloth: Vector2 = renderer._bandana_material.get_shader_parameter("cloth_flutter")
	var held_offset: Vector2 = renderer.pose.tail - retro
	var travel: Vector2 = renderer.pose.ground - ground
	_require(not travel.is_zero_approx() and held_offset.is_equal_approx(travel) and same_cloth == cloth,
		"Retro must hold the secondary pose while the snake glides.")
	timeline.value = 31
	var next_cloth: Vector2 = renderer._bandana_material.get_shader_parameter("cloth_flutter")
	_require(next_cloth != cloth, "Retro must advance to the next held pose.")
	menu.select(1)
	menu.item_selected.emit(1)
	var smooth_cloth: Vector2 = renderer._bandana_material.get_shader_parameter("cloth_flutter")
	timeline.value = 32
	_require(renderer._bandana_material.get_shader_parameter("cloth_flutter") != smooth_cloth,
		"Smooth wobble must update between consecutive frames.")
	menu.select(2)
	menu.item_selected.emit(2)


func _check_layers() -> bool:
	var timeline: HSlider = current_scene.find_child("PlaybackFrame", true, false) as HSlider
	if timeline == null:
		_fail("Debug timeline is missing.")
		return false
	timeline.value = timeline.max_value
	if not await _wait_for_debug_export(PLAYBACK_SIZE):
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


func _check_prop_lane() -> void:
	var preview := current_scene.get_node("Preview")
	var full: Image = current_scene.export_image()
	preview.set_key_exit_state(preview.KeyExit.HIDDEN)
	await preview.render_next()
	var empty: Image = current_scene.export_image()
	var turn := Rect2i(0, 0, 495, PLAYBACK_SIZE.y)
	_require(full.get_region(turn).get_data() == empty.get_region(turn).get_data(),
		"The floor key and exit must sit outside the turn.")
	_require(full.get_data() != empty.get_data(), "Playback export must include the props in the side lane.")
	preview.set_key_exit_state(preview.KeyExit.FLOOR)
	await preview.render_next()


func _check_reload_art() -> bool:
	var button := _find_button(current_scene, "Reload art")
	if button == null:
		_fail("Debug Reload art button is missing.")
		return false
	var timeline := current_scene.find_child("PlaybackFrame", true, false) as HSlider
	var preview := current_scene.get_node("Preview")
	timeline.value = 27
	_press(KEY_B)
	if not await _wait_for_debug_export(PLAYBACK_SIZE):
		return false
	var playback: Image = current_scene.export_image()
	_press(KEY_3)
	if not await _wait_for_debug_export(Vector2i(990, 990)):
		return false
	var comparison: Image = current_scene.export_image()
	button.pressed.emit()
	if not await _wait_for_debug_export(Vector2i(990, 990)):
		return false
	_require(preview.game.route == Routes.Id.DOWN_LEFT and preview.art_reload_failures.is_empty(),
		"Reloading must keep the selected route and load its source PNGs.")
	_require(current_scene.export_image().get_data() == comparison.get_data(),
		"Reloading unchanged art must preserve the comparison and its layers.")
	_press(KEY_P)
	if not await _wait_for_debug_export(PLAYBACK_SIZE):
		return false
	button.pressed.emit()
	if not await _wait_for_debug_export(PLAYBACK_SIZE):
		return false
	_require(timeline.value == 27 and preview.current_frame() == 27 and not preview.game.moving,
		"Reloading must keep the selected frame and paused playback.")
	_require(current_scene.export_image().get_data() == playback.get_data(),
		"Reloading unchanged art must preserve the paused frame and its layers.")
	_press(KEY_B)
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
