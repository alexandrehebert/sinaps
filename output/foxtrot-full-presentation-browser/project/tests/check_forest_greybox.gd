extends SceneTree

const Session := preload("res://game/sluice/play/sluice_session.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const PREVIEW := preload("res://debug/sluice/sluice_forest_greybox.tscn")
const STEP := 1.0 / Session.STEPS_PER_SECOND
const DIR := {"R": Vector2i.RIGHT, "L": Vector2i.LEFT, "U": Vector2i.UP, "D": Vector2i.DOWN}

var failed := false
var normal: Game
var preview: Node2D
var game: Game
var model: Session


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	preview = PREVIEW.instantiate()
	root.add_child(preview)
	for index in Flow.LEVELS.size():
		preview._open_level(index)
		game = preview.game
		game.set_physics_process(false)
		normal = (load(Flow.LEVELS[index]) as PackedScene).instantiate()
		root.add_child(normal)
		normal.set_physics_process(false)
		var model_host := (load(Flow.LEVELS[index]) as PackedScene).instantiate() as Game
		root.add_child(model_host)
		model = model_host.session
		model_host.free()
		for candidate: Game in [normal, game]:
			candidate.session._rng.seed = 42
			candidate.session._forage_bag.clear()
			candidate.session._previous_forage = -1
			candidate._restart()
		_reset_model()
		_compare("initial map %d" % index)
		_check_sampling_is_read_only()
		_check(preview.presentation.enabled and not game._board.visible
			and not game._floor.visible and not game.get_node("VortexWarp").visible
			and not game._floor_warp_layer.visible,
			"Greybox replaces the world canvas without hiding the HUD.")
		_check(game._score.visible and game._minimap.visible, "HUD and minimap remain active.")
		if index == 0:
			for seed_value in [3, 17, 91, 2048]:
				for candidate: Game in [normal, game]:
					candidate.session._rng.seed = seed_value
					candidate.session._forage_bag.clear()
					candidate.session._previous_forage = -1
					candidate._restart()
				model._rng.seed = seed_value
				model._forage_bag.clear()
				model._previous_forage = -1
				model.reset()
				_compare("randomized food seed %d" % seed_value)
				var sampled_food: Array[Vector2i] = []
				sampled_food.assign(game.session.placed_forage.keys())
				_follow_first_bites_food(sampled_food)
				_step_both(Session.DOOR_ALIGN_SECONDS + Session.DOOR_USE_SECONDS
					+ Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS + STEP)
				_check(game.session.phase == Session.Phase.WON,
					"Randomized seed %d must complete in both presentations." % seed_value)
			for candidate: Game in [normal, game]:
				candidate.session._rng.seed = 42
				candidate._restart()
			_reset_model()
			var locale := TranslationServer.get_locale()
			TranslationServer.set_locale("fr")
			normal._refresh_status()
			game._refresh_status()
			_check(normal._status.text == game._status.text and game._status.text.contains("Aliments"),
				"Both presentations keep the localized gameplay status.")
			TranslationServer.set_locale(locale)
			normal._refresh_status()
			game._refresh_status()
		if index == 4:
			_check(not (preview.get_node("ModeHint") as Label).get_global_rect().intersects(
				game._objective.get_global_rect()),
				"Diagnostic controls do not cover the Threefold Gate objective.")
		preview._unhandled_key_input(_key(KEY_G))
		_check(game._board.visible and game._floor.visible and not preview.presentation.visible,
			"The artwork can be restored in the same run.")
		preview._unhandled_key_input(_key(KEY_G))
		var frozen_head := game.snake._head.position
		var frozen_idle := game.snake._ready_time
		var frozen_mist := game._mist_time
		_keyboard_move_right()
		_check(game.snake._head.position == frozen_head and game.snake._ready_time == frozen_idle
			and game._mist_time == frozen_mist and normal._mist_time > frozen_mist,
			"Diagnostic play advances the session without advancing hidden artwork.")
		preview.presentation.set_enabled(false)
		_check(game.snake._head.position != frozen_head and game._board.visible,
			"Restoring artwork immediately samples the current gameplay pose.")
		preview.presentation.set_enabled(true)
		for candidate: Game in [normal, game]:
			candidate._unhandled_key_input(_key(KEY_SPACE))
		model.toggle_pause()
		var paused_station := game.session.head_station()
		_step_both(STEP)
		_check(game.session.phase == Session.Phase.PAUSED
			and is_equal_approx(game.session.head_station(), paused_station),
			"Pause holds the same run in either presentation.")
		preview.presentation.set_enabled(false)
		preview.presentation.set_enabled(true)
		for candidate: Game in [normal, game]:
			candidate._unhandled_key_input(_key(KEY_SPACE))
			candidate.session._rng.seed = 42
			candidate.session._forage_bag.clear()
			candidate.session._previous_forage = -1
			candidate._unhandled_key_input(_key(KEY_R))
		model.toggle_pause()
		_reset_model()
		_compare("restart after pause")
		match index:
			0:
				_first_bites()
			1:
				_move(Vector2i.RIGHT, 3)
				_move(Vector2i.UP, 1)
				_move(Vector2i.LEFT, 1)
				_move(Vector2i.UP, 5)
			2:
				_move(Vector2i.RIGHT, 2)
				_move(Vector2i.RIGHT, 1)
				_check(preview.presentation.trail_paths(game.session).size() == 2,
					"A crossing draws two separate snake trails, not a line across the chasm.")
				preview.presentation.set_enabled(false)
				_check(game._board.visible and game.get_node("VortexWarp").visible,
					"Artwork and its vortex warp return during a split crossing.")
				preview.presentation.set_enabled(true)
				_move(Vector2i.RIGHT, 1)
				_move(Vector2i.UP, 4)
			3:
				_move(Vector2i.RIGHT, 11)
				_move(Vector2i.RIGHT, 1)
				_check(preview.presentation.trail_paths(game.session).size() == 2,
					"Vortex Riff splits the diagnostic trail at the portal.")
				_move(Vector2i.RIGHT, 4)
				_move(Vector2i.DOWN, 2)
				_move(Vector2i.RIGHT, 6)
				_move(Vector2i.UP, 4)
			4:
				_follow("DRRRRRRRRRUULLLLLLLLUULUURRRRRRRRDDDDDLLLLLLUUUUUURRRU")
		_step_both(Session.DOOR_ALIGN_SECONDS + Session.DOOR_USE_SECONDS
			+ Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS + STEP)
		_check(game.session.phase == Session.Phase.WON,
			"Map %d must complete its existing winning route." % index)
		preview.presentation.set_enabled(false)
		_check_restored_art()
		_compare("art after win")
		preview.presentation.set_enabled(true)
		game._restart()
		_check(preview.presentation.enabled and not game._board.visible
			and game.session.phase == Session.Phase.READY,
			"Restart preserves the selected presentation.")
		if index + 1 < Flow.LEVELS.size():
			game._next_level.pressed.emit()
			await process_frame
			await process_frame
			_check(preview.level_index == index + 1 and preview.game.scene_file_path == Flow.LEVELS[index + 1]
				and preview.presentation.enabled and get_meta(Flow.LEVEL_SELECTION, -1) == index + 1,
				"Next Level retains the diagnostic mode and campaign selection.")
		normal.queue_free()
	preview._unhandled_key_input(_key(KEY_4))
	_check(preview.level_index == 3 and preview.game.scene_file_path == Flow.VORTEX_RIFF,
		"Number shortcuts select the existing Forest map.")
	_check_loss_switch()
	preview.queue_free()
	if not failed:
		print("PASS: all five Forest greybox routes match the artwork presentation.")
	quit(int(failed))


func _first_bites() -> void:
	var food := [Vector2i(3, 3), Vector2i(6, 5), Vector2i(9, 2)]
	for candidate: Game in [normal, game]:
		candidate.session.placed_forage.clear()
		for index in food.size():
			candidate.session.placed_forage[food[index]] = Session.FIRST_BITES_FOOD[index]
		candidate.session.forage_altars.assign(candidate.session.placed_forage)
	model.placed_forage.assign(game.session.placed_forage)
	model.forage_altars.assign(model.placed_forage)
	_follow_first_bites_food(food)


func _follow_first_bites_food(food: Array) -> void:
	for cell: Vector2i in food:
		_move(Vector2i.RIGHT, cell.x - game.session.cells[0].x)
		var vertical := cell.y - game.session.cells[0].y
		_move(Vector2i(0, signi(vertical)), absi(vertical))
		preview.presentation.set_enabled(false)
		_check_restored_art()
		preview.presentation.set_enabled(true)
	_move(Vector2i.RIGHT, game.session.board_size.x - 1 - game.session.cells[0].x)
	_move(Vector2i.UP, game.session.cells[0].y)
	_move(Vector2i.LEFT, game.session.cells[0].x - game.session.door_cell.x)
	_move(Vector2i.UP, 1)


func _keyboard_move_right() -> void:
	var press := _key(KEY_RIGHT)
	var release := _key(KEY_RIGHT)
	release.pressed = false
	for candidate: Game in [normal, game]:
		candidate._unhandled_key_input(press)
		candidate._unhandled_key_input(release)
	model.steer(Vector2i.RIGHT)
	_step_both(STEP)


func _follow(route: String) -> void:
	for key in route:
		_move(DIR[key], 1)


func _move(direction: Vector2i, count: int) -> void:
	for index in count:
		for candidate: Game in [normal, game]:
			candidate._steer(direction)
		model.steer(direction)
		var scale := Session.PORTAL_STEP_SCALE if game.session._can_enter_vortex(game.session.cells[0]) else 1.0
		_step_both(STEP * scale)


func _step_both(delta: float) -> void:
	normal.step(delta)
	game.step(delta)
	model.advance(delta)
	_compare("step")


func _compare(label: String) -> void:
	var a := normal.session
	var b := game.session
	_check(a.cells == b.cells and a.heading == b.heading and a.phase == b.phase
		and a.collision == b.collision and a.score == b.score and a.fruit == b.fruit
		and a.forage_type == b.forage_type and a.placed_forage == b.placed_forage
		and a.has_key == b.has_key and a.door_open == b.door_open
		and a.is_door_opening() == b.is_door_opening()
		and is_equal_approx(a.head_station(), b.head_station())
		and is_equal_approx(a.tail_station(), b.tail_station())
		and normal._board.position == game._board.position
		and normal._minimap._camera_rect == game._minimap._camera_rect
		and normal._score.text == game._score.text and normal._status.text == game._status.text
		and normal._vortex_visuals.entry_aperture == game._vortex_visuals.entry_aperture
		and normal._vortex_visuals.exit_aperture == game._vortex_visuals.exit_aperture,
		"Gameplay differs after " + label)
	if preview.presentation.enabled:
		_check(not game._board.visible and not game._floor.visible
			and not game.get_node("VortexWarp").visible and not game._floor_warp_layer.visible,
			"Art canvases must stay hidden while the diagnostic adapter is active.")
	_check(a.cells == model.cells and a.heading == model.heading and a.phase == model.phase
		and a.collision == model.collision and a.score == model.score and a.fruit == model.fruit
		and a.forage_type == model.forage_type and a.placed_forage == model.placed_forage
		and a.has_key == model.has_key and a.door_open == model.door_open
		and a.is_door_opening() == model.is_door_opening()
		and is_equal_approx(a.head_station(), model.head_station())
		and is_equal_approx(a.tail_station(), model.tail_station()),
		"Standalone session differs after " + label)


func _reset_model() -> void:
	model._rng.seed = 42
	model._forage_bag.clear()
	model._previous_forage = -1
	model.reset()


func _check_sampling_is_read_only() -> void:
	var cells := model.cells.duplicate()
	var food := model.placed_forage.duplicate()
	var fruit := model.fruit
	var head := model.head_station()
	var tail := model.tail_station()
	var phase := model.phase
	for index in 3:
		RunPose.camera_focus(model)
		RunPose.opening_look_weight(model)
		RunPose.door_entry_stretch(model, model.point_at(head).y)
		RunPose.door_depth_at(model, head)
		PortalPose.contacts(model)
		PortalPose.approach_field(model)
		PortalPose.visual_pull(model)
		PortalPose.upright_floor(model, head)
	_check(model.cells == cells and model.placed_forage == food and model.fruit == fruit
		and model.head_station() == head and model.tail_station() == tail and model.phase == phase,
		"Sampling presentation state must not mutate the standalone run.")


func _check_restored_art() -> void:
	if game._court_exit != null:
		_check(game._court_exit.get_node("Key").visible == normal._court_exit.get_node("Key").visible
			and game._door_opening.visible == normal._door_opening.visible,
			"Restored artwork reflects the live key and door state.")
	for item in game._placed_food:
		_check(game._placed_food[item].visible == normal._placed_food[item].visible,
			"Restored artwork reflects collected food.")
	for index in game._pressure_plate_sprites.size():
		_check(game._pressure_plate_sprites[index].frame == normal._pressure_plate_sprites[index].frame,
			"Restored artwork reflects live pressure plates.")


func _check_loss_switch() -> void:
	preview._open_level(0)
	game = preview.game
	game.set_physics_process(false)
	game._steer(Vector2i.UP)
	game.step(STEP * 11.0)
	_check(game.session.phase == Session.Phase.LOST and not game._loss_fade.visible,
		"Diagnostic loss does not require the hidden artwork pose.")
	preview.presentation.set_enabled(false)
	_check(game._loss_fade.visible and game.snake._defeated,
		"Restoring artwork after loss creates its current defeat pose and fade.")
	preview.presentation.set_enabled(true)
	_check(not game._loss_fade.visible, "Diagnostic mode removes the artwork loss mask.")


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	return event


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
