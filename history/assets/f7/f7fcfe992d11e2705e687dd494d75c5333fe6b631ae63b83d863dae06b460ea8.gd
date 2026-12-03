extends SceneTree
## Capture the actual viewport and exercise the public steering input.

const SCENE := preload("res://sluice_source_milestone.tscn")
const RIGHT_SCENE := preload("res://sluice_source_down_right.tscn")
const RIGHT_DOWN_SCENE := preload("res://sluice_source_right_down.tscn")
const LEFT_DOWN_SCENE := preload("res://sluice_source_left_down.tscn")
const STEP := 1.0 / 60.0

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args.size() > 2 or not DirAccess.dir_exists_absolute(args[0]) \
			or (args.size() == 2 and args[1] not in ["right", "right-down", "left-down"]):
		printerr("Pass an existing output directory after --, optionally followed by right, right-down or left-down.")
		quit(1)
		return
	var output := args[0]
	var right_turn := args.size() == 2 and args[1] == "right"
	var right_to_down := args.size() == 2 and args[1] == "right-down"
	var left_to_down := args.size() == 2 and args[1] == "left-down"
	var horizontal_approach := right_to_down or left_to_down
	var turn_key := KEY_DOWN if horizontal_approach else (KEY_RIGHT if right_turn else KEY_LEFT)
	var route := RIGHT_DOWN_SCENE if right_to_down else (RIGHT_SCENE if right_turn else SCENE)
	if left_to_down:
		route = LEFT_DOWN_SCENE
	var scene = route.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_physics_process(false)
	_require(scene.view == scene.View.PLAY and scene._stage.visible and scene._play_guides.visible,
		"The milestone must open in guided live play.")
	var cardinal := [[KEY_1, "down", Vector2(343, 337), Vector2(79, 223), 0],
		[KEY_2, "right", Vector2(308, 222), Vector2(89, 99), 2] if right_turn
		else [KEY_2, "left", Vector2(129, 350), Vector2(319, 117), 2]]
	if right_to_down:
		cardinal = [[KEY_1, "right", Vector2(308, 222), Vector2(89, 99), 0],
			[KEY_2, "down", Vector2(343, 337), Vector2(79, 223), 2]]
	elif left_to_down:
		cardinal = [[KEY_1, "left", Vector2(129, 350), Vector2(319, 117), 0],
			[KEY_2, "down", Vector2(343, 337), Vector2(79, 223), 2]]
	for entry in cardinal:
		await _press(entry[0])
		_save(await _capture(), output.path_join("%s-1x.png" % entry[1]))
		scene.set_guides_visible(false)
		var native := await _capture()
		var left := native.get_region(Rect2i(scene.COMPARISON_LEFT, scene.PANEL_SIZE))
		var right := native.get_region(Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE))
		_require(native.get_size() == scene.VIEWPORT_SIZE, "Capture must use the native viewport.")
		_require(left.get_data() == right.get_data(), "%s grid-aligned static layers differ from the shifted source." % entry[1])
		_save(left, output.path_join("%s-original-native.png" % entry[1]))
		_save(right, output.path_join("%s-static-native.png" % entry[1]))
		await _press(KEY_3)
		_save(await _capture(), output.path_join("%s-live-comparison.png" % entry[1]))
		var guide: Image = scene._guide_view.get_texture().get_image()
		_require(guide.get_used_rect().has_area(), "The comparison guide must be visible.")
		_save(guide, output.path_join("%s-guide.png" % entry[1]))
		scene.set_guides_visible(false)
		var aligned := await _capture()
		var unchanged_source := aligned.get_region(Rect2i(scene.COMPARISON_LEFT, scene.PANEL_SIZE))
		var live := aligned.get_region(Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE))
		_require(unchanged_source.get_data() == left.get_data(), "Live comparison must preserve the source view.")
		_require(scene._board_point(scene.pose.ground).is_equal_approx(entry[2])
			and scene._board_point(scene.pose.tail).is_equal_approx(entry[3]),
			"%s live comparison must use the registered source head and tail positions." % entry[1])
		_require(scene.head_cel == entry[4], "Live comparison must use the original facing drawing.")
		_save(live, output.path_join("%s-live-native.png" % entry[1]))

	await _press(KEY_P)
	var timeline: HSlider = scene._timeline
	_require(timeline.visible and timeline.value == 0.0, "Live Play must open with the timeline at the start.")
	await _click(timeline.position + Vector2(timeline.size.x * 0.7, timeline.size.y / 2.0))
	_require(timeline.value > 100.0 and not scene.moving, "Clicking the timeline must seek and pause playback.")
	timeline.value = 40.0
	var scrubbed_station: float = scene.body.station
	_require(scene.head_cel == 1 and scene._guides._socket == scene._board_point(scene.pose.ground),
		"Seeking the diagonal frame must update the head and motion guides.")
	_save(await _capture(), output.path_join("timeline-frame-40.png"))
	await _capture_diagonal(scene, output)
	await _press(turn_key)
	scene._physics_process(STEP)
	_require(scene.moving and is_equal_approx(scene.body.station - scrubbed_station, scene.SPEED * STEP)
		and timeline.value == 41.0, "Playback must resume from the selected frame.")
	timeline.value = timeline.max_value
	_require(scene.tail_clear and not scene.moving and scene.body.station == scene.body.finish_station(),
		"Seeking the last frame must clear the tail and pause at the finish.")
	await _press(KEY_R)
	_require(timeline.value == 0.0 and scene.body.station == scene.body.START, "Reset must rewind the timeline.")
	if horizontal_approach:
		var tail: Vector2 = scene.pose.tail
		_require(tail.is_equal_approx(Vector2(488 if left_to_down else 10, 94)),
			"Start must place the tail on the incoming lane.")
		_require(tail.x - 3.0 >= 0.0 and tail.x + 3.0 < scene.PANEL_SIZE.x, "The starting tail and ink must fit.")
	await _check_cream_layers(scene, horizontal_approach)
	await _press(KEY_LEFT if left_to_down else (KEY_RIGHT if right_to_down else KEY_DOWN))
	for step in range(60):
		scene._physics_process(STEP)
	_require(is_zero_approx(scene.body.station) and scene.head_cel == 0,
		"Forward input must wait at the corner for the requested steering command.")
	if horizontal_approach:
		_require(scene.pose.ground.is_equal_approx(Vector2(121 if left_to_down else 377, 94)),
			"Approach must stop at the arc entry.")
	await _press(KEY_R)
	_require(is_equal_approx(scene.body.station, scene.body.START), "Reset must return to the approach.")
	await _press(turn_key)
	_require(scene.turn_queued and scene.moving, "The requested steering key must queue and start the turn.")
	# The rest of the recording advances the clock explicitly. Ignore desktop
	# input during capture so the pointer cannot seek the timeline mid-replay.
	root.gui_disable_input = true

	var previous_station: float = scene.body.station
	var previous_ground: Vector2 = scene.pose.ground
	var previous_eye_y := -INF
	var head_cels: Array[int] = []
	var bend_frames := [0, 0, 0]
	var max_step_error := 0.0
	var captured := 0
	for frame in range(300):
		if scene.body.station >= 0.0 and scene.body.station < scene.body.exit_station():
			bend_frames[scene.head_cel] += 1
		var eye_y: float = scene._head.position.y + scene.head_eye_row()
		_require(eye_y >= previous_eye_y and eye_y - previous_eye_y <= 2.0 or frame == 0,
			"Head's eye line jumped at frame %d: %.0f to %.0f." % [frame, previous_eye_y, eye_y])
		previous_eye_y = eye_y
		if horizontal_approach:
			if scene.head_cel == 0:
				var eye_x: float = scene.LEFT_PROFILE_EYE_X if left_to_down else scene.RIGHT_PROFILE_EYE_X
				var eye_offset: float = scene._head.position.x + eye_x - scene.pose.ground.x
				_require(absf(eye_offset - (-15.0 if left_to_down else 15.0)) <= 0.51,
					"The profile eye must lead its guide by 15 px.")
			if scene.head_cel == 2:
				_require(absf(scene._head.position.x + scene.HEAD_SOCKET.x - scene.pose.ground.x) <= 0.51,
					"The Down face must center independently of its bandana knot.")
			_require(_neck_cap_is_covered(scene), "The neck end is exposed at frame %d." % frame)
			_require(scene._head.scale == Vector2.ONE, "The head must stay at its native scale.")
		elif scene.head_cel == 2:
			var eye_x: float = scene.RIGHT_PROFILE_EYE_X if right_turn else scene.LEFT_PROFILE_EYE_X
			var socket_x: float = scene._board_point(scene.pose.ground).x
			var eye_offset: float = (scene._head.position.x + eye_x - socket_x) * (1.0 if right_turn else -1.0)
			var expected_offset: float = scene.HEAD_SOCKET.x - scene.LEFT_PROFILE_EYE_X
			_require(absf(eye_offset - expected_offset) <= 0.51,
				"The profile eye must be at the same distance from the guide in either direction.")
		if right_turn and scene.body.station >= scene.body.exit_station() * scene.DIAGONAL_START \
				and scene.body.station < scene.body.exit_station() + scene.body.RIGHT_BEND_SETTLE_LENGTH:
			_require(_neck_cap_is_covered(scene), "The Right neck end is exposed at frame %d." % frame)
		var native := await _capture()
		var video_crop := Rect2i(Vector2i(scene.PLAY_ORIGIN.x - 16, 0), Vector2i(528, 576))
		var play := native.get_region(video_crop)
		_save(play, output.path_join("play-%04d.png" % frame))
		captured += 1
		if head_cels.is_empty() or head_cels[-1] != scene.head_cel:
			head_cels.append(scene.head_cel)
			_save(play, output.path_join("head-cel-%d.png" % scene.head_cel))
		if scene.tail_clear and not scene.moving:
			_save(native, output.path_join("tail-clear.png"))
			break
		scene._physics_process(STEP)
		var distance: float = scene.body.station - previous_station
		if scene.moving:
			_require(is_equal_approx(distance, scene.SPEED * STEP), "Rail speed changed during playback.")
			max_step_error = maxf(max_step_error, absf(previous_ground.distance_to(scene.pose.ground) - distance))
		previous_station = scene.body.station
		previous_ground = scene.pose.ground
	_require(head_cels == [0, 1, 2], "The player must show the three gaze cels once, in order.")
	_require(bend_frames == [6, 9, 9], "At 60 Hz the turn should hold the three cels for 6, 9 and 9 frames.")
	_require(max_step_error < 0.01, "World-space head travel must be uniform to within 0.01 px per step.")
	_require(scene.tail_clear, "The snake must finish with the entire tail past the arc.")
	var clearance: float = scene.body.station - scene.body.BODY_LENGTH - scene.body.exit_station()
	_require(clearance >= scene.body.CLEARANCE - 0.001, "The final tail needs the requested clearance.")
	if horizontal_approach:
		var exit_x := 91 if left_to_down else 407
		_require(scene.pose.ground.is_equal_approx(Vector2(exit_x, 443)) and scene.pose.tail.is_equal_approx(Vector2(exit_x, 131)),
			"The final head and tail must sit on the outgoing centerline at their registered landmarks.")
		var head_bounds: Rect2i = scene._head.texture.get_image().get_used_rect().grow(3)
		head_bounds.position += Vector2i(scene._head.position)
		_require(Rect2i(Vector2i.ZERO, scene.PANEL_SIZE).encloses(head_bounds), "The final head and outline must fit.")
	var pixels_per_tick: float = scene.SPEED * STEP
	if left_to_down:
		root.gui_disable_input = false
		await _check_route_switches()
	if not _failed:
		print("PASS: Two native static/live comparisons with matched head and tail registration, keyboard steering, all three source head cels in order, %d native frames, %.1f px tail clearance."
			% [captured, clearance])
		print("PASS: %s bend frames by cel, %.3f px per tick, maximum screen-space socket chord error %.4f px."
			% [bend_frames, pixels_per_tick, max_step_error])
		if right_turn:
			print("PASS: Matched profile-eye offset. Right neck end stays covered throughout the bend and collar handoff.")
		if horizontal_approach:
			print("PASS: Profile and Down head registration, covered neck cap in every frame, final head fit and board landmarks.")
	quit(int(_failed))


func _neck_cap_is_covered(scene: Node2D) -> bool:
	var vertices = scene.body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var end_a: Vector2 = scene._board_point(Vector2(vertices[-2].x, vertices[-2].y))
	var end_b: Vector2 = scene._board_point(Vector2(vertices[-1].x, vertices[-1].y))
	var sprite: Image = scene._head.texture.get_image()
	var bounds := Rect2i(Vector2i.ZERO, sprite.get_size())
	for index in range(1, 12):
		var local := Vector2i((end_a.lerp(end_b, index / 12.0) - scene._head.position).floor())
		if not bounds.has_point(local) or sprite.get_pixelv(local).a < 0.5:
			return false
	return true


func _check_cream_layers(scene: Node2D, horizontal_approach: bool) -> void:
	var crop := Rect2i(scene.PLAY_ORIGIN, scene.PANEL_SIZE)
	var cream: Texture2D = scene._body_material.get_shader_parameter("source_cream")
	var transparent := ImageTexture.create_from_image(
		Image.create_empty(cream.get_width(), cream.get_height(), false, Image.FORMAT_RGBA8))
	scene.set_guides_visible(false)
	for horizontal in [true, false]:
		scene._timeline.value = 0.0 if horizontal == horizontal_approach else scene._timeline.max_value
		var painted := (await _capture()).get_region(crop)
		scene._body_material.set_shader_parameter("source_cream", transparent)
		var unpainted := (await _capture()).get_region(crop)
		scene._body_material.set_shader_parameter("source_cream", cream)
		if horizontal:
			var mid: Vector2 = scene._board_point(scene.pose.ground.lerp(scene.pose.tail, 0.5))
			for x in range(roundi(mid.x) - 12, roundi(mid.x) + 13):
				var rows: Array[int] = []
				for y in range(roundi(mid.y) - 20, roundi(mid.y) + 21):
					if painted.get_pixel(x, y) != unpainted.get_pixel(x, y):
						rows.append(y)
				_require(rows.size() == 5 and rows.back() - rows.front() == 4,
					"The live straight flank needs five contiguous cream rows at x=%d (got %s)." % [x, rows])
		else:
			_require(painted.get_data() == unpainted.get_data(),
				"The isolated cream layer must be invisible on a fully vertical body.")
	scene._timeline.value = 0.0
	scene.set_guides_visible(true)
	if not _failed:
		print("PASS: Five contiguous cream rows at 25 straight-flank columns and no visible cream on the vertical body.")


func _capture_diagonal(scene: Node2D, output: String) -> void:
	var crop := Rect2i(scene.PLAY_ORIGIN, scene.PANEL_SIZE)
	var travel := scene._board_direction(scene.pose.forward) as Vector2
	_require(absf(absf(travel.x) - travel.y) < 0.1,
		"The intermediate review must use the center of the arc.")
	print("%s → %s frame 40: travel %.1f°, illustrated gaze %.0f°." % [
		scene._entry_facing().capitalize(), scene._exit_facing().capitalize(),
		rad_to_deg(travel.angle()), rad_to_deg(scene._gaze_direction().angle())])
	print("Diagonal socket %s and tail %s." % [scene.pose.ground, scene.pose.tail])
	var guide: Image = scene._guide_view.get_texture().get_image()
	_require(guide.get_used_rect().has_area(), "The diagonal needs the live motion guides.")
	_save(guide, output.path_join("diagonal-guide.png"))
	scene.set_guides_visible(false)
	var neutral: Image = (await _capture()).get_region(crop)
	_save(neutral, output.path_join("diagonal-live-native.png"))
	var original_color: Color = scene.bandana_color
	scene.bandana_color = Color("559ade")
	var blue: Image = (await _capture()).get_region(crop)
	_save(blue, output.path_join("diagonal-blue-native.png"))
	var tint_mask: Image = scene._head_material.get_shader_parameter("bandana_shades").get_image()
	var at := Vector2i(scene._head.position)
	var changed := neutral.get_data() != blue.get_data()
	var leaked := false
	for y in range(neutral.get_height()):
		for x in range(neutral.get_width()):
			if neutral.get_pixel(x, y) == blue.get_pixel(x, y):
				continue
			var local := Vector2i(x, y) - at
			if not Rect2i(Vector2i.ZERO, tint_mask.get_size()).has_point(local):
				leaked = true
			elif tint_mask.get_pixelv(local).a < 0.5:
				leaked = true
	_require(changed and not leaked, "Changing the palette must affect only the cloth mask.")
	scene.bandana_color = original_color
	scene._stage.hide()
	var floor: Image = (await _capture()).get_region(crop)
	_save(floor, output.path_join("floor.png"))
	if scene._horizontal_approach():
		var columns := [218, 278, 308, 348] if scene.left_to_down else [150, 190, 220, 280]
		for x in columns:
			_require(neutral.get_pixel(x, 126) != floor.get_pixel(x, 126)
				and neutral.get_pixel(x, 127) == floor.get_pixel(x, 127),
				"The horizontal body shadow must reach the lower grout at x=%d." % x)
	var art := Sprite2D.new()
	var source := "diagonal-right-reference.png"
	if scene._horizontal_approach():
		source = "diagonal-%s-down-reference.png" % scene._entry_facing()
	art.texture = load(scene.ART + source)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.centered = false
	art.flip_h = not scene.right_turn and not scene._horizontal_approach()
	art.position = Vector2(scene.PLAY_ORIGIN)
	scene.add_child(art)
	_save((await _capture()).get_region(crop), output.path_join("diagonal-static-native.png"))
	art.queue_free()
	scene._stage.show()
	scene.set_guides_visible(true)


func _check_route_switches() -> void:
	for entry in [[KEY_7, SCENE], [KEY_8, RIGHT_SCENE], [KEY_9, RIGHT_DOWN_SCENE], [KEY_0, LEFT_DOWN_SCENE]]:
		await _press(entry[0])
		for frame in range(4):
			await process_frame
		_require(current_scene != null and current_scene.scene_file_path == entry[1].resource_path
			and current_scene._play_guides.visible, "The route key must open its guided Play view.")


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.physical_keycode = key
	Input.parse_input_event(event)
	await process_frame


func _click(at: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.global_position = at
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame


func _capture() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _save(image: Image, path: String) -> void:
	_require(image.save_png(path) == OK, "Could not save " + path)


func _require(condition: bool, explanation: String) -> void:
	if not condition:
		printerr("FAIL: " + explanation)
		_failed = true
