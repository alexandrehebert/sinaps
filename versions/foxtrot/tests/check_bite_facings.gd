extends SceneTree
## Checks the Game bite and chew art through straight pickups and turns.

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
	change_scene_to_file("res://game/sluice/play/sluice_board.tscn")
	await scene_changed
	var game := current_scene as Game
	game.set_physics_process(false)
	_check_straight_opening(game)
	_check_turn_bite(game, Vector2i.DOWN, "right-down-early", "down-right")
	_check_turn_bite(game, Vector2i.UP, "right-up-early", "up-right")
	if not _failed:
		print("PASS: registered bite and chew faces, straight anticipation and two diagonal pickups.")
	quit(int(_failed))


func _check_art() -> void:
	_check(BiteArt.FRAMES.size() == Art.SOCKETS.size(), "Each head socket must have bite cels.")
	for facing in Art.SOCKETS:
		var frames: Array = BiteArt.FRAMES.get(facing, [])
		if not _check(frames.size() == 5, "Missing bite or chew cels for %s." % facing):
			continue
		var idle := load(Art.HEAD_ART + facing + "-skin.png") as Texture2D
		for texture: Texture2D in frames:
			_check(texture.get_size() == idle.get_size(), "The bite must fit the %s socket canvas." % facing)
		_check(frames[BiteArt.OPEN].get_image().get_data() != frames[BiteArt.CLOSED].get_image().get_data(),
			"The open and closing cels should differ for %s." % facing)
		var opening: PackedByteArray = frames[BiteArt.OPENING].get_image().get_data()
		_check(opening != idle.get_image().get_data() and opening != frames[BiteArt.OPEN].get_image().get_data(),
			"The opening cel should differ from travel and the full gape for %s." % facing)
		var chew: PackedByteArray = frames[BiteArt.CHEW].get_image().get_data()
		var relaxed: PackedByteArray = frames[BiteArt.CHEW_RELAXED].get_image().get_data()
		_check(chew != relaxed, "The cheek should move between chew cels for %s." % facing)
		for cel: int in [BiteArt.OPEN, BiteArt.CLOSED, BiteArt.OPENING]:
			var bite: PackedByteArray = frames[cel].get_image().get_data()
			_check(chew != bite and relaxed != bite,
				"Both chew cels should differ from bite cel %d for %s." % [cel, facing])


func _check_straight_opening(game: Game) -> void:
	game._restart()
	game._steer(Vector2i.RIGHT)
	game.step(STEP_SECONDS * 0.80)
	_check(game.snake._head.texture == game.snake._head_base_texture,
		"The snake should keep its travel face on a step without food.")
	game.step(STEP_SECONDS * 0.90)
	_check(game.snake._head.texture == game.snake._head_base_texture,
		"The snake should keep its travel face before the opening beat.")
	game.step(STEP_SECONDS * 0.10)
	_check(game.session.score == 0 and not game.snake.is_biting(),
		"The opening beat should precede the confirmed bite.")
	_check_face(game, "right", BiteArt.OPENING)
	game.session.toggle_pause()
	game.step(0.3)
	_check_face(game, "right", BiteArt.OPENING)
	game.session.toggle_pause()
	game.step(STEP_SECONDS * 0.14)
	_check_face(game, "right", BiteArt.OPEN)
	game.step(STEP_SECONDS * 0.06)
	_check(game.session.score == 1 and game.session.cells.size() == 5,
		"Straight pickups should still score and grow at the step boundary.")
	game.session.fruit = Session.NO_FRUIT
	game.step(0.23)
	_check_face(game, "right", BiteArt.CHEW)
	game.step(0.075)
	_check_face(game, "right", BiteArt.CHEW)
	game.step(0.075)
	_check_face(game, "right", BiteArt.CHEW_RELAXED)
	game.step(0.075)
	_check_face(game, "right", BiteArt.CHEW_RELAXED)
	game.step(0.075)
	_check(not game.snake.is_eating() and game.snake._bandana_ink.get_shader_parameter("head_mask")
		== game.snake._head_base_texture,
		"One chew should finish and restore the travel face.")


func _check_turn_bite(game: Game, direction: Vector2i, early: String, diagonal: String) -> void:
	game._restart()
	game._steer(Vector2i.RIGHT)
	game.step(STEP_SECONDS * 1.80)
	game._steer(direction)
	_check(game.session.score == 0, "Bite anticipation must preserve the pickup clock.")
	_check_face(game, early, BiteArt.OPENING)
	game.step(STEP_SECONDS * 0.14)
	_check_face(game, early, BiteArt.OPEN)
	game.step(STEP_SECONDS * 0.06)
	_check(game.session.score == 1 and game.session.cells.size() == 5,
		"The chomp must still coincide with confirmed pickup and growth.")
	game.session.fruit = Session.NO_FRUIT
	game.step(0.138)
	_check_face(game, diagonal, BiteArt.OPEN)
	game.session.toggle_pause()
	game.step(0.3)
	_check_face(game, diagonal, BiteArt.OPEN)
	game.session.toggle_pause()
	game.step(0.045)
	_check_face(game, diagonal, BiteArt.CLOSED)
	game.step(0.04)
	_check(not game.snake.is_biting() and game.snake.is_eating(),
		"Chewing should begin after the bite while the turn continues.")
	_check_face(game, game.snake._facing, BiteArt.CHEW)
	game.session.toggle_pause()
	game.step(0.3)
	_check_face(game, game.snake._facing, BiteArt.CHEW)
	game.session.toggle_pause()
	game.step(0.157)
	_check(game.snake._facing != diagonal, "The snake should turn while chewing.")
	_check_face(game, game.snake._facing, BiteArt.CHEW_RELAXED)
	game._restart()
	_check(not game.snake.is_eating(), "Restart must clear the chew.")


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
