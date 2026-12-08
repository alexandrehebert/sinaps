extends SceneTree
## Headless check for the forage entrance clock and the handoff to the idle atlas.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const COURT := preload("res://game/sluice/play/sluice_game.tscn")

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
	if current_scene.scene_file_path == "res://debug/sluice/debug_startup.tscn":
		await scene_changed
	if current_scene.scene_file_path == SceneFlow.DEBUG:
		# The Debug button waits for a rendered preview. Use its scene
		# transition directly when running without a renderer.
		await process_frame
		RenderingServer.frame_post_draw.emit()
		await process_frame
		SceneFlow.open_game(self, SceneFlow.Routes.Id.DOWN_LEFT)
		await scene_changed
	if current_scene.scene_file_path == SceneFlow.LANDING:
		(current_scene.get_node("%Next") as Button).pressed.emit()
		await scene_changed
	if current_scene.scene_file_path == SceneFlow.LEVEL_SELECT:
		(current_scene.get_node("%Levels/VortexRiff") as Button).pressed.emit()
		(current_scene.get_node("%Play") as Button).pressed.emit()
		await scene_changed

	var game := current_scene as Game
	if game == null:
		_check(false, "The Game scene must open.")
		quit(1)
		return
	game.set_physics_process(false)
	var session := game.session
	var body := game._forage
	var shadow := game._forage_shadow
	var flecks := game._forage_flecks
	var cel := game.FORAGE_CEL
	var entrance_tick := game.ENTRANCE_SECONDS / game.ENTRANCE_FRAMES

	_check_spawn_types()
	_check_door_depth()
	for item in Session.FORAGE_TYPE_COUNT:
		game._restart()
		session.forage_type = item
		game._refresh_forage()
		var center := Session.cell_center(session.fruit)
		if item == Session.Forage.Item.MOREL:
			center.y -= 16.0
		for frame in game.ENTRANCE_FRAMES:
			_check(body.visible and body.texture == game.FORAGE_ENTRANCES
				and body.region_rect == Rect2(Vector2i(frame, item) * cel, cel) and body.position == center,
				"Forage %d must show entrance frame %d." % [item, frame])
			_check(shadow.visible and shadow.texture == game.ENTRANCE_SHADOWS
				and shadow.region_rect == body.region_rect
				and shadow.self_modulate == game.snake._shadow.self_modulate
				and shadow.position - body.position == GroundShadow.DIRECTION * GroundShadow.PROP_DROP,
				"Forage %d must cast the matching entrance shadow below the sprite." % item)
			_check(flecks.visible and flecks.position == body.position
				and flecks.region_rect == Rect2(Vector2i(game.ENTRANCE_FRAMES + frame, item) * cel, cel),
				"Forage %d must show the matching detail frame." % item)
			game.step(entrance_tick * (1.25 if frame == 0 else 1.0))
		_check(body.texture == game.FORAGE and not flecks.visible
			and body.region_rect == Rect2(game._forage_frame() * cel, cel) and body.position == center,
			"Forage %d must return to its normal atlas." % item)
		_check(shadow.texture == game.FORAGE_SHADOWS and shadow.region_rect == body.region_rect,
			"Forage %d must switch to the corresponding idle shadow." % item)

	game._restart()
	session.fruit = session.cells[0] + Vector2i.RIGHT
	var collected_type := session.forage_type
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
		and body.region_rect.position == Vector2(0, session.forage_type * cel.y)
		and is_zero_approx(game._forage_time),
		"Collection must advance the score and start the next item at frame zero.")
	var bursts := game._pickup_effects._bursts
	_check(bursts.size() == 1 and bursts[0].item == collected_type,
		"The bite effect must use the type Charlie collected.")

	session.fruit = Session.NO_FRUIT
	game._refresh_forage()
	_check(not body.visible and not shadow.visible and not flecks.visible,
		"A filled board must hide all forage layers.")
	game._restart()
	_check(body.visible and body.region_rect.position == Vector2(0, session.forage_type * cel.y),
		"Restart must play the starting pickup's entrance.")
	_check_forage_body(game)
	_check_key_reactions(game)

	if main == SceneFlow.DEBUG:
		var back := InputEventKey.new()
		back.physical_keycode = KEY_F1
		back.pressed = true
		game._unhandled_key_input(back)
		await scene_changed
		_check(current_scene.scene_file_path == main, "F1 must return from Game to Debug.")
		# Let the restored Debug view finish its render wait in headless mode.
		await process_frame
		RenderingServer.frame_post_draw.emit()
		await process_frame

	if not _failed:
		print("PASS: biome forage pools, all 42 entrances and key reactions, collection, localized growth, and configured launch flow.")
	quit(int(_failed))


func _check_spawn_types() -> void:
	var seen_catalog := {}
	for habitat: Session.Forage.Habitat in Session.Forage.POOLS:
		var session := Session.new(false, false, false, false, false, Session.IntroLevel.NONE, false, habitat)
		session._rng.seed = 2026
		var pool: Array = Session.Forage.POOLS[habitat]
		var seen_cycle := {}
		var last_item := -1
		for draw in range(pool.size() * 3):
			var item := session.forage_type
			_check(item in pool and not seen_cycle.has(item) and item != last_item,
				"A biome should finish its own pool before repeating a pickup.")
			seen_cycle[item] = true
			seen_catalog[item] = true
			last_item = item
			if seen_cycle.size() == pool.size():
				seen_cycle.clear()
			session.reset()
	_check(seen_catalog.size() == Session.FORAGE_TYPE_COUNT, "Every forage item belongs to a biome.")
	var check_switch := Session.new()
	var original_cell := check_switch.fruit
	check_switch.use_forage_habitat(Session.Forage.Habitat.SEA)
	_check(check_switch.fruit == original_cell
		and check_switch.forage_type in Session.Forage.POOLS[Session.Forage.Habitat.SEA],
		"Changing the biome immediately updates the pickup in its original cell.")


func _check_door_depth() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1106, 876)
	root.add_child(view)
	var game := COURT.instantiate() as Game
	view.add_child(game)
	game.set_physics_process(false)
	var session := game.session
	var door := game.get_node("Board/CourtExit")
	var outline := game._forage.get_parent()
	session.fruit = session.door_cell + Vector2i(-1, -1)
	_check(session.allows_forage(session.fruit), "The behind-door forage fixture must be walkable.")
	game._refresh_forage()
	_check(game._forage.visible and game._forage_flecks.visible and outline.get_index() < door.get_index()
		and game._forage_flecks.get_index() < door.get_index() and door.get_index() < game.snake.get_index(),
		"Food behind the exit draws its outline and entrance flecks under the door.")
	session.fruit = session.door_cell + Vector2i(-1, 1)
	_check(session.allows_forage(session.fruit), "The front-of-door forage fixture must be walkable.")
	game._refresh_forage()
	_check(game._forage.visible and door.get_index() < outline.get_index()
		and door.get_index() < game._forage_flecks.get_index(),
		"Food in front of the exit draws over the door.")
	view.free()


func _check_forage_body(game: Game) -> void:
	var session := game.session
	var step := 1.0 / Session.STEPS_PER_SECOND
	var tiles_to_fruit := session.fruit.x - session.cells[0].x
	game._steer(Vector2i.RIGHT)
	game.step(step * (tiles_to_fruit - 0.06))
	var first_bite := Session.CELL_SIZE * float(tiles_to_fruit)
	_check(is_inf(session.distance_to_forage_pickup(first_bite)),
		"The fruit should begin widening the body only after collection.")
	game.step(step * 0.06)
	session.fruit = session.cells[0] + Vector2i.RIGHT
	game.step(step)
	var second_bite := session.head_station()
	session.fruit = Session.NO_FRUIT
	game.step(step)
	var regular := _body_and_shadow_width(game, first_bite - Session.CELL_SIZE)
	var first := _body_and_shadow_width(game, first_bite)
	var second := _body_and_shadow_width(game, second_bite)
	var between := _body_and_shadow_width(game, (first_bite + second_bite) * 0.5)
	_check(session.score == 2 and first.x > regular.x + 11.0 and second.x > regular.x + 11.0
		and between.x < minf(first.x, second.x) - 6.0,
		"Each bite must leave a distinct wider section as the body moves past it.")
	_check(first.y > regular.y + 11.0 and second.y > regular.y + 11.0,
		"The shadow must widen at both pickups.")
	game._steer(Vector2i.DOWN)
	game.step(step * 2.0)
	game._steer(Vector2i.LEFT)
	game.step(step)
	_check(is_equal_approx(session.tail_station(), first_bite)
		and _body_and_shadow_width(game, first_bite).x < 2.0,
		"The widening must taper back into the tip as it reaches the tail.")
	game._restart()
	_check(is_inf(session.distance_to_forage_pickup(first_bite)), "Restart must clear the body widening.")


func _body_and_shadow_width(game: Game, station: float) -> Vector2:
	var body := game.snake._body
	var from_tail := station - game.session.tail_station()
	var section := roundi(from_tail / float(game.snake.pose.length) * body.sample_count)
	var vertices: PackedVector2Array = body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var shadow: PackedVector2Array = game.snake.pose.shadow
	return Vector2(vertices[section * 2].distance_to(vertices[section * 2 + 1]),
		shadow[section].distance_to(shadow[-section - 1]))


func _check_key_reactions(game: Game) -> void:
	var session := game.session
	var reactions := game._forage_reactions
	var atlas := reactions.ATLAS.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var step := 1.0 / Session.STEPS_PER_SECOND
	var previous_key := session.key_cell
	session.key_cell = session.cells[0] + Vector2i.RIGHT
	for index in Session.FORAGE_TYPE_COUNT:
		game._restart()
		var item := (index + Session.INSECT_FIRST) % Session.FORAGE_TYPE_COUNT
		session.forage_type = item
		session.fruit = session.key_cell + Vector2i.RIGHT
		var target := session.fruit
		game._refresh_forage()
		var forage_center := game._forage.position
		game._steer(Vector2i.RIGHT)
		game.step(step)
		_check(session.has_key, "The key must be in Charlie's mouth before reaching the forage.")
		game.step(step * 0.95)
		_check(session.forage_approach() == 0.0 and not game.snake.is_eating(),
			"Carrying the key must suppress bite anticipation.")
		game.step(step * 0.05)
		_check(session.has_key and session.cells[0] == target and session.score == 0
			and session.cells.size() == Session.START_CELLS.size() and not game.snake.is_eating()
			and is_inf(session.distance_to_forage_pickup(session.head_station())),
			"A key reaction must leave the key, score, body length and bite history alone.")
		_check(session.forage_index() == 1 and session.fruit != target
			and is_zero_approx(game._forage_time),
			"A key reaction must spawn the next forage item at frame zero.")
		_check(reactions._reactions.size() == 1, "Each encounter must start one reaction.")
		if reactions._reactions.size() != 1:
			continue
		var active := reactions._reactions[0]
		_check(active.center == forage_center and active.item == item and active.insect == Session.Forage.is_insect(item)
			and (active.travel != Vector2.ZERO) == active.insect,
			"Each food must crush at contact and each insect must flee.")
		var distinct_frames: Array[PackedByteArray] = []
		var frame_count := reactions.FRAMES if active.insect else reactions.FRAMES + reactions.PIXEL_FRAMES
		var previous_coverage := 0
		for frame in frame_count:
			var cel := Vector2i(reactions.CEL)
			var image := atlas.get_region(Rect2i(Vector2i(frame, item) * cel, cel))
			var pixels := image.get_data()
			_check(image.get_used_rect().has_area() and not distinct_frames.has(pixels),
				"Forage %d needs distinct artwork for reaction frame %d." % [item, frame])
			distinct_frames.append(pixels)
			if frame >= reactions.FRAMES:
				var coverage := 0
				var translucent := false
				for alpha in range(3, pixels.size(), 4):
					coverage += int(pixels[alpha] == 255)
					translucent = translucent or pixels[alpha] not in [0, 255]
				_check(not translucent and coverage > 0, "Crushed food must break into opaque pixels.")
				if frame > reactions.FRAMES:
					_check(coverage <= previous_coverage, "The breakup must shed pixels as it progresses.")
				previous_coverage = coverage

	session.fruit = Session.NO_FRUIT
	session.toggle_pause()
	game.step(reactions.CRUMB_SECONDS)
	_check(reactions._reactions.size() == 1 and reactions._reactions[0].age == 0.0,
		"Pausing must hold the reaction frame.")
	session.toggle_pause()
	game.step(0.12)
	_check(reactions._reactions.size() == 1 and reactions._frame(reactions._reactions[0]) > 0,
		"Resuming must advance the reaction.")
	game.step(reactions.PIXEL_START_SECONDS - 0.12 + 0.01)
	_check(reactions._reactions.size() == 1 and reactions._frame(reactions._reactions[0]) == reactions.FRAMES,
		"Settled crumbs must switch to the pixel breakup cels.")
	game.step(reactions.CRUMB_SECONDS)
	_check(reactions._reactions.is_empty(), "Expired reactions must be cleared.")
	session.key_cell = previous_key
	game._restart()
	_check(not session.has_key and session.forage_index() == 0 and reactions._reactions.is_empty(),
		"Restart must clear the key, encounter count and leftover reaction sprites.")


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
