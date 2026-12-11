extends Node2D
## Select any existing campaign map without changing the player campaign.

const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Greybox := preload("res://debug/sluice/sluice_greybox_presentation.gd")

var game: Game
var presentation: Greybox
var level_index := 0
var _greybox_enabled := true


func _ready() -> void:
	_open_level(0)


func _open_level(index: int) -> void:
	if game != null:
		remove_child(game)
		game.queue_free()
	level_index = index
	game = (load(Flow.LEVELS[index]) as PackedScene).instantiate()
	game.name = "Game"
	add_child(game)
	game.next_level_requested.connect(_advance_level)
	presentation = Greybox.new()
	presentation.name = "GreyboxPresentation"
	game.add_child(presentation)
	presentation.setup(game)
	presentation.set_enabled(_greybox_enabled)


func _advance_level(index: int) -> void:
	get_tree().set_meta(Flow.LEVEL_SELECTION, index)
	_open_level.call_deferred(index)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_G:
		_greybox_enabled = not _greybox_enabled
		presentation.set_enabled(_greybox_enabled)
	elif event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
		_open_level(event.physical_keycode - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()
