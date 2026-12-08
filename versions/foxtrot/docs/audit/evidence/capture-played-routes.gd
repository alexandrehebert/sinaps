extends SceneTree
## Replay the tested Forest routes and save representative rendered states.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
const STEP := 1.0 / Session.STEPS_PER_SECOND
const OUT := "res://docs/audit/evidence/played-routes"
const DIRECTIONS := {
	"U": Vector2i.UP, "D": Vector2i.DOWN, "L": Vector2i.LEFT, "R": Vector2i.RIGHT,
}
const THREEFOLD_ROUTE := "DRRRRRRRRRUULLLLLLLLUULUURRRRRRRRDDDDDLLLL"

var route := ""
var game: Game


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT)) != OK:
		push_error("Cannot create capture directory.")
		quit(1)
		return
	change_scene_to_file(Flow.LANDING)
	await scene_changed
	(current_scene.get_node("%Next") as Button).pressed.emit()
	await scene_changed
	for index in Flow.LEVELS.size():
		var selector := current_scene
		(selector.get_node("%Levels").get_child(index) as Button).pressed.emit()
		(selector.get_node("%Play") as Button).pressed.emit()
		await scene_changed
		game = current_scene as Game
		if not _expect(game != null and game.scene_file_path == Flow.LEVELS[index], "selected campaign scene"):
			quit(1)
			return
		game.set_physics_process(false)
		game.session._rng.seed = 42
		game._restart()
		root.size = root.content_scale_size
		game._layout_view()
		route = ""
		if not await _capture("%d-spawn" % (index + 1)):
			quit(1)
			return
		var passed := false
		match index:
			0: passed = await _first_bites()
			1: passed = await _key_level()
			2: passed = await _portal_crossing()
			3: passed = await _vortex_riff()
			4: passed = await _threefold()
		if not passed or not _expect(game.session.phase == Session.Phase.WON, "level completed"):
			quit(1)
			return
		if not await _capture("%d-win" % (index + 1)):
			quit(1)
			return
		print("COMPLETED scene=", game.scene_file_path, " route=", route)
		if index + 1 < Flow.LEVELS.size():
			game._open_levels()
			await scene_changed
	print("PASS: five seeded Forest campaign routes and rendered checkpoints.")
	quit()


func _first_bites() -> bool:
	var s := game.session
	var food := s.placed_forage.keys()
	food.sort()
	print("FIRST_BITES seed=42 food=", food)
	for cell: Vector2i in food:
		_move(Vector2i.RIGHT, cell.x - s.cells[0].x)
		var vertical := cell.y - s.cells[0].y
		_move(Vector2i(0, signi(vertical)), absi(vertical))
		if not _expect(s.cells[0] == cell and s.phase == Session.Phase.RUNNING, "food reached"):
			return false
		if not await _capture("1-food-%d" % s.score):
			return false
	_move(Vector2i.RIGHT, s.board_size.x - 1 - s.cells[0].x)
	_move(Vector2i.UP, s.cells[0].y)
	_move(Vector2i.LEFT, s.cells[0].x - s.door_cell.x)
	if not _expect(s.score == 3 and s.door_open and s.cells[0] == s.door_cell + Vector2i.DOWN, "open First Bites gate"):
		return false
	if not await _capture("1-gate"):
		return false
	_move(Vector2i.UP, 1)
	game.step(Session.DOOR_EXIT_SECONDS + Session.DOOR_OPEN_SECONDS)
	return true


func _key_level() -> bool:
	var s := game.session
	_move(Vector2i.RIGHT, s.key_cell.x - s.cells[0].x)
	if not _expect(s.has_key, "key collected"):
		return false
	if not await _capture("2-key"):
		return false
	_move(Vector2i.UP, 1)
	_move(Vector2i.LEFT, 1)
	_move(Vector2i.UP, 5)
	game.step(Session.DOOR_USE_SECONDS * 0.5)
	if not await _capture("2-unlocking"):
		return false
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	return true


func _portal_crossing() -> bool:
	var s := game.session
	_move(Vector2i.RIGHT, s.blue_pool.x - s.cells[0].x - 1)
	game.step(STEP * 0.65)
	if not await _capture("3-approach"):
		return false
	game.step(STEP * 0.35)
	route += "R"
	game.step(STEP * s.portal_step_scale() * 0.49)
	if not await _capture("3-transit"):
		return false
	game.step(STEP * s.portal_step_scale() * 0.51)
	if not _expect(s.cells[0] == s.amber_pool + Vector2i.RIGHT, "portal crossing landed"):
		return false
	if not await _capture("3-emergence"):
		return false
	for size: Vector2i in [Vector2i(1440, 700), Vector2i(650, 1100)]:
		root.size = size
		game._layout_view()
		if not await _capture("3-viewport-%dx%d" % [size.x, size.y]):
			return false
	root.size = root.content_scale_size
	game._layout_view()
	_move(Vector2i.RIGHT, 1)
	if not _expect(s.has_key, "portal key collected"):
		return false
	if not await _capture("3-key"):
		return false
	_move(Vector2i.UP, 4)
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	return true


func _vortex_riff() -> bool:
	var s := game.session
	_move(Vector2i.RIGHT, s.blue_pool.x - s.cells[0].x - 1)
	game.step(STEP * 0.65)
	if not await _capture("4-approach"):
		return false
	game.step(STEP * 0.35)
	route += "R"
	var crossing := STEP * s.portal_step_scale()
	game.step(crossing * 0.49)
	if not await _capture("4-transit"):
		return false
	game.step(crossing * 0.51)
	if not _expect(s.cells[0] == s.amber_pool + Vector2i.RIGHT, "riff crossing landed"):
		return false
	if not await _capture("4-emergence"):
		return false
	for size: Vector2i in [Vector2i(1440, 700), Vector2i(650, 1100)]:
		root.size = size
		game._layout_view()
		if not await _capture("4-viewport-%dx%d" % [size.x, size.y]):
			return false
	root.size = root.content_scale_size
	game._layout_view()
	_move(Vector2i.RIGHT, s.key_cell.x - s.cells[0].x)
	_move(Vector2i.DOWN, s.key_cell.y - s.cells[0].y)
	if not _expect(s.has_key, "riff key collected"):
		return false
	if not await _capture("4-key"):
		return false
	_move(Vector2i.RIGHT, s.door_cell.x - s.cells[0].x)
	_move(Vector2i.UP, s.cells[0].y - s.door_cell.y)
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + 0.02)
	if not _expect(s.phase == Session.Phase.EXITING, "riff exit animation"):
		return false
	if not await _capture("4-exiting"):
		return false
	game.step(Session.DOOR_EXIT_SECONDS)
	return true


func _threefold() -> bool:
	var s := game.session
	var captured_two := false
	for move in THREEFOLD_ROUTE:
		_move(DIRECTIONS[move], 1)
		if s.score == 2 and not captured_two:
			if not await _capture("5-two-food"):
				return false
			captured_two = true
	if not _expect(s.score == 5 and s.is_door_opening(), "all plates occupied"):
		return false
	if not await _capture("5-plates"):
		return false
	_follow("LL")
	_follow("UUUUUURRR")
	if not _expect(s.door_open and s.cells[0] == s.door_cell + Vector2i.DOWN, "Threefold gate approach"):
		return false
	if not await _capture("5-gate"):
		return false
	_move(Vector2i.UP, 1)
	game.step(Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	return true


func _follow(directions: String) -> void:
	for move in directions:
		_move(DIRECTIONS[move], 1)


func _move(direction: Vector2i, count: int) -> void:
	if count <= 0:
		return
	var letter := ""
	for key in DIRECTIONS:
		if DIRECTIONS[key] == direction:
			letter = key
			break
	route += letter.repeat(count)
	game._steer(direction)
	game.step(STEP * count)


func _capture(name: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := OUT.path_join(name + ".png")
	if image == null or image.is_empty() or image.save_png(path) != OK:
		push_error("Cannot save capture: " + path)
		return false
	var transform := root.get_screen_transform()
	print("CAPTURE ", name, " scene=", game.scene_file_path, " route=", route,
		" head=", game.session.cells[0], " phase=", game.session.phase,
		" score=", game.session.score, " key=", game.session.has_key,
		" image=", image.get_size(), " window=", root.size,
		" scale=", [transform.x.length(), transform.y.length()],
		" camera=", game._board.position)
	return true


func _expect(condition: bool, label: String) -> bool:
	if not condition:
		push_error("Route assertion failed: " + label + " route=" + route)
	return condition
