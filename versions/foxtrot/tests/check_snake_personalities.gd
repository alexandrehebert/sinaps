extends SceneTree
## Verifies the selection and registered cels in the project or its player pack.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const Bite := preload("res://game/sluice/play/sluice_bite_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const KeyArt := preload("res://game/sluice/play/sluice_key_art.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for profile: String in Bandanas.ART_PROFILES:
		if not profile.is_empty():
			_check_assets(profile)
	_check_eyes()
	await _check_landing()
	for index in Bandanas.COLORS.size():
		for level in Flow.FOREST_LEVELS:
			await _check_level(index, level)
	if Flow.supports_debug():
		_check_turns()
	if not _failed:
		print("PASS: snake portraits, registered cels and selected artwork in all five Forest levels.")
	quit(int(_failed))


func _check_menu_focus() -> void:
	for button: Button in current_scene.find_children("*", "Button", true, false):
		_check(button.get_theme_stylebox("focus") is StyleBoxEmpty, "%s must have no focus outline." % button.name)


func _check_landing() -> void:
	change_scene_to_file(Flow.LANDING)
	await scene_changed
	_check_menu_focus()
	var portrait := current_scene.get_node("%Portrait") as TextureRect
	var choices := current_scene.get_node("%Choices") as HBoxContainer
	var first := choices.get_child(0) as Button
	_check(first.text == "Gold" and Bandanas.DEFAULT == 0 and Bandanas.profile_id(0) == "gold",
		"Gold must be first and use Charlie's original artwork by default.")
	var saved_choice := choices.get_child(Bandanas.saved_index()) as Button
	_check(saved_choice.button_pressed and saved_choice.has_focus(), "The initial choice must be selected and focused.")
	for index in Bandanas.COLORS.size():
		var choice := choices.get_child(index) as Button
		choice.pressed.emit()
		var expected := load(Art.profile_path(Bandanas.profile_id(index), "portrait.png")) as Texture2D
		_check(portrait.texture == expected and choice.button_pressed, "Incorrect portrait for %s." % Bandanas.NAMES[index])
		_check(expected != null and expected.get_size() == Vector2(976, 704), "Incorrect selector art dimensions.")
	(current_scene.get_node("%Next") as Button).pressed.emit()
	await scene_changed
	_check_menu_focus()
	_check(current_scene.scene_file_path == Flow.LEVEL_SELECT
		and Bandanas.current_index(self) == Bandanas.COLORS.size() - 1, "Next must carry the selected snake forward.")
	for choice: Button in current_scene.get_node("%Levels").get_children():
		var normal := choice.get_theme_stylebox("normal")
		for state in ["hover", "pressed", "hover_pressed"]:
			var box := choice.get_theme_stylebox(state)
			_check(box.get_offset() == normal.get_offset() and box.get_minimum_size() == normal.get_minimum_size(),
				"%s must keep its text in place when %s." % [choice.name, state])


func _check_level(index: int, level: String) -> void:
	set_meta(Bandanas.SELECTION, index)
	change_scene_to_file(level)
	await scene_changed
	var game = current_scene
	game.set_physics_process(false)
	var snake = game.snake
	var profile: String = Bandanas.ART_PROFILES[index]
	var facing := "down-right" if game.map_rows.is_empty() else "right"
	var head_file := facing + "-skin.png"
	var expected_head := Art.HEAD_ART + head_file if profile.is_empty() else Art.profile_path(profile, "heads/" + head_file)
	var expected_back := Art.BODY_BACK_PATH if profile.is_empty() else Art.profile_path(profile, "back.png")
	var body: Texture2D = snake._paint.get_shader_parameter("source_back_paint")
	_check(snake._head_base_texture.resource_path == expected_head and body.resource_path == expected_back,
		"Wrong head or body for %s on %s." % [Bandanas.NAMES[index], level])
	_check(snake._dye.get_shader_parameter("bandana_color") == Bandanas.COLORS[index], "Wrong cloth dye.")
	_check(game._minimap._head == Bandanas.COLORS[index]
		and game._minimap._trail == Bandanas.BODY_COLORS[index],
		"The minimap dot and trail must use %s's bandana and body colors." % Bandanas.NAMES[index])
	_check(snake._bandana.texture.resource_path == Art.BANDANA_ART + facing + "-dye.png",
		"The live bandana must use the painted shading and silhouette for %s." % facing)
	snake.start_bite()
	snake.render_pose()
	var expected_bite := load(Bite.path_for(facing, Bite.OPEN, profile)) as Texture2D
	_check(snake._head.texture == expected_bite, "Feeding must retain the selected character.")
	game.session.has_key = true
	snake.render_pose()
	var expected_grip := load(Bite.path_for(facing, Bite.CLOSED, profile)) as Texture2D
	_check(snake._key.visible and snake._head.texture == expected_grip
		and snake._bandana_ink.get_shader_parameter("head_mask") == expected_grip,
		"The key must sit between the selected snake's closed jaws.")
	var key_offset: Vector2 = KeyArt.FRAMES[facing][1]
	_check(snake._key.position == (snake._head.transform * key_offset).round(), "The key must follow the jaw transform.")
	game.session.phase = Session.Phase.LOST
	snake.render_pose()
	var expected_fallen := Art.HEAD_ART + "defeat/shadowed-eyes/right.png" if profile.is_empty() else Art.profile_path(profile, "defeat/right.png")
	_check(snake._head.texture.resource_path == expected_fallen, "Defeat must retain the selected character.")
	game._restart()
	_check(snake._head_base_texture.resource_path == expected_head, "Restart must retain the selected character.")
	_check(game._minimap._head == Bandanas.COLORS[index] and game._minimap._trail == Bandanas.BODY_COLORS[index],
		"Restart must retain the minimap's snake colors.")
	# Near the end of the door animation only a few pixels of trail remain.
	game.session._tail_progress = (game.session.head_station() - 3.0) / Session.CELL_SIZE
	snake.render_pose()
	_check(is_equal_approx(snake.pose.length, 3.0), "A short trail must still build a registered neck mesh.")


func _check_assets(profile: String) -> void:
	for facing: String in Art.SOCKETS:
		var base := load(Art.HEAD_ART + facing + "-skin.png") as Texture2D
		var paths := PackedStringArray(["heads/" + facing + "-skin.png"])
		for suffix: String in Bite.SUFFIXES:
			paths.append("bite/%s-%s.png" % [facing, suffix])
		for relative_path: String in paths:
			var path := Art.profile_path(profile, relative_path)
			var texture := load(path) as Texture2D
			_check(texture != null and texture.get_size() == base.get_size(), "Missing or unregistered cel: " + path)
	for heading in ["right", "down", "left", "up"]:
		var path := Art.profile_path(profile, "defeat/%s.png" % heading)
		var texture := load(path) as Texture2D
		_check(texture != null and texture.get_size() == Vector2(160, 112), "Missing or unregistered defeat: " + path)


func _check_turns() -> void:
	for path: String in Flow.DEMO_SCENES.values():
		var scene := load(path) as PackedScene
		var demo = scene.instantiate()
		demo.embedded_preview = true
		root.add_child(demo)
		var renderer = demo.renderer
		for profile: String in Bandanas.ART_PROFILES:
			renderer.set_profile(profile)
			for cel in range(Routes.Cel.ENTRY, Routes.Cel.EXIT + 1):
				var facing: String = renderer._cel_facing(cel)
				var filename := facing + "-skin.png"
				var expected := Art.HEAD_ART + filename if profile.is_empty() else Art.profile_path(profile, "heads/" + filename)
				renderer._show_head_cel(cel, facing)
				_check(renderer._head_base_texture.resource_path == expected, "Incorrect Debug turn sprite: " + expected)
		demo.free()


func _check_eyes() -> void:
	var iris_areas := {}
	for profile: String in Bandanas.ART_PROFILES:
		var path := Art.HEAD_ART + "down-skin.png" if profile.is_empty() else Art.profile_path(profile, "heads/down-skin.png")
		var neutral := load(path) as Texture2D
		var blink := Blink.new()
		blink.set_profile(profile)
		var closed := blink.texture_with_lids("down", neutral, Blink.Lid.CLOSED).get_image()
		var open := neutral.get_image()
		var left: Rect2i = Blink.EYES.down[0]
		var right: Rect2i = Blink.EYES.down[1]
		iris_areas[profile] = Vector2i(_iris_area(open, left), _iris_area(open, right))
		_check(_iris_area(closed, left) + _iris_area(closed, right) == 0, "Both eyes should close for %s." % profile)
	var coral: Vector2i = iris_areas.coral
	var gold: Vector2i = iris_areas[""]
	var cyan: Vector2i = iris_areas.cyan
	var ivory: Vector2i = iris_areas.ivory
	_check(coral.y > coral.x * 1.25, "Coral should have a visible one-sided squint.")
	_check(gold.x > cyan.x and cyan.x > ivory.x and ivory.x > 0,
		"Gold's open eye, Cyan's narrowed eye, and Ivory's heavy lid should have distinct apertures.")


func _iris_area(image: Image, bounds: Rect2i) -> int:
	var count := 0
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			count += int(Blink._is_amber(image.get_pixel(x, y)))
	return count


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		printerr("FAIL: ", message)
