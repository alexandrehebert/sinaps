extends SceneTree
## Drive the campaign expansion through level selection and each gate mechanism.

const FOREST_FLOOR_PATH := "res://game/sluice/art/biomes/forest-kit-v1/floor.png"
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
const STEP := 1.0 / Session.STEPS_PER_SECOND
const DIRECTIONS := {
	"U": Vector2i.UP, "D": Vector2i.DOWN, "L": Vector2i.LEFT, "R": Vector2i.RIGHT,
}
const ROUTES := {
	Flow.SWITCHYARD: "RRRRRRRRDLLLLUUUUUUULLLLUU",
	# Cross east without the key, return west for it, then cross east again.
	Flow.TIDEBREAK: "RRRURRRDLLLULUULLUULURRDDDRRDDRUUURUU",
	Flow.CANOPY_BENDS: "ULUUUUURDDDRRRRUUURRRUU",
	Flow.JADE_GALLERIES: "RDRRRRRRRULLLLUUURRRRRUUULLLLLUU",
	Flow.THREEFOLD_GATE: "DRRRRRRRRRUULLLLLLLLUULUURRRRRRRRDDDDDLLLL",
}

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	set_meta(Flow.LEVEL_SELECTION, 4)
	change_scene_to_file(Flow.LEVEL_SELECT)
	await scene_changed
	var choices: Container = current_scene.get_node("%Levels")
	_check(choices.get_child_count() == 4 and Flow.LEVELS.size() == 4,
		"Only the four playtest maps must appear in the campaign selector.")
	_check((choices.get_child(0) as Button).button_pressed,
		"A previously selected slot outside the campaign must fall back to First Bites.")
	var disabled := [Flow.SWITCHYARD, Flow.TIDEBREAK, Flow.CANOPY_BENDS, Flow.JADE_GALLERIES]
	for path: String in disabled:
		_check(path not in Flow.LEVELS and Flow.next_level_index(path) == -1,
			"Disabled maps must be outside campaign navigation: " + path)
	Flow.open_level(self, 4)
	await process_frame
	_check(current_scene.scene_file_path == Flow.LEVEL_SELECT, "Disabled slots must not launch.")
	(choices.get_node("VortexRiff") as Button).pressed.emit()
	(current_scene.get_node("%Play") as Button).pressed.emit()
	await scene_changed
	var game := current_scene as Game
	if game == null or game.scene_file_path != Flow.VORTEX_RIFF:
		_check(false, "The fourth slot must launch Vortex Riff.")
		quit(1)
		return
	_check(Flow.next_level_index(Flow.VORTEX_RIFF) == -1, "The playtest ends at Vortex Riff.")
	change_scene_to_file(Flow.THREEFOLD_GATE)
	await scene_changed
	game = current_scene as Game
	game.set_physics_process(false)
	_check_map_fit(game)
	_check_pressure_puzzle(game, ROUTES[Flow.THREEFOLD_GATE])
	for path: String in disabled:
		change_scene_to_file(path)
		await scene_changed
		game = current_scene as Game
		game.set_physics_process(false)
		_check_map_fit(game)
		_check_exit_rendering(game)
		_check_route(game, ROUTES[path])
		_check(not game._next_level.is_visible_in_tree(), "Disabled levels have no campaign continuation.")
	if not _failed:
		print("PASS: Forest selection, Threefold Gate pressure plates, and four inactive routes.")
	quit(1 if _failed else 0)


func _check_exit_rendering(game: Game) -> void:
	var shutter := game._painted_exit
	_check(shutter.z_index == game.snake.z_index and shutter.get_index() < game.snake.get_index(),
		"The painted shutter must draw behind Charlie on the approach.")
	if game.scene_file_path != Flow.CANOPY_BENDS:
		return
	var near_gate := Rect2(496, 44, 322, 106)
	var has_east_boundary := false
	for dash in game._playable_boundary._dashes:
		for point in dash:
			if near_gate.has_point(point):
				_check(false, "The Canopy Bends guide must clear the gate and its roots.")
				return
			if absf(point.x - 801.0) < 0.1 and point.y > near_gate.end.y:
				has_east_boundary = true
	_check(has_east_boundary, "The east boundary guide must resume past the gate scenery.")


func _check_map_fit(game: Game) -> void:
	var original_size := root.size
	var native_size := root.content_scale_size
	for size: Vector2i in [native_size, native_size + Vector2i(93, 57),
			Vector2i(1440, 700), Vector2i(650, 1100)]:
		root.size = size
		game._layout_view()
		var stretch := root.get_screen_transform()
		# The viewport can round an edge by a fraction of a pixel.
		var rounding_tolerance := 1.0 / float(mini(native_size.x, native_size.y))
		_check(absf(stretch.x.length() - stretch.y.length()) <= rounding_tolerance,
			"%s must keep equal horizontal and vertical scale at %s." % [game.name, size])
		var view := game.get_viewport_rect()
		_check(view.encloses(game._minimap.get_rect()) and game._minimap._camera_rect.size == game._board.size,
			"%s must fit the minimap and show the full board at %s." % [game.name, size])
		var displayed := stretch * view
		_check((displayed.size - Vector2(size)).abs().length() <= 2.0,
			"%s must use the whole window at %s, got %s." % [game.name, size, displayed])
		_check(view.encloses(game._board.get_rect()),
			"%s must keep the playable board in view at %s." % [game.name, size])
		var board_uv: Vector4 = game._floor_material.get_shader_parameter(&"board_uv_rect")
		var ground_span := Vector2(board_uv.z, board_uv.w) * game._floor.size
		_check(ground_span.is_equal_approx(game._board.size),
			"%s must map ground texels to the same board span at %s." % [game.name, size])
	var forest_campaign := game.scene_file_path == Flow.THREEFOLD_GATE
	if forest_campaign:
		_check(game._floor_material.get_shader_parameter(&"use_repeatable_floor") == true
			and game._floor.texture.resource_path == FOREST_FLOOR_PATH,
			"Threefold Gate repeats the same floor inside and outside the board.")
	else:
		_check(game._floor_material.get_shader_parameter(&"biome_edge_texture") == game.biome.surround_texture,
			"%s uses its biome texture past the registered painting." % game.name)
	root.size = original_size
	game._layout_view()


func _check_route(game: Game, route: String) -> void:
	var session := game.session
	var shutter := game._painted_exit
	_check(shutter != null and shutter.frame == 0 and game._court_exit.get_node("Key").visible,
		"The integrated exit must start closed with its key on the ground.")
	var has_crossing := game.scene_file_path == Flow.TIDEBREAK
	_check(session.has_floor_vortices == has_crossing and not game.upright_portals,
		"Only Tidebreak must have the expansion's floor portal pair.")
	_check(not session.is_walkable(session.door_cell)
		and session.is_walkable(session.door_cell + Vector2i.DOWN),
		"The locked gate must sit beyond its northbound approach.")
	if has_crossing:
		_check(session.bidirectional_vortices and not session.is_walkable(Vector2i(8, 5)),
			"Water must block direct travel between Tidebreak's docks.")
		var surface: Texture2D = game._floor_material.get_shader_parameter(&"vortex_surface")
		_check(surface != null and surface.resource_path.get_file() == "tidebreak-vortex-paint.png"
			and surface.get_size() == Vector2(1148, 328),
			"Tidebreak must use its painted dock vortexes.")
	session.fruit = Session.NO_FRUIT
	var crossings := 0
	for index in route.length() - 1:
		var through_portal := session.has_floor_vortices and session.cells[0] in [
			session.blue_vortex, session.amber_vortex,
		]
		crossings += int(through_portal)
		game._steer(DIRECTIONS[route[index]])
		var duration := Session.PORTAL_STEP_SCALE if through_portal else 1.0
		game.step(STEP * duration)
		if session.phase != Session.Phase.RUNNING:
			_check(false, "%s stopped at step %d on %s." % [game.name, index + 1, session.cells[0]])
			return
		_check(game._floor_material.get_shader_parameter(&"show_exit_arrow") == session.has_key,
			"The exit arrow becomes visible on the same step as key pickup.")
	_check(session.has_key and crossings == (3 if has_crossing else 0),
		"The complete approach must collect the key and use the planned crossings.")
	game._steer(DIRECTIONS[route[-1]])
	game.step(STEP + Session.DOOR_ALIGN_SECONDS + Session.DOOR_USE_SECONDS
		+ Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	_check(session.phase == Session.Phase.WON, "Charlie must unlock and clear the exit on " + str(game.name))
	_check(shutter != null and shutter.frame == shutter.hframes - 1,
		"The painted shutter must fully lift by the time Charlie clears the opening.")


func _check_pressure_puzzle(game: Game, route: String) -> void:
	var session := game.session
	var exit := game._court_exit.get_node("Door") as Node2D
	var shutter := game._painted_exit
	_check(game.biome.resource_path.get_file() == "forest.tres"
		and shutter != null and shutter.frame == 0 and shutter.visible
		and exit.position == session.door_ground(),
		"The Forest gate must start closed and centered on the original approach.")
	_check(session.board_size == Vector2i(15, 11)
		and session.pressure_plates == [Vector2i(3, 3), Vector2i(11, 4), Vector2i(7, 8)],
		"The expanded courtyard must space plates across distinct rows and columns.")
	_check(session.map_forage_count() == 5 and session.pressure_plates.size() == 3
		and game._pressure_plate_sprites.size() == 3 and session.key_cell == Session.NO_FRUIT,
		"Threefold Gate has five fruit locations, three visible plates and a keyless exit.")
	var scenery := game.get_node_or_null("Board/ForestScenery")
	_check(scenery != null and scenery.has_node("Foreground") and scenery.has_node("GateSurround")
		and game._floor_material.get_shader_parameter(&"use_ground_painting") != true,
		"Threefold Gate places its gate surround and plants over the repeatable floor.")
	_check_single_fruit(game)
	_check(session.fruit == Vector2i(5, 9), "The opening fruit must be in the southern lane.")
	for index in game._pressure_plate_sprites.size():
		var plate := game._pressure_plate_sprites[index]
		_check(plate.texture != null and plate.is_visible_in_tree()
			and plate.position == Session.cell_center(session.pressure_plates[index]),
			"Each floor plate must use its atlas at the scripted cell center.")

	_check_plate_climb(game)
	game._restart()

	# Skip the cherries and take the shortest route across all three plates.
	_follow(game, "DRRRRRRRRRUULLLLLLLLLUUUURRRRRRRRDDDDDLLLL")
	_check(session.score == 4 and session.cells.size() == 16 and not session.is_door_opening()
		and not session.door_open and game._pressure_plate_sprites[0].frame == 0,
		"Four fruits and sequential presses must leave the gate closed.")
	_follow(game, "LLUUUUUURRRU")
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.LOCKED_EXIT,
		"The locked shutter must block the attempted exit.")

	game._restart()
	_follow(game, route)
	_check(session.score == 5 and session.cells.size() == 19 and session.is_door_opening()
		and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"Five fruits let the snake reach all plates together and release the shutter.")
	_check(session.fruit == Vector2i(5, 9),
		"Food must cycle back to an open location after the fifth pickup.")
	for sprite in game._pressure_plate_sprites:
		_check(sprite.frame == 1, "Occupied plates must display their pressed state.")
	_follow(game, "LL")
	_check(game._pressure_plate_sprites[0].frame == 0 and (session.is_door_opening() or session.door_open),
		"Leaving a plate raises it while the gate stays released.")
	_check(session.door_open and game._floor_material.get_shader_parameter(&"show_exit_arrow") == true
		and game._floor_material.get_shader_parameter(&"exit_arrow_mask") == game.biome.exit_arrow,
		"The open Forest gate lights its approach with the local arrow pattern.")
	var arrow_cell := session.door_cell + Vector2i.DOWN
	game._exit_arrow_time = 0.0
	game._refresh_exit_cues(Game.EXIT_ARROW_PERIOD * 0.5)
	var back: Vector2 = game._floor_material.get_shader_parameter(&"exit_arrow_center")
	game._refresh_exit_cues(Game.EXIT_ARROW_PERIOD * 0.5)
	var forward: Vector2 = game._floor_material.get_shader_parameter(&"exit_arrow_center")
	game._refresh_exit_cues(0.0)
	var returned: Vector2 = game._floor_material.get_shader_parameter(&"exit_arrow_center")
	_check(forward.x == Session.cell_center(arrow_cell).x and back.y - forward.y == 12.0 and returned == back
		and game._floor_material.get_shader_parameter(&"exit_light_strength") > 0.0,
		"The Forest exit lights up and its floor arrow travels twelve pixels before returning.")
	_follow(game, "UUUUUURRR")
	_check(session.cells[0] == arrow_cell and game._floor_material.get_shader_parameter(&"show_exit_arrow") == true,
		"Charlie can move across the Forest floor arrow without collision.")
	game._steer(Vector2i.UP)
	game.step(STEP + Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	_check(session.phase == Session.Phase.WON, "Charlie must clear the gate after releasing the plates.")
	_check(shutter.frame == shutter.hframes - 1 and not game._next_level.is_visible_in_tree(),
		"The open passage must show after victory and end the Forest campaign.")
	for sprite in game._pressure_plate_sprites:
		_check(sprite.frame == 0, "Every plate must rise after the tail clears it during the exit.")
	game._restart()
	_check(shutter.frame == 0 and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"Restart must lower the painted shutter and clear its arrow.")
	_check(session.phase == Session.Phase.READY and session.cells.size() == 4
		and session.fruit == Vector2i(5, 9) and not session.door_open and not session.is_door_opening(),
		"Restart must restore fruit, starting length and the closed shutter.")
	_check_single_fruit(game)
	for sprite in game._pressure_plate_sprites:
		_check(sprite.frame == 0, "Restart must raise every plate.")


func _check_plate_climb(game: Game) -> void:
	var session := game.session
	var body := game.snake._body
	for cell in session.pressure_plates:
		var center := Session.cell_center(cell)
		var lift := body.surface_lift_at(center)
		var slope := body.surface_lift_at(center + Vector2.RIGHT * 26.0)
		_check(is_equal_approx(lift, body.PLATE_RISE) and slope > 0.0 and slope < lift
			and is_zero_approx(body.surface_lift_at(center + Vector2.RIGHT * Session.CELL_SIZE)),
			"Each pressure plate must provide a raised tread and a smooth return to the floor.")
	_follow(game, "RRR")
	var highest_head_lift := 0.0
	for frame in 30:
		game.step(STEP / 12.0)
		var rail := session.point_at(session.head_station())
		var head: Vector2 = game.snake.pose.ground
		highest_head_lift = maxf(highest_head_lift, rail.y - head.y)
	var centerline: PackedVector2Array = game.snake.pose.centerline
	var plate_center := Session.cell_center(session.pressure_plates[-1])
	var highest_body_lift := 0.0
	for point in centerline:
		if absf(point.x - plate_center.x) <= 8.0:
			highest_body_lift = maxf(highest_body_lift, plate_center.y - point.y)
	_check(highest_head_lift >= body.PLATE_RISE - 1.0
		and highest_body_lift >= body.PLATE_RISE - 1.0
		and is_equal_approx(centerline[-1].y, plate_center.y),
		"The head and trailing body must both rise over the plate and settle on the far side.")


func _follow(game: Game, route: String) -> void:
	for move in route:
		var previous_score := game.session.score
		var previous_fruit := game.session.fruit
		game._steer(DIRECTIONS[move])
		game.step(STEP)
		if game.session.phase == Session.Phase.RUNNING:
			_check_single_fruit(game)
			if game.session.score > previous_score:
				_check(game.session.fruit != previous_fruit, "The next fruit must appear on the bite step.")


func _check_single_fruit(game: Game) -> void:
	var session := game.session
	_check(session.placed_forage.is_empty() and session.allows_forage(session.fruit)
		and not session.cells.has(session.fruit) and game._forage.visible and game._placed_food.is_empty()
		and game._minimap._food_cells() == [session.fruit],
		"Exactly one fruit must appear on the board and minimap at the same free cell.")


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
