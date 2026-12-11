extends SceneTree
## Run outside the checkout with --main-pack and an absolute path to this script.

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const FOREST_FLOOR_PATH := "res://game/sluice/art/biomes/forest-kit-v1/floor.png"
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main_scene: String = ProjectSettings.get_setting_with_override("application/run/main_scene")
	_check(main_scene == SceneFlow.LANDING, "The player pack must boot into the bandana landing.")
	_check(not SceneFlow.supports_debug(), "The player pack must omit Debug.")
	for path in SceneFlow.DEMO_SCENES.values():
		_check(not ResourceLoader.exists(path), "The player pack must omit turn demos.")
	for path in [SceneFlow.SWITCHYARD, SceneFlow.TIDEBREAK, SceneFlow.CANOPY_BENDS, SceneFlow.JADE_GALLERIES, SceneFlow.THREEFOLD_GATE]:
		_check(not ResourceLoader.exists(path), "The player pack must omit inactive levels: " + path)
	for directory in ["archive", "art", "tools", "tests", "animation"]:
		_check(not DirAccess.dir_exists_absolute("res://" + directory), "Unexpected packed directory: " + directory)
	if _failed or change_scene_to_file(main_scene) != OK:
		quit(1)
		return
	await scene_changed
	var choices := current_scene.get_node("%Choices") as HBoxContainer
	var saved_choice := choices.get_child(Bandanas.saved_index()) as Button
	_check(choices.get_child_count() == Bandanas.COLORS.size() and saved_choice.button_pressed,
		"The landing must preselect the saved bandana and offer the full palette.")
	(current_scene.get_node("%Next") as Button).pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == SceneFlow.LEVEL_SELECT, "Next opens the packaged level selector.")
	(current_scene.get_node("%Play") as Button).pressed.emit()
	await scene_changed
	var first := current_scene as Game
	_check(first != null and first.scene_file_path == SceneFlow.PLAYER_SCENE
		and first.session.placed_forage.size() == 3
		and first._placed_food.size() == 3 and not first.session.has_portals
		and first._floor_material.get_shader_parameter(&"floor_detail_texture") is Texture2D,
		"The player pack opens First Bites with food and a keyless exit.")
	for path in SceneFlow.LEVELS:
		var packed_level := load(path) as PackedScene
		_check(packed_level != null, "The player pack must include " + path)
		if packed_level == null:
			continue
		var level := packed_level.instantiate() as Game
		_check(level != null, "The packed level must instantiate the game: " + path)
		if level == null:
			continue
		root.add_child(level)
		_check(level._map_ambience != null and level._map_ambience.get_script().resource_path == "res://debug/sluice/autumn/forest.gd" and level._map_ambience.get("composition") != null,
			"The player pack must install the Autumn composition: " + path)
		var floor_node := level.get_node("Floor") as TextureRect
		var material := floor_node.material as ShaderMaterial
		_check(material.get_shader_parameter(&"use_repeatable_floor") == true
			and floor_node.texture.resource_path == FOREST_FLOOR_PATH,
			"The packed level must resolve its repeatable Forest floor: " + path)
		var has_channel: bool = path in [SceneFlow.PORTAL_LEVEL, SceneFlow.VORTEX_RIFF]
		_check(material.get_shader_parameter(&"has_floor_channel") == false,
			"The packed level must use the expected channel setting: " + path)
		if has_channel:
			_check(material.get_shader_parameter(&"ground_painting") is Texture2D,
				"The packed level must resolve its channel texture: " + path)
		var scenery := level.get_node_or_null("Board/ForestScenery")
		_check(scenery != null and scenery.get_child_count() > 1,
			"The packed level must contain its Forest scenery: " + path)
		if scenery != null:
			var foreground := scenery.get_node_or_null("Foreground")
			_check(foreground != null and foreground.get_child_count() > 0,
				"The packed level must contain its Forest foreground: " + path)
			for prop in scenery.get_children():
				if prop == foreground:
					continue
				_check(prop is Sprite2D and prop.texture is Texture2D,
					"The packed scenery must resolve the texture for " + str(prop.name) + ": " + path)
			if foreground != null:
				for prop in foreground.get_children():
					_check(prop is Sprite2D and prop.texture is Texture2D,
						"The packed foreground must resolve the texture for " + str(prop.name) + ": " + path)
		level.free()
	if DisplayServer.get_name() == "headless":
		if not _failed:
			print("PASS: player pack contains four Autumn Forest maps and omits inactive levels and Debug.")
		quit(int(_failed))
		return
	change_scene_to_file("res://game/sluice/play/sluice_board.tscn")
	await scene_changed
	var game := current_scene as Game
	if game == null:
		_check(false, "Player scene did not instantiate the game.")
		quit(1)
		return

	game.set_physics_process(false)
	_check(game.upright_portals and game._upright_art.visible and not game._portals.visible,
		"The compact player pack must show only the upright portals.")
	var session := game.session
	var snake := game.snake
	var cloth := snake.get_node("BandanaOutline/Bandana") as Sprite2D
	_check(cloth.material.get_shader_parameter("bandana_color") == Bandanas.COLORS[Bandanas.saved_index()],
		"Play must carry the confirmed bandana color to the snake.")
	var expected_motif := Bandanas.saved_index() if Bandanas.SHOW_MOTIFS else -1
	_check(cloth.material.get_shader_parameter("motif_index") == expected_motif
		and cloth.material.get_shader_parameter("motif_atlas") == Bandanas.MOTIF_ATLAS,
		"The player pack must respect the current motif visibility.")
	var initial_cells := session.cells.duplicate()
	_press(KEY_F1)
	_press(KEY_7)
	await process_frame
	_check(current_scene == game and session.phase == Session.Phase.READY, "Dev keys must leave the game alone.")
	var short_pattern := await _body_diamonds(game)
	_check(short_pattern.size() == 2 and short_pattern[-1] - short_pattern[0] == 49,
		"The straight body must repeat its painted diamonds every 49 native pixels.")
	await _check_touch_steering(game)
	_check_mouse_steering(game)

	_press(KEY_D)
	var start_head := session.head_station()
	var start_tail := session.tail_station()
	game.step(STEP * 0.25)
	var early_travel := session.head_station() - start_head
	_check(is_equal_approx(early_travel, Session.CELL_SIZE * 0.34375)
		and is_equal_approx(session.tail_station() - start_tail, early_travel),
		"Game must default to Quick glide for both the head and tail.")
	game.step(STEP * 0.5)
	var late_start := session.head_station()
	game.step(STEP * 0.25)
	_check(is_equal_approx(session.head_station() - late_start, Session.CELL_SIZE * 0.15625),
		"Quick glide must ease into the next tile.")
	_check(session.cells[0] == Vector2i(4, 5), "WASD must start play on the same board.")
	var tail_before_food := session.tail_station()
	var half_growth := _quick_time_at(0.5)
	game.step(half_growth)
	var growing_pattern := await _body_diamonds(game)
	_check(growing_pattern == short_pattern, "Diamonds must follow the head while the tail holds during growth.")
	game.step(STEP - half_growth)
	_check(session.cells[0] == Vector2i(5, 5) and session.score == 1, "The first fruit must score.")
	_check(session.cells.size() == initial_cells.size() + 1 and is_equal_approx(session.tail_station(), tail_before_food),
		"The tail must stay put during growth.")
	_check(not session.cells.has(session.fruit), "New fruit must spawn in a free cell.")
	var grown_pattern := await _body_diamonds(game)
	_check(grown_pattern == short_pattern, "The bite must preserve the rendered diamond spacing and phase behind the head.")

	# Fix the next fruit away from the test path after checking random placement.
	session.fruit = Vector2i(7, 2)
	var head := snake.get_node("Outline/Head") as Sprite2D
	var bandana := snake.get_node("BandanaOutline/Bandana") as Sprite2D
	var before_turn := session.head_station()
	var straight_motif: Vector4 = bandana.material.get_shader_parameter("motif_rect")
	_press(KEY_UP)
	_check(snake._facing == "right-up-early" and head.transform.is_equal_approx(bandana.transform)
		and session.head_station() == before_turn,
		"Steering up must immediately show the first Right to Up drawing.")
	_check(bandana.material.get_shader_parameter("motif_rect") != straight_motif,
		"The motif must follow the registered cloth on the turn drawing.")
	_press(KEY_LEFT)
	_check(snake._facing == "right-up-early", "A second queued turn must keep the first drawing.")
	var corner_midpoint := _quick_time_at(0.5)
	game.step(corner_midpoint)
	_check(snake._facing == "up-right", "The first drawing must lead into the registered diagonal.")
	_check(session.direction_at(session.head_station()).is_equal_approx(Vector2(1, -1).normalized()),
		"The head must follow the arc through the first corner.")
	var midway := session.head_station()
	_press(KEY_SPACE)
	game.step(STEP)
	_check(session.phase == Session.Phase.PAUSED and session.head_station() == midway,
		"Pause must freeze the snake inside the corner.")
	_press(KEY_SPACE)
	game.step(STEP * 2.0 - corner_midpoint)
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
	var board := game.get_node("Board") as Control
	var board_bounds := Rect2i(board.get_rect())
	_check(board.size == Vector2(Session.BOARD_SIZE) * Session.CELL_SIZE
		and is_equal_approx(session.point_at(session.head_station()).x, board.size.x),
		"The last column must be a full cell and a straight wall hit must reach its visible edge.")
	var with_crash := await _viewport_pixels()
	snake.hide()
	var without_crash := await _viewport_pixels()
	snake.show()
	var right_margin := Rect2i(board_bounds.end.x, board_bounds.position.y,
		with_crash.get_width() - board_bounds.end.x, board_bounds.size.y)
	_check(with_crash.get_region(right_margin).get_data() != without_crash.get_region(right_margin).get_data(),
		"The snake must remain visible beyond the grid when it hits the wall.")
	_check(current_scene == game and game.snake == snake, "Restart and collisions must not reload the scene.")

	_press(KEY_R)
	_press(KEY_D)
	game.step(STEP * 0.5)
	var approach := session.head_station()
	var profile_texture := head.texture
	_press(KEY_S)
	_check(head.texture != profile_texture and snake._facing == "right-down-early"
		and session.head_station() == approach,
		"Down must immediately show the first Right to Down drawing before the snake moves.")
	game.step(STEP * 0.5)
	_check(snake._facing == "right-down-early", "The first drawing must hold through the straight approach.")
	var down_cels := ["right-down-early", "down-right", "right-down-late", "down"]
	for index in down_cels.size():
		game.step(_quick_time_at((index + 1) * 0.25) - _quick_time_at(index * 0.25))
		_check(snake._facing == down_cels[index], "Right to Down must show %s in sequence." % down_cels[index])
	_check_all_turn_cels(game)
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
	# Put the second pickup on the remaining straightaway.
	session.fruit = Vector2i(6, 5)
	game.step(STEP)
	_check(session.score == 2 and session.cells.size() == initial_cells.size() + 2,
		"Collecting the second food must still score and grow the snake.")
	_check(game._forage.texture == game.FORAGE_ENTRANCES
		and game._forage.region_rect.position == Vector2(0, session.forage_type * game.FORAGE_CEL.y),
		"The new pickup must spawn on its matching entrance frame.")
	# Stage a scarab away from the snake so only its poses change the crop.
	session.fruit = Vector2i(4, 2)
	session.forage_type = Session.INSECT_FIRST
	game._refresh_forage()
	game.step(game.ENTRANCE_SECONDS)
	_check(game._forage_frame() == Vector2i(0, 3), "The scarab must settle into its resting pose.")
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
	_check(game._forage.region_rect.position == Vector2(0, session.forage_type * game.FORAGE_CEL.y),
		"Restart must play the starting pickup's entrance.")
	session.forage_type = Session.INSECT_FIRST + 1 # Moth
	session.fruit = Vector2i.ZERO
	game._forage_time = game.ENTRANCE_SECONDS + game.INSECT_POSE_SECONDS * 2.1
	game._refresh_forage()
	var with_moth := await _pickup_pixels(game)
	session.fruit = Session.NO_FRUIT
	game._refresh_forage()
	var without_moth := await _viewport_pixels()
	var board_origin := Vector2i(board.position)
	var cell_center := board_origin + Vector2i(Session.cell_center(Vector2i.ZERO).round())
	var plain_cel := without_moth.get_region(Rect2i(cell_center - game.FORAGE_CEL / 2, game.FORAGE_CEL))
	var margin := Rect2i(0, 0, game.FORAGE_CEL.x / 2 - (cell_center.x - board_origin.x), game.FORAGE_CEL.y)
	_check(with_moth.get_data() != plain_cel.get_data(), "The open moth must remain visible at the edge.")
	_check(with_moth.get_region(margin).get_data() != plain_cel.get_region(margin).get_data(),
		"The moth's open wing must draw past the board edge.")
	await _check_head_overlap(game)
	await _check_shadow_gap(game)
	_check_late_steering(game)
	if not _failed:
		print("PASS: player pack verified mouse, touch, and keyboard steering, growth, collisions, restart, forage, head overlap ink, and shadow coverage.")
	quit(int(_failed))


func _check_touch_steering(game: Game) -> void:
	var joystick := game._joystick
	var session := game.session
	var origin := (game.get_node("Title") as Label).position + Vector2(68, 18)
	_check(not joystick.visible, "The joystick must start hidden.")
	var before := await _viewport_pixels()
	_touch(2, origin, true)
	_check(joystick.visible and joystick.position == origin and session.phase == Session.Phase.READY,
		"Touching the HUD must show the joystick at the finger without starting the snake.")
	var image := await _viewport_pixels()
	_check(image.get_pixelv(Vector2i(origin)) != before.get_pixelv(Vector2i(origin)),
		"The joystick handle must draw over the HUD.")
	_drag(2, origin + Vector2(0, 4))
	_touch(3, Vector2(200, 300), true)
	_drag(3, Vector2(200, 260))
	_touch(3, Vector2(200, 260), false)
	_check(session.phase == Session.Phase.READY and joystick.visible and joystick.position == origin,
		"Small drags and other fingers must leave the first touch in control.")
	_drag(2, origin + Vector2(8, 95))
	_check(session.phase == Session.Phase.RUNNING and session.upcoming_turn() == Vector2i.DOWN
		and is_equal_approx(joystick._offset.length(), joystick.TRAVEL),
		"A drag must start the snake along the dominant axis and clamp the handle travel.")
	game.step(STEP)
	_drag(2, origin + Vector2(90, 20))
	game.step(STEP)
	_check(session.heading == Vector2i.RIGHT, "Changing the drag direction must steer on the same touch.")
	_touch(2, origin, false)
	_check(not joystick.visible, "Releasing the controlling finger must hide the joystick.")
	game.step(STEP * 5.0)
	_check(session.phase == Session.Phase.LOST, "Releasing the stick must let the snake keep moving.")
	var next_origin := game._status.position + Vector2(494, 1)
	_touch(0, next_origin, true)
	_check(session.phase == Session.Phase.READY and joystick.visible and joystick.position == next_origin,
		"The first touch after a loss must reset the run and anchor the stick at the new spot.")
	_touch(0, next_origin, false, true)
	_check(not joystick.visible, "A canceled touch must clear the joystick.")
	_press(KEY_R)


func _touch(index: int, at: Vector2, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	event.canceled = canceled
	root.push_input(event, true)


func _drag(index: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	root.push_input(event, true)


func _check_mouse_steering(game: Game) -> void:
	var joystick := game._joystick
	var origin := (game.get_node("Title") as Label).position + Vector2(254, 18)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = origin
	click.pressed = true
	click.device = InputEvent.DEVICE_ID_EMULATION
	root.push_input(click, true)
	_check(not joystick.visible, "A mouse event synthesized from touch must not claim the stick.")
	click.device = 0
	root.push_input(click, true)
	_check(joystick.visible and joystick.position == origin and game.session.phase == Session.Phase.READY,
		"A left click must anchor the stick at the cursor without starting the snake.")
	_touch(2, Vector2(200, 200), true)
	_touch(2, Vector2(200, 200), false)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = origin + Vector2(4, 65)
	root.push_input(motion, true)
	game.step(STEP)
	_check(joystick.visible and joystick.position == origin and game.session.heading == Vector2i.DOWN,
		"Dragging with the left button must steer while the joystick stays anchored.")
	click.position = motion.position
	click.pressed = false
	root.push_input(click, true)
	_check(not joystick.visible, "Releasing the left button must hide the stick.")
	root.push_input(motion, true)
	_check(not joystick.visible, "Mouse motion after release must leave the stick hidden.")
	_press(KEY_R)


func _check_all_turn_cels(game: Game) -> void:
	var head := game.snake.get_node("Outline/Head") as Sprite2D
	var cloth := game.snake.get_node("BandanaOutline/Bandana") as Sprite2D
	for route in Routes.ROUTES.values():
		var entry: String = route.facings[0]
		var exit: String = route.facings[2]
		_press(KEY_R)
		game.session.fruit = Session.NO_FRUIT
		_press(KEY_RIGHT)
		game.step(STEP * 2.0)
		if entry == "left":
			_press(KEY_UP)
			game.step(STEP)
		if entry != "right":
			_press(Steering.DIRECTION_KEYS[entry])
			game.step(STEP * 2.0)
		_press(Steering.DIRECTION_KEYS[exit])
		var cels := [
			Routes.inbetween_facing(entry, exit, Routes.Cel.EARLY), route.facings[1],
			Routes.inbetween_facing(entry, exit, Routes.Cel.LATE), exit,
		]
		for index in cels.size():
			game.step(_quick_time_at((index + 1) * 0.25) - _quick_time_at(index * 0.25))
			_check(game.snake._facing == cels[index] and head.texture != null and cloth.texture != null,
				"%s must render the head and bandana for %s." % [route.name, cels[index]])


func _quick_time_at(distance_fraction: float) -> float:
	# Invert the Quick glide curve to sample a specific position on the rail.
	return STEP * (1.5 - sqrt(2.25 - 2.0 * distance_fraction))


func _check_late_steering(game: Game) -> void:
	var session := game.session
	_press(KEY_R)
	session.fruit = Vector2i(4, 5)
	_press(KEY_RIGHT)
	var start_tail := session.tail_station()
	var late_press := _quick_time_at(0.18)
	var midway := _quick_time_at(0.5)
	game.step(late_press)
	var station := session.head_station()
	var ground := session.point_at(station)
	_press(KEY_DOWN)
	_check(session.point_at(station).is_equal_approx(ground)
		and session.tail_station() == start_tail,
		"A late turn must preserve the current rail position and tail position.")
	_press(KEY_LEFT)
	game.step(midway - late_press)
	_check(session.direction_at(session.head_station()).is_equal_approx(Vector2(1, 1).normalized()),
		"The head must travel through the tighter corner on the current step.")
	game.step(STEP - midway)
	_check(session.cells[0] == Vector2i(3, 6) and session.score == 0
		and is_equal_approx(session.tail_station(), start_tail + Session.CELL_SIZE),
		"A late turn must take the current corner and update the predicted pickup.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(2, 6), "The next queued turn must follow the late corner.")

	_press(KEY_R)
	session.fruit = Vector2i(3, 6)
	_press(KEY_RIGHT)
	game.step(late_press)
	var moving_tail := session.tail_station()
	_press(KEY_DOWN)
	game.step(STEP - late_press)
	_check(session.cells[0] == Vector2i(3, 6) and session.score == 1
		and is_equal_approx(session.tail_station(), moving_tail),
		"A late turn into food must grow without moving the tail backward.")
	session.fruit = Session.NO_FRUIT
	game.step(STEP)
	_check(is_equal_approx(session.head_station() - session.tail_station(),
		(session.cells.size() - 1) * Session.CELL_SIZE),
		"After a late pickup, the rendered body must settle at the new grid length.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 0.5)
	_press(KEY_DOWN)
	game.step(STEP * 0.5)
	_check(session.cells[0] == Vector2i(4, 5), "A press after the turn window must finish the straight step.")
	game.step(STEP)
	_check(session.cells[0] == Vector2i(4, 6), "A press after the turn window must take the next corner.")

	_press(KEY_R)
	session.fruit = Session.NO_FRUIT
	_press(KEY_RIGHT)
	game.step(STEP * 4.0 + late_press)
	_press(KEY_UP)
	game.step(STEP - late_press)
	_check(session.cells[0] == Vector2i(7, 4) and session.phase == Session.Phase.RUNNING,
		"A turn within the window must still avoid the wall.")
	_press(KEY_RIGHT)
	game.step(STEP)
	var impact := session.point_at(session.head_station())
	var right_edge := Session.cell_center(Vector2i(7, 4)) + Vector2.RIGHT * Session.CELL_SIZE * 0.5
	_check(session.collision == Session.Collision.WALL and impact.is_equal_approx(right_edge)
		and session.direction_at(session.head_station()).is_equal_approx(Vector2.RIGHT),
		"Turning out of the last column must reach the right wall facing the impact.")


func _check_head_overlap(game: Game) -> void:
	_press(KEY_R)
	var moves: Array[Key] = [KEY_RIGHT, KEY_RIGHT, KEY_UP, KEY_LEFT, KEY_LEFT, KEY_LEFT, KEY_DOWN, KEY_RIGHT]
	var pickups := {0: Session.FIRST_FRUIT, 1: Session.FIRST_FRUIT, 2: Vector2i(5, 4), 3: Vector2i(4, 4)}
	# Grow into the upper row, then follow it east on the row immediately below.
	for index in range(moves.size()):
		game.session.fruit = pickups.get(index, Session.NO_FRUIT)
		_press(moves[index])
		game.step(STEP)
	_check(game.session.cells[0] == Vector2i(3, 5) and game.session.phase == Session.Phase.RUNNING,
		"The hairpin must place the head in front of the parallel body segment.")

	var head := game.snake.get_node("Outline/Head") as Sprite2D
	var crown := Vector2i(head.global_position) + Vector2i(98, 15)
	var image := await _viewport_pixels()
	var ink := Color8(30, 34, 25)
	_check(image.get_pixelv(crown).is_equal_approx(ink)
		and image.get_pixelv(crown + Vector2i.DOWN).is_equal_approx(ink)
		and not image.get_pixelv(crown + Vector2i(0, 4)).is_equal_approx(ink),
		"The crown must retain its two-pixel outline where the head covers the body.")
	var body := game.snake.get_node("Outline/Body") as CanvasItem
	head.hide()
	var body_only := await _viewport_pixels()
	body.hide()
	var without_body := await _viewport_pixels()
	body.show()
	head.show()
	_check(not body_only.get_pixelv(crown).is_equal_approx(without_body.get_pixelv(crown)),
		"The sampled crown edge must overlap the painted trail.")


func _check_shadow_gap(game: Game) -> void:
	_press(KEY_R)
	var session := game.session
	var moves: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN,
		Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT]
	for direction in moves:
		session.fruit = session.cells[0] + direction
		session.steer(direction)
		game.step(STEP)
	session.fruit = Session.NO_FRUIT
	session.steer(Vector2i.DOWN)
	_check(session.upcoming_turn() == Vector2i.ZERO, "Do not preview a turn into the body.")
	game.step(STEP * 0.35)

	var snake := game.snake
	_check(snake._facing == "left", "Approaching a self-collision must keep the pre-move facing.")
	var shadow := snake.get_node("Shadow") as CanvasItem
	var outline := snake.get_node("Outline") as CanvasItem
	var bandana := snake.get_node("BandanaOutline") as CanvasItem
	outline.hide()
	bandana.hide()
	# Sample the exposed floor inside the closed loop in the shadow.
	var gap := Vector2i(snake.to_global(Vector2(404, 445)))
	for expected_phase in [Session.Phase.RUNNING, Session.Phase.LOST]:
		_check(session.phase == expected_phase, "The path must approach and then hit the body.")
		var contact := Vector2i(snake.to_global(session.point_at(session.head_station()) + Vector2(6, 18)))
		var shadow_on := await _viewport_pixels()
		shadow.hide()
		var shadow_off := await _viewport_pixels()
		shadow.show()
		_check(shadow_on.get_pixelv(gap) == shadow_off.get_pixelv(gap),
			"The floor inside the shadow loop must stay clear before and after impact.")
		_check(shadow_on.get_pixelv(contact) != shadow_off.get_pixelv(contact),
			"The shadow under the snake must still darken the floor.")
		if expected_phase == Session.Phase.RUNNING:
			game.step(STEP * 0.65)
	_check(session.collision == Session.Collision.TAIL, "The loop must end in a body collision.")
	var head := snake.get_node("Outline/Head") as Sprite2D
	_check(head.texture == snake.FALLEN_POSES[2][0], "The fallen head must retain the pre-move facing.")
	var ground := session.point_at(session.head_station())
	var unadjusted := (ground - Vector2(snake.FALLEN_POSES[2][1])).round()
	_check(head.position.x > unadjusted.x and is_equal_approx(head.position.y, unadjusted.y),
		"The fallen west-facing head must pull back from the older body without rising off the floor.")
	var body: Array = snake._body._skin.mesh.surface_get_arrays(0)
	var cap: PackedVector2Array = body[Mesh.ARRAY_VERTEX]
	var face := head.texture.get_image()
	_check(snake.FallenFit._covers_cap(face, head.position, cap),
		"The pulled-back head must still cover the neck cap.")
	outline.show()
	bandana.show()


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
	var centerline: PackedVector2Array = game.snake.pose.centerline
	var length: float = game.snake.pose.length
	var growth := roundi(length) - (Session.START_CELLS.size() - 1) * int(Session.CELL_SIZE)
	var starts: Array[int] = []
	var was_gold := false
	# Sample the same straight flank behind the head before, during, and after growth.
	for sample in range(55, 141):
		var offset := sample + growth
		var section := float(offset) / length * (centerline.size() - 1)
		var index := floori(section)
		var center_y := lerpf(centerline[index].y, centerline[index + 1].y, section - index)
		var y := floori(board.position.y + center_y) - 3
		var pixel := image.get_pixel(floori(tail.x) + offset, y)
		var is_gold := pixel.r8 >= 135 and pixel.r8 > pixel.g8 + 13 and pixel.r8 > pixel.b8 + 40
		if is_gold and not was_gold:
			starts.append(sample)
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
