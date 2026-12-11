extends SceneTree
## Headless checks through the Debug and Game entry points.

const FOREST_FLOOR_PATH := "res://game/sluice/art/biomes/forest-kit-v1/floor.png"
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND
const CROSSING := STEP * Session.PORTAL_STEP_SCALE
const DIRECTIONS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if change_scene_to_file(Flow.DEBUG) != OK:
		quit(1)
		return
	await scene_changed
	var debug := current_scene
	var route: int = debug.get("_route")
	_check_upright_prop_preview(debug)
	await _check_upright_debug(debug)
	debug._large_map_button.pressed.emit()
	await process_frame
	if debug._portal_container == null:
		_check(false, "Debug must open the embedded floor-portal board.")
		quit(1)
		return
	var viewport := debug._portal_container.get_child(0) as SubViewport
	var game := viewport.get_child(0) as Game
	_check(current_scene == debug and not game.upright_portals and not debug._grid.visible,
		"The floor-portal board must appear in the full Debug view.")
	game.set_physics_process(false)
	var session := game.session
	_check(session.board_size == Vector2i(11, 8) and game._board.size == Vector2(682, 496),
		"All three preview columns belong to the playable board.")
	_check(game._portals.get_index() < game.snake.get_index(), "The floor portals draw beneath Charlie.")
	_check_aperture_art(game)
	_check_flow_reversal(game)
	var right := InputEventKey.new()
	right.physical_keycode = KEY_RIGHT
	right.pressed = true
	root.push_input(right)
	_check(session.phase == Session.Phase.RUNNING, "Keyboard input starts the embedded floor board.")
	for direction: Vector2i in DIRECTIONS:
		_cross(game, session.blue_pool, direction)
	_check_exit(game)
	_check_amber_walkby(game)
	_check_occupied_exit(game)

	var back := InputEventKey.new()
	back.physical_keycode = KEY_F1
	back.pressed = true
	root.push_input(back)
	await process_frame
	await process_frame
	_check(current_scene == debug and debug._portal_container == null and debug._grid.visible
		and debug.get("_route") == route, "F1 restores the turn demo in the same Debug view.")

	await _check_debug_sluice(current_scene, route)
	await _check_compact_playtest()
	await _check_court_biome_picker()
	if change_scene_to_file("res://game/sluice/play/sluice_level_one.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var direct_game := current_scene as Game
	_check(direct_game != null and direct_game.session.board_size == Session.SLUICE_BOARD_SIZE
		and direct_game.upright_portals and direct_game.get_node_or_null("Board/CourtExit/Key") != null,
		"The base Sluice court must show the upright arches and key.")
	direct_game.set_physics_process(false)
	_check_sluice_arena(direct_game)
	_check_sluice_goal(direct_game)
	_check(direct_game.biome == null and direct_game._floor.texture == Game.Art.BOARD,
		"The base Sluice court keeps its original paving.")
	change_scene_to_file("res://game/sluice/play/sluice_board.tscn")
	await scene_changed
	game = current_scene as Game
	game.set_physics_process(false)
	_check(game.session.board_size == Session.BOARD_SIZE and game.upright_portals
		and game._upright_art.visible and not game._portals.visible,
		"Starting the compact scene directly must also show the upright arches.")
	_check_joystick_placeholder(game)
	_check_compact_crossing(game)
	_check_upright_closure(game)
	_check_occupied_exit(game)
	await _check_game_over(game)
	await _check_vortex_pass(game)
	if not _failed:
		print("PASS: four-way steering into blue, amber remnant walkover, split rail, collisions, large-map goal and F1.")
	quit(int(_failed))


func _check_joystick_placeholder(game: Game) -> void:
	var hint := game._joystick_hint
	var joystick := game._joystick
	_check(hint.visible, "The compact board must show the idle joystick placeholder.")
	var center := hint.get_global_transform_with_canvas().origin
	var radius := joystick.HINT_RADIUS * joystick.scale.x
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	var touch := InputEventScreenTouch.new()
	for press in [click, touch]:
		press.position = center + Vector2.RIGHT * (radius - 1.0)
		press.pressed = true
		root.push_input(press, true)
		_check(joystick.visible and joystick.position == hint.position and game.session.phase == Session.Phase.READY,
			"An off-center mouse or touch press on the placeholder must anchor at its center without starting play.")
		if press == touch:
			var drag := InputEventScreenDrag.new()
			drag.position = touch.position + Vector2.UP
			root.push_input(drag, true)
			_check(game.session.phase == Session.Phase.READY,
				"A slight wobble near the right rim must stay inside the dead zone.")
			drag.position = touch.position + Vector2.UP * (joystick.DEAD_ZONE + 2.0)
			root.push_input(drag, true)
			_check(joystick._direction == Vector2i.UP and game.session.phase != Session.Phase.READY,
				"Swiping up from the right rim must steer up.")
		press.pressed = false
		root.push_input(press, true)
		_check(hint.visible and not joystick.visible, "Releasing the joystick must restore the placeholder.")
		if press == touch:
			game._restart()
		press.position = center + Vector2.RIGHT * (radius + 1.0)
		press.pressed = true
		root.push_input(press, true)
		_check(joystick.visible and joystick.get_global_transform_with_canvas().origin.is_equal_approx(press.position),
			"A press outside the placeholder must anchor at the pointer.")
		press.pressed = false
		root.push_input(press, true)


func _check_debug_sluice(debug: Node, route: int) -> void:
	# Debug waits for its render fence before leaving. Release it headlessly.
	await process_frame
	RenderingServer.frame_post_draw.emit()
	await process_frame
	var button := debug.find_children("*", "Button", true, false).filter(
		func(candidate: Button) -> bool: return candidate.text == "Game").front() as Button
	button.pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == Flow.LANDING, "Debug Game opens the bandana selector.")
	var bandana := current_scene.get_node("%Choices/Ivory") as Button
	var previous := int(current_scene.get("_selected"))
	bandana.pressed.emit()
	(current_scene.get_node("%Next") as Button).pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == Flow.LEVEL_SELECT, "Next opens a separate level menu.")
	(current_scene.get_node("%Back") as Button).pressed.emit()
	await scene_changed
	var selected := current_scene.get_node("%Choices/Ivory") as Button
	_check(current_scene.scene_file_path == Flow.LANDING and selected.button_pressed,
		"Back returns to the bandana screen with the chosen color selected.")
	(current_scene.get_node("%Choices").get_child(previous) as Button).pressed.emit()
	(current_scene.get_node("%Next") as Button).pressed.emit()
	await scene_changed
	(current_scene.get_node("%Play") as Button).pressed.emit()
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	_check(game.scene_file_path == Flow.PLAYER_SCENE and game.session.intro_level == Session.IntroLevel.FORAGE,
		"Debug Game and Play open First Bites.")
	var first_bites_cell_size := _displayed_cell_size(game)
	var session := game.session
	_check_biome(game, "forest")
	_check_autumn_scene(game, Vector2(301, 280))
	_check_forest_kit_layout(game, "first-bites")
	var canopy: Node2D = game._map_ambience.composition.get_node("NearCanopy")
	var plants := canopy.find_children("*", "Sprite2D", true, false)
	var initial := plants.map(func(plant): return plant.position)
	game.step(0.2)
	_check(canopy.is_visible_in_tree() and plants.map(func(plant): return plant.position) != initial,
		"First Bites advances the visible canopy through the gameplay clock.")
	_check_top_exit(game)
	_check(not session.has_portals and not game._portals.visible and session.key_cell == Session.NO_FRUIT
		and not game.get_node("Board/CourtExit/Key").visible
		and game._door_opening.texture == game.biome.keyless_shutter,
		"First Bites shows its keyless exit without a floor key or portals.")
	_check(session.board_size == Vector2i(13, 9), "First Bites uses the expanded clearing.")
	_check_turned_start(game, Vector2i(2, 8), Vector2i.UP)
	_check_first_bites_placements(game)
	_move(game, Vector2i.RIGHT, 7)
	_move(game, Vector2i.UP, session.cells[0].y + 1)
	_check(session.collision == Session.Collision.WALL, "The top edge is solid away from the exit frame.")
	session._rng.seed = 42
	game._restart()
	_check_first_bites_placements(game)
	var fruit_cells := session.placed_forage.keys()
	fruit_cells.sort()
	var first_cell: Vector2i = fruit_cells[0]
	_move(game, Vector2i.RIGHT, first_cell.x - session.cells[0].x)
	_move(game, Vector2i.UP, session.cells[0].y)
	_move(game, Vector2i.RIGHT, session.door_cell.x - session.cells[0].x)
	_move(game, Vector2i.UP, 1)
	_check(session.score == 1 and session.collision == Session.Collision.LOCKED_EXIT,
		"The keyless exit stays locked after eating only one fruit.")
	game._restart()
	_check_turned_start(game, Vector2i(2, 8), Vector2i.UP)
	_check_first_bites_placements(game)
	_check(session.score == 0 and not session.door_open,
		"Restart resets the score and closes the exit.")
	fruit_cells = session.placed_forage.keys()
	fruit_cells.sort()
	for cell: Vector2i in fruit_cells:
		var item := session.placed_forage[cell]
		var previous_score := session.score
		_move(game, Vector2i.RIGHT, cell.x - session.cells[0].x)
		var vertical := cell.y - session.cells[0].y
		if vertical != 0:
			_move(game, Vector2i(0, signi(vertical)), absi(vertical))
		_check(session.score == previous_score + 1
			and session.placed_forage.size() == 3 - session.score
			and game._minimap._food_cells().size() == 3 - session.score
			and cell not in game._minimap._food_cells()
			and not game._placed_food[item].visible and not game._placed_food_shadows[item].visible
			and session.is_door_opening() == (session.score == 3),
			"Each pickup disappears and only the last opens the exit.")
		var center := Session.cell_center(cell)
		var body := game.snake._body
		var slope := body.surface_lift_at(center + Vector2(46.0, 0.0))
		var north := body.surface_lift_at(center + Vector2(0.0, -22.0))
		var south := body.surface_lift_at(center + Vector2(0.0, 22.0))
		_check(session.forage_altars.get(cell) == item
			and is_equal_approx(body.surface_lift_at(center), RunPose.FORAGE_ALTAR_RISE)
			and slope > 0.0 and slope < RunPose.FORAGE_ALTAR_RISE
			and is_zero_approx(body.surface_lift_at(center + Vector2(80.0, 0.0))),
			"Each empty altar keeps its raised tread and slopes back to the clearing.")
		_check(north > 0.0 and north < RunPose.FORAGE_ALTAR_RISE and is_equal_approx(north, south)
			and is_zero_approx(body.surface_lift_at(center + Vector2.UP * Session.CELL_SIZE))
			and is_zero_approx(body.surface_lift_at(center + Vector2.DOWN * Session.CELL_SIZE)),
			"Northbound and southbound climbs use the same rise and return to the clearance floor.")
	_check(session.score == 3 and session.cells.size() == Session.START_CELLS.size() + 3
		and session.fruit == Session.NO_FRUIT and session.placed_forage.is_empty()
		and session.is_door_opening() and game._door_opening.visible and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"The last pickup starts lifting the door and leaves no food.")
	_move(game, Vector2i.RIGHT, 1)
	_check(is_equal_approx(game._map_ambience.composition.gate.fraction, session.door_opening_progress())
		and session.door_opening_progress() > 0.0 and session.door_opening_progress() < 1.0,
		"The maple panels follow the opening timer after the final bite.")
	var centerline: PackedVector2Array = game.snake.pose.centerline
	var highest_lift := 0.0
	var side_drift := 0.0
	for section in range(centerline.size()):
		var fraction := float(section) / (centerline.size() - 1)
		var station := lerpf(session.tail_station(), session.head_station(), fraction)
		if session.head_station() - station <= 52.0:
			# This part of the body has no lateral wobble.
			var rail := session.point_at(station)
			highest_lift = maxf(highest_lift, rail.y - centerline[section].y)
			side_drift = maxf(side_drift, absf(centerline[section].x - rail.x))
	_check(highest_lift >= RunPose.FORAGE_ALTAR_RISE - 1.0 and is_zero_approx(side_drift),
		"The trailing body climbs straight up onto the empty altar after the head moves on.")
	_move(game, Vector2i.RIGHT, session.board_size.x - 1 - session.cells[0].x)
	_check(session.door_open and game._floor_material.get_shader_parameter(&"show_exit_arrow") == true
		and game._floor_material.get_shader_parameter(&"exit_arrow_mask") == game.biome.exit_arrow
		and (game._floor_material.get_shader_parameter(&"exit_arrow_center") as Vector2).x
			== Session.cell_center(session.door_cell).x,
		"The forest arrow appears on the open exit's approach tile.")
	var arrow_center: Vector2 = game._floor_material.get_shader_parameter(&"exit_arrow_center")
	session.toggle_pause()
	game.step(Game.EXIT_ARROW_PERIOD * 0.5)
	_check(game._floor_material.get_shader_parameter(&"exit_arrow_center") == arrow_center,
		"Pausing holds the floor arrow in place.")
	session.toggle_pause()
	_move(game, Vector2i.UP, session.cells[0].y)
	_move(game, Vector2i.LEFT, session.cells[0].x - session.door_cell.x)
	var shadow := game.get_node("Board/SnakeShadow") as CanvasItem
	_check(session.cells[0] == session.door_cell + Vector2i.DOWN
		and game._floor_material.get_shader_parameter(&"show_exit_arrow") == true
		and game._floor.z_index <= shadow.z_index and game._floor.get_index() < game._board.get_index(),
		"Charlie crawls over the floor arrow with his shadow above the paint.")
	_move(game, Vector2i.UP, 1)
	game.step(Session.DOOR_EXIT_SECONDS + Session.DOOR_OPEN_SECONDS)
	_check(session.phase == Session.Phase.WON and session.door_open and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"First Bites ends after entering the open exit and clears the cue.")
	_check_biome(game, "forest")

	var bandana_color: Color = game.snake._dye.get_shader_parameter("bandana_color")
	game = await _advance_level(game)
	_check(_displayed_cell_size(game).is_equal_approx(first_bites_cell_size),
		"The Key keeps the same displayed grid pitch as First Bites.")
	session = game.session
	_check_turned_start(game, Vector2i(2, 5))
	var garden: Node2D = game._map_ambience.composition
	var seal := garden.gate.left.get_node("Seal") as Sprite2D
	var lock := game.get_node("Board/CourtExit/Door/Keyhole") as Marker2D
	_check(seal.to_global(Vector2(16,0)).distance_to(lock.global_position) < 1.0,
		"The two seal halves meet at the live insertion marker.")
	_check(garden.gate.position == Vector2(279, 0) and game._floor_material.get_shader_parameter(&"key_light_center") == Session.cell_center(session.key_cell)
		and game._floor_material.get_shader_parameter(&"key_light_enabled") and garden.gate.fraction == 0.0,
		"The lantern garden registers the bronze lock and floor key.")
	_check_forest_kit_layout(game, "the-key")
	_check_top_exit(game)
	_check(game.scene_file_path == Flow.KEY_LEVEL and session.phase == Session.Phase.READY
		and game.snake._dye.get_shader_parameter("bandana_color") == bandana_color,
		"Next Level starts The Key with a fresh run and the same bandana.")
	_check(session.fruit == Session.NO_FRUIT and not game._forage.visible and not session.has_portals
		and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"The Key starts with the exit cue hidden.")
	var lock_warning := game._door_glow.get_node("LockWarning") as Sprite2D
	_check(is_zero_approx(lock_warning.self_modulate.a), "The painted keyhole starts unlit.")
	_move(game, Vector2i.RIGHT, session.door_cell.x - session.cells[0].x)
	_move(game, Vector2i.UP, 6)
	var warning := lock_warning.self_modulate
	_check(session.collision == Session.Collision.LOCKED_EXIT and warning.a > 0.0,
		"The painted keyhole warns when Charlie approaches without the key.")
	game._restart()
	_move(game, Vector2i.RIGHT, session.key_cell.x - session.cells[0].x)
	_check(not game._floor_material.get_shader_parameter(&"key_light_enabled"), "The key light clears on pickup.")
	_check(session.has_key and not session.has_ground_key() and session.fruit == Session.NO_FRUIT and session.score == 0,
		"Walking over the key picks it up without spawning food.")
	_check(not session.door_open and game._floor_material.get_shader_parameter(&"show_exit_arrow") == true
		and game._floor_material.get_shader_parameter(&"exit_arrow_mask") == game.biome.exit_arrow
		and is_zero_approx(game._floor_material.get_shader_parameter(&"exit_light_strength"))
		and is_zero_approx(lock_warning.self_modulate.a),
		"Picking up the key lights the gate and starts the floor fade from darkness.")
	game._restart()
	_check(session.has_ground_key() and game._floor_material.get_shader_parameter(&"key_light_enabled")
		and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"Restart clears the cue and returns the key to the floor.")
	_move(game, Vector2i.RIGHT, session.key_cell.x - session.cells[0].x)
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.UP, 5)
	game.step(Session.DOOR_USE_SECONDS * 0.5)
	_check(game._floor_material.get_shader_parameter(&"show_exit_arrow") == true,
		"The floor arrow stays visible while Charlie unlocks the door.")
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	_check(session.phase == Session.Phase.WON and not session.has_key
		and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"The key opens the second exit and victory clears the arrow.")
	_check(garden.gate.fraction == 1.0, "The bronze seal separates to reveal the passage.")

	game = await _advance_level(game)
	_check(_displayed_cell_size(game).is_equal_approx(first_bites_cell_size),
		"Portal Crossing keeps the same displayed grid pitch as First Bites.")
	_check(game.get_viewport_rect().encloses(game._board.get_rect()),
		"Both Portal Crossing platforms fit in the shared viewport.")
	session = game.session
	_check_turned_start(game, Vector2i(2, 3))
	_check_autumn_scene(game, Vector2(255, 260))
	_check_forest_kit_layout(game, "portal-crossing")
	_check_top_exit(game)
	_check(game.scene_file_path == Flow.PORTAL_LEVEL and session.fruit == Session.NO_FRUIT
		and game._portals.visible and session.key_cell.x >= session.chasm.y,
		"Portal Crossing puts the key across the gap and has no food.")
	var forest_in := game._portals.blue.material as ShaderMaterial
	var forest_out := game._portals.amber.material as ShaderMaterial
	_check(forest_in.get_shader_parameter(&"vortex_art") == Game.Biome.VortexArt.GALAXY
		and forest_out.get_shader_parameter(&"vortex_art") == Game.Biome.VortexArt.GALAXY,
		"Portal Crossing uses Forest vortex materials.")
	_check_vortex_surface(game, "forest-portal-seal", true)
	_check(game._floor_apertures == Vector2.ZERO, "The painted blue mouth is visible before the transit animation starts.")
	_check_idle_vortex_lens(game)
	game._steer(Vector2i.RIGHT)
	game.step(Game.PortalPools.OPEN_SECONDS * 0.5)
	_check(game._floor_apertures.x > 0.0 and game._floor_apertures.x < 1.0
		and game._floor_apertures.y == 0.0,
		"Approaching blue opens it progressively and leaves the distant amber mouth dormant.")
	game._restart()
	var floor_textures := 0
	for uniform in game._floor_material.shader.get_shader_uniform_list():
		if uniform.hint == PROPERTY_HINT_RESOURCE_TYPE and uniform.hint_string == "Texture2D":
			floor_textures += 1
	_check(floor_textures > 0 and floor_textures <= 8,
		"The floor shader's texture slots must fit before the Compatibility renderer's reserved units.")
	_move(game, Vector2i.DOWN, 1)
	_move(game, Vector2i.RIGHT, session.chasm.x - session.cells[0].x)
	_check(session.collision == Session.Collision.WALL and not session.has_key,
		"Charlie cannot walk across the gap to the key.")
	game._restart()
	_move(game, Vector2i.RIGHT, session.blue_pool.x - session.cells[0].x)
	game.step(CROSSING)
	_check(session.cells[0] == session.amber_pool + Vector2i.RIGHT,
		"The blue portal reaches the isolated key platform.")
	_check(session.crossing_pending(false)
		and session.point_at(session.tail_station()).x < session.chasm.x * Session.CELL_SIZE
		and session.point_at(session.head_station()).x >= session.chasm.y * Session.CELL_SIZE
		and game._floor_apertures.is_equal_approx(Vector2.ONE),
		"Portal Crossing keeps both mouths open with the head and tail on opposite banks.")
	_move(game, Vector2i.RIGHT, 1)
	_check(session.has_key and session.fruit == Session.NO_FRUIT,
		"Charlie collects the platform key without spawning food.")
	_move(game, Vector2i.UP, 2)
	_check(session.crossing_pending(false) and is_equal_approx(game._floor_apertures.y, 1.0),
		"The amber mouth stays open while the tail is inside the tether range.")
	_move(game, Vector2i.UP, 1)
	_check(not session.crossing_pending(false)
		and session.point_at(session.tail_station()).x >= session.chasm.y * Session.CELL_SIZE
		and game._floor_apertures.y < 1.0,
		"Portal Crossing releases the amber mouth after the tail reaches the key platform.")
	_move(game, Vector2i.UP, 1)
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + Session.DOOR_EXIT_SECONDS)
	_check(session.phase == Session.Phase.WON, "The platform key opens the third exit.")

	game = await _advance_level(game)
	_check(_displayed_cell_size(game).is_equal_approx(first_bites_cell_size),
		"Vortex Riff keeps the same displayed grid pitch as First Bites.")
	_check(game._forage.visible and game.session.forage_type in Session.Forage.POOLS[Session.Forage.Habitat.FOREST],
		"Vortex Riff must open with a pickup from the Forest pool.")
	_check_turned_start(game, Vector2i(2, 3))
	_check_ridge(game)
	var host := Node.new()
	root.add_child(host)
	var embedded := load(Flow.VORTEX_RIFF).instantiate() as Game
	host.add_child(embedded)
	_check_composed_floor(embedded, "vortex-riff-channel.png", Vector2(833, -255))
	_check_forest_kit_layout(embedded, "vortex-riff")
	host.free()
	_check_painted_forest_gate(game, "vortex-riff")
	_check(game._portals.blue.material.get_shader_parameter(&"vortex_art") == Game.Biome.VortexArt.GALAXY
		and game._portals.amber.material.get_shader_parameter(&"vortex_art") == Game.Biome.VortexArt.GALAXY,
		"Vortex Riff uses the same Forest portal artwork.")
	_check_vortex_surface(game, "forest-portal-seal", true)
	_check_idle_vortex_lens(game)
	_check(game.scene_file_path == Flow.VORTEX_RIFF and game.session.phase == Session.Phase.READY
		and get_meta(Flow.LEVEL_SELECTION, -1) == 3,
		"Next Level starts Vortex Riff and remembers the fourth slot in Level Select.")
	var back := InputEventKey.new()
	back.physical_keycode = KEY_F1
	back.pressed = true
	game._unhandled_key_input(back)
	await scene_changed
	_check(current_scene.scene_file_path == Flow.DEBUG and current_scene.get("_route") == route,
		"F1 after advancing returns to the selected Debug route.")
	await process_frame
	RenderingServer.frame_post_draw.emit()
	await process_frame
	if not _failed:
		print("PASS: three introductory exits, Next Level progression to Vortex Riff, and F1.")


func _displayed_cell_size(game: Game) -> Vector2:
	return game._board.get_screen_transform().get_scale() * Session.CELL_SIZE


func _check_forest_kit_layout(game: Game, layout: String) -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://art/source/full-maps/forest-kit-v1/%s.json" % layout))
	for pair in [
		["board", game.session.board_size], ["start", game.session.cells[0]],
		["key", game.session.key_cell], ["exit", game.session.door_cell]
	]:
		if not manifest.has(pair[0]):
			continue
		var cell: Array = manifest[pair[0]]
		_check(Vector2i(cell[0], cell[1]) == pair[1],
			"%s populated proof and playable map agree on the %s cell." % [layout, pair[0]])

	var scenery := game.get_node_or_null("Board/ForestScenery")
	_check(scenery != null, "%s loads the standalone Forest scenery." % layout)
	if scenery == null:
		return
	var foreground := scenery.get_node("Foreground")
	var props := scenery.get_children().filter(func(node): return node is Sprite2D and node.material == scenery.material)
	_check(props.size() == manifest.get("scenery", []).size()
		and foreground.get_child_count() == manifest.get("foreground", []).size(),
		"%s runtime plant and rock counts match the populated layout." % layout)
	for sprite: Sprite2D in props + foreground.get_children():
		_check(sprite.texture.resource_path.begins_with("res://game/sluice/art/biomes/forest-kit-v1/")
			and sprite.material == scenery.material, "%s draws the shared plant sprites with rooted wind." % layout)


func _check_ridge(game: Game) -> void:
	var composition: Node2D = game._map_ambience.composition
	var mat := game._floor_material
	var ravine := composition.get_node("Ravine") as Sprite2D
	var limits := Rect2(ravine.position + ravine.get_rect().position, ravine.get_rect().size)
	var s := game.session
	_check(not game._forest_scenery.visible and mat.get_shader_parameter(&"ground_painting") == composition.SOIL
		and mat.get_shader_parameter(&"use_ground_painting") and not mat.get_shader_parameter(&"has_floor_channel"),
		"Golden Ridge supplies clean soil and exactly one independently placed ravine.")
	_check(absf(limits.position.x - s.chasm.x * Session.CELL_SIZE) < 16
		and absf(limits.end.x - s.chasm.y * Session.CELL_SIZE) < 16
		and limits.position.y <= 0 and limits.end.y >= s.board_size.y * Session.CELL_SIZE
		and not limits.has_point(Session.cell_center(s.blue_vortex)) and not limits.has_point(Session.cell_center(s.amber_vortex)),
		"The ravine covers the four blocked columns and leaves both live vortex centers on soil.")
	_check(composition.get_node("Grounded/Housing").position == s.door_ground() + Vector2.DOWN * 8
		and game._painted_exit.hframes == 12, "The ridge arch shares the animated shutter sill.")


func _check_autumn_scene(game: Game, origin: Vector2) -> void:
	var material := game._floor_material
	var sheet := material.get_shader_parameter(&"ground_painting") as Texture2D
	var maple := game.scene_file_path == Flow.PLAYER_SCENE
	var texture := "maple/sprites/soil.png"
	_check(sheet != null and sheet.resource_path == "res://debug/sluice/autumn/" + texture
		and material.get_shader_parameter(&"use_ground_painting") == true
		and material.get_shader_parameter(&"ground_painting_origin") == -origin
		and (not game.get_node("Board/CourtExit/Door").visible if maple else game._painted_exit != null and not game._painted_exit.visible),
		"Debug uses the registered Autumn painting and hides the campaign shutter.")
	if maple:
		_check(material.get_shader_parameter(&"show_forage_stones") == false
			and game._map_ambience.composition.gate.fraction == 0.0
			and origin + Vector2(Session.cell_center(game.session.door_cell).x, 0) == Vector2(704, 280),
			"The modular gate uses the fixed sill and the floor supplies no props.")
	else:
		var crossing: Node2D = game._map_ambience.composition
		var housing_maple := crossing.get_node("GateMaple") as Node2D
		_check(housing_maple.scene_file_path.ends_with("/crossing/hollow_maple.tscn")
			and housing_maple.position == crossing.gate.position and housing_maple.get_index() < crossing.get_node("River").get_index(),
			"The complete gate maple shares the threshold and stands behind the cascade and masonry.")
		var seal := crossing.gate.left.get_node("Seal") as Sprite2D
		var lock := game.get_node("Board/CourtExit/Door/Keyhole") as Marker2D
		_check(crossing.gate.position == Vector2(Session.cell_center(game.session.door_cell).x, 0)
			and seal.to_global(Vector2(16,0)).distance_to(lock.global_position) <= 1.1,
			"The crossing gate and low seal meet the insertion point.")
		_check(crossing.get_node("River").position.x == 7 * Session.CELL_SIZE
			and not material.get_shader_parameter(&"has_floor_channel"),
			"The live stream replaces the embedded channel over the two blocked columns.")

	# An embedded game keeps the campaign floor and shutter.
	var host := Node.new()
	root.add_child(host)
	var embedded := load(game.scene_file_path).instantiate() as Game
	host.add_child(embedded)
	if game.scene_file_path == Flow.PLAYER_SCENE:
		_check_composed_floor(embedded)
	else:
		_check_composed_floor(embedded, "portal-crossing-channel.png", Vector2(325, -80))
		_check_painted_forest_gate(embedded, "portal-crossing")
	host.free()


func _check_composed_floor(game: Game, channel := "", channel_origin := Vector2.ZERO) -> void:
	var material := game._floor_material
	var landmark := material.get_shader_parameter(&"ground_painting") as Texture2D
	_check(material.get_shader_parameter(&"use_repeatable_floor") == true and game._floor.texture.resource_path == FOREST_FLOOR_PATH,
		"%s repeats the shared Forest floor across its viewport." % game.name)
	if channel.is_empty():
		_check(material.get_shader_parameter(&"has_floor_channel") != true and landmark == null,
			"%s has no full-map background texture." % game.name)
	else:
		_check(material.get_shader_parameter(&"has_floor_channel") == true
			and material.get_shader_parameter(&"use_ground_painting") != true
			and landmark != null and landmark.resource_path.get_file() == channel
			and material.get_shader_parameter(&"ground_painting_origin") == channel_origin
			and landmark.get_width() < game._board.size.x,
			"%s binds only its channel artwork at native board coordinates." % game.name)


func _check_painted_forest_gate(game: Game, name: String) -> void:
	var shutter := game._painted_exit
	var monument := game.get_node("Board/CourtExit/Door/Monument") as Sprite2D
	_check(game.biome.resource_path.get_file() == "forest.tres"
		and shutter != null and shutter.texture.resource_path.get_file() == "forest-painted-" + name + "-shutter.png"
		and shutter.visible and shutter.frame == 0 and not monument.visible,
		"The painted Forest arch and its shutter replace the shared monument.")
	if shutter != null:
		var panel := shutter.get_rect()
		var sill := game.session.door_ground() + Vector2(0, 8)
		_check(absf(shutter.position.x + panel.get_center().x - sill.x) <= 1.5
			and absf(shutter.position.y + panel.end.y - sill.y) <= 1.5,
			"The painted panel must reach the original threshold.")

func _check_biome(game: Game, biome_name: String) -> void:
	var prefix := "res://game/sluice/art/biomes/" + biome_name
	var frame := game.get_node("Board/CourtExit/Door/Monument") as Sprite2D
	var crest := game._door_glow.get_node("Crown") as Sprite2D
	var lock_warning := game._door_glow.get_node("LockWarning") as Sprite2D
	var closed := game.get_node("Board/CourtExit/Door/Locked") as Sprite2D
	var open := game.get_node("Board/CourtExit/Door/Open") as Sprite2D
	var keyless := game.session.intro_level == Session.IntroLevel.FORAGE
	var warning_path := "res://game/sluice/art/key-exit-v2/door-lock-warning.png"
	if biome_name in ["desert", "snow", "volcanic"]:
		warning_path = prefix + "-keyhole-warning.png"
	_check(lock_warning.texture != null and lock_warning.texture.resource_path == warning_path,
		"The %s gate uses its fitted keyhole warning." % biome_name)
	_check(not game.has_node("Board/DoorShadow") and not game.has_node("Board/CourtExit/DoorShadow"),
		"The %s exit has no ground shadow." % biome_name)
	if game.has_node("BiomePicker"):
		var painting := game.biome.court_ground_texture
		var expected_texture := painting if painting != null else game.biome.surround_texture
		var material := game._floor_material
		_check(material.get_shader_parameter(&"use_ground_painting") == (painting != null)
			and material.get_shader_parameter(&"ground_painting") == expected_texture,
			"The %s court uses the selected biome’s terrain." % biome_name)
	var painted: bool = game._floor_material.get_shader_parameter(&"use_ground_painting") == true
	var edge_texture := game.biome.surround_texture if painted else game.biome.rim_texture
	var composed: bool = game._floor_material.get_shader_parameter(&"use_repeatable_floor") == true
	_check(game.biome != null and game._floor.texture.resource_path == (FOREST_FLOOR_PATH if composed else prefix + "-terrain-floor.png")
		and game.biome.surround_texture.resource_path == prefix + "-terrain-exterior.png"
		and game.biome.rim_texture != null
		and game.biome.rim_texture.resource_path == prefix + "-terrain-rim.png"
		and frame.texture.resource_path == prefix + "-exit.png"
		and crest.texture.resource_path == prefix + "-exit-glow.png"
		and frame.offset == game.biome.exit_frame_offset
		and crest.offset == frame.offset
		and closed.texture.resource_path == prefix + ("-keyless.png" if keyless else "-locked.png")
		and open.texture.resource_path == prefix + "-open.png"
		and (composed or game._floor_material.get_shader_parameter(&"biome_edge_texture") == edge_texture)
		and game._floor_material.get_shader_parameter(&"floor_light") == game.biome.floor_light,
		"The %s biome uses its own floor, scenery, exit frame, and crest." % biome_name)
	var relative := game._board.get_global_transform().affine_inverse() * frame.get_global_transform()
	var rect := frame.get_rect()
	var center := relative * rect.get_center()
	var locked := frame.get_parent().get_node("Locked") as Sprite2D
	var shutter_cover := game.snake._paint.get_shader_parameter("door_shape") as Texture2D
	_check(shutter_cover != null and shutter_cover.get_size().is_equal_approx(locked.get_rect().size),
		"The %s shutter cover samples one door cel." % biome_name)
	var key := game.get_node("Board/CourtExit/Key") as Sprite2D
	var atlas := game.snake._paint.get_shader_parameter("fixed_prop_shapes") as Texture2D
	_check(atlas != null, "The %s key and exit frame share a cover texture." % biome_name)
	if atlas == null:
		return
	var atlas_image := atlas.get_image()
	var atlas_size := Vector2(atlas_image.get_size())
	for mask in [["key", key.texture], ["door_frame", frame.texture]]:
		var region: Vector4 = game.snake._paint.get_shader_parameter(mask[0] + "_shape_region")
		var origin := Vector2i((Vector2(region.x, region.y) * atlas_size).round())
		var size := Vector2i((Vector2(region.z, region.w) * atlas_size).round())
		var source: Image = mask[1].get_image()
		source.convert(Image.FORMAT_RGBA8)
		_check(size == source.get_size() and atlas_image.get_region(Rect2i(origin, size)).get_data() == source.get_data(),
			"The %s atlas preserves the %s mask pixels." % [biome_name, mask[0]])
	for material in game.snake._prop_cover_materials:
		if material.get_shader_parameter("fixed_prop_shapes") != atlas:
			_check(false, "Each snake layer uses the %s exit frame as a cover mask." % biome_name)
			continue
		var bounds: Vector4 = material.get_shader_parameter("door_frame_bounds")
		var basis: Vector4 = material.get_shader_parameter("door_frame_uv_basis")
		var origin: Vector2 = material.get_shader_parameter("door_frame_uv_origin")
		var uv := Vector2(basis.x, basis.y) * center.x + Vector2(basis.z, basis.w) * center.y + origin
		_check(is_equal_approx(material.get_shader_parameter("door_frame_ground_y"), game.session.door_ground().y)
			and Rect2(Vector2(bounds.x, bounds.y), Vector2(bounds.z, bounds.w)).is_equal_approx(relative * rect)
			and uv.is_equal_approx(Vector2(0.5, 0.5)),
			"The %s exit frame covers the snake layers at the painted position and door depth." % biome_name)


func _check_first_bites_placements(game: Game) -> void:
	var session := game.session
	var items := session.placed_forage.values()
	_check(items.size() == 3 and items.has(Session.Forage.Item.BERRIES)
		and items.has(Session.Forage.Item.CRABAPPLE) and items.has(Session.Forage.Item.PEAR)
		and session.forage_altars == session.placed_forage
		and game._placed_food.size() == 3 and game._placed_food_shadows.size() == 3,
		"First Bites starts with one of each forest fruit and its altar.")
	var stones: PackedVector3Array = game._floor_material.get_shader_parameter(&"forage_stones")
	var altar_texture: Texture2D = game._floor_material.get_shader_parameter(&"floor_detail_texture")
	_check(altar_texture != null and altar_texture.resource_path.get_file() == "forest-moss-altars.png",
		"The painted floor keeps its forage altar atlas when the exit is set up.")
	var cells := session.placed_forage.keys()
	cells.sort()
	_check(cells == [Vector2i(3, 2), Vector2i(6, 6), Vector2i(9, 2)],
		"Two upper fruit flank a centered lower fruit.")
	for cell: Vector2i in session.placed_forage:
		var item := session.placed_forage[cell]
		var center := Session.cell_center(cell)
		var tile := center / Session.CELL_SIZE
		var fruit_center := center + Vector2.UP * RunPose.FORAGE_ALTAR_RISE
		var shadow := game._placed_food_shadows[item]
		_check(game._placed_food[item].visible and game._placed_food[item].position == fruit_center
			and shadow.visible and shadow.position == fruit_center + Game.GroundShadow.DIRECTION * Game.GroundShadow.PROP_DROP
			and stones.has(Vector3(tile.x, tile.y, item)) and session.allows_forage(cell) and not session.cells.has(cell),
			"Each fruit, shadow and painted stone shares an empty playable cell.")


func _check_top_exit(game: Game) -> void:
	var session := game.session
	var door := game.get_node("Board/CourtExit/Door") as Node2D
	var platform_center := (session.chasm.y + session.board_size.x) * 0.5 * Session.CELL_SIZE
	var footing := Session.CELL_SIZE * 0.5 - Session.DOOR_FLOOR_INSET
	_check(is_equal_approx(door.position.x, platform_center) and is_zero_approx(door.position.y + footing)
		and not session.is_walkable(session.door_cell)
		and session.is_walkable(session.door_cell + Vector2i.DOWN),
		"The exit must sit outside the playable area with its feet on the top center seam.")


func _advance_level(game: Game) -> Game:
	await process_frame
	var next := game._next_level
	_check(next.is_visible_in_tree() and next.has_focus(), "Victory offers a focused Next Level button.")
	if next.is_visible_in_tree():
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = next.get_global_rect().get_center()
		click.pressed = true
		root.push_input(click, true)
		_check(game.session.phase == Session.Phase.WON and not game._joystick.visible,
			"Clicking Next Level must not restart the won run.")
		click.pressed = false
		root.push_input(click, true)
		await scene_changed
	var next_game := current_scene as Game
	next_game.set_physics_process(false)
	return next_game


func _check_sluice_arena(game: Game) -> void:
	var session := game.session
	var spans := [3, 7, 9, 9, 11, 11, 11, 9, 9, 7, 3]
	for y in spans.size():
		for x in session.board_size.x:
			var cell := Vector2i(x, y)
			var inside: bool = absi(x - 5) * 2 < spans[y]
			_check(session.is_walkable(cell) == inside and (inside or not session.allows_forage(cell)),
				"Sluice must use the stepped arena for movement and forage at %s." % cell)
	_check(game._floor_material.get_shader_parameter(&"stepped_arena")
		and game._floor_material.get_shader_parameter(&"arena_spans") == PackedVector2Array(Session.SLUICE_ARENA_SPANS),
		"The floor must draw the same spans that limit movement.")
	for cell in session.cells:
		_check(session.is_walkable(cell), "The starting snake must fit inside the arena.")
	_move(game, Vector2i.RIGHT, 6)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL
		and session.cells[0] == Vector2i(9, 7),
		"Crossing into a cut-off corner must count as a wall collision.")


func _check_sluice_goal(game: Game) -> void:
	var session := game.session
	_check(game.upright_portals and game._upright_art.visible
		and session.blue_pool == Vector2i(1, 5) and session.amber_pool == Vector2i(9, 5),
		"Sluice places upright portals on the middle row.")
	_check(session.key_cell == Vector2i(5, 9) and session.door_cell == Vector2i(5, 1),
		"The key and exit share the center column.")
	var door := game.get_node("Board/CourtExit/Door") as Node2D
	var monument := door.get_node("Monument") as Sprite2D
	var cell_bottom := (session.door_cell.y + 1) * Session.CELL_SIZE
	_check(is_equal_approx(door.position.x, Session.cell_center(session.door_cell).x)
		and is_equal_approx(door.position.y + 8.0, cell_bottom),
		"The Sluice door's footings line up with the lower seam of its cell.")
	var monument_bounds := monument.texture.get_image().get_used_rect()
	_check(monument_bounds.size.x > Session.CELL_SIZE * 2.0,
		"The decorative stonework frames the single-tile exit.")
	_check(not game.has_node("Board/DoorShadow") and not game.has_node("Board/CourtExit/DoorShadow"),
		"The Sluice exit has no ground shadow.")
	_check(game._floor_material.get_shader_parameter("door_paving_origin") == Vector2(4, 1)
		and game._floor_material.get_shader_parameter(&"floor_detail_texture") == Game.DOOR_PAVING,
		"The exit foundation and approach are registered to the board's tile seams.")
	for state in ["Locked", "Open"]:
		var sprite := door.get_node(state) as Sprite2D
		var bounds := sprite.texture.get_image().get_used_rect()
		var center_x := float(bounds.position.x) + bounds.size.x * 0.5 + sprite.offset.x
		_check(absf(center_x) <= 1.0 and bounds.size.x > Session.CELL_SIZE,
			"The %s door frame stays centered and covers the tile seams." % state)
	_check_sluice_door_collisions(game)
	game._restart()
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 3)
	_move(game, Vector2i.UP, 1)
	game.step(STEP * Session.UPRIGHT_STEP_SCALE)
	_check(session.cells[0] == session.amber_pool + Vector2i.DOWN,
		"The left arch carries Charlie to the right side.")
	_move(game, Vector2i.DOWN, 2)
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.DOWN, 1)
	_move(game, Vector2i.LEFT, 3)
	_check(session.has_key and game.snake.get_node("HeldKey").visible,
		"Charlie picks up the key in the center of the bottom lane.")
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.UP, 7)
	_move(game, Vector2i.RIGHT, 1)
	_line_up_at_door(game)
	game.step(STEP * (1.0 - Session.DOOR_APPROACH_END) + Session.DOOR_USE_SECONDS
		+ Session.DOOR_OPEN_SECONDS)
	var head := game.snake._head
	var aperture: Image = Game.OPEN_DOOR_COVER.get_image()
	var stone := monument.texture.get_image()
	var open := door.get_node("Open") as Sprite2D
	var sample_count := 16
	var sample_step := Session.DOOR_EXIT_SECONDS / 48.0
	for frame in range(1, sample_count + 1):
		game.step(sample_step)
		var paint := head.texture.get_image().get_used_rect()
		var crown := head.transform * Vector2(paint.get_center().x, paint.position.y)
		var local := door.transform.affine_inverse() * crown
		var pixel := Vector2i((local - open.offset).floor())
		var stone_pixel := Vector2i((local - monument.offset).floor())
		_check(Rect2i(Vector2i.ZERO, aperture.get_size()).has_point(pixel)
			and aperture.get_pixelv(pixel).a < 0.5
			and Rect2i(Vector2i.ZERO, stone.get_size()).has_point(stone_pixel)
			and stone.get_pixelv(stone_pixel).a < 0.5,
			"The original door keeps Charlie's crown inside the aperture during the visible hop (frame %d)." % frame)
	game.step(Session.DOOR_EXIT_SECONDS - sample_count * sample_step)
	_check(session.phase == Session.Phase.WON and not game.snake.visible,
		"Charlie unlocks the exit and disappears inside.")


func _check_sluice_door_collisions(game: Game) -> void:
	var session := game.session
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT]:
		game._restart()
		session.fruit = Session.NO_FRUIT
		session.has_key = true
		game._refresh_court_exit()
		if direction == Vector2i.LEFT:
			_move(game, Vector2i.RIGHT, 3)
			_move(game, Vector2i.UP, 6)
		else:
			_move(game, Vector2i.UP, 1)
			_move(game, Vector2i.LEFT, 1)
			_move(game, Vector2i.UP, 5)
		_move(game, direction, 1)
		_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.EXIT_FRAME
			and session.cells[0] == session.door_cell - direction * 2
			and session.has_key and not session.door_open
			and game._result_reason.text == "Hit the door frame",
			"Hitting the outer buttress from %s ends the run without using the key." % str(-direction))
	for offset in [Vector2i.LEFT, Vector2i.ZERO, Vector2i.RIGHT]:
		_check(not session.allows_forage(session.door_cell + offset),
			"Forage stays out of all three exit cells.")
	_check(session._exit_collision(session.door_cell, Vector2i.DOWN) == Session.Collision.EXIT_FRAME
		and session._exit_collision(session.door_cell + Vector2i.LEFT, Vector2i.UP)
			== Session.Collision.EXIT_FRAME,
		"The rear of the center opening and the front of a buttress are both solid.")


func _check_compact_crossing(game: Game) -> void:
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 2)
	_move(game, Vector2i.UP, 2)
	game.step(STEP * Session.UPRIGHT_STEP_SCALE)
	_check(game.session.cells[0] == game.session.amber_pool + Vector2i.DOWN,
		"The compact board must play the upright crossing.")


func _line_up_at_door(game: Game) -> void:
	var session := game.session
	game._steer(Vector2i.UP)
	game.step(STEP * Session.DOOR_APPROACH_END)
	var station := session.head_station()
	game.step(Session.DOOR_ALIGN_SECONDS * 0.60)
	_check(RunPose.door_alignment(session) > 0.0 and RunPose.door_alignment(session) < 1.0
		and is_zero_approx(session.door_use_progress()) and is_equal_approx(session.head_station(), station),
		"Charlie lines up the head and key while the rail waits.")
	game.step(Session.DOOR_ALIGN_SECONDS * 0.40)
	var key := game.snake.get_node("HeldKey") as Sprite2D
	var key_center := key.position.x + key.texture.get_width() * key.scale.x * 0.5
	_check(is_equal_approx(RunPose.door_alignment(session), 1.0) and game.snake._facing == "up"
		and absf(key_center - session.door_ground().x) <= 2.0,
		"Expected a forward key centered on the lock. Alignment: %.3f, facing: %s, offset: %.2f px."
		% [RunPose.door_alignment(session), game.snake._facing, key_center - session.door_ground().x])


func _check_upright_closure(game: Game) -> void:
	game._restart()
	var portals := game._upright_art
	var open_scale: Vector2 = portals.amber.scale
	var forage_outline := game._forage.get_parent()
	var foreground: ShaderMaterial = portals._amber_front.material
	for portal_cell in [game.session.blue_pool, game.session.amber_pool]:
		game.session.fruit = portal_cell + Vector2i.UP
		game._refresh_forage()
		_check(forage_outline.get_index() < portals.get_index() and game._forage_flecks.get_index() < portals.get_index()
			and portals.get_index() < game.snake.get_index()
			and foreground.get_shader_parameter(&"forage_bounds") == Vector4.ZERO,
			"Food behind an arch draws beneath it and does not mask its foreground ribbon.")
	game.session.fruit = game.session.amber_pool + Vector2i.LEFT
	game._refresh_forage()
	var forage_cover: Vector4 = foreground.get_shader_parameter(&"forage_bounds")
	_check(portals.get_index() < forage_outline.get_index() and forage_outline.get_index() < game.snake.get_index()
		and game._forage_flecks.get_index() > portals.get_index()
		and foreground.get_shader_parameter(&"forage_shape") == game._forage.texture
		and Rect2(Vector2(forage_cover.x, forage_cover.y), Vector2(forage_cover.z, forage_cover.w)).get_center() == game._forage.position,
		"Food beside the portal draws above its aura and arch and masks the foreground ribbon.")
	game.session.forage_type = 4 # Mushroom
	game.session.fruit = game.session.amber_pool + Vector2i.DOWN
	game._refresh_forage()
	var forage := game._forage
	var ink := forage_outline.material as ShaderMaterial
	_check(forage.visible and portals.get_index() < forage_outline.get_index()
		and not ink.get_shader_parameter(&"clip_forage_portals")
		and forage.material == null and game._forage_shadow.material == null and game._forage_flecks.material == null
		and game.snake._paint.get_shader_parameter(&"forage_portal_half_cell") in [null, 0.0],
		"A mushroom in front of the arch keeps its full silhouette in the forage and snake layers.")
	var uv_basis: Vector4 = foreground.get_shader_parameter(&"forage_uv_basis")
	var uv_origin: Vector2 = foreground.get_shader_parameter(&"forage_uv_origin")
	var uv := Transform2D(Vector2(uv_basis.x, uv_basis.y), Vector2(uv_basis.z, uv_basis.w), uv_origin)
	_check((uv * forage.position).is_equal_approx(Vector2(0.5, 0.5)),
		"The foreground ribbon samples the mushroom at its board position.")
	game._restart()
	var floor: ShaderMaterial = game._floor_material
	var centers: Vector4 = floor.get_shader_parameter(&"upright_centers")
	_check(floor.get_shader_parameter(&"upright_refraction")
		and floor.get_shader_parameter(&"portal_cracks") == portals._blue_cracks.texture
		and Vector2(centers.x, centers.y) * Session.CELL_SIZE == portals.blue.position
		and Vector2(centers.z, centers.w) * Session.CELL_SIZE == portals.amber.position,
		"The upright refraction follows the portal cells on the floor material.")
	_check(portals._blue_aura.get_rect().get_center() == portals.blue.position
		and portals._amber_aura.get_rect().get_center() == portals.amber.position
		and portals._blue_aura.size == Vector2(108, 48)
		and portals._amber_aura.size == portals._blue_aura.size
		and portals._amber_aura.get_index() < portals._ink.get_index(),
		"The floor auras are centered, match the portal pixel pitch, and draw beneath the arches.")
	var closing: Array[Texture2D] = []
	for value: float in [1.0, 0.75, 0.5, 0.25, 0.0]:
		game._set_exit_aperture(value)
		var texture: Texture2D = portals.amber.texture
		_check(not closing.has(texture) and texture.get_size() == Vector2(108, 168)
			and portals.amber.scale == Vector2.ONE,
			"Closing uses separate native cels at 1×.")
		closing.append(texture)
	for index in range(1, closing.size()):
		game._set_exit_aperture(float(index) / (closing.size() - 1))
		_check(portals.amber.texture == closing[-index - 1],
			"Opening plays the painted cels in reverse.")
	game._set_exit_aperture(0.125)
	_check(portals.amber.visible and portals.amber.position.y > portals._amber_aura.get_rect().get_center().y
		and portals.amber.material.get_shader_parameter(&"floor_ember"),
		"The last visible light sinks toward the crack as the floor ember takes over.")
	game._set_exit_aperture(0.375)
	var blend: Vector4 = portals.amber.material.get_shader_parameter(&"portal_orange_blend")
	_check(portals.amber.texture == closing[3] and portals.amber_next == closing[2]
		and is_equal_approx(blend.x, 0.5) and blend.y < 1.0 and blend.z > 1.0
		and game.snake._paint.get_shader_parameter(&"portal_orange_blend") == blend
		and game.snake._paint.get_shader_parameter(&"portal_orange_next") == closing[2],
		"Between cels the paint and depth mask blend the same grounded drawings.")
	game._restart()
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 2)
	_move(game, Vector2i.RIGHT, 2)
	game.step(STEP * 0.5)
	_check(game._exit_aperture > 0.0 and game._exit_aperture < 1.0,
		"The arch animates toward closed when Charlie passes diagonally nearby.")
	var paused_head := game.session.head_station()
	game.session.toggle_pause()
	game.step(Game.PORTAL_EXIT_APERTURE_SECONDS)
	_check(game._exit_aperture == 0.0 and not portals.amber.visible
		and game.session.head_station() == paused_head,
		"The arch finishes closing while Charlie stays parked near it.")
	game._restart()

	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 3)
	_move(game, Vector2i.RIGHT, 3)
	_check(game.session.cells[0] == game.session.amber_pool and not game.session.portal_crossing_pending(),
		"Charlie can walk across the closed exit cell.")
	_check(not portals.amber.visible and portals.amber.texture == closing[-1] and not portals._amber_front.visible
		and portals._amber_aura.material.get_shader_parameter(&"intensity") == 0.0
		and portals._amber_aura.material.get_shader_parameter(&"ember_weight") == 1.0
		and floor.get_shader_parameter(&"refraction_exit_aperture") == 0.0
		and portals.get_index() < game.snake.get_index()
		and portals._ink.material.get_shader_parameter(&"portal_floor_ink") == 1.0
		and game.snake._paint.get_shader_parameter(&"portal_orange_rect") == Vector4.ZERO
		and game.snake._head_ink.get_shader_parameter(&"portal_orange_rect") == Vector4.ZERO,
		"The closed exit draws its ember in the floor crack underneath Charlie, with no occlusion.")
	_move(game, Vector2i.RIGHT, 1)
	_check(game.session.phase == Session.Phase.RUNNING
		and game.session.cells[0] == game.session.amber_pool + Vector2i.RIGHT
		and portals.amber.texture == closing[-1], "The exit stays closed under Charlie's trailing body.")
	_move(game, Vector2i.DOWN, 5)
	_move(game, Vector2i.LEFT, 1)
	_check(portals.amber.visible and portals.amber.texture == closing[0]
		and portals._amber_aura.material.get_shader_parameter(&"intensity") == 1.0
		and portals._amber_aura.material.get_shader_parameter(&"ember_weight") == 0.0
		and floor.get_shader_parameter(&"refraction_exit_aperture") == 1.0
		and portals._ink.material.get_shader_parameter(&"portal_floor_ink") == 0.0,
		"The exit opens again once Charlie's tail has cleared it.")
	if not _failed:
		print("PASS: upright exit uses painted closing and opening cels and draws below Charlie when shut.")


func _check_compact_playtest() -> void:
	if change_scene_to_file("res://debug/sluice/sluice_compact_portal_playtest.tscn") != OK:
		_check(false, "The compact floor-portal playtest must load.")
		return
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	_check(game.session.board_size == Session.BOARD_SIZE and not game.upright_portals
		and game.session.bidirectional_vortices
		and game._portals.is_visible_in_tree(), "The playtest shows the floor portals on the 8 × 8 board.")
	_check_aperture_art(game)
	_check_early_suction(game)
	_check_canceled_amber_approach(game)
	_check_vortex_walkby(game)
	_check_vortex_forage(game)
	_cross(game, game.session.blue_pool, Vector2i.UP)
	_cross(game, game.session.amber_pool, Vector2i.DOWN)
	if not _failed:
		print("PASS: the standalone compact floor-portal playtest works in both directions.")


func _check_court_biome_picker() -> void:
	root.size = Vector2i(672, 744)
	if change_scene_to_file(Flow.DEBUG) != OK:
		_check(false, "Debug must open before selecting the biome court.")
		return
	await scene_changed
	await process_frame
	RenderingServer.frame_post_draw.emit()
	await process_frame
	var court_button := current_scene.find_child("BiomeCourtButton", true, false) as Button
	if court_button == null:
		_check(false, "Debug must offer the biome court.")
		return
	court_button.pressed.emit()
	await scene_changed
	var game := current_scene as Game
	if game == null or game.scene_file_path != Flow.BIOME_COURT:
		_check(false, "The Biome court button must open the standalone Sluice playtest.")
		return
	game.set_physics_process(false)
	var picker := game.get_node_or_null("BiomePicker") as OptionButton
	if picker == null:
		_check(false, "The standalone Sluice playtest must show the biome picker.")
		return
	_check(game.upright_portals and game.session.board_size == Session.PLAYTEST_BOARD_SIZE
		and picker.item_count == 8 and picker.selected == 0,
		"The expanded court opens with upright portals and eight biome choices starting in Forest.")
	_check(root.size.x > 672 and root.size.y > 744, "The playtest opens in a larger window.")
	var court_size := root.size
	root.size = root.content_scale_size + Vector2i(40, 40)
	game._layout_view()
	_check(root.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_FRACTIONAL
		and root.get_screen_transform().get_scale().x > 1.0,
		"The court uses the extra window space even just above native size.")
	root.size = root.content_scale_size - Vector2i(40, 40)
	game._layout_view()
	_check(root.get_screen_transform().get_scale().x < 1.0
		and game.get_viewport_rect().encloses(game._board.get_rect()),
		"A compact window fits the whole court below native size.")
	root.size = court_size
	game._layout_view()
	_check(root.title == "sinaps · Sluice Court Playtest", "The playtest has a distinct window title.")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = picker.get_global_rect().get_center()
	root.push_input(click, true)
	_check(not game._joystick.visible, "The biome control must not activate the joystick.")
	click.pressed = false
	root.push_input(click, true)
	_check(picker.get_popup().visible, "Clicking the biome control must open its menu.")
	picker.get_popup().hide()
	var session := game.session
	game._steer(Vector2i.RIGHT)
	game.step(STEP * 0.5)
	session.toggle_pause()
	var station := session.head_station()
	var habitats := [
		Session.Forage.Habitat.DESERT, Session.Forage.Habitat.SNOW, Session.Forage.Habitat.VOLCANIC,
		Session.Forage.Habitat.URBAN, Session.Forage.Habitat.SEA, Session.Forage.Habitat.TROPICAL,
		Session.Forage.Habitat.TEMPLE, Session.Forage.Habitat.FOREST,
	]
	var biome_names := ["desert", "snow", "volcanic", "urban", "sea", "tropical", "temple", "forest"]
	var court_frames: Array[Texture2D] = []
	var court_shutters: Array[Texture2D] = []
	var minimap_colors: Array[Color] = []
	for i in biome_names.size():
		var biome_name: String = biome_names[i]
		picker.get_popup().index_pressed.emit((i + 1) % picker.item_count)
		var biome := game.biome
		var minimap_floor := game._minimap._floor
		_check(minimap_floor not in minimap_colors
			and game._minimap._visible_floor.get_luminance() > minimap_floor.get_luminance(),
			"Picking %s refreshes the minimap palette and keeps the visible area distinct." % biome_name)
		minimap_colors.append(minimap_floor)
		var frame := game.get_node("Board/CourtExit/Door/Monument") as Sprite2D
		var locked := game.get_node("Board/CourtExit/Door/Locked") as Sprite2D
		var opened := game.get_node("Board/CourtExit/Door/Open") as Sprite2D
		var opening := game._door_opening
		var rim: Sprite2D = game._portals.get_node("BlueRim")
		var amber_rim: Sprite2D = game._portals.get_node("AmberRim")
		_check(biome.resource_path.get_file() == biome_name + ".tres"
			and game._floor.texture == biome.floor_texture
			and game._floor_material.get_shader_parameter(&"ground_painting") == (
				biome.court_ground_texture if biome.court_ground_texture != null else biome.surround_texture)
			and game._floor_material.get_shader_parameter(&"biome_edge_texture") == (
				biome.surround_texture if biome.court_ground_texture != null else biome.rim_texture)
			and frame.texture == biome.exit_frame and locked.texture == biome.locked_door
			and opening.texture == biome.keyed_shutter and opened.texture == biome.open_door
			and rim.texture == null and amber_rim.texture == null
			and game._portals.blue.material.get_shader_parameter(&"vortex_art") == biome.vortex_art
			and game._portals.amber.material.get_shader_parameter(&"vortex_art") == biome.vortex_art,
			"Picking %s must refresh the terrain, exit, and vortex artwork immediately." % biome_name)
		_check(biome.forage_habitat == habitats[i]
			and game.session.forage_type in Session.Forage.POOLS[habitats[i]]
			and game._forage.region_rect.position == Vector2(0, game.session.forage_type * game.FORAGE_CEL.y),
			"Picking %s refreshes the visible forage with a local item." % biome_name)
		var paint_name := biome_name
		if biome_name == "forest":
			paint_name += "-portal-seal"
		elif biome_name in ["desert", "snow", "volcanic", "urban"]:
			paint_name += "-forest-style"
		_check_vortex_surface(game, paint_name)
		if biome_name == "snow":
			_check(game._glacier_portals == null and not game._vortex_visuals.raised,
				"Snow Court uses ground-level vortexes at the former glacier thresholds.")
			biome.glacier_floor_portals = true
			game._style_biome_portals()
			_check_glacier_portals(game)
			biome.glacier_floor_portals = false
			game._style_biome_portals()
		_check(frame.texture != null and frame.texture not in court_frames
			and opening.texture != null and opening.texture not in court_shutters
			and locked.texture != null and opened.texture != null,
			"%s must use a distinct court exit and keyed shutter atlas." % biome_name)
		court_frames.append(frame.texture)
		court_shutters.append(opening.texture)
		_check(frame.offset == biome.exit_frame_offset
			and opening.get_rect() == locked.get_rect() and opened.get_rect() == locked.get_rect(),
			"%s must keep the locked, lifting, and open artwork on the registered sill." % biome_name)
		var prefix: String = "res://game/sluice/art/biomes/" + biome_name
		var keyhole := game.get_node("Board/CourtExit/Door/Keyhole") as Marker2D
		_check(keyhole.position == biome.exit_keyhole_offset,
			"%s must register the key insertion at its painted lock." % biome_name)
		_check(biome.exit_arrow != null and biome.exit_arrow.resource_path == prefix + "-exit-arrow.png"
			and game._floor_material.get_shader_parameter(&"exit_arrow_mask") == biome.exit_arrow
			and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
			"%s registers its own arrow and keeps it hidden before key pickup." % biome_name)
		_check(game._upright_art.get_node_or_null("BlueHousing") == null
			and game._upright_art.get_node_or_null("AmberHousing") == null
			and game._upright_art.blue.is_visible_in_tree()
			and game._upright_art.amber.is_visible_in_tree(),
			"%s must show both upright portal effects without housings." % biome_name)
	_check(game.session == session and session.phase == Session.Phase.PAUSED
		and is_equal_approx(session.head_station(), station),
		"Switching biomes must keep the same session, pause state, and snake position.")
	_check_expanded_court_portals(game)
	for variant_index in [1, 2, 3, 4]:
		picker.get_popup().index_pressed.emit(variant_index)
		_check_expanded_court_portals(game)
	if not _failed:
		print("PASS: the larger Sluice court playtest switches between all eight biomes in place.")


func _check_glacier_portals(game: Game) -> void:
	var glaciers := game._glacier_portals
	_check(glaciers != null and glaciers.frames.size() == 2,
		"Snow Court installs a pair of raised glacier portals.")
	if glaciers == null:
		return
	_check(not game._portals.blue.visible and not game._portals.amber.visible
		and not game._floor_material.get_shader_parameter(&"has_vortex_surface")
		and not game._vortex_warp.visible and not game._floor_warp_layer.visible,
		"The glacier pair replaces the floor paint, particles, and both screen warp layers.")
	_check(glaciers.frames[0].position == Session.cell_center(game.session.blue_vortex)
		and glaciers.frames[1].position == Session.cell_center(game.session.amber_vortex),
		"Both glacier thresholds use the original bidirectional transit cells.")
	_check(VortexDeformation.stretch(game.session, game._vortex_visuals,
			glaciers.frames[0].position + Vector2(62, 0)) == Transform2D.IDENTITY,
		"An ordinary walk beside a glacier portal does not stretch nearby objects.")
	var flow := glaciers._phase
	game.step(0.125)
	_check(glaciers._phase == flow, "Pausing the court holds the glacier current on its current frame.")


func _check_vortex_surface(game: Game, paint_name: String, autumn_soil := false) -> void:
	var material := game._floor_material
	var surface: Texture2D = material.get_shader_parameter(&"vortex_surface")
	var sealed_art := paint_name.ends_with("-portal-seal") or paint_name.ends_with("-forest-style")
	var black_hole := sealed_art
	var frames := 8 if sealed_art else 7
	var cel_size := 232 if sealed_art else 164
	var expected_file := "vortex-marks.png" if autumn_soil else paint_name + "-vortex-paint.png"
	_check(surface != null and surface.resource_path.get_file() == expected_file
		and surface.get_size() == Vector2(cel_size * frames, cel_size * 2)
		and not game._portals.blue.visible and not game._portals.amber.visible,
		"%s must bind its populated-map paint without double-drawing the old effects." % paint_name)
	_check(material.get_shader_parameter(&"vortex_surface_curls") == not black_hole
		and game._vortex_material.get_shader_parameter(&"vortex_black_hole") == black_hole,
		"The ring and ground both use the black-hole screen lens in courts with sealing vortexes.")
	var crown_lensing := black_hole and game.biome.vortex_crown_lensing
	_check(material.get_shader_parameter(&"vortex_crown_lensing") == (crown_lensing and not autumn_soil)
		and game._vortex_material.get_shader_parameter(&"vortex_crown_lensing") == crown_lensing,
		"The autumn floor keeps its hue while the screen lens still distorts the spiral.")
	_check(game._vortex_material.get_shader_parameter(&"split_amber_warp") == black_hole
		and game._floor_warp_material.get_shader_parameter(&"terrain_only") == true,
		"Only the sealing courts split the orange screen warp between terrain and actors.")
	var reach := 1.9 if black_hole else 1.2
	if black_hole and game.vortex_surface_override != null:
		reach = 1.5
	_check(is_equal_approx(game._vortex_material.get_shader_parameter(&"vortex_reach"), reach),
		"Each biome uses its own floor distortion radius.")
	var view := Rect2(Vector2.ZERO, game._floor.size)
	for cell: Vector2i in [game.session.blue_vortex, game.session.amber_vortex]:
		var center := game._board.position + Session.cell_center(cell)
		var lens := Rect2(center, Vector2.ZERO).grow(ceilf(reach * Session.CELL_SIZE))
		var visible := lens.intersection(view)
		if visible.has_area():
			_check(game._vortex_warp.get_rect().encloses(visible)
				and game._vortex_copy.rect.encloses(visible),
				"The warp pass covers the whole visible lens after a biome change.")
	_check(material.get_shader_parameter(&"vortex_entry_aperture") == game._floor_apertures.x
		and material.get_shader_parameter(&"vortex_surface_aperture") == game._floor_apertures.y,
		"Each row of the painted atlas uses its own current aperture.")
	var expected_shade := 0.36 if paint_name.ends_with("-forest-style") else 0.0
	if autumn_soil:
		expected_shade = 0.22
	_check(is_equal_approx(material.get_shader_parameter(&"vortex_ground_shade"), expected_shade),
		"The adapted vortexes shade the live floor. The original Forest atlas keeps its painted shade.")


func _check_idle_vortex_lens(game: Game) -> void:
	var phase: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_phase")
	game.step(0.5)
	_check(game._vortex_material.get_shader_parameter(&"vortex_phase") != phase
		and game._floor_apertures == Vector2.ZERO and game._vortex_warp.visible,
		"The campaign lens animates while Charlie is idle and amber is sealed.")


func _check_expanded_court_portals(game: Game) -> void:
	var session := game.session
	game._restart()
	_check_turned_start(game, Vector2i(6, 11))
	var floor := game._floor_material
	_check(floor.get_shader_parameter(&"arena_spans") == PackedVector2Array(session.arena_spans)
		and game._board.size == Vector2(session.board_size) * Session.CELL_SIZE,
		"The enlarged floor uses the same stepped outline as the playable court.")
	var glacier := game._glacier_portals != null
	_check(game._portals.visible and game._upright_art.visible and session.bidirectional_vortices
		and game._vortex_warp.is_visible_in_tree() == not glacier
		and floor.get_shader_parameter(&"upright_refraction")
		and floor.get_shader_parameter(&"portal_cracks") == game._upright_art.FLOOR_CRACKS
		and floor.get_shader_parameter(&"vortex_surface") == (null if glacier else game.biome.vortex_surface)
		and game._vortex_material.get_shader_parameter(&"vortex_centers") != floor.get_shader_parameter(&"upright_centers"),
		"The arches and vortexes are visible and have separate distortion effects.")
	for cell: Vector2i in [session.blue_pool, session.amber_pool, session.blue_vortex, session.amber_vortex]:
		_check(session.is_walkable(cell) and not session.allows_forage(cell),
			"Each portal sits on playable ground and reserves its tile.")

	game._restart()
	_move(game, Vector2i.UP, 6)
	_move(game, Vector2i.LEFT, 2)
	game.step(CROSSING * 0.5)
	_check(session.portal_sink_at(session.head_station()) > 0.95
		and PortalPose.contacts(session).length() > 0.0 and PortalPose.contacts(session, true) == Vector2.ZERO,
		"A floor vortex submerges Charlie and animates only the floor pair.")
	game.step(CROSSING * 0.5)
	_check(session.cells[0] == session.amber_vortex + Vector2i.LEFT, "The blue vortex leads to amber.")
	if game.biome.vortex_amber_seals:
		_check(game._floor_apertures.y == 1.0 and not game._floor_warp_layer.visible,
			"The orange transit aperture stays open until the tail passes through.")
		if glacier:
			_check(game._glacier_portals.frames[1].material.get_shader_parameter(&"opening") == 1.0
				and game._glacier_portals.frames[1].material.get_shader_parameter(&"contact") > 0.0,
				"The amber glacier mouth glows and opens through emergence.")
		for index in range(180):
			game.step(1.0 / 60.0)
			if not session.crossing_pending(false) and game._floor_apertures.y < 1.0:
				break
		_check(game._floor_apertures.y > 0.0 and game._floor_apertures.y < 1.0,
			"The orange exit begins sealing after Charlie clears the crossing.")
		game.step(Game.PortalPools.SEAL_SECONDS)
		_check(game._floor_apertures.y == 0.0, "The orange exit reaches its sealed frame.")
		if glacier:
			_check(game._glacier_portals.frames[1].material.get_shader_parameter(&"opening") == 0.0,
				"The amber glacier aperture freezes over after the crossing.")
		game._restart()
		_move(game, Vector2i.DOWN, 1)
		_move(game, Vector2i.RIGHT, 9)
		_check(session.cells[0] == session.amber_vortex + Vector2i(1, 1)
			and game._floor_apertures.y == 0.0 and not session.crossing_pending(false)
			and game._floor_warp_layer.visible == not glacier,
			"Walking beside the sealed exit only keeps a floor warp in the vortex presentation.")

	game._restart()
	_move(game, Vector2i.RIGHT, 8)
	game.step(CROSSING)
	_check(session.cells[0] == session.blue_vortex + Vector2i.RIGHT, "The amber vortex also leads to blue.")

	game._restart()
	_move(game, Vector2i.UP, 3)
	_move(game, Vector2i.LEFT, 4)
	var arch_duration := STEP * Session.UPRIGHT_STEP_SCALE
	game.step(arch_duration * 0.5)
	_check(is_finite(PortalPose.upright_floor(session, session.head_station()))
		and PortalPose.contacts(session, true).length() > 0.0 and PortalPose.contacts(session) == Vector2.ZERO,
		"The blue arch uses upright depth and animates only the upright pair.")
	game.step(arch_duration * 0.5)
	_check(session.cells[0] == session.amber_pool + Vector2i.DOWN, "The blue arch still exits south from amber.")

	game._restart()
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 3)
	_move(game, Vector2i.DOWN, 4)
	_check(session.has_key, "The expanded court's key is reachable from the starting side.")
	_move(game, Vector2i.LEFT, 2)
	_move(game, Vector2i.UP, 12)
	_move(game, Vector2i.RIGHT, 2)
	_move(game, Vector2i.UP, 2)
	game.step(3.0)
	_check(session.phase == Session.Phase.WON, "The key opens a reachable exit on the expanded court.")


func _check_early_suction(game: Game) -> void:
	var session := game.session
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 2)
	game._steer(Vector2i.UP)
	game.step(STEP * 0.65)
	var ground := session.point_at(session.head_station())
	_check(ground.distance_to(Session.cell_center(session.blue_pool)) > Session.CELL_SIZE
		and game.snake.pose.ground.distance_to(ground) < 1.0,
		"The approaching head anchor remains on the route as the vortex reacts.")
	var expansion: float = game._portals.blue.material.get_shader_parameter(&"core_expansion")
	var strength: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_strength")
	_check(is_equal_approx(expansion, PortalPose.approach_pull(session)) and expansion > 0.2
		and game._portals.amber.material.get_shader_parameter(&"core_expansion") == 0.0,
		"The approaching snake expands only the selected portal core.")
	_check(game._vortex_warp.is_visible_in_tree()
		and strength.x > strength.y and strength.x > 0.45,
		"The board warp strengthens around the same portal as its core expands.")
	game._steer(Vector2i.RIGHT)
	_check(PortalPose.head_target(session) == Session.NO_FRUIT
		and game.snake._head_ink.get_shader_parameter(&"portal_opacity") == 1.0,
		"Turning away stops the dive while the nearby current can still tug on Charlie.")
	game.step(1.0 / 60.0)
	var release: float = game._portals.blue.material.get_shader_parameter(&"core_expansion")
	_check(release > expansion * 0.75 and release < expansion,
		"Approach distortion eases from its last visible strength after a turn.")
	game._restart()
	_check(game._portals.blue.material.get_shader_parameter(&"core_expansion") == 0.0,
		"Restart restores the resting core.")


func _check_canceled_amber_approach(game: Game) -> void:
	var session := game.session
	_arrange(game, session.amber_vortex, Vector2i.DOWN)
	game.step(STEP * 0.14)
	var phase := game._portals._flow_phase
	_check(session._segment_progress > Session.LATEST_TURN_PROGRESS - 0.02
		and session._segment_progress <= Session.LATEST_TURN_PROGRESS
		and PortalPose.approach_field(session).y > 0.4 and not session.portal_outflow_is_blue(),
		"An amber approach widens its mouth while the direction is still cancelable.")
	game._steer(Vector2i.RIGHT)
	game.step(1.0 / 60.0)
	_check(PortalPose.approach_field(session) == Vector2.ZERO
		and game._vortex_material.get_shader_parameter(&"vortex_direction") == Vector2(1.0, -1.0)
		and angle_difference(phase.y, game._portals._flow_phase.y) < 0.0,
		"Steering away from amber leaves its resting spin moving continuously.")
	game._restart()


func _check_vortex_walkby(game: Game) -> void:
	var session := game.session
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 2)
	_move(game, Vector2i.LEFT, 2)
	game.step(STEP * 0.50)
	var ground := session.point_at(session.head_station())
	var center := Session.cell_center(session.blue_pool)
	var snake := game.snake
	var nearby := snake.pose.ground as Vector2
	var head_socket := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var toward := (center - ground).normalized()
	var head_pull: Vector4 = snake._head_ink.get_shader_parameter(&"vortex_head_pull")
	var body_pull := snake._body._section_pull(ground)
	var near_edge := ground + toward * 16.0
	var far_edge := ground - toward * 16.0
	_check(nearby.distance_to(ground) < 1.0 and head_socket.distance_to(ground) < 2.0
		and snake._head.scale.is_equal_approx(Vector2.ONE) and Vector2(head_pull.z, head_pull.w).dot(toward) > 0.2
		and snake._dye.get_shader_parameter(&"vortex_head_pull") == head_pull
		and snake._body._pull_edge(near_edge, ground, body_pull, toward).distance_to(center) < near_edge.distance_to(center)
		and snake._body._pull_edge(far_edge, ground, body_pull, toward).is_equal_approx(far_edge)
		and PortalPose.head_target(session) == Session.NO_FRUIT
		and game.snake._head_ink.get_shader_parameter(&"portal_opacity") == 1.0,
		"Passing beside a pool pulls the near flank while the far flank and head socket stay in place.")
	for material in [snake._head_ink, snake._dye, snake._head_shadow_ink]:
		_check(material.get_shader_parameter(&"vortex_rim_weight") == 0.0
			and not material.get_shader_parameter(&"vortex_pixels"),
			"A walk-by keeps the head, dye and shadow free of vortex cutouts.")
	_check(snake._body_ink.get_shader_parameter(&"vortex_ink_fade") == Vector2.ZERO
		and snake._bandana_ink.get_shader_parameter(&"vortex_ink_fade") == Vector2.ZERO,
		"A walk-by keeps the body and cloth outlines intact.")
	game.step(STEP * 0.50)
	_check(session.cells[0] == session.blue_pool + Vector2i(-1, 1)
		and session.heading == Vector2i.LEFT and session.phase == Session.Phase.RUNNING,
		"The visible pull leaves the passing snake on its chosen grid route.")
	game._restart()


func _check_vortex_forage(game: Game) -> void:
	var session := game.session
	for portal in [session.blue_pool, session.amber_pool]:
		session.fruit = portal
		game._refresh_forage()
		_check(not game._forage.visible and not game._forage_shadow.visible and not game._forage_flecks.visible,
			"No part of a food pickup can draw on a portal cell.")
	for index in range(48):
		session._place_fruit()
		_check(session.allows_forage(session.fruit), "Random forage spawns on valid floor.")
	session.fruit = session.blue_pool + Vector2i.DOWN
	session.forage_type = Session.Forage.Item.FIG
	game._refresh_forage()
	_check(game._forage.visible and game._forage.position == Session.cell_center(session.fruit)
		and game._forage.transform.y.length() > 1.2 and game._forage.transform.x == Vector2.RIGHT,
		"Nearby fruit stretches toward the vortex with its pickup position anchored.")
	var stretch := game._forage.transform.y
	session.forage_type = Session.Forage.Item.MOREL
	game._refresh_forage()
	_check(game._forage.position == Session.cell_center(session.fruit) + Vector2(0, -16)
		and game._forage.transform.y == stretch,
		"The morel sits higher while its vortex stretch stays anchored to the pickup cell.")
	var outline := game._forage.get_parent() as CanvasGroup
	_check(outline.material.get_shader_parameter(&"clip_forage_portals")
		and game._forage.material.get_shader_parameter(&"forage_portal_half_cell") == Session.CELL_SIZE * 0.5
		and game.snake._paint.get_shader_parameter(&"forage_portal_half_cell") == Session.CELL_SIZE * 0.5,
		"Floor vortexes still clip neighboring forage where it overlaps their tiles.")
	game._restart()


func _check_aperture_art(game: Game) -> void:
	var portals := game._portals
	var blue_cell := Session.cell_center(game.session.blue_pool)
	var amber_cell := Session.cell_center(game.session.amber_pool)
	_check(portals.blue.position == blue_cell and portals.amber.position == amber_cell,
		"Both sprites are anchored at their exact tile centers.")
	var diagonal := roundi(Session.CELL_SIZE * sqrt(2.0))
	for portal: Sprite2D in [portals.blue, portals.amber]:
		var art := portal.texture.get_image()
		var paint := art.get_used_rect()
		var center := Vector2i(portal.texture.get_size() * 0.5)
		_check(portal.centered and paint.size == Vector2i(diagonal, diagonal)
			and paint.get_center() == center, "The centered portal artwork spans the cell diagonal.")
		var filled := 0
		for angle in range(32):
			var point := center + Vector2i((Vector2.from_angle(TAU * angle / 32) * 36).round())
			filled += int(art.get_pixelv(point).a >= 0.5)
		_check(filled > 0 and filled < 24, "Transparent gaps leave the outer spiral arms open.")
	var start := portals._flow_phase
	game.step(0.2)
	var phase := portals._flow_phase
	_check(angle_difference(start.x, phase.x) > 0.0
		and angle_difference(start.y, phase.y) < 0.0
		and game._vortex_material.get_shader_parameter(&"vortex_direction") == Vector2(1.0, -1.0),
		"At rest, the blue pool pulls inward and the amber pool spins outward.")


func _check_flow_reversal(game: Game) -> void:
	var portals := game._portals
	var start := portals._flow_phase
	var quarter := portals.REVERSAL_SECONDS * 0.25
	var advances: Array[float] = []
	for index in range(4):
		var phase := portals._flow_phase
		portals.animate(quarter, Vector2.ZERO, Vector2.ZERO, true)
		advances.append(angle_difference(phase.x, portals._flow_phase.x))
		if index == 1:
			var warp_direction: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_direction")
			_check(warp_direction.length() < 0.001,
				"The floor ripple reaches neutral halfway through the spin reversal.")
	_check(advances[0] > advances[1] and advances[1] > 0.0
		and advances[2] < 0.0 and advances[3] < advances[2]
		and absf(angle_difference(start.x, portals._flow_phase.x)) < 0.001,
		"The vortex slows down, then builds speed in the other direction without a phase jump.")
	portals.animate(portals.REVERSAL_SECONDS)
	var direction: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_direction")
	_check(direction.is_equal_approx(Vector2(1.0, -1.0))
		and absf(angle_difference(start.x, portals._flow_phase.x)) < 0.001
		and absf(angle_difference(start.y, portals._flow_phase.y)) < 0.001,
		"One full step through the easing curve matches the phase of smaller steps.")


func _check_upright_prop_preview(debug: Node) -> void:
	var pair: Node2D = debug._preview._portals
	_check(pair.is_visible_in_tree()
		and pair.blue.texture.resource_path == "res://game/sluice/art/portals/native/blue.png"
		and pair.amber.texture.resource_path == "res://game/sluice/art/portals/native/orange.png"
		and pair.blue.texture.get_size() == Vector2(108, 168)
		and pair.amber.texture.get_size() == Vector2(108, 168)
		and pair.blue.scale == Vector2.ONE and pair.amber.scale == Vector2.ONE,
		"The Debug side lane must show the native upright artwork at 1×.")
	_check(pair._blue_cracks.is_visible_in_tree() and pair._amber_cracks.is_visible_in_tree()
		and pair._blue_cracks.texture.resource_path == "res://game/sluice/art/portals/native/floor-cracks-v2.png",
		"The default Debug side lane shows the cracked terracotta beneath both portals.")
	debug._portals.button_pressed = false
	_check(not pair.is_visible_in_tree(), "The Debug Portals toggle hides the upright props.")
	debug._portals.button_pressed = true
	_check(pair.is_visible_in_tree(), "The Debug Portals toggle restores the upright props.")


func _check_upright_debug(debug: Node) -> void:
	debug._portal_button.pressed.emit()
	await process_frame
	if debug._portal_container == null:
		_check(false, "Debug must open the embedded upright board.")
		return
	var viewport := debug._portal_container.get_child(0) as SubViewport
	var game := viewport.get_child(0) as Game
	game.set_physics_process(false)
	_check(current_scene == debug and game.large_map and game.upright_portals
		and not game._portals.visible and game._upright_art.visible
		and not debug._grid.visible,
		"The upright art must occupy the playable large board inside Debug.")
	_check(game._upright_art.blue.scale == Vector2.ONE and game._upright_art.amber.scale == Vector2.ONE,
		"The playable upright arches have the same 1× sampling as the Debug side lane.")

	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 4)
	_move(game, Vector2i.RIGHT, 3)
	_check(game.session.cells[0] == game.session.blue_pool + Vector2i.UP
		and not game.session.portal_crossing_pending()
		and game.snake._head_ink.get_shader_parameter(&"behind_portal")
		and game.snake._dye.get_shader_parameter(&"behind_portal")
		and game.snake._body_ink.get_shader_parameter(&"soft_portal_edges"),
		"Charlie passes behind the blue portal with translucency on the head, bandana, and body ink.")
	game._restart()

	var right := InputEventKey.new()
	right.physical_keycode = KEY_RIGHT
	right.pressed = true
	root.push_input(right)
	_check(game.session.phase == Session.Phase.RUNNING, "Keyboard steering must reach the embedded board.")
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 3)
	_move(game, Vector2i.UP, 3)
	_check(game.session.cells[0] == game.session.blue_pool, "The blue arch is reachable from below.")
	var duration := STEP * Session.UPRIGHT_STEP_SCALE
	var blue_material: ShaderMaterial = game._upright_art.blue.material
	var amber_material: ShaderMaterial = game._upright_art.amber.material
	_check(blue_material.get_shader_parameter(&"reflection_progress") == 0.0,
		"The reflection waits until Charlie is being swallowed by the blue arch.")
	game.step(duration * 0.25)
	var inlet: float = blue_material.get_shader_parameter(&"crossing_progress")
	_check(inlet > 0.0 and inlet < 1.0
		and amber_material.get_shader_parameter(&"crossing_progress") == 0.0
		and amber_material.get_shader_parameter(&"reflection_progress") == 0.0,
		"The blue pulse runs during intake, before the orange pulse or reflection starts.")
	var reflection: float = blue_material.get_shader_parameter(&"reflection_progress")
	game.step(duration * 0.08)
	_check(reflection > 0.0
		and blue_material.get_shader_parameter(&"reflection_progress") > reflection
		and blue_material.get_shader_parameter(&"reflected_face") != null,
		"The stretched reflection moves up the opening during straight intake.")
	game.step(duration * 0.13)
	_check(blue_material.get_shader_parameter(&"reflection_progress") > 0.0,
		"The reflection lingers near the top late in the blue intake.")
	game.step(duration * 0.035)
	var exit_reflection: float = amber_material.get_shader_parameter(&"reflection_progress")
	_check(blue_material.get_shader_parameter(&"reflection_progress") > 0.0
		and exit_reflection > 0.0 and game.snake._facing == "up"
		and amber_material.get_shader_parameter(&"reflected_face") != null,
		"The orange reflection starts while the last of the blue reflection fades.")
	game.step(duration * 0.055)
	_check(game.snake.pose.cuts.size() == 1 and game.snake._facing == "down",
		"The live upright traversal emerges at orange with an independent tail.")
	var outlet: float = amber_material.get_shader_parameter(&"crossing_progress")
	_check(outlet > 0.0 and outlet < 1.0
		and blue_material.get_shader_parameter(&"crossing_progress") > inlet
		and amber_material.get_shader_parameter(&"reflection_progress") > exit_reflection,
		"The orange pulse and reflection advance as Charlie begins to emerge.")
	game.step(duration * 0.25)
	_check(blue_material.get_shader_parameter(&"reflection_progress") == 0.0
		and amber_material.get_shader_parameter(&"reflection_progress") > 0.0,
		"The orange reflection is still fading as Charlie reaches the lip.")
	game.step(duration * 0.08)
	_check(amber_material.get_shader_parameter(&"reflection_progress") == 0.0,
		"The orange reflection clears before Charlie finishes emerging.")
	game.step(duration * 0.12)
	_check(game.session.cells[0] == game.session.amber_pool + Vector2i.DOWN,
		"The orange arch deposits Charlie on the cell in front of it.")
	var at_exit := game.snake._head.scale
	_check(at_exit.y > 1.20 and at_exit.x < 0.80,
		"Charlie's head stays stretched as he clears the orange portal.")
	game.step(STEP * 0.4)
	var outside := game.snake._head.scale
	_check(outside.y > 1.05 and outside.y < at_exit.y and outside.x < 0.95
		and game.snake._bandana.transform == game.snake._head.transform,
		"The head and bandana relax together and still stretch outside the portal's lip.")
	_check(amber_material.get_shader_parameter(&"crossing_progress") == 1.0,
		"The exit pulse finishes once Charlie has cleared the lip.")
	game.step(STEP * 0.6)
	_check(game.snake._head.scale.is_equal_approx(Vector2.ONE),
		"The head returns to its natural proportions one step beyond the exit.")

	_check_upright_side_entry(game, Vector2i.RIGHT)
	_check_upright_side_entry(game, Vector2i.LEFT)

	var back := InputEventKey.new()
	back.physical_keycode = KEY_F1
	back.pressed = true
	root.push_input(back)
	await process_frame
	await process_frame
	_check(current_scene == debug and debug._portal_container == null and debug._grid.visible,
		"F1 closes the embedded board and restores the Debug preview.")
	if not _failed:
		print("PASS: upright portals play inside full Debug and F1 restores the turn demo.")


func _check_upright_side_entry(game: Game, direction: Vector2i) -> void:
	game._restart()
	var session := game.session
	session.fruit = Session.NO_FRUIT
	if direction == Vector2i.RIGHT:
		_move(game, Vector2i.UP, 3)
		_move(game, Vector2i.RIGHT, 3)
	else:
		_move(game, Vector2i.RIGHT, 4)
		_move(game, Vector2i.UP, 3)
		_move(game, Vector2i.LEFT, 1)
	_check(session.cells[0] == session.blue_pool and session.portal_crossing_pending(),
		"Entering the blue tile from either side starts a crossing.")
	var edge := session.point_at(session.head_station())
	var travel := STEP * Session.UPRIGHT_STEP_SCALE
	var blue_material: ShaderMaterial = game._upright_art.blue.material
	_check(blue_material.get_shader_parameter(&"reflection_progress") == 0.0,
		"A side approach waits until Charlie is being swallowed before showing the reflection.")
	game.step(travel * 0.001)
	_check(session.point_at(session.head_station()).distance_to(edge) < 1.0,
		"Side entry begins at the snake's existing position without a jump.")
	var entry_facing := "right" if direction == Vector2i.RIGHT else "left"
	var entry_head := game.snake._head_base_texture
	var entry_bandana := game.snake._bandana.texture
	var bend: Vector3 = game.snake._head_ink.get_shader_parameter(&"portal_bend")
	_check(game.snake._head.scale.x > 1.15 and game.snake._head.scale.y < 1.0
		and bend.y == direction.x and bend.z > 20.0
		and game.snake._dye.get_shader_parameter(&"portal_bend") == bend
		and game.snake._bandana_ink.get_shader_parameter(&"portal_bend") == bend
		and game.snake._bandana.transform == game.snake._head.transform
		and game.snake._dye.get_shader_parameter(&"portal_mouth") == Vector2.ZERO,
		"The face and bandana stretch and bend toward blue without the straight-entry mouth taper.")
	game.step(travel * 0.249)
	var intake := session.point_at(session.head_station())
	_check(intake.y < edge.y - 10.0 and absf(intake.x - Session.cell_center(session.blue_pool).x) < 12.0,
		"The snake curves into the blue arch while being swallowed.")
	_check(game.snake._facing == entry_facing and game.snake._head_base_texture == entry_head
		and game.snake._bandana.texture == entry_bandana,
		"The side-facing head and bandana drawings stay registered through the curve.")
	_check(game.snake._body_ink.get_shader_parameter(&"side_intake_mask") == 1.0
		and game.snake._bandana_ink.get_shader_parameter(&"side_intake_mask") == 1.0
		and game.snake._body_ink.get_shader_parameter(&"portal_blue_shape") == game._upright_art.blue.texture,
		"The finished face and bandana are contained by the blue portal during side intake.")
	var clip: float = game.snake._head_ink.get_shader_parameter(&"portal_clip_top")
	var clip_y := game.snake._head.position.y + clip * game.snake._head.scale.y
	_check(clip > 0.0 and game.snake._dye.get_shader_parameter(&"portal_clip_top") == clip
		and is_equal_approx(clip_y, edge.y - PortalPose.UPRIGHT_MOUTH_DEPTH)
		and blue_material.get_shader_parameter(&"reflection_progress") > 0.0,
		"The side intake clips the live face and cloth at body depth and shows the reflection above.")
	game.step(travel * 0.22)
	_check(is_zero_approx(game.snake._head_ink.get_shader_parameter(&"portal_opacity"))
		and is_zero_approx(game.snake._dye.get_shader_parameter(&"portal_opacity"))
		and game.snake._head_base_texture == entry_head and game.snake._bandana.texture == entry_bandana,
		"The stretched face and bandana fade together before the crossing switches portals.")
	_check(blue_material.get_shader_parameter(&"reflection_progress") > 0.0,
		"The side-entry reflection lingers after the live face fades.")
	game.step(travel * 0.06)
	_check(blue_material.get_shader_parameter(&"reflection_progress") > 0.0
		and game._upright_art.amber.material.get_shader_parameter(&"reflection_progress") > 0.0,
		"The reflections briefly overlap after either side entry.")
	game.step(travel * 0.47)
	_check(session.cells[0] == session.amber_pool + Vector2i.DOWN
		and session.heading == Vector2i.DOWN and game.snake._facing == "down"
		and game.snake._body_ink.get_shader_parameter(&"side_intake_mask") == 0.0,
		"Both side entrances emerge from the orange arch facing down.")


func _cross(game: Game, entry: Vector2i, direction: Vector2i) -> void:
	_arrange(game, entry, direction)
	var session := game.session
	var snake := game.snake
	var destination := session.amber_pool if entry == session.blue_pool else session.blue_pool
	var entrance_ink_index := 0 if entry == session.blue_pool else 1
	var original_length := session.cells.size()
	var entry_facing: String = snake.FACINGS[posmod(roundi(Vector2(direction).angle() / (PI * 0.25)),
		snake.FACINGS.size())]
	game.step(STEP * 0.20)
	var early_pull: Vector4 = snake._head_ink.get_shader_parameter(&"vortex_head_pull")
	var initial_stretch := Vector2(early_pull.z, early_pull.w)
	_check(initial_stretch.dot(Vector2(direction)) > 0.0
		and initial_stretch.length() > VortexDeformation.flank_pull(session, game._vortex_visuals, snake.pose.ground).length() * 1.4
		and snake._head.scale.is_equal_approx(Vector2.ONE)
		and snake._head_ink.get_shader_parameter(&"portal_opacity") == 1.0,
		"The floor current pulls the leading side of the head toward the vortex.")
	game.step(STEP * 0.45)
	var throat := Session.cell_center(entry)
	var approach: Vector3 = snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	var head_on_approach := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var rail_on_approach := session.point_at(session.head_station()) - throat
	_check(session.cells[0] != entry and snake._head.scale.is_equal_approx(Vector2.ONE)
		and Vector2(approach.x, approach.y) == throat and approach.z > 0.20 and approach.z < 0.50
		and snake._head_ink.get_shader_parameter(&"vortex_rim_weight") == 1.0
		and snake._dye.get_shader_parameter(&"vortex_head_opening") == approach
		and snake._head_shadow_ink.get_shader_parameter(&"vortex_head_opening") == approach
		and rail_on_approach.angle_to(head_on_approach - throat) < -0.28
		and head_on_approach.distance_to(snake.pose.ground) < 3.0
		and snake._bandana.transform == snake._head.transform
		and snake._facing == entry_facing and is_zero_approx(snake._head.rotation),
		"The head follows the vortex path on approach while keeping its entry facing.")
	_check(absf(head_on_approach.distance_to(throat) - rail_on_approach.length()) < 3.0,
		"The approach wraps around the vortex without radial translation.")

	game.step(STEP * 0.349)
	var before_lip := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var lip: Vector3 = snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	var lip_scale := snake._head.scale.x
	var lip_opacity: float = snake._head_ink.get_shader_parameter(&"portal_opacity")
	var lip_ink_fade: Vector2 = snake._body_ink.get_shader_parameter(&"vortex_ink_fade")
	_check(lip_ink_fade[entrance_ink_index] == 1.0
		and snake._bandana_ink.get_shader_parameter(&"vortex_ink_fade") == lip_ink_fade,
		"The body and cloth fade their ink together at the mouth before the crossing.")
	_check(lip_scale < 0.75 and lip_opacity < 0.80 and lip_opacity > 0.0
		and snake._head_ink.get_shader_parameter(&"vortex_pixels")
		and snake._dye.get_shader_parameter(&"vortex_pixels")
		and snake._head_ink.get_shader_parameter(&"vortex_reassembly") == 1.0
		and snake._dye.get_shader_parameter(&"portal_opacity") == lip_opacity,
		"The exposed face and cloth contract and dissolve together at the rim.")
	game.step(STEP * 0.001)
	_check(session.cells[0] == entry, "Steering reaches the requested pool.")
	_check_floor_pools_open(game)
	var phase_before := game._portals._flow_phase
	game.step(CROSSING * 0.001)
	var after_lip := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var inside: Vector3 = snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	_check(before_lip.distance_to(after_lip) < 3.0 and absf(inside.z - lip.z) < 0.02,
		"The neck socket and waterline continue through the lip without snapping.")
	game.step(CROSSING * 0.099)
	var head_socket := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var outer_intake: Vector3 = snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	var outer_scale := snake._head.scale.x
	var outer_opacity: float = snake._head_ink.get_shader_parameter(&"portal_opacity")
	_check(head_socket.distance_to(snake.pose.ground) < 3.0
		and outer_opacity < lip_opacity and outer_scale < lip_scale
		and outer_intake.z > inside.z
		and snake._bandana.transform == snake._head.transform
		and snake._facing == entry_facing and is_zero_approx(snake._head.rotation),
		"The body and head follow the spiral while the face holds its entry direction.")
	game.step(CROSSING * 0.15)
	var inner_intake: Vector3 = snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	_check(inner_intake.z > outer_intake.z and snake._head.scale.x < outer_scale
		and snake._head_ink.get_shader_parameter(&"portal_opacity") <= outer_opacity,
		"The remaining silhouette contracts and loses more coverage deeper into the spiral.")
	var crossing := session._portal_breaks[-1]
	var coil: Array[Vector2] = []
	for distance: float in [0.88, 0.58, 0.30]:
		var station := crossing - distance * Session.CELL_SIZE
		var from_tail := inverse_lerp(session.tail_station(), session.head_station(), station)
		var section := roundi(from_tail * snake._body.sample_count)
		coil.append(snake.pose.centerline[section] - throat)
	var sweep := coil[0].angle_to(coil[1]) + coil[1].angle_to(coil[2])
	_check(sweep < -2.2 and coil[0].length() > coil[1].length() and coil[1].length() > coil[2].length(),
		"The rendered body winds around the vortex center as it narrows toward the throat.")
	var phase_after := game._portals._flow_phase
	var entering_blue := entry == session.blue_pool
	var blue_phase := angle_difference(phase_before.x, phase_after.x)
	var amber_phase := angle_difference(phase_before.y, phase_after.y)
	var entrance_phase := blue_phase if entering_blue else amber_phase
	var outlet_phase := amber_phase if entering_blue else blue_phase
	var idle_rate := 1.6 if entering_blue else 1.9
	var warp_direction: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_direction")
	_check(entrance_phase > idle_rate * CROSSING * 0.25 + 0.1 and outlet_phase < 0.0
		and warp_direction.is_equal_approx(Vector2(1.0, -1.0) if entering_blue else Vector2(-1.0, 1.0)),
		"The intake speeds up while the receiving pool and its floor ripple run in reverse.")
	var colors: PackedColorArray = snake._body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var shadow_colors: PackedColorArray = snake._body_shadow.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	_check(colors[0].a == 1.0 and colors[-1].a > 0.8 and colors[-1].a < 1.0
		and absf(shadow_colors[-1].a - colors[-1].a) <= 1.0 / 255.0
		and snake._paint.get_shader_parameter(&"vortex_pixels")
		and snake._head_ink.get_shader_parameter(&"vortex_pixels")
		and snake._dye.get_shader_parameter(&"vortex_pixels")
		and snake._pixel_shadow.get_shader_parameter(&"vortex_pixels"),
		"The head, bandana, body and shadow break into pixels during the spiral.")
	game.step(CROSSING * 0.20)
	_check_floor_pools_open(game)
	var submerged_ink_fade: Vector2 = snake._body_ink.get_shader_parameter(&"vortex_ink_fade")
	_check(is_zero_approx(snake._head_ink.get_shader_parameter(&"portal_opacity"))
		and snake._head.scale.x < 0.33 and snake._bandana.transform == snake._head.transform
		and session.point_at(session.head_station()).distance_to(Session.cell_center(entry)) < 5.0
		and snake._facing == entry_facing and is_zero_approx(snake._head.rotation),
		"The live head and cloth disappear underwater before reaching the other pool.")
	_check(submerged_ink_fade[entrance_ink_index] == lip_ink_fade[entrance_ink_index],
		"The entrance outline stays faded from the lip through full submersion.")
	var contacts := PortalPose.contacts(session)
	_check((contacts.x if entry == session.blue_pool else contacts.y) > 0.8,
		"The entrance pool reacts on approach.")
	var station := session.head_station()
	var paused_phase := game._portals._flow_phase
	session.toggle_pause()
	game.step(STEP)
	_check(session.head_station() == station and game._portals._flow_phase == paused_phase,
		"Pause holds the crossing and currents.")
	session.toggle_pause()
	var exit := Vector2i(-direction.y, direction.x)
	game._steer(exit)
	_check(session.direction_at(session.head_station()) == Vector2(direction),
		"A pre-move changes the exit without turning the head on the entrance side.")
	game.step(CROSSING * 0.10)
	_check(session.point_at(session.head_station()).distance_to(Session.cell_center(destination)) < 5.0
		and session.direction_at(session.head_station()) == Vector2(exit)
		and snake._head_ink.get_shader_parameter(&"vortex_reassembly") == 0.0,
		"Charlie emerges facing the direction entered during teleportation.")
	var split_ink_fade: Vector2 = snake._body_ink.get_shader_parameter(&"vortex_ink_fade")
	_check(split_ink_fade == Vector2.ONE
		and snake._bandana_ink.get_shader_parameter(&"vortex_ink_fade") == split_ink_fade,
		"The entrance coil keeps shedding ink as the head begins rebuilding at the other mouth.")
	var indices: PackedInt32Array = snake.pose.indices
	_check(snake.pose.cuts.size() == 1 and indices.size() == (snake._body.sample_count - 1) * 6
		and snake._body_shadow.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == indices.size(),
		"The body and shadow split cleanly while the tail follows.")
	_check(Vector2.INF in snake.loss_focus_path(), "The loss overlay skips the portal gap.")
	contacts = PortalPose.contacts(session)
	_check((contacts.y if entry == session.blue_pool else contacts.x) > 0.0
		and game._portals.blue.material.get_shader_parameter("contact") == contacts.x
		and game._portals.amber.material.get_shader_parameter("contact") == contacts.y,
		"The exit pool responds as Charlie emerges.")
	game._steer(direction)
	_check(session.direction_at(session.head_station()) == Vector2(direction)
		and session.upcoming_turn() == Vector2i.ZERO,
		"Steering still changes the exit while Charlie is invisible inside the destination.")
	game._steer(exit)
	game.step(CROSSING * 0.20)
	var opacity: float = snake._head_ink.get_shader_parameter(&"portal_opacity")
	var reassembly: float = snake._head_ink.get_shader_parameter(&"vortex_reassembly")
	var exit_pull: Vector4 = snake._head_ink.get_shader_parameter(&"vortex_head_pull")
	var exit_center := Session.cell_center(destination)
	var resurfacing := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	var painted_angle := snake.FACINGS.find(snake._facing) * PI * 0.25
	var exit_roll := snake._head.rotation
	_check(opacity > 0.4 and opacity < 1.0 and resurfacing.distance_to(snake.pose.ground) < 3.0
		and reassembly > 0.0 and reassembly < 0.30
		and Vector2(exit_pull.z, exit_pull.w).dot(Vector2(exit)) > 0.8
		and snake._head_ink.get_shader_parameter(&"vortex_rim_weight") == 0.0
		and snake._body_ink.get_shader_parameter(&"vortex_reassembly") == reassembly
		and snake._dye.get_shader_parameter(&"vortex_reassembly") == reassembly
		and snake._bandana_ink.get_shader_parameter(&"vortex_reassembly") == reassembly
		and absf(angle_difference(painted_angle, Vector2(exit).angle())) < 0.01
		and exit_roll < deg_to_rad(-26.0) and exit_roll >= deg_to_rad(-35.0)
		and snake._bandana.transform == snake._head.transform,
		"The head and cloth tilt together while rebuilding along the outward route.")
	game._steer(direction)
	game.step(CROSSING * 0.10)
	var leaving := snake._head.transform * Vector2(Game.Art.SOCKETS[snake._facing])
	_check((leaving - resurfacing).dot(Vector2(exit)) > 4.0
		and absf((leaving - exit_center).cross(Vector2(exit))) < 7.0
		and leaving.distance_to(snake.pose.ground) < 3.0
		and snake._head.rotation < 0.0 and snake._head.rotation > exit_roll
		and snake._head_ink.get_shader_parameter(&"vortex_reassembly") > reassembly,
		"More head pixels resolve as Charlie travels outward from the opening.")
	var exit_coil: Array[Vector2] = []
	for distance: float in [0.12, 0.20, 0.30]:
		var body_station := crossing + distance * Session.CELL_SIZE
		var from_tail := inverse_lerp(session.tail_station(), session.head_station(), body_station)
		var section := roundi(from_tail * snake._body.sample_count)
		exit_coil.append(snake.pose.centerline[section] - exit_center)
	var exit_sweep := exit_coil[0].angle_to(exit_coil[1]) + exit_coil[1].angle_to(exit_coil[2])
	_check(exit_sweep > 1.3 and exit_coil[0].length() < exit_coil[1].length()
		and exit_coil[1].length() < exit_coil[2].length(),
		"The emerging body winds out in the opposite direction to the entering body.")
	game.step(CROSSING * 0.15)
	_check(session.cells[0] == destination + exit and session.cells.size() == original_length
		and session.score == 0 and snake._head_ink.get_shader_parameter(&"portal_opacity") == 1.0
		and absf((snake.pose.ground - exit_center).cross(Vector2(exit))) < 4.0
		and snake._head_ink.get_shader_parameter(&"vortex_reassembly") < 0.75,
		"The face is still rebuilding when the snake reaches the tile outside the vortex.")
	game.step(STEP)
	_check(session.cells[0] == destination + exit + direction and session.heading == direction
		and snake._head_ink.get_shader_parameter(&"vortex_reassembly") == 1.0
		and is_zero_approx(snake._head.rotation),
		"The face finishes rebuilding as the next queued turn takes effect.")
	var visible_coil: Array[Vector2] = []
	for distance: float in [0.35, 0.55, 0.75]:
		var body_station := crossing + distance * Session.CELL_SIZE
		var from_tail := inverse_lerp(session.tail_station(), session.head_station(), body_station)
		var section := roundi(from_tail * snake._body.sample_count)
		visible_coil.append(snake.pose.centerline[section] - exit_center)
		_check(snake._body._rail_opacity(body_station) == 1.0,
			"The outer exit coil is visible above the vortex.")
	var visible_sweep := visible_coil[0].angle_to(visible_coil[1]) + visible_coil[1].angle_to(visible_coil[2])
	_check(visible_sweep > 1.6,
		"The visible body keeps winding past the rim after the head has cleared the vortex.")
	var trailing := crossing + Session.CELL_SIZE * 0.76
	_check(session.tail_station() < crossing and session.head_station() > trailing
		and snake._body._rail_width_scale(trailing) < 0.75
		and snake._body.portal_tether_offset(trailing).length() > 6.0
		and snake._body._rail_opacity(trailing) == 1.0,
		"The visible body stays thin and stretched beyond the opening while the tail crosses.")
	_check(is_equal_approx(snake._body._rail_width_scale(session.head_station()), 1.0),
		"Sections past the wider stretch zone recover their normal width.")
	game._restart()
	_check(session.cells == Session.START_CELLS and snake.pose.cuts.is_empty()
		and game._portals.blue.material.get_shader_parameter("contact") == 0.0,
		"Restart clears the crossing and the currents' reactions.")


func _arrange(game: Game, entry: Vector2i, direction: Vector2i) -> void:
	game._restart()
	var session := game.session
	var before := entry - direction
	var side := Vector2i(-direction.y, direction.x)
	session.cells.assign([before, before + side, before + side * 2])
	session.heading = direction
	session._next_heading = direction
	session._rail_start = 1 - session.cells.size()
	session._tail_progress = float(session._rail_start)
	session._rail.clear()
	session._rail.append(Session.RailSegment.new(Session.cell_center(before + side * 2), -side, -side))
	session._rail.append(Session.RailSegment.new(Session.cell_center(before + side), -side, -side))
	session.fruit = Session.NO_FRUIT
	game._steer(direction)


func _check_occupied_exit(game: Game) -> void:
	var session := game.session
	_arrange(game, session.blue_pool, Vector2i.UP)
	game.step(STEP)
	var exit := Vector2i.DOWN if game.upright_portals else Vector2i.RIGHT
	session.cells[1] = session.amber_pool + exit
	if not game.upright_portals:
		game._steer(exit)
	game.step(STEP * Session.UPRIGHT_STEP_SCALE if game.upright_portals else CROSSING)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.TAIL,
		"An occupied exit landing causes a body collision.")
	_check(game._run_result.visible and game._result_reason.text == "Hit your tail",
		"Game Over shows the body collision reason.")
	var fallen_art := "down.png" if game.upright_portals else "right.png"
	_check(game.snake._head.texture.resource_path.get_file() == fallen_art,
		"The fallen head at a blocked portal exit must face the exit direction.")


func _check_amber_walkby(game: Game) -> void:
	game._restart()
	var session := game.session
	_check(not session.bidirectional_vortices, "Floor vortexes are one-way by default.")
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 2)
	_move(game, Vector2i.RIGHT, session.amber_pool.x - Session.START_CELLS[0].x - 1)
	game.step(STEP * 0.5)
	var amber: ShaderMaterial = game._portals.amber.material
	var aperture: float = amber.get_shader_parameter(&"aperture")
	_check(aperture > 0.0 and aperture < 1.0 and game._exit_aperture == aperture,
		"The amber aperture shrinks as Charlie approaches on foot.")
	game.step(STEP * 0.5)
	_check(session.cells[0] == session.amber_pool + Vector2i.DOWN
		and amber.get_shader_parameter(&"aperture") == 0.0
		and game._vortex_material.get_shader_parameter(&"vortex_exit_aperture") == 0.0
		and VortexDeformation.flank_pull(session, game._vortex_visuals, Session.cell_center(session.cells[0])).is_zero_approx(),
		"The closed remnant has no board warp or pull.")
	_move(game, Vector2i.UP, 1)
	_check(session.cells[0] == session.amber_pool and not session.portal_crossing_pending()
		and PortalPose.head_target(session) == Session.NO_FRUIT and PortalPose.approach_pull(session) == 0.0,
		"Charlie walks onto the amber remnant without entering it.")
	game.step(STEP)
	_check(session.cells[0] == session.amber_pool + Vector2i.UP
		and amber.get_shader_parameter(&"aperture") == 0.0,
		"Charlie continues across the remnant, which stays closed under the tail.")
	_move(game, Vector2i.LEFT, 5)
	_check(amber.get_shader_parameter(&"aperture") == 1.0,
		"The amber vortex reopens when Charlie's entire body moves away.")
	_check_floor_pools_open(game)


func _check_floor_pools_open(game: Game) -> void:
	var strength: Vector2 = game._vortex_material.get_shader_parameter(&"vortex_strength")
	var painted: bool = game._floor_material.get_shader_parameter(&"has_vortex_surface") == true
	var open_art := game._portals.blue.is_visible_in_tree() and game._portals.amber.is_visible_in_tree()
	if painted:
		open_art = game._floor.is_visible_in_tree() \
			and game._floor_material.get_shader_parameter(&"vortex_surface_aperture") == 1.0
	var apertures := game._floor_apertures if painted else Vector2(1.0, game._exit_aperture)
	_check(open_art and apertures == Vector2.ONE and strength.x >= 0.29 and strength.y >= 0.29,
		"Both floor vortexes are open and their currents are active during transit.")


func _check_exit(game: Game) -> void:
	var session := game.session
	_move(game, Vector2i.RIGHT, 2)
	_check(session.score == 1 and session.cells.size() == Session.START_CELLS.size() + 1,
		"Food still scores and grows Charlie on the full board.")
	game._restart()
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 7)
	_move(game, Vector2i.UP, 3)
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.UP, 1)
	var warning_strength := game._door_glow._approach_strength
	_check(warning_strength > 0.15, "The approach brightens the warning before the final cell.")
	game._steer(Vector2i.LEFT)
	game.step(0.08)
	_check(RunPose.locked_door_approach(session) == 0.0 and game._door_glow._approach_strength > 0.0
		and game._door_glow._approach_strength < warning_strength,
		"Turning away begins to fade the warning without cutting it off.")
	game.step(Game.DoorGlow.APPROACH_FADE_SECONDS)
	_check(is_zero_approx(game._door_glow._approach_strength),
		"The locked warning turns off after Charlie moves away.")
	game._restart()
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 7)
	_move(game, Vector2i.UP, 4)
	_move(game, Vector2i.LEFT, 1)
	var warning := game.get_node("Board/CourtExit/Door/Glow/LockWarning") as Sprite2D
	var crown := game.get_node("Board/CourtExit/Door/Glow/Crown") as Sprite2D
	_check(is_zero_approx(warning.self_modulate.a), "Passing the gate sideways leaves the lock warning off.")
	game._steer(Vector2i.UP)
	game.step(STEP * 0.25)
	_check(session.phase == Session.Phase.RUNNING and warning.self_modulate.a > 0.15,
		"The lock flashes before Charlie hits it without the key.")
	_check(crown.self_modulate.a > 0.15 and crown.self_modulate.r > crown.self_modulate.g * 3.0,
		"The crown glows red on a keyless approach.")
	game.step(STEP * 0.75)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.LOCKED_EXIT,
		"The exit stays locked until Charlie has the key.")
	_check(game._run_result.visible and game._result_reason.text == "Find the key to open the exit",
		"Game Over shows why the exit is locked.")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = game._run_result.get_rect().get_center()
	game.get_viewport().push_input(tap)
	_check(session.phase == Session.Phase.READY and not game._run_result.visible and game._joystick.visible,
		"Tapping Game Over restarts in place and anchors the joystick.")
	_check(is_zero_approx(warning.self_modulate.a), "Restart resets the lock warning.")
	tap.pressed = false
	game.get_viewport().push_input(tap)
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 6)
	_move(game, Vector2i.UP, 1)
	_check(session.has_key and not game.get_node("Board/CourtExit/Key").visible
		and game.snake.get_node("HeldKey").visible and game.get_node("Board/CourtExit/Door/Locked").visible,
		"Picking up the key puts it in Charlie's mouth while the door stays locked.")
	_move(game, Vector2i.RIGHT, 1)
	_move(game, Vector2i.UP, 3)
	_move(game, Vector2i.LEFT, 1)
	_line_up_at_door(game)
	var stopped_head := session.head_station()
	var stopped_tail := session.tail_station()
	var key := game.snake.get_node("HeldKey") as Sprite2D
	var key_before_insertion := key.position
	var lamps := game.get_node("Board/CourtExit/Door/Glow/Lamps") as Sprite2D
	var passage_light := game.get_node("Board/CourtExit/Door/Glow/Passage") as Sprite2D
	var rays := game.get_node("Board/CourtExit/Door/Glow/Rays") as Sprite2D
	_check(is_zero_approx(lamps.self_modulate.a) and is_zero_approx(passage_light.self_modulate.a),
		"The locked gate's lights are off.")
	_check(crown.self_modulate.a > 0.1 and crown.self_modulate.a < 0.5
		and crown.self_modulate.g > 0.5 and rays.self_modulate.a > 0.0
		and is_zero_approx(warning.self_modulate.a),
		"Carrying the key lights the crown softly in amber before unlocking.")
	_check(game.snake._key_ink.get_shader_parameter("keyhole_plane") == Vector3.ZERO,
		"The carried key shows its entire shaft before insertion.")
	game.step(Session.DOOR_USE_SECONDS * 0.23)
	_check(key.position.y > key_before_insertion.y,
		"Charlie pulls the key back before hopping to the lock.")
	game.step(Session.DOOR_USE_SECONDS * 0.18)
	_check(is_equal_approx(session.head_station(), stopped_head)
		and is_equal_approx(session.tail_station(), stopped_tail)
		and session.has_key and not session.door_open and key.visible and key.position.y < key_before_insertion.y,
		"Charlie hops the key into the lock while the rail stays still.")
	var plane: Vector3 = game.snake._key_ink.get_shader_parameter("keyhole_plane")
	var outward := Vector2(plane.x, plane.y)
	var key_tail := Vector2(key.texture.get_width() * 0.5, key.texture.get_height())
	var exposed := outward.dot(key.transform * key_tail) - plane.z
	_check(outward.dot(key.position) < plane.z and exposed > 0.0,
		"The key goes behind the lock with part of its shaft still visible.")
	game.step(Session.DOOR_USE_SECONDS * 0.16)
	var inserted := game.get_node("Board/CourtExit/Door/Keyhole/InsertedKey") as Sprite2D
	_check(inserted.visible and inserted.global_position.is_equal_approx(warning.global_position),
		"The inserted key meets the center of the keyhole marked by the lock warning.")
	var latch_pose := inserted.global_transform
	var latch_frame := inserted.frame
	var head := game.snake.get_node("Outline/Head") as Sprite2D
	var first_shake_x := head.position.x
	game.step(Session.DOOR_USE_SECONDS * 0.11)
	_check(is_equal_approx(session.head_station(), stopped_head) and head.position.x != first_shake_x
		and not key.visible and inserted.visible and inserted.global_transform == latch_pose
		and inserted.frame == latch_frame,
		"The key stays anchored to the lock while Charlie shakes his head.")
	game.step(Session.DOOR_USE_SECONDS * 0.27)
	_check(inserted.visible and inserted.frame == inserted.vframes - 1,
		"The key shows its final outlined cel before it slides out of sight.")
	game.step(Session.DOOR_USE_SECONDS * 0.05)
	var shutter := game.get_node("Board/CourtExit/Door/Opening") as Sprite2D
	_check(session.is_door_opening() and shutter.visible and not key.visible and not inserted.visible,
		"The bronze shutter begins to rattle when Charlie releases the key.")
	game.step(Session.DOOR_OPEN_SECONDS * 0.5)
	_check(shutter.frame > 4 and not session.door_open
		and is_equal_approx(game._door_dust._lift, 0.5)
		and is_equal_approx(session.head_station(), stopped_head)
		and is_equal_approx(session.tail_station(), stopped_tail),
		"The shutter lifts while Charlie waits outside.")
	_check(lamps.self_modulate.a > 0.0 and is_zero_approx(passage_light.self_modulate.a),
		"The lamps light before the shutter clears the stairs.")
	_check(crown.self_modulate.a > rays.self_modulate.a and rays.self_modulate.a > 0.0,
		"The sunburst lights from its center outward.")
	_check(crown.self_modulate.r > crown.self_modulate.b, "The sunburst is warm while opening.")
	var waiting_scale := head.scale
	game.step(Session.DOOR_OPEN_SECONDS * 0.5)
	_check(session.phase == Session.Phase.RUNNING and session.door_open and not session.has_key
		and not key.visible
		and game.get_node("Board/CourtExit/Door/Open").visible,
		"The key opens the door during the final step and leaves Charlie's mouth.")
	_check(passage_light.self_modulate.a > 0.8, "The stairs glow when the shutter clears them.")
	_check(crown.self_modulate.g > crown.self_modulate.b and crown.self_modulate.g > 0.7
		and is_zero_approx(warning.self_modulate.a), "The open crown glows gold.")
	_check(head.scale.x < waiting_scale.x and head.scale.y > waiting_scale.y,
		"Charlie starts stretching smoothly as the shutter lifts.")
	var door_cover := game.snake._paint.get_shader_parameter("door_shape") as Texture2D
	var cover_image := door_cover.get_image()
	var clear_width := 0
	for x in range(36, 100):
		clear_width += int(is_zero_approx(cover_image.get_pixel(x, 76).a))
	_check(clear_width == int(Session.CELL_SIZE) and cover_image.get_pixel(68, 7).a > 0.5,
		"The cover leaves a tile-wide opening and hides the jump above the lintel.")
	game.step(STEP * (1.0 - Session.DOOR_APPROACH_END))
	_check(session.phase == Session.Phase.EXITING and session.cells[0] == session.door_cell,
		"Entering the open door starts Charlie's jump.")
	var exit_start := session.head_station()
	var exit_tail := session.tail_station()
	var initial_lamp_glow := lamps.self_modulate.a
	var entry_scale := head.scale
	_check(is_equal_approx(game.snake._head_ink.get_shader_parameter("portal_opacity"), 1.0),
		"Charlie stays opaque when the exit hop begins outside the sill.")
	game.step(Session.DOOR_EXIT_SECONDS * 0.38)
	_check(session.head_station() > exit_start and session.tail_station() > exit_tail and game.snake.visible,
		"Charlie's body follows his head into the doorway.")
	_check(not is_equal_approx(lamps.self_modulate.a, initial_lamp_glow),
		"The lamp glow keeps moving as Charlie enters.")
	_check(is_equal_approx(game.snake._head_ink.get_shader_parameter("door_front_weight"), 1.0)
		and is_equal_approx(game.snake._bandana_ink.get_shader_parameter("door_front_weight"), 1.0),
		"The open arch occludes the head and bandana throughout the entry hop.")
	var head_depth: float = game.snake._head_ink.get_shader_parameter("doorway_depth")
	var body_fade: Vector2 = game.snake._paint.get_shader_parameter("doorway_fade_range")
	_check(head_depth > 0.0 and head_depth < 1.0
		and body_fade == Vector2(RunPose.DOOR_DARK_START, RunPose.DOOR_DARK_END),
		"The head and each body section pixelate according to their depth in the recess.")
	var mouth := exit_start + Session.CELL_SIZE * 0.5 - Session.DOOR_FLOOR_INSET
	var sill := mouth + 18.0
	var recess := mouth + 34.0
	var depth := RunPose.door_depth_at(session, recess)
	_check(is_equal_approx(session.point_at(recess).y, session.door_ground().y - 34.0)
		and is_zero_approx(RunPose.door_depth_at(session, sill)) and depth > 0.0 and depth < 1.0,
		"Pixel breakup starts in the dark recess beyond the sill.")
	var head_opacity: float = game.snake._head_ink.get_shader_parameter("portal_opacity")
	var sill_opacity: float = game.snake._body._rail_opacity(sill)
	var recess_opacity: float = game.snake._body._rail_opacity(recess)
	_check(is_equal_approx(game.snake._body._rail_opacity(exit_tail), 1.0)
		and sill_opacity < 0.60 and recess_opacity < 0.12 and recess_opacity > 0.0
		and is_equal_approx(head_opacity, game.snake._body._rail_opacity(session.head_station()))
		and is_equal_approx(game.snake._dye.get_shader_parameter("portal_opacity"), head_opacity),
		"The head, bandana and body are nearly transparent in the recess while the trailing body stays opaque.")
	var body := game.snake._body
	var stretched_span := body._rail_point(sill).distance_to(body._rail_point(recess))
	_check(head.scale.x < entry_scale.x * 0.5 and head.scale.y < entry_scale.y
		and head.scale.y / head.scale.x > entry_scale.y / entry_scale.x
		and body._rail_width_scale(recess) < body._rail_width_scale(sill) * 0.65
		and stretched_span > (recess - sill) * 1.25,
		"The head and body narrow and stretch toward the passage light as they enter.")
	game.step(Session.DOOR_EXIT_SECONDS * 0.28)
	_check(is_zero_approx(game.snake._head_ink.get_shader_parameter("portal_opacity"))
		and is_zero_approx(game.snake._body._rail_opacity(session.head_station()))
		and game.snake.visible,
		"The head and leading body disappear before the trailing body finishes entering.")
	game.step(Session.DOOR_EXIT_SECONDS * 0.34)
	_check(session.phase == Session.Phase.WON and not game.snake.visible and not game.snake._shadow.visible,
		"The win appears after Charlie and his shadow disappear inside.")
	_check(game._run_result.visible and not game._status.visible
		and game._result_art.texture == Game.YOU_WIN_TITLE and game._result_reason.text == "Reached the exit",
		"The exit win uses the shared result panel with victory art and the exit message.")
	game._restart()
	_check(not session.has_key and game.snake.visible and game.snake._shadow.visible
		and game.get_node("Board/CourtExit/Key").visible
		and game.get_node("Board/CourtExit/Door/Locked").visible
		and game.snake._paint.get_shader_parameter("doorway_fade_range") == Vector2.ZERO,
		"Restart restores the floor key and locked door.")


func _check_game_over(game: Game) -> void:
	game._restart()
	_check(not game._run_result.visible, "Game Over starts hidden.")
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, game.session.board_size.x)
	await process_frame
	var overlay := game._run_result.get_rect()
	var view := game.get_viewport_rect()
	_check(game.session.collision == Session.Collision.WALL and game._run_result.visible
		and game._result_art.texture == Game.GAME_OVER_TITLE
		and game._result_reason.text == "Hit the wall" and not game._status.visible,
		"Game Over shows the wall collision in place of the status text.")
	var mask: Texture2D = game._loss_fade._material.get_shader_parameter(&"body_distance")
	var mask_origin: Vector2 = game._loss_fade._material.get_shader_parameter(&"mask_origin")
	var mask_bounds := Rect2(mask_origin, mask.get_size() * game.LossFade.MASK_PIXEL)
	var has_padded_trail := true
	for point in game.snake.loss_focus_path():
		if point.is_finite():
			has_padded_trail = has_padded_trail and mask_bounds.grow(-game.LossFade.MASK_PADDING).grow(0.1).has_point(point)
	_check(has_padded_trail and mask_bounds.size.y < game._board.size.y + 2.0 * game.LossFade.MASK_PADDING,
		"The loss distance mask covers the trail and falloff without sweeping the entire board.")
	var center_offset := (overlay.get_center() - view.get_center()).abs()
	_check(view.encloses(overlay) and center_offset.x <= 0.5 and center_offset.y <= 0.5,
		"Game Over overlay %s must be centered in viewport %s." % [overlay, view])
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("fr_CA")
	await process_frame
	_check(game._result_art.is_visible_in_tree() and game._result_art.texture == Game.GAME_OVER_TITLE_FR
		and game._result_art.accessibility_name == "Partie terminée" and not game._result_heading.visible
		and game._loss_fade.visible and not game._victory_shade.visible,
		"Canadian French uses the French Game Over art with the loss fade.")
	TranslationServer.set_locale(locale)
	var restart := InputEventKey.new()
	restart.physical_keycode = KEY_R
	restart.pressed = true
	root.push_input(restart)
	_check(game.session.phase == Session.Phase.READY and not game._run_result.visible and game._status.visible,
		"R dismisses Game Over and restores the ready HUD.")


func _check_vortex_pass(compact: Game) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = compact._levels.get_global_rect().get_center()
	click.pressed = true
	root.push_input(click, true)
	_check(not compact._joystick.visible, "The Levels button receives clicks before joystick steering.")
	click.pressed = false
	root.push_input(click, true)
	await scene_changed
	_check(current_scene.scene_file_path == Flow.LEVEL_SELECT, "Levels opens the level screen directly.")
	var level := current_scene.get_node("%Levels/VortexRiff") as Button
	_check(level.button_pressed, "The level menu remembers the level reached through Next Level.")
	level.pressed.emit()
	(current_scene.get_node("%Play") as Button).pressed.emit()
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	var session := game.session
	_check(current_scene.scene_file_path == Flow.VORTEX_RIFF and session.board_size == Vector2i(36, 7)
		and not game.upright_portals and not session.bidirectional_vortices and game._portals.visible,
		"Selecting Vortex Riff opens the scrolling floor-vortex level.")
	_check_ridge(game)
	_check_painted_forest_gate(game, "vortex-riff")
	_check(not game._floor_material.get_shader_parameter(&"animate_lava"),
		"The Forest ravine has no lava layer.")
	_check(not game._ambience.visible and game.get_node_or_null("Board/MapAmbience") == null,
		"Vortex Riff keeps its surrounding terrain free of animated ambience.")
	var start_camera := game._board.position
	var hud := game._levels.position
	var minimap := game._minimap
	var minimap_position := minimap.position
	var start_view := minimap._camera_rect
	var start_trail := minimap._trail_paths(session.tail_station(), session.head_station())
	_check(minimap.visible and minimap.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and minimap._world_size == game._board.size
		and minimap._floor_spans.has(Rect2(Session.CHASM_END, 0, 28 - Session.CHASM_END, 1)),
		"The minimap includes the far bank and leaves touch steering available.")
	_check(not session.is_walkable(Vector2i(30, 0))
		and not session._can_step_to(Vector2i(30, 1), Vector2i.UP)
		and not session.allows_forage(Vector2i(31, 1))
		and session.is_walkable(Vector2i(30, 2))
		and session.is_walkable(session.door_cell + Vector2i.DOWN),
		"The rocks block movement and forage while the gate approach stays walkable.")
	var shutter := game._painted_exit
	var keyhole := game.get_node("Board/CourtExit/Door/Keyhole") as Marker2D
	var keyhole_pixel := Vector2i((session.door_ground() + keyhole.position - shutter.position).round())
	var closed_shutter := shutter.texture.get_image()
	var slot := closed_shutter.get_pixelv(keyhole_pixel)
	var rim := closed_shutter.get_pixelv(keyhole_pixel + Vector2i(-5, -4))
	_check(slot.a > 0.99 and slot.get_luminance() + 0.10 < rim.get_luminance(),
		"The closed shutter has a dark key slot inside its brass rim at the insertion marker.")
	_move(game, Vector2i.RIGHT, 10 - session.cells[0].x)
	_check(game._board.position.x < start_camera.x and game._levels.position == hud
		and game._vortex_material.get_shader_parameter(&"board_origin") == game._board.position,
		"The distortion follows the scrolling board while the HUD stays in screen space.")
	_check(minimap.position == minimap_position and minimap._camera_rect.position.x > start_view.position.x,
		"The minimap stays fixed while its brighter area follows the camera.")
	_move(game, Vector2i.DOWN, 1)
	_check(game._board.position.y == start_camera.y,
		"The corridor stays vertically centered while it fits in the viewport.")
	_move(game, Vector2i.RIGHT, 6)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.WALL
		and session.cells[0].x == Session.CHASM_START - 1,
		"Ordinary movement stops at the chasm edge.")
	_check(not minimap.visible, "The minimap clears for the result.")

	game._restart()
	_check(game._board.position == start_camera, "Restart returns the camera to the start.")
	_check(minimap.visible and minimap._camera_rect == start_view
		and minimap._trail_paths(session.tail_station(), session.head_station()) == start_trail,
		"Restart restores the minimap viewport and starting trail.")
	_check(game._floor_material.get_shader_parameter(&"mist_time") == 0.0,
		"Restart resets the lava clock.")
	_move(game, Vector2i.RIGHT, session.blue_pool.x - session.cells[0].x - 1)
	game.step(STEP * 0.65)
	var approach: Vector3 = game.snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	_check(session.cells[0] != session.blue_pool
		and approach.z > 0.20,
		"The head starts submerging on the Vortex Riff approach.")
	game.step(STEP * 0.35)
	var entrance_camera := game._board.position
	var crossing_seconds := STEP * session.portal_step_scale()
	game.step(crossing_seconds * 0.10)
	var inside: Vector3 = game.snake._head_ink.get_shader_parameter(&"vortex_head_opening")
	_check(inside.z > approach.z,
		"The head continues dipping along the Vortex Riff vortex spiral.")
	game.step(crossing_seconds * 0.39)
	var before_throat := game._board.position
	_check(entrance_camera.x - before_throat.x > Session.CELL_SIZE
		and game._objective.text.contains("Enter the blue vortex"),
		"The camera starts sliding across the chasm while Charlie is still entering.")
	for view_size in [Vector2(1106, 876), Vector2(1106, 2100), Vector2(1800, 876)]:
		game._layout_vortex_warp(view_size)
		var view := Rect2(Vector2.ZERO, view_size)
		var draw_rect := game._vortex_warp.get_rect()
		var copy_rect := game._vortex_copy.rect
		var entrance := game._board.position + Session.cell_center(session.blue_vortex)
		_check(draw_rect.has_point(entrance) and copy_rect.encloses(draw_rect)
			and view.encloses(copy_rect) and copy_rect.get_area() < view.get_area(),
			"The vortex copy includes the lens and its sample padding within the viewport.")
	game._layout_vortex_warp(game.get_viewport_rect().size)
	var scene_time: float = game._floor_material.get_shader_parameter(&"mist_time")
	session.toggle_pause()
	game.step(crossing_seconds * 0.25)
	_check(game._board.position == before_throat, "Pausing holds the camera during the slide.")
	_check(scene_time > 0.0 and game._floor_material.get_shader_parameter(&"mist_time") == scene_time,
		"The scene clock advances during play and holds while paused.")
	session.toggle_pause()
	game.step(crossing_seconds * 0.02)
	_check(game._floor_material.get_shader_parameter(&"mist_time") > scene_time,
		"The scene clock advances again after resuming.")
	var throat_travel := before_throat.x - game._board.position.x
	_check(throat_travel > 0.0 and throat_travel < Session.CELL_SIZE
		and game._objective.text.contains("Find the key"),
		"The camera keeps sliding through the throat as the objective switches banks.")
	var split_trail := minimap._trail_paths(session.tail_station(), session.head_station())
	_check(split_trail.size() == 2
		and split_trail[0][-1].x < minimap._map_point(Session.cell_center(session.blue_vortex)).x
		and split_trail[1][0].x >= minimap._map_point(Session.cell_center(session.amber_vortex)).x,
		"The minimap keeps the trailing body on the entrance bank and starts a separate path on the far bank.")
	_check_floor_pools_open(game)
	game.step(crossing_seconds * 0.48)
	var before_landing := game._board.position
	game.step(crossing_seconds * 0.01)
	_check(entrance_camera.x - game._board.position.x > Session.CELL_SIZE * 8.0
		and absf(before_landing.x - game._board.position.x) <= 1.0
		and game._board.position.y == start_camera.y and game._levels.position == hud,
		"The camera settles on the destination bank with the HUD fixed in screen space.")
	_check(session.cells[0] == session.amber_pool + Vector2i.RIGHT
		and session.is_walkable(session.fruit) and session.fruit.x >= Session.CHASM_END,
		"The linked vortex reaches the isolated chamber and moves forage to that chamber.")
	_move(game, Vector2i.RIGHT, session.key_cell.x - session.cells[0].x)
	_move(game, Vector2i.DOWN, session.key_cell.y - session.cells[0].y)
	_check(session.has_key and not session.door_open and game._objective.text.contains("Bring the key to the door"),
		"Carrying the key updates the objective to the locked door.")
	_check(is_zero_approx(game._floor_material.get_shader_parameter(&"exit_light_strength"))
		and not game._floor_material.get_shader_parameter(&"show_exit_arrow"),
		"The Vortex Riff apron starts dark after key pickup and uses the existing carvings.")
	game._refresh_exit_cues(Game.EXIT_LIGHT_FADE_SECONDS * 0.5)
	var mid_light: float = game._floor_material.get_shader_parameter(&"exit_light_strength")
	_check(is_equal_approx(mid_light, 0.5), "The apron light eases in after collecting the key.")
	var door := game.get_node("Board/CourtExit/Door")
	var sill_light := (door.get_node("Monument") as Sprite2D).material as ShaderMaterial
	_check(sill_light != null, "The gate frame receives the apron light.")
	if sill_light != null:
		_check(is_equal_approx(sill_light.get_shader_parameter(&"exit_light_strength"), mid_light)
			and (door.get_node("Locked") as Sprite2D).material == sill_light
			and (door.get_node("Opening") as Sprite2D).material == sill_light
			and (door.get_node("Open") as Sprite2D).material == sill_light,
			"The sill shares the floor fade across all shutter states.")
	session.toggle_pause()
	game.step(Game.EXIT_LIGHT_FADE_SECONDS)
	_check(is_equal_approx(game._floor_material.get_shader_parameter(&"exit_light_strength"), mid_light),
		"Pausing holds the apron light at its current brightness.")
	session.toggle_pause()
	game._refresh_exit_cues(Game.EXIT_LIGHT_FADE_SECONDS * 0.5)
	_check(is_equal_approx(game._floor_material.get_shader_parameter(&"exit_light_strength"), 1.0),
		"The apron light reaches full brightness at the end of its fade.")
	_move(game, Vector2i.RIGHT, session.door_cell.x - session.cells[0].x)
	_move(game, Vector2i.UP, session.cells[0].y - session.door_cell.y)
	game.step(Session.DOOR_USE_SECONDS + Session.DOOR_OPEN_SECONDS + 0.02)
	_check(session.phase == Session.Phase.EXITING, "Vortex Riff enters the exit animation after opening the gate.")
	scene_time = game._floor_material.get_shader_parameter(&"mist_time")
	game.step(Session.DOOR_EXIT_SECONDS)
	_check(game._floor_material.get_shader_parameter(&"mist_time") > scene_time,
		"Vortex Riff's scene clock keeps advancing during the exit animation.")
	_check(session.phase == Session.Phase.WON and session.cells[0] == session.door_cell,
		"Charlie completes Vortex Riff by reaching the open exit.")
	await process_frame
	var overlay := game._run_result.get_rect()
	var center_offset := (overlay.get_center() - game.get_viewport_rect().get_center()).abs()
	_check(game._run_result.visible and game._result_art.texture == Game.YOU_WIN_TITLE
		and game._next_level.is_visible_in_tree()
		and game._next_level_index == Flow.LEVELS.find(Flow.THREEFOLD_GATE)
		and center_offset.x <= 0.5 and center_offset.y <= 0.5,
		"Vortex Riff's centered win panel offers Threefold Gate as the next level.")
	game.step(Game.LossFade.FADE_SECONDS)
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("fr")
	await process_frame
	_check(game._result_art.is_visible_in_tree() and game._result_art.texture == Game.YOU_WIN_TITLE_FR
		and game._result_art.accessibility_name == "Victoire" and not game._result_heading.visible
		and game._victory_shade.visible and not game._loss_fade.visible
		and is_equal_approx(game._victory_shade.modulate.a, 1.0)
		and game._victory_shade.get_rect() == game.get_viewport_rect(),
		"French wins use the Victoire art over a full-viewport victory shade.")
	TranslationServer.set_locale(locale)
	var restart := InputEventKey.new()
	restart.physical_keycode = KEY_R
	restart.pressed = true
	root.push_input(restart)
	_check(session.phase == Session.Phase.READY and not game._run_result.visible
		and not game._victory_shade.visible and game._status.visible,
		"R dismisses the win panel and shade and restores the ready HUD.")
	if not _failed:
		print("PASS: level selection, scrolling camera, chasm collision and Vortex Riff completion.")


func _move(game: Game, direction: Vector2i, tiles: int) -> void:
	game._steer(direction)
	game.step(STEP * tiles)


func _check_turned_start(game: Game, head: Vector2i, tail_direction := Vector2i.DOWN) -> void:
	var session := game.session
	_check(session.phase == Session.Phase.READY and session.cells[0] == head
		and session.cells.size() == Session.START_CELLS.size()
		and session.cells[-1] == head + Vector2i(-2, 0) + tail_direction and session.heading == Vector2i.RIGHT
		and game.snake._facing == "down-right", "Charlie waits near the edge with his face visible.")
	var tail_station := session.tail_station()
	var head_station := session.head_station()
	_check((session.point_at(tail_station + Session.CELL_SIZE) - session.point_at(tail_station))
		.is_equal_approx(-Vector2(tail_direction) * Session.CELL_SIZE), "The opening trail has a full vertical leg.")
	_check((session.point_at(head_station) - session.point_at(head_station - Session.CELL_SIZE))
		.is_equal_approx(Vector2.RIGHT * Session.CELL_SIZE), "The opening trail has a full horizontal leg.")
	for cell in session.cells:
		_check(session.is_walkable(cell), "The opening trail stays on playable ground.")


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
