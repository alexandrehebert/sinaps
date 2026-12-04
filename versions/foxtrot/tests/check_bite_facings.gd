extends SceneTree
## Checks the Game bite art and steering at the pickup boundary.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const BiteArt := preload("res://game/sluice/play/sluice_bite_art.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const STEP_SECONDS := 1.0 / Session.STEPS_PER_SECOND

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_art()
	change_scene_to_file("res://game/sluice/play/sluice_game.tscn")
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	_check_turn_bite(game, Vector2i.DOWN, "right-down-early", "down-right")
	_check_turn_bite(game, Vector2i.UP, "right-up-early", "up-right")
	if not _failed:
		print("PASS: all registered bite faces and two pre-move diagonal pickups.")
	quit(int(_failed))


func _check_art() -> void:
	_check(BiteArt.FRAMES.size() == Art.SOCKETS.size(), "Each head socket must have a bite pair.")
	for facing in Art.SOCKETS:
		var frames: Array = BiteArt.FRAMES.get(facing, [])
		if not _check(frames.size() == 2, "Missing bite pair for %s." % facing):
			continue
		var idle := load(Art.HEAD_ART + facing + "-skin.png") as Texture2D
		for texture: Texture2D in frames:
			_check(texture.get_size() == idle.get_size(), "The bite must fit the %s socket canvas." % facing)
		_check(frames[BiteArt.OPEN].get_image().get_data() != frames[BiteArt.CLOSED].get_image().get_data(),
			"The open and closing cels should differ for %s." % facing)


func _check_turn_bite(game: Game, direction: Vector2i, early: String, diagonal: String) -> void:
	game._restart()
	game._steer(Vector2i.RIGHT)
	game.step(STEP_SECONDS * 1.94)
	game._steer(direction)
	_check(game.session.score == 0, "Bite anticipation must preserve the pickup clock.")
	_check_face(game, early, BiteArt.OPEN)
	game.step(STEP_SECONDS * 0.06)
	_check(game.session.score == 1 and game.session.cells.size() == 5,
		"The chomp must still coincide with confirmed pickup and growth.")
	game.step(0.138)
	_check_face(game, diagonal, BiteArt.OPEN)
	game.session.toggle_pause()
	game.step(0.3)
	_check_face(game, diagonal, BiteArt.OPEN)
	game.session.toggle_pause()
	game.step(0.045)
	_check_face(game, diagonal, BiteArt.CLOSED)
	game.step(0.04)
	_check(not game.snake.is_biting(), "The bite should finish while the turn continues.")
	game._restart()
	_check(not game.snake.is_biting(), "Restart must clear the bite.")


func _check_face(game: Game, facing: String, cel: int) -> void:
	var snake := game.snake
	var expected: Texture2D = BiteArt.FRAMES[facing][cel]
	_check(snake._facing == facing and snake._head.texture == expected,
		"Expected %s bite cel %d, got %s." % [facing, cel, snake._facing])
	_check(snake._bandana_ink.get_shader_parameter("head_mask") == expected
		and snake._bandana.transform == snake._head.transform, "The scarf must track the bite face.")


func _check(condition: bool, message: String) -> bool:
	if not condition:
		_failed = true
		push_error(message)
	return condition
