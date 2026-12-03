extends SceneTree
## Capture the actual viewport and exercise the public steering input.

const Routes := preload("res://sluice_turn_routes.gd")
const DiagonalReference := preload("res://sluice_diagonal_reference.gd")
# Use the landmarks from the registered artwork as independent checks.
const CARDINAL_LANDMARKS := {
	"down": [Vector2(343, 337), Vector2(79, 223)],
	"right": [Vector2(308, 222), Vector2(89, 99)],
	"left": [Vector2(129, 350), Vector2(319, 117)],
}
const STEP := 1.0 / 60.0

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args.size() > 2 or not DirAccess.dir_exists_absolute(args[0]):
		printerr("Pass an existing output directory after --, optionally followed by a route such as up-left.")
		quit(1)
		return

	var output := args[0]
	var route_name := args[1] if args.size() == 2 else "down-left"
	if route_name == "right":
		route_name = "down-right"
	var turn: Dictionary
	for candidate in Routes.ROUTES.values():
		if candidate.name == route_name:
			turn = candidate
			break
	if turn.is_empty():
		printerr("Unknown Foxtrot route: ", route_name)
		quit(1)
		return

	var entry_facing := route_name.get_slice("-", 0)
	var exit_facing := route_name.get_slice("-", 1)
	var turns_up := exit_facing == "up"
	var starts_up := entry_facing == "up"
	var from_left := entry_facing == "left"
	var horizontal_approach := entry_facing in ["left", "right"]
	var exits_right := exit_facing == "right"
	var turn_key: Key = Routes.DIRECTION_KEYS[exit_facing]
	var scene_resource: PackedScene = load(turn.scene)
	if scene_resource == null:
		printerr("Could not load Foxtrot route: ", turn.scene)
		quit(1)
		return
	var scene = scene_resource.instantiate()
	if not scene.has_method("_update_pose"):
		printerr("Could not load the Foxtrot turn controller for: ", turn.scene)
		scene.free()
		quit(1)
		return
	root.add_child(scene)
	current_scene = scene
	scene.set_physics_process(false)
	_require(scene.view == scene.View.PLAY and scene._stage.visible and scene._play_guides.visible,
		"The milestone must open in guided live play.")
	var east_lane := entry_facing == "right" or route_name == "up-left"
	var up_lane := 407 if east_lane else 91
	for face in [entry_facing, exit_facing]:
		var is_entry: bool = face == entry_facing
		var landmarks: Array = [Vector2(up_lane, 63), Vector2(up_lane, 375)] if face == "up" else CARDINAL_LANDMARKS[face]
		await _press(KEY_1 if is_entry else KEY_2)
		_save(await _capture(), output.path_join("%s-1x.png" % face))
		scene.set_guides_visible(false)
		var native := await _capture()
		var left := native.get_region(Rect2i(scene.COMPARISON_LEFT, scene.PANEL_SIZE))
		var right := native.get_region(Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE))
		_require(native.get_size() == scene.VIEWPORT_SIZE, "Capture must use the native viewport.")
		_require(left.get_data() == right.get_data(), "%s grid-aligned static layers differ from the shifted source." % face)
		_save(left, output.path_join("%s-original-native.png" % face))
		_save(right, output.path_join("%s-static-native.png" % face))
		await _press(KEY_3)
		_save(await _capture(), output.path_join("%s-live-comparison.png" % face))
		var guide: Image = scene._guide_view.get_texture().get_image()
		_require(guide.get_used_rect().has_area(), "The comparison guide must be visible.")
		_save(guide, output.path_join("%s-guide.png" % face))
		scene.set_guides_visible(false)
		var aligned := await _capture()
		var unchanged_source := aligned.get_region(Rect2i(scene.COMPARISON_LEFT, scene.PANEL_SIZE))
		var live := aligned.get_region(Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE))
		_require(unchanged_source.get_data() == left.get_data(), "Live comparison must preserve the source view.")
		_require(scene._board_point(scene.pose.ground).is_equal_approx(landmarks[0])
			and scene._board_point(scene.pose.tail).is_equal_approx(landmarks[1]),
			"%s live comparison must use the registered source head and tail positions." % face)
		_require(scene.head_cel == (0 if is_entry else 2), "Live comparison must use the original facing drawing.")
		_save(live, output.path_join("%s-live-native.png" % face))
		_require(_neck_cap_is_covered(scene), "The aligned comparison needs the same bare skin overlap.")
		if face in ["up", "down"]:
			_check_vertical_head_shadow(scene)
		if face == "up":
			await _check_palette(scene, live, Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE),
				output.path_join("up-blue-native.png"))
		await _press(KEY_B)
		if face in ["up", "down"]:
			_check_vertical_head_shadow(scene)
		_save((await _capture()).get_region(Rect2i(scene.COMPARISON_RIGHT, scene.PANEL_SIZE)),
			output.path_join("%s-bare-native.png" % face))
		await _press(KEY_B)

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
	await _press(KEY_B)
	scene.set_guides_visible(false)
	_require(not scene._bandana.visible and _neck_cap_is_covered(scene),
		"The bare head must overlap the body when the bandana is hidden.")
	_save((await _capture()).get_region(Rect2i(scene.PLAY_ORIGIN, scene.PANEL_SIZE)),
		output.path_join("diagonal-bare-native.png"))
	await _press(KEY_B)
	scene.set_guides_visible(true)
	_require(scene._bandana.visible, "The bandana should toggle back on.")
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
		_require(tail.is_equal_approx(Vector2(488 if from_left else 10, 412 if turns_up else 94)),
			"Start must place the tail on the incoming lane.")
		_require(tail.x - 3.0 >= 0.0 and tail.x + 3.0 < scene.PANEL_SIZE.x, "The starting tail and ink must fit.")
	if starts_up:
		_require(scene.pose.tail.is_equal_approx(Vector2(up_lane, 491)),
			"The Up tail must start on its lane and fit inside the board.")
	await _check_cream_layers(scene, horizontal_approach)
	var forward_key: Key = Routes.DIRECTION_KEYS[entry_facing]
	await _press(forward_key)
	for step in range(60):
		scene._physics_process(STEP)
	_require(is_zero_approx(scene.body.station) and scene.head_cel == 0,
		"Forward input must wait at the corner for the requested steering command.")
	if horizontal_approach:
		_require(scene.pose.ground.is_equal_approx(Vector2(121 if from_left else 377, 412 if turns_up else 94)),
			"Approach must stop at the arc entry.")
	if starts_up:
		_require(scene.pose.ground.is_equal_approx(Vector2(up_lane, 124)),
			"The Up approach must stop at the arc entry.")
		await _press(KEY_LEFT if exits_right else KEY_RIGHT)
		_require(not scene.turn_queued and not scene.moving, "The opposite turn key must leave the snake waiting.")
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
		_require(_neck_cap_is_covered(scene), "The bare skin does not cover the neck at frame %d." % frame)
		_require(_body_shape_is_preserved(scene), "Neck fitting changed body width or folded the mesh at frame %d." % frame)
		if horizontal_approach and not turns_up:
			_require(_body_respects_approach_height(scene), "The body rose past its approach height at frame %d." % frame)
		if scene.body.station >= 0.0 and scene.body.station < scene.body.exit_station():
			bend_frames[scene.head_cel] += 1
		var eye_y: float = scene._head.position.y + scene.head_eye_row()
		if horizontal_approach and not turns_up:
			var registered_eye := roundf(scene.pose.ground.y - scene.HEAD_SOCKET.y + scene.HEAD_EYE_ROWS[2])
			_require(is_equal_approx(eye_y, registered_eye), "The head registration moved at frame %d." % frame)
		if turns_up or starts_up:
			var anchor: Vector2 = scene._head.position + scene.up_route_head_socket()
			_require(anchor.distance_to(scene.pose.ground) <= 0.72,
				"The Up route head must stay registered through both swaps.")
		else:
			_require(eye_y >= previous_eye_y and eye_y - previous_eye_y <= 2.0 or frame == 0,
				"Head's eye line jumped at frame %d: %.0f to %.0f." % [frame, previous_eye_y, eye_y])
		previous_eye_y = eye_y
		if horizontal_approach:
			if scene.head_cel == 0:
				var eye_x: float = scene.LEFT_PROFILE_EYE_X if from_left else scene.RIGHT_PROFILE_EYE_X
				var eye_offset: float = scene._head.position.x + eye_x - scene.pose.ground.x
				_require(absf(eye_offset - (-15.0 if from_left else 15.0)) <= 0.51,
					"The profile eye must lead its guide by 15 px.")
			if scene.head_cel == 2:
				var socket_x: float = scene.up_route_head_socket().x if turns_up else scene.HEAD_SOCKET.x
				_require(absf(scene._head.position.x + socket_x - scene.pose.ground.x) <= 0.51,
					"The vertical head must center independently of its bandana knot.")
			_require(scene._head.scale == Vector2.ONE, "The head must stay at its native scale.")
		elif scene.head_cel == 2:
			var eye_x: float = scene.RIGHT_PROFILE_EYE_X if exits_right else scene.LEFT_PROFILE_EYE_X
			var socket_x: float = scene._board_point(scene.pose.ground).x
			var eye_offset: float = (scene._head.position.x + eye_x - socket_x) * (1.0 if exits_right else -1.0)
			var expected_offset: float = scene.HEAD_SOCKET.x - scene.LEFT_PROFILE_EYE_X
			_require(absf(eye_offset - expected_offset) <= 0.51,
				"The profile eye must be at the same distance from the guide in either direction.")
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
		var exit_x := 91 if from_left else 407
		_require(scene.pose.ground.is_equal_approx(Vector2(exit_x, 63 if turns_up else 443))
			and scene.pose.tail.is_equal_approx(Vector2(exit_x, 375 if turns_up else 131)),
			"The final head and tail must sit on the outgoing centerline at their registered landmarks.")
		var head_bounds: Rect2i = scene._head.texture.get_image().get_used_rect().grow(3)
		head_bounds.position += Vector2i(scene._head.position)
		_require(Rect2i(Vector2i.ZERO, scene.PANEL_SIZE).encloses(head_bounds), "The final head and outline must fit.")
	if starts_up:
		_require(scene.pose.ground.is_equal_approx(Vector2(440 if exits_right else 58, 94))
			and scene.pose.tail.is_equal_approx(Vector2(128 if exits_right else 370, 94)),
			"The head and tail must finish on the outgoing row after the whole turn.")
		var head_bounds: Rect2i = scene._head.texture.get_image().get_used_rect().grow(3)
		head_bounds.position += Vector2i(scene._head.position)
		_require(Rect2i(Vector2i.ZERO, scene.PANEL_SIZE).encloses(head_bounds), "The final head and outline must fit.")
	var pixels_per_tick: float = scene.SPEED * STEP
	if horizontal_approach or starts_up:
		root.gui_disable_input = false
		await _check_route_switches()
	if not _failed:
		print("PASS: Two native static/live comparisons with matched head and tail registration, keyboard steering, all three source head cels in order, %d native frames, %.1f px tail clearance."
			% [captured, clearance])
		print("PASS: %s bend frames by cel, %.3f px per tick, maximum screen-space socket chord error %.4f px."
			% [bend_frames, pixels_per_tick, max_step_error])
		if route_name == "down-right":
			print("PASS: Matched profile-eye offset. Right neck end stays covered throughout the bend and collar handoff.")
		if horizontal_approach:
			print("PASS: Profile and vertical head registration, covered neck cap in every frame, final head fit and board landmarks.")
	quit(int(_failed))


func _body_respects_approach_height(scene: Node2D) -> bool:
	var vertices: PackedVector2Array = scene.body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for edge in range(vertices.size() - 2):
		if vertices[edge].y < scene._approach_edges[edge].y - 0.001:
			return false
	return true


func _body_shape_is_preserved(scene: Node2D) -> bool:
	var painted: Mesh = scene.body._skin.mesh
	var fitted: PackedVector2Array = painted.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	scene.body.set_travel(0.0)
	var original: PackedVector2Array = scene.body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	scene.body._skin.mesh = painted
	for edge in range(0, fitted.size() - 2, 2):
		var fitted_width := fitted[edge + 1] - fitted[edge]
		var original_width := original[edge + 1] - original[edge]
		if absf(fitted_width.length() - original_width.length()) > 0.001:
			return false
	for edge in range(0, fitted.size() - 4, 2):
		# New triangle reversals can kink the cream stripe even at full width.
		if _triangle_area(fitted, edge, edge + 1, edge + 2) * _triangle_area(original, edge, edge + 1, edge + 2) < -0.01:
			return false
		if _triangle_area(fitted, edge + 1, edge + 3, edge + 2) * _triangle_area(original, edge + 1, edge + 3, edge + 2) < -0.01:
			return false
	return true


func _triangle_area(vertices: PackedVector2Array, a: int, b: int, c: int) -> float:
	return (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a])


func _neck_cap_is_covered(scene: Node2D) -> bool:
	var vertices = scene.body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var end_a: Vector2 = scene._head.to_local(scene.body.to_global(vertices[-2]))
	var end_b: Vector2 = scene._head.to_local(scene.body.to_global(vertices[-1]))
	var sprite: Image = scene._head.texture.get_image()
	var bounds := Rect2i(Vector2i.ZERO, sprite.get_size())
	for index in range(13):
		var local := Vector2i(end_a.lerp(end_b, index / 12.0).floor())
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
			var grout := 126 if mid.y < 253.0 else 442
			scene._shadow.hide()
			var without_shadow := (await _capture()).get_region(crop)
			scene._shadow.show()
			for x in range(roundi(mid.x) - 12, roundi(mid.x) + 13):
				_require(painted.get_pixel(x, grout) != without_shadow.get_pixel(x, grout)
					and painted.get_pixel(x, grout + 1) == without_shadow.get_pixel(x, grout + 1),
					"The straight body shadow must reach the grout at (%d, %d)." % [x, grout])
				var rows: Array[int] = []
				for y in range(roundi(mid.y) - 20, roundi(mid.y) + 21):
					if painted.get_pixel(x, y) != unpainted.get_pixel(x, y):
						rows.append(y)
				_require(rows.size() == 5 and rows.back() - rows.front() == 4,
					"The live straight flank needs five contiguous cream rows at x=%d (got %s)." % [x, rows])
		else:
			_require(painted.get_data() == unpainted.get_data(),
				"The isolated cream layer must be invisible on a fully vertical body.")
			_check_vertical_head_shadow(scene)
			await _press(KEY_B)
			_check_vertical_head_shadow(scene)
			await _press(KEY_B)
	scene._timeline.value = 0.0
	scene.set_guides_visible(true)
	if not _failed:
		print("PASS: Five contiguous cream rows at 25 straight-flank columns and no visible cream on the vertical body.")
		print("PASS: Horizontal body shadow reaches the grout at 25 columns. Vertical head shadow centers on the grid with and without the bandana.")


func _check_vertical_head_shadow(scene: Node2D) -> void:
	var footprint: PackedVector2Array = scene._head_shadow_footprint()
	var center_x := (footprint[0].x + footprint[footprint.size() / 2].x) * 0.5
	var socket: Vector2 = scene._board_point(scene.pose.ground)
	_require(is_equal_approx(center_x, socket.x),
		"The head shadow must center on the vertical lane at x=%.2f (got %.2f)." % [socket.x, center_x])


func _capture_diagonal(scene: Node2D, output: String) -> void:
	var crop := Rect2i(scene.PLAY_ORIGIN, scene.PANEL_SIZE)
	var travel := scene._board_direction(scene.pose.forward) as Vector2
	_require(absf(absf(travel.x) - absf(travel.y)) < 0.1,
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
	await _check_palette(scene, neutral, crop, output.path_join("diagonal-blue-native.png"))
	scene._stage.hide()
	var floor: Image = (await _capture()).get_region(crop)
	_save(floor, output.path_join("floor.png"))
	if scene._horizontal_approach():
		var columns := [218, 278, 308, 348] if scene._entry_facing() == "left" else [150, 190, 220, 280]
		var grout := 442 if scene._turns_up() else 126
		for x in columns:
			_require(neutral.get_pixel(x, grout) != floor.get_pixel(x, grout)
				and neutral.get_pixel(x, grout + 1) == floor.get_pixel(x, grout + 1),
				"The horizontal body shadow must reach the lower grout at x=%d." % x)
	var reference := DiagonalReference.new(scene.route)
	var art := reference.draw_layers()
	art.position = Vector2(scene.PLAY_ORIGIN)
	scene.add_child(art)
	var artwork := reference.authored_image()
	if artwork != null:
		_save(artwork, output.path_join("diagonal-original-native.png"))
	_save((await _capture()).get_region(crop), output.path_join("diagonal-static-native.png"))
	art.queue_free()
	scene._stage.show()
	scene.set_guides_visible(true)


func _check_palette(scene: Node2D, neutral: Image, crop: Rect2i, destination: String) -> void:
	var original_color: Color = scene.bandana_color
	scene.bandana_color = Color("559ade")
	var blue: Image = (await _capture()).get_region(crop)
	_save(blue, destination)
	var tint_mask: Image = scene._bandana_material.get_shader_parameter("bandana_shades").get_image()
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


func _check_route_switches() -> void:
	for turn in Routes.ROUTES.values():
		await _press(turn.shortcut)
		for frame in range(4):
			await process_frame
		_require(current_scene != null and current_scene.scene_file_path == turn.scene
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
