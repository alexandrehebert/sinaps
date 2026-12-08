extends Node
## Render the actual foreground in normal sprite order.

const LEVEL := preload("res://game/sluice/play/sluice_first_bites.tscn")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND
const WEST := Rect2i(-55, 370, 112, 73)

var _view: SubViewport
var _game: Game
var _failed := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "First Bites foliage requires a renderer.")
		get_tree().quit(1)
		return

	_view = SubViewport.new()
	_view.size = Vector2i(1106, 876)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_game = LEVEL.instantiate() as Game
	_view.add_child(_game)
	_game.set_physics_process(false)
	_game.session._rng.seed = 1
	_game._restart()
	var scenery := _game.get_node("Board/ForestScenery") as Node2D
	var foreground := scenery.get_node("Foreground") as Node2D
	var wind := scenery.material as ShaderMaterial

	_game._steer(Vector2i.UP)
	_game.step(STEP)
	_game._steer(Vector2i.LEFT)
	_game.step(STEP * 2.0)
	_game._steer(Vector2i.UP)
	_game.step(STEP)
	_check(_game.session.cells[0] == Vector2i(0, 6), "The snake reaches the west fern.")

	wind.set_shader_parameter(&"wind_time", 0.0)
	var together := await _pixels()
	_game.snake.hide()
	_game.snake._shadow.hide()
	var foliage := await _pixels()
	foreground.hide()
	var baseline := await _pixels()
	_game.snake.show()
	_game.snake._shadow.show()
	var snake := await _pixels()
	var overlap := 0
	var exposed := 0
	for y in WEST.size.y:
		for x in WEST.size.x:
			var base := baseline.get_pixel(x, y)
			var actor := snake.get_pixel(x, y)
			var leaf := foliage.get_pixel(x, y)
			var combined := together.get_pixel(x, y)
			if actor.is_equal_approx(base):
				continue
			if leaf.is_equal_approx(base):
				exposed += int(combined.is_equal_approx(actor))
			else:
				overlap += int(combined.is_equal_approx(leaf))
	_check(overlap > 0 and exposed > 0, "The foreground sprite covers part of Charlie while leaving his exposed silhouette visible.")

	_game.snake.hide()
	_game.snake._shadow.hide()
	foreground.show()
	wind.set_shader_parameter(&"wind_time", 1.9)
	var moved := await _pixels()
	_check(moved.get_data() != foliage.get_data(), "The rooted fern bends on its own sprite.")

	if not _failed:
		print("PASS: First Bites animates its own foreground sprites and draws them over Charlie.")
	get_tree().quit(1 if _failed else 0)


func _pixels() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image().get_region(Rect2i(WEST.position + Vector2i(_game._board.position), WEST.size))


func _check(expectation: bool, message: String) -> void:
	if not expectation:
		_failed = true
		push_error(message)
