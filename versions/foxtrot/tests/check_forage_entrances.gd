extends SceneTree
## Headless check for the forage entrance clock and the handoff to the idle atlas.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	create_timer(10.0).timeout.connect(func() -> void:
		push_error("Timed out waiting for the forage test scene.")
		quit(1)
	)
	var main: String = ProjectSettings.get_setting_with_override("application/run/main_scene")
	if change_scene_to_file(main) != OK:
		_check(false, "The configured main scene must load.")
		quit(1)
		return
	await scene_changed
	if main == SceneFlow.DEBUG:
		# The Debug button waits for a rendered preview. Use its scene
		# transition directly when running without a renderer.
		SceneFlow.open_game(self, SceneFlow.Routes.Id.DOWN_LEFT)
		await scene_changed

	var game := current_scene as Game
	if game == null:
		_check(false, "The Game scene must open.")
		quit(1)
		return
	game.set_physics_process(false)
	var session := game.session
	var body := game._forage
	var flecks := game._forage_flecks
	var cel := game.FORAGE_CEL
	var entrance_tick := game.ENTRANCE_SECONDS / game.ENTRANCE_FRAMES

	for index in game.FORAGE_ORDER.size():
		game._restart()
		session.score = index
		game._refresh_forage()
		var item: int = game.FORAGE_ORDER[index]
		for frame in game.ENTRANCE_FRAMES:
			_check(body.visible and body.texture == game.FORAGE_ENTRANCES
				and body.region_rect == Rect2(Vector2i(frame, item) * cel, cel),
				"Forage %d must show entrance frame %d." % [item, frame])
			_check(flecks.visible and flecks.position == body.position
				and flecks.region_rect == Rect2(Vector2i(game.ENTRANCE_FRAMES + frame, item) * cel, cel),
				"Forage %d must show the matching detail frame." % item)
			game.step(entrance_tick * (1.25 if frame == 0 else 1.0))
		_check(body.texture == game.FORAGE and not flecks.visible
			and body.region_rect == Rect2(game._forage_frame() * cel, cel),
			"Forage %d must return to its normal atlas." % item)

	game._restart()
	session.fruit = session.cells[0] + Vector2i.RIGHT
	game._refresh_forage()
	game._steer(Vector2i.RIGHT)
	game.step(entrance_tick * 2.25)
	session.toggle_pause()
	var paused_region := body.region_rect
	game.step(game.ENTRANCE_SECONDS)
	_check(body.region_rect == paused_region, "Pause must hold the entrance frame.")
	session.toggle_pause()
	game.step(1.0 / Session.STEPS_PER_SECOND - entrance_tick * 2.25)
	_check(session.score == 1 and body.texture == game.FORAGE_ENTRANCES
		and body.region_rect.position == Vector2(0, cel.y) and is_zero_approx(game._forage_time),
		"Collection must advance the score and start the next item at frame zero.")

	session.fruit = Session.NO_FRUIT
	game._refresh_forage()
	_check(not body.visible and not flecks.visible, "A filled board must hide both entrance layers.")
	game._restart()
	_check(body.visible and body.region_rect.position == Vector2.ZERO,
		"Restart must replay the crabapple entrance.")

	if main == SceneFlow.DEBUG:
		var back := InputEventKey.new()
		back.physical_keycode = KEY_F1
		back.pressed = true
		game._unhandled_key_input(back)
		await scene_changed
		_check(current_scene.scene_file_path == main, "F1 must return from Game to Debug.")

	if not _failed:
		print("PASS: all 15 forage entrances, pause, collection, restart, idle handoff, and configured launch flow.")
	quit(int(_failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
