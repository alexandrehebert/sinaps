extends SceneTree
## Headless checks through the Debug and Game entry points.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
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
	var right := InputEventKey.new()
	right.physical_keycode = KEY_RIGHT
	right.pressed = true
	root.push_input(right)
	_check(session.phase == Session.Phase.RUNNING, "Keyboard input starts the embedded floor board.")
	for entry in [session.blue_pool, session.amber_pool]:
		for direction: Vector2i in DIRECTIONS:
			_cross(game, entry, direction)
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

	await _check_debug_compact(current_scene, route)
	await _check_compact_playtest()
	change_scene_to_file(Flow.PLAYER_SCENE)
	await scene_changed
	game = current_scene as Game
	game.set_physics_process(false)
	_check(game.session.board_size == Session.BOARD_SIZE and game.upright_portals
		and game._upright_art.visible and not game._portals.visible,
		"Starting the compact scene directly must also show the upright arches.")
	_check_compact_crossing(game)
	_check_upright_closure(game)
	_check_occupied_exit(game)
	await _check_game_over(game)
	if not _failed:
		print("PASS: both pools from four directions, split rail and shadow, pause, restart, collisions, large-map goal and F1.")
	quit(int(_failed))


func _check_debug_compact(debug: Node, route: int) -> void:
	# Debug waits for its render fence before leaving. Release it headlessly.
	await process_frame
	RenderingServer.frame_post_draw.emit()
	await process_frame
	var button := debug.find_children("*", "Button", true, false).filter(
		func(candidate: Button) -> bool: return candidate.text == "Game").front() as Button
	button.pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == Flow.LANDING, "Debug Game opens the bandana selector.")
	(current_scene.get_node("%Play") as Button).pressed.emit()
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	_check(game.session.board_size == Session.BOARD_SIZE and game.upright_portals
		and game._upright_art.visible and not game._portals.visible,
		"Debug Game and Play must open the compact board with upright arches.")
	_check_compact_crossing(game)
	var back := InputEventKey.new()
	back.physical_keycode = KEY_F1
	back.pressed = true
	game._unhandled_key_input(back)
	await scene_changed
	_check(current_scene.scene_file_path == Flow.DEBUG and current_scene.get("_route") == route,
		"The compact game returns to the selected Debug route.")
	if not _failed:
		print("PASS: Debug Game and Play use upright portals on the compact board.")


func _check_compact_crossing(game: Game) -> void:
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 2)
	_move(game, Vector2i.UP, 2)
	game.step(STEP * Session.UPRIGHT_STEP_SCALE)
	_check(game.session.cells[0] == game.session.amber_pool + Vector2i.DOWN,
		"The compact board must play the upright crossing.")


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
	var floor: ShaderMaterial = game._floor_material
	var centers: Vector4 = floor.get_shader_parameter(&"vortex_centers")
	_check(floor.get_shader_parameter(&"upright_refraction")
		and floor.get_shader_parameter(&"portal_cracks") == portals._blue_cracks.texture
		and Vector2(centers.x, centers.y) * Session.CELL_SIZE == portals.blue.position
		and Vector2(centers.z, centers.w) * Session.CELL_SIZE == portals.amber.position,
		"The upright refraction follows the portal cells on the floor material.")
	_check(portals._blue_aura.get_rect().get_center() == portals.blue.position
		and portals._amber_aura.get_rect().get_center() == portals.amber.position
		and portals._blue_aura.size == Vector2(72, 32) * open_scale
		and portals._amber_aura.size == portals._blue_aura.size
		and portals._amber_aura.get_index() < portals._ink.get_index(),
		"The floor auras are centered, match the portal pixel pitch, and draw beneath the arches.")
	var closing: Array[Texture2D] = []
	for value: float in [1.0, 0.75, 0.5, 0.25, 0.0]:
		game._set_exit_aperture(value)
		var texture: Texture2D = portals.amber.texture
		_check(not closing.has(texture) and portals.amber.scale == open_scale,
			"Closing uses separate painted cels at a fixed scale.")
		closing.append(texture)
	for index in range(1, closing.size()):
		game._set_exit_aperture(float(index) / (closing.size() - 1))
		_check(portals.amber.texture == closing[-index - 1],
			"Opening plays the painted cels in reverse.")
	game._set_exit_aperture(0.125)
	_check(portals.amber.visible and portals.amber.position.y > portals._amber_aura.get_rect().get_center().y
		and portals.amber.material.get_shader_parameter(&"floor_ember"),
		"The last visible curl sinks toward the crack as the floor ember takes over.")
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
	game.step(Game.UPRIGHT_EXIT_APERTURE_SECONDS)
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
		and game._portals.is_visible_in_tree(), "The playtest shows the floor portals on the 8 × 8 board.")
	_check_aperture_art(game)
	_check_early_suction(game)
	_cross(game, game.session.blue_pool, Vector2i.UP)
	_cross(game, game.session.amber_pool, Vector2i.DOWN)
	if not _failed:
		print("PASS: the standalone compact floor-portal playtest works in both directions.")


func _check_early_suction(game: Game) -> void:
	var session := game.session
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 1)
	_move(game, Vector2i.LEFT, 2)
	game._steer(Vector2i.UP)
	game.step(STEP * 0.65)
	var ground := session.point_at(session.head_station())
	_check(ground.distance_to(Session.cell_center(session.blue_pool)) > Session.CELL_SIZE
		and game.snake._head.scale.y > 1.12
		and (game.snake.pose.ground - ground).dot(Vector2.UP) > 3.0,
		"Suction stretches Charlie and pulls his neck forward more than one cell from the vortex.")
	var expansion: float = game._portals.blue.material.get_shader_parameter(&"core_expansion")
	var strength: Vector2 = game._floor_material.get_shader_parameter(&"vortex_strength")
	_check(is_equal_approx(expansion, session.portal_approach_pull()) and expansion > 0.2
		and game._portals.amber.material.get_shader_parameter(&"core_expansion") == 0.0,
		"The approaching snake expands only the selected portal core.")
	_check(game._floor_material.get_shader_parameter(&"floor_vortices") == true
		and strength.x > strength.y and strength.x > 0.45,
		"The floor warp strengthens around the same portal as its core expands.")
	game._restart()
	_check(game._portals.blue.material.get_shader_parameter(&"core_expansion") == 0.0,
		"Restart restores the resting core.")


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
	var start := portals._time
	game.step(0.2)
	var animated: float = portals.blue.material.get_shader_parameter(&"pool_time")
	_check(animated > start, "The floor portals animate while waiting for steering.")


func _check_upright_prop_preview(debug: Node) -> void:
	var pair: Node2D = debug._preview._portals
	_check(pair.is_visible_in_tree()
		and pair.blue.texture.resource_path == "res://game/sluice/art/portals/blue.png"
		and pair.amber.texture.resource_path == "res://game/sluice/art/portals/orange.png",
		"The regular Debug side lane must show the upright artwork.")
	_check(pair._blue_cracks.is_visible_in_tree() and pair._amber_cracks.is_visible_in_tree()
		and pair._blue_cracks.texture.resource_path == "res://game/sluice/art/portals/floor-cracks-v2.png",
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
	_check(blue_material.get_shader_parameter(&"face_reflection") == 1.0
		and blue_material.get_shader_parameter(&"reflected_face") != null,
		"Approaching the blue arch straight-on lights the face reflection in the opening.")
	game.step(duration * 0.25)
	var inlet: float = blue_material.get_shader_parameter(&"crossing_progress")
	_check(inlet > 0.0 and inlet < 1.0
		and amber_material.get_shader_parameter(&"crossing_progress") == 0.0,
		"The blue pulse runs while Charlie enters, before the orange pulse starts.")
	game.step(duration * 0.30)
	_check(game.snake.pose.cuts.size() == 1 and game.snake._facing == "down",
		"The live upright traversal emerges at orange with an independent tail.")
	var outlet: float = amber_material.get_shader_parameter(&"crossing_progress")
	_check(outlet > 0.0 and outlet < 1.0
		and blue_material.get_shader_parameter(&"crossing_progress") > inlet
		and blue_material.get_shader_parameter(&"face_reflection") == 0.0,
		"The orange pulse starts as Charlie emerges and the blue pulse finishes.")
	game.step(duration * 0.45)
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
		and game.snake._head_ink.get_shader_parameter(&"portal_clip_top") == 0.0
		and game.snake._dye.get_shader_parameter(&"portal_mouth") == Vector2.ZERO,
		"The face and bandana stretch and bend toward blue without the vertical mouth clip.")
	game.step(travel * 0.249)
	var intake := session.point_at(session.head_station())
	_check(intake.y < edge.y - 10.0 and absf(intake.x - Session.cell_center(session.blue_pool).x) < 12.0,
		"The snake curves into the blue arch while being swallowed.")
	_check(game.snake._facing == entry_facing and game.snake._head_base_texture == entry_head
		and game.snake._bandana.texture == entry_bandana,
		"The side-facing head and bandana drawings stay registered through the curve.")
	_check(game.snake._body_ink.get_shader_parameter(&"side_intake_mask") == 1.0
		and game.snake._bandana_ink.get_shader_parameter(&"side_intake_mask") == 1.0
		and game._upright_art.blue.material.get_shader_parameter(&"face_reflection") == 0.0
		and game.snake._body_ink.get_shader_parameter(&"portal_blue_shape") == game._upright_art.blue.texture,
		"The finished face and bandana are contained by the blue portal during side intake.")
	game.step(travel * 0.22)
	_check(is_zero_approx(game.snake._head_ink.get_shader_parameter(&"portal_opacity"))
		and is_zero_approx(game.snake._dye.get_shader_parameter(&"portal_opacity"))
		and game.snake._head_base_texture == entry_head and game.snake._bandana.texture == entry_bandana,
		"The stretched face and bandana fade together before the crossing switches portals.")
	game.step(travel * 0.53)
	_check(session.cells[0] == session.amber_pool + Vector2i.DOWN
		and session.heading == Vector2i.DOWN and game.snake._facing == "down"
		and game.snake._body_ink.get_shader_parameter(&"side_intake_mask") == 0.0,
		"Both side entrances emerge from the orange arch facing down.")


func _cross(game: Game, entry: Vector2i, direction: Vector2i) -> void:
	_arrange(game, entry, direction)
	var session := game.session
	var snake := game.snake
	var destination := session.amber_pool if entry == session.blue_pool else session.blue_pool
	var original_length := session.cells.size()
	game.step(STEP * 0.65)
	var scale := snake._head.scale
	var along := scale.dot(Vector2(direction).abs())
	var across := scale.dot(Vector2(direction).orthogonal().abs())
	_check(along > 1.2 and across < 0.9 and snake._bandana.transform == snake._head.transform
		and snake._head_ink.get_shader_parameter(&"portal_opacity") == 1.0,
		"Charlie stretches in the approach direction with his head and bandana fully visible.")
	_check((snake.pose.ground - session.point_at(session.head_station())).dot(Vector2(direction)) > 4.0,
		"The neck reaches forward with the head.")
	game.step(STEP * 0.35)
	_check(session.cells[0] == entry, "Steering reaches the requested pool.")
	game._set_exit_aperture(0.0)
	var phase_before := game._portals._flow_phase
	game.step(CROSSING * 0.25)
	var sample := session.head_station() - Session.CELL_SIZE * 0.03
	var lateral := Vector2(direction).orthogonal()
	var curled := (session.point_at(sample, true) - session.point_at(sample)).dot(lateral)
	_check(absf(curled) > 8.0 and absf(session.direction_at(sample, true).dot(lateral)) > 0.15,
		"The visible body curves around the throat of the vortex.")
	var phase_after := game._portals._flow_phase
	var entering_blue := entry == session.blue_pool
	var entrance_phase := phase_after.x - phase_before.x if entering_blue else phase_after.y - phase_before.y
	var idle_rate := 1.6 if entering_blue else 1.9
	_check(fposmod(entrance_phase, TAU) > idle_rate * CROSSING * 0.25 + 0.1,
		"The active vortex speeds up as Charlie enters.")
	var opacity: float = snake._head_ink.get_shader_parameter(&"portal_opacity")
	_check(opacity > 0.0 and opacity < 1.0
		and snake._dye.get_shader_parameter(&"portal_opacity") == opacity
		and is_equal_approx(snake._head_shadow.color.a, opacity),
		"Charlie's head, cloth, and shadow start fading together.")
	var colors: PackedColorArray = snake._body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var shadow_colors: PackedColorArray = snake._body_shadow.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	_check(colors[0].a == 1.0 and absf(colors[-1].a - opacity) <= 1.0 / 255.0
		and absf(shadow_colors[-1].a - opacity) <= 1.0 / 255.0,
		"The submerged body and its shadow fade while the trailing end remains visible.")
	game.step(CROSSING * 0.20)
	_check(_amber_aperture(game) == 1.0, "A committed crossing opens the amber pool in time.")
	_check(is_zero_approx(snake._head_ink.get_shader_parameter(&"portal_opacity"))
		and snake._head.scale.x > 0.65 and snake._bandana.transform == snake._head.transform
		and session.point_at(session.head_station()).distance_to(Session.cell_center(entry)) < 5.0,
		"The live head and cloth disappear underwater before reaching the other pool.")
	var contacts := session.portal_contacts()
	_check((contacts.x if entry == session.blue_pool else contacts.y) > 0.8,
		"The entrance pool reacts on approach.")
	var station := session.head_station()
	var time := game._portals._time
	session.toggle_pause()
	game.step(STEP)
	_check(session.head_station() == station and game._portals._time == time,
		"Pause holds the crossing and currents.")
	session.toggle_pause()
	var exit := Vector2i(-direction.y, direction.x)
	game._steer(exit)
	_check(session.direction_at(session.head_station()) == Vector2(direction),
		"A pre-move changes the exit without turning the head on the entrance side.")
	game.step(CROSSING * 0.10)
	_check(session.point_at(session.head_station()).distance_to(Session.cell_center(destination)) < 5.0
		and session.direction_at(session.head_station()) == Vector2(exit),
		"Charlie emerges facing the direction entered during teleportation.")
	var indices: PackedInt32Array = snake.pose.indices
	_check(snake.pose.cuts.size() == 1 and indices.size() == (snake._body.sample_count - 1) * 6
		and snake._body_shadow.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == indices.size(),
		"The body and shadow split cleanly while the tail follows.")
	_check(Vector2.INF in snake.loss_focus_path(), "The loss overlay skips the portal gap.")
	contacts = session.portal_contacts()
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
	opacity = snake._head_ink.get_shader_parameter(&"portal_opacity")
	_check(opacity > 0.0 and opacity < 1.0, "Charlie's head fades back in as he surfaces.")
	game._steer(direction)
	game.step(CROSSING * 0.25)
	_check(session.cells[0] == destination + exit and session.cells.size() == original_length
		and session.score == 0 and snake._head.scale.is_equal_approx(Vector2.ONE),
		"The first tile outside the vortex follows the pre-move and keeps length and score.")
	game.step(STEP)
	_check(session.cells[0] == destination + exit + direction and session.heading == direction,
		"A turn queued after emerging applies on the next tile.")
	var crossing := session._portal_breaks[-1]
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
	_check(game._game_over.visible and game._game_over_reason.text == "Hit your tail",
		"Game Over shows the body collision reason.")
	var fallen_art := "down.png" if game.upright_portals else "right.png"
	_check(game.snake._head.texture.resource_path == game.snake.FALLEN_ART + fallen_art,
		"The fallen head at a blocked portal exit must face the exit direction.")


func _check_amber_walkby(game: Game) -> void:
	game._restart()
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.UP, 2)
	_move(game, Vector2i.RIGHT, game.session.amber_pool.x - Session.START_CELLS[0].x - 1)
	game.step(STEP * 0.5)
	_check(game._exit_aperture > 0.0 and game._exit_aperture < 1.0,
		"The amber aperture eases closed as Charlie approaches its adjacent row.")
	game.step(STEP * 0.5)
	_check(game.session.cells[0] == game.session.amber_pool + Vector2i.DOWN
		and not game.session.portal_crossing_pending()
		and is_zero_approx(game._exit_aperture)
		and is_zero_approx(_amber_aperture(game))
		and game._portals.amber.scale.is_equal_approx(Vector2.ONE),
		"Passing beside the amber pool closes only that pool.")
	_move(game, Vector2i.DOWN, 1)
	_check(is_zero_approx(game._exit_aperture), "The passing tail keeps the amber pool closed.")
	_move(game, Vector2i.LEFT, 5)
	_check(_amber_aperture(game) == 1.0, "The amber pool reopens after the tail clears the area.")


func _amber_aperture(game: Game) -> float:
	return game._portals.amber.material.get_shader_parameter(&"aperture")


func _check_exit(game: Game) -> void:
	var session := game.session
	_move(game, Vector2i.RIGHT, 2)
	_check(session.score == 1 and session.cells.size() == Session.START_CELLS.size() + 1,
		"Food still scores and grows Charlie on the full board.")
	game._restart()
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 7)
	_move(game, Vector2i.UP, 4)
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.UP, 1)
	_check(session.phase == Session.Phase.LOST and session.collision == Session.Collision.LOCKED_EXIT,
		"The exit stays locked until Charlie has the key.")
	_check(game._game_over.visible and game._game_over_reason.text == "Find the key to open the exit",
		"Game Over shows why the exit is locked.")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = game._game_over.get_rect().get_center()
	game.get_viewport().push_input(tap)
	_check(session.phase == Session.Phase.READY and not game._game_over.visible and game._joystick.visible,
		"Tapping Game Over restarts in place and anchors the joystick.")
	tap.pressed = false
	game.get_viewport().push_input(tap)
	session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, 6)
	_move(game, Vector2i.UP, 1)
	_check(session.has_key and not game.get_node("Board/CourtExit/Key").visible
		and game.get_node("Board/CourtExit/Door/Open").visible, "The key pickup opens the exit.")
	_move(game, Vector2i.RIGHT, 1)
	_move(game, Vector2i.UP, 3)
	_move(game, Vector2i.LEFT, 1)
	_move(game, Vector2i.UP, 1)
	_check(session.phase == Session.Phase.WON and session.cells[0] == session.door_cell,
		"Reaching the open door wins the large-map run.")
	_check(not game._game_over.visible and game._status.visible, "A win keeps its own result text.")
	game._restart()
	_check(not session.has_key and game.get_node("Board/CourtExit/Key").visible
		and game.get_node("Board/CourtExit/Door/Locked").visible,
		"Restart restores the floor key and locked door.")


func _check_game_over(game: Game) -> void:
	game._restart()
	_check(not game._game_over.visible, "Game Over starts hidden.")
	game.session.fruit = Session.NO_FRUIT
	_move(game, Vector2i.RIGHT, game.session.board_size.x)
	await process_frame
	var overlay := game._game_over.get_rect()
	var view := game.get_viewport_rect()
	_check(game.session.collision == Session.Collision.WALL and game._game_over.visible
		and game._game_over_reason.text == "Hit the wall" and not game._status.visible,
		"Game Over shows the wall collision in place of the status text.")
	var center_offset := (overlay.get_center() - view.get_center()).abs()
	_check(view.encloses(overlay) and center_offset.x <= 0.5 and center_offset.y <= 0.5,
		"Game Over overlay %s must be centered in viewport %s." % [overlay, view])
	var restart := InputEventKey.new()
	restart.physical_keycode = KEY_R
	restart.pressed = true
	root.push_input(restart)
	_check(game.session.phase == Session.Phase.READY and not game._game_over.visible and game._status.visible,
		"R dismisses Game Over and restores the ready HUD.")


func _move(game: Game, direction: Vector2i, tiles: int) -> void:
	game._steer(direction)
	game.step(STEP * tiles)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
