extends SceneTree
## Check the live snake's rail, body mesh and motion at reproducible game steps.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := Game.Session
const STEP := 1.0 / Session.STEPS_PER_SECOND
var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://game/sluice/play/sluice_board.tscn")
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	var session := game.session
	game._steer(Vector2i.RIGHT)
	game.step(STEP * 0.5)
	_check(is_equal_approx(session.head_station(), 38.75) and session.cells[0] == Vector2i(3, 5),
		"Quick glide advances 0.625 cells at half a tick, before committing the cell.")
	game.step(STEP * 1.5)
	_check(session.cells[0] == Vector2i(5, 5) and session.score == 1 and session.cells.size() == 5
		and is_equal_approx(session.head_station() - session.tail_station(), 4.0 * Session.CELL_SIZE),
		"The pickup holds the tail, grows the rail and scores at the step boundary.")
	session.fruit = Session.NO_FRUIT
	game._steer(Vector2i.UP)
	game.step(STEP * 0.4)
	_check(session.direction_at(session.head_station()).x > 0.0
		and session.direction_at(session.head_station()).y < 0.0, "The turn has a continuous diagonal tangent.")
	_check_mesh(game, false)
	var turning_centerline: PackedVector2Array = game.snake.pose.centerline
	var flutter: Vector2 = game.snake._body.wobble.bandana_flutter()
	_check(flutter.length() > 0.1, "Travel contributes secondary cloth motion at the turn.")
	var held_station := session.head_station()
	session.toggle_pause()
	game.step(STEP * 2.0)
	_check(session.head_station() == held_station and game.snake.pose.centerline == turning_centerline
		and game.snake._body.wobble.bandana_flutter() == flutter, "Pause holds rail, mesh and cloth phase.")
	session.toggle_pause()
	game.step(STEP * 0.6)
	_check(session.cells[0] == Vector2i(5, 4) and session.heading == Vector2i.UP, "Resume finishes the same turn.")
	_profile(game, "grown turn")

	change_scene_to_file(Game.SceneFlow.PORTAL_LEVEL)
	await scene_changed
	game = current_scene as Game
	game.set_physics_process(false)
	session = game.session
	game._steer(Vector2i.RIGHT)
	game.step(STEP * 2.0)
	var duration := STEP * session.portal_step_scale()
	game.step(duration * 0.49)
	_check(absf(session.portal_distance_at(session.head_station())) < Session.CELL_SIZE * 0.025,
		"Half the longer portal step reaches the throat at the linear crossing fraction.")
	var station := session.head_station() - 17.0
	var logical := session.point_at(station)
	var coil: Vector2 = game.snake._body._rail_point(station)
	var tangent: Vector2 = game.snake._body._rail_tangent(station)
	_check(logical.distance_to(Vector2(261.38, 217.0)) < 0.01
		and coil.distance_to(Vector2(295.7565, 211.5516)) < 0.01
		and tangent.distance_to(Vector2(-0.079185, 0.99686)) < 0.001,
		"The logical rail, painted intake position and coil tangent match the pre-refactor pose.")
	game.step(duration * 0.51)
	_check(session.cells[0] == Vector2i(10, 3) and session.crossing_pending(false),
		"The head reaches the amber bank while the tail remains in flight.")
	_check_mesh(game, true)
	_profile(game, "portal split")
	game.step(STEP)
	game._steer(Vector2i.UP)
	game.step(STEP * 3.0)
	_check(not session.crossing_pending(false), "The portal rail releases after tail clearance.")
	_check_mesh(game, false)
	if not _failed:
		print("PASS: quick glide, turn, growth, pause, cloth motion, and split snake meshes.")
	quit(int(_failed))


func _check_mesh(game: Game, split: bool) -> void:
	var snake := game.snake
	var pose := snake.pose
	var sections: int = snake._body.sample_count
	var skin: Array = snake._body._skin.mesh.surface_get_arrays(0)
	var shadow: Array = snake._body_shadow.mesh.surface_get_arrays(0)
	_check(pose.centerline.size() == sections + 1 and pose.cuts.size() == int(split),
		"The sampled centerline has one break only during a split crossing.")
	_check(pose.indices.size() == (sections - int(split)) * 6
		and skin[Mesh.ARRAY_INDEX] == pose.indices and shadow[Mesh.ARRAY_INDEX] == pose.indices,
		"Skin and shadow share the same triangles, with no strip joining the two mouths.")
	_check(skin[Mesh.ARRAY_CUSTOM0].size() == (sections + 1) * 2,
		"The skin carries a ground depth for both vertices of every section.")


func _profile(game: Game, label: String) -> void:
	if "--profile-snake" not in OS.get_cmdline_user_args():
		return
	for sample in 8:
		game.snake.render_pose()
	var before := Time.get_ticks_usec()
	for sample in 120:
		game.snake.render_pose()
	print("Snake pose CPU %s: %.1f us/pose over 120 frozen poses" % [
		label, (Time.get_ticks_usec() - before) / 120.0])


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)
