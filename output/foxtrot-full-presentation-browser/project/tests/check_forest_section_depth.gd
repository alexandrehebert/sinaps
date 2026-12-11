extends Node
## Render two reaches of the same long snake against one existing Forest sprite.

const LEVEL := preload("res://game/sluice/play/sluice_first_bites.tscn")
const OAK := preload("res://game/sluice/art/biomes/forest-kit-v1/oak.png")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Frames := preload("res://tests/verification_frames.gd")
const STEP := 1.0 / Game.Session.STEPS_PER_SECOND
const PIVOT_Y := 248.0
const OAK_ORIGIN := Vector2i(310, 170)

var _view: SubViewport
var _game: Game


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		_end(false, "Forest section depth requires a renderer.")
		return
	_view = SubViewport.new()
	_view.size = Vector2i(1106, 876)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_game = LEVEL.instantiate() as Game
	_view.add_child(_game)
	_game.set_physics_process(false)
	_game.session.placed_forage.clear()
	_game.session.forage_altars.clear()
	# Grow with normal movement while keeping the two straight reaches in view.
	_game.session._pending_growth = 24
	_move(Vector2i.UP, 5)
	_move(Vector2i.RIGHT, 8)
	_move(Vector2i.DOWN, 1)
	_move(Vector2i.LEFT, 7)
	if _game.session.cells[0] != Vector2i(3, 4) or _game.session.cells.size() < 20:
		_end(false, "The long-body route must reach both sides of the depth pivot.")
		return

	# A static copy isolates depth from wind. This tree exists only in the fixture.
	var cover := Sprite2D.new()
	cover.texture = OAK
	cover.centered = false
	cover.position = Vector2(OAK_ORIGIN)
	cover.set_meta(&"ground_y", PIVOT_Y)
	_game._board.add_child(cover)
	_game._board.move_child(cover, 0)
	_game.snake._shadow.hide()

	_game.snake.hide()
	var scenery := await _capture()
	cover.hide()
	var bare := await _capture()
	cover.show()
	_game.snake.show()
	var unmasked := await _capture()
	_game._depth_scenery = cover
	_game._refresh_exit_masks()
	var masked := await _capture()
	_game._depth_scenery = null
	_game._refresh_exit_masks()
	var cleared: bool = _game.snake._paint.get_shader_parameter(&"scenery_bounds") == Vector4.ZERO
	var restored := await _capture()

	var mask := OAK.get_image()
	var far := 0
	var near := 0
	var incorrect := 0
	for y in mask.get_height():
		var board_y := int(cover.position.y) + y
		# Sample each horizontal body reach away from the turn and pivot.
		var is_far := absi(board_y - 217) <= 13
		if not is_far and absi(board_y - 279) > 13:
			continue
		for x in mask.get_width():
			var pixel := Vector2i(x, y)
			if mask.get_pixelv(pixel).a < 0.98:
				continue
			var leaf := scenery.get_pixelv(pixel)
			var actor := unmasked.get_pixelv(pixel)
			if _distance(leaf, bare.get_pixelv(pixel)) < 0.04 or _distance(actor, leaf) < 0.12:
				continue
			var expected := leaf if is_far else actor
			far += int(is_far)
			near += int(not is_far)
			incorrect += int(_distance(masked.get_pixelv(pixel), expected) > 0.025)

	print("Forest oak: %d far and %d near contacts, %d incorrect pixels." % [far, near, incorrect])
	Frames.save(unmasked, "Whole snake in front")
	Frames.save(masked, "Section depth on both sides")
	_end(far >= 40 and near >= 40 and incorrect == 0 and cleared and restored.get_data() == unmasked.get_data(),
		"The far reach must pass behind the oak, the near reach must stay in front, and removing the depth cover must restore the whole-sprite comparison.")


func _move(direction: Vector2i, tiles: int) -> void:
	_game._steer(direction)
	_game.step(STEP * tiles)


func _capture() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image().get_region(
		Rect2i(Vector2i(_game._board.position) + OAK_ORIGIN, OAK.get_size()))


func _distance(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


func _end(passed: bool, message: String) -> void:
	if passed:
		print("PASS: one Forest snake passes both in front of and behind the same oak.")
	else:
		push_error(message)
	get_tree().quit(0 if passed else 1)
