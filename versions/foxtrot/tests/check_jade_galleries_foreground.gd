extends Node
## Compare actual player sprites with and without the foreground stonework.

const LEVEL := preload("res://game/sluice/play/sluice_jade_galleries.tscn")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Frames := preload("res://tests/verification_frames.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND
const NATIVE_VIEW := Vector2i(1218, 970)
const FOOD_AREA := Rect2i(166, 298, 110, 88)
const SNAKE_AREA := Rect2i(40, 520, 300, 108)
const WEST_PILLAR_FACE := Rect2i(174, 454, 20, 44)
const EAST_PILLAR_FACE := Rect2i(370, 460, 20, 73)
const EAST_LINTEL_FACE := Rect2i(366, 356, 24, 26)
const NORTH_LINTEL_FACE := Rect2i(220, 300, 145, 84)

var _view: SubViewport
var _game: Game
var _foreground: Sprite2D
var _failed := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Jade Galleries foreground requires a renderer.")
		get_tree().quit(1)
		return
	_view = SubViewport.new()
	_view.size = NATIVE_VIEW
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_game = LEVEL.instantiate() as Game
	_view.add_child(_game)
	_game.set_physics_process(false)
	_foreground = _game.get_node_or_null("Board/ForegroundScenery") as Sprite2D
	if _foreground == null or _foreground.texture == null:
		Frames.save(await _capture(), "Missing foreground layer")
		push_error("Jade Galleries must have a foreground stonework layer.")
		get_tree().quit(1)
		return
	var lintel := _game.get_node_or_null("Board/DepthScenery") as Sprite2D
	if lintel == null or lintel.texture == null:
		push_error("Jade Galleries must register the stairwell lintel separately.")
		get_tree().quit(1)
		return
	await _check_joystick_hint()

	# Re-create both contacts on playable cells. Keep the ambient clock fixed
	# while toggling visibility so unrelated animation cannot affect the diff.
	_game.session.fruit = Vector2i(3, 5)
	_game.session.forage_type = Session.Forage.Item.CHESTNUT
	_game._forage_time = Game.ENTRANCE_SECONDS
	_game._refresh_forage()
	await _check_overlap("Food at stairwell lintel", FOOD_AREA, _game._forage.get_parent(), lintel)
	for size in [Vector2i(1418, 876), Vector2i(980, 1116)]:
		_view.size = size
		_game._layout_view()
		await _check_overlap("Food at stairwell lintel %s" % str(size), FOOD_AREA, _game._forage.get_parent(), lintel)

	_view.size = NATIVE_VIEW
	_game._layout_view()
	_game._steer(Vector2i.DOWN)
	_game.step(STEP)
	_game._steer(Vector2i.RIGHT)
	for sample in range(4):
		_game.step(STEP * 0.2)
		await _check_overlap("Snake behind south parapet (%d)" % sample, SNAKE_AREA, _game.snake, _foreground)

	_game._restart()
	_game._steer(Vector2i.RIGHT)
	_game.step(STEP * 0.30)
	await _check_pillar_face("Charlie passing the western pillar", WEST_PILLAR_FACE)

	_game._restart()
	_game._steer(Vector2i.DOWN)
	_game.step(STEP)
	_game._steer(Vector2i.RIGHT)
	_game.step(STEP * 3.0)
	_game._steer(Vector2i.UP)
	_game.step(STEP * 1.25)
	await _check_pillar_face("Charlie passing the eastern pillar", EAST_PILLAR_FACE)
	_game.step(STEP * 2.52)
	await _check_pillar_face("Charlie passing the east end of the lintel", EAST_LINTEL_FACE)
	_game.session.fruit = Session.NO_FRUIT
	_game._refresh_forage()
	_game.step(STEP * 0.28)
	_game._steer(Vector2i.LEFT)
	_game.step(STEP * 1.50)
	await _check_overlap("Charlie behind the lintel", NORTH_LINTEL_FACE, _game.snake, lintel)

	if not _failed:
		print("PASS: Jade Galleries foreground covers snake and food overlaps at native scale.")
	get_tree().quit(1 if _failed else 0)


func _check_overlap(label: String, area: Rect2i, actor: CanvasItem, cover: Sprite2D) -> void:
	var viewport_area := Rect2i(area.position + Vector2i(_game._board.position), area.size)
	var frame := await _capture()
	var layered := frame.get_region(viewport_area)
	cover.hide()
	var test_snake_depth := actor == _game.snake and cover == _game._depth_scenery
	var depth_bounds := Vector4.ZERO
	if test_snake_depth:
		depth_bounds = _game.snake._head_ink.get_shader_parameter(&"scenery_bounds")
		_set_snake_depth_bounds(Vector4.ZERO)
	var exposed := (await _capture()).get_region(viewport_area)
	actor.hide()
	var bare := (await _capture()).get_region(viewport_area)
	cover.show()
	var stone := (await _capture()).get_region(viewport_area)
	if test_snake_depth:
		_set_snake_depth_bounds(depth_bounds)
	actor.show()

	var mask := cover.texture.get_image()
	var mask_origin := Vector2i(cover.position)
	var mask_bounds := Rect2i(Vector2i.ZERO, mask.get_size())
	var covered := 0
	var clear := 0
	var mismatches := 0
	for y in area.size.y:
		for x in area.size.x:
			var pixel := Vector2i(x, y)
			var full_actor := exposed.get_pixelv(pixel)
			var scenery := stone.get_pixelv(pixel)
			var point := pixel + area.position - mask_origin
			var behind := mask_bounds.has_point(point) and mask.get_pixelv(point).a > 0.5
			if _distance(full_actor, bare.get_pixelv(pixel)) > 0.12:
				covered += int(behind)
				clear += int(not behind)
			var expected := scenery if behind else full_actor
			if _distance(layered.get_pixelv(pixel), expected) > 0.025:
				# Cutting the body paint can redraw its outline on the exposed
				# side of the stencil. The stone pixels must still match exactly.
				if test_snake_depth and not behind and _touches_cover(mask, mask_bounds, point):
					continue
				mismatches += 1
	print("%s: %d covered, %d visible, %d incorrect pixels." % [label, covered, clear, mismatches])
	if covered < 8 or clear < 80 or mismatches > 0:
		Frames.save(frame, label)
		_failed = true
		push_error("%s must cover the overlap and preserve the exposed silhouette." % label)


func _capture() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image()


func _set_snake_depth_bounds(bounds: Vector4) -> void:
	for material in _game.snake._prop_cover_materials:
		material.set_shader_parameter(&"scenery_bounds", bounds)


func _touches_cover(mask: Image, bounds: Rect2i, point: Vector2i) -> bool:
	for y in range(-2, 3):
		for x in range(-2, 3):
			var sample := point + Vector2i(x, y)
			if bounds.has_point(sample) and mask.get_pixelv(sample).a > 0.5:
				return true
	return false


func _check_pillar_face(label: String, area: Rect2i) -> void:
	var viewport_area := Rect2i(area.position + Vector2i(_game._board.position), area.size)
	var frame := await _capture()
	_game.snake.hide()
	var without_snake := await _capture()
	_game.snake.show()
	var visible := _changed_pixels(frame, without_snake, viewport_area, 0.12)
	print("%s: %d snake pixels over the pillar face." % [label, visible])
	if visible < 20:
		Frames.save(frame, label)
		_failed = true
		push_error("%s must remain visible over the near face." % label)


func _check_joystick_hint() -> void:
	var hint := _game._joystick_hint
	var original_position := hint.position
	# Put the ring and caption on the solid part of the southwest parapet.
	hint.position = _game._board.position + Vector2(206, 616)
	var ring := Rect2i(Vector2i(hint.position) + Vector2i(-40, 0), Vector2i(80, 40))
	var caption := Rect2i(_game._joystick_caption.get_global_rect())
	var frame := await _capture()
	hint.hide()
	var without_hint := await _capture()
	hint.position = original_position
	_game._refresh_joystick_hint()
	var ring_pixels := _changed_pixels(frame, without_hint, ring, 0.05)
	var caption_pixels := _changed_pixels(frame, without_hint, caption, 0.05)
	print("Joystick hint over parapet: %d ring and %d caption pixels." % [ring_pixels, caption_pixels])
	if ring_pixels < 100 or caption_pixels < 50:
		Frames.save(frame, "Joystick hint over parapet")
		_failed = true
		push_error("The joystick ring and caption must draw above foreground scenery.")


func _changed_pixels(shown: Image, hidden: Image, area: Rect2i, threshold: float) -> int:
	var changed := 0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			changed += int(_distance(shown.get_pixel(x, y), hidden.get_pixel(x, y)) > threshold)
	return changed


func _distance(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))
