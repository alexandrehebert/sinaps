extends Node2D
## Select any existing campaign map without changing the player campaign.

const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const Game := preload("res://game/sluice/play/sluice_game_core.gd")
const Greybox := preload("res://debug/sluice/sluice_greybox_presentation.gd")
const Shell := preload("res://game/sluice/play/sluice_game_shell.tscn")

var game: Game
var presentation: Greybox
var level_index := 0
var _greybox_enabled := true
var _slow_entry := true


func _ready() -> void:
	_open_level(0)


func _open_level(index: int) -> void:
	if game != null:
		remove_child(game)
		game.queue_free()
	level_index = index
	if _greybox_enabled:
		game = Shell.instantiate()
		game.scene_file_path = Flow.FOREST_LEVELS[index]
	else:
		game = (load(Flow.FOREST_LEVELS[index]) as PackedScene).instantiate()
	game.name = "Game"
	add_child(game)
	game.session.slow_entry_preview = _slow_entry
	game.session.disable_wall_escape = true
	game.next_level_requested.connect(_advance_level)
	presentation = Greybox.new()
	presentation.name = "GreyboxPresentation"
	presentation.artwork_requested.connect(_create_artwork)
	game.add_child(presentation)
	presentation.setup(game)
	presentation.set_enabled(_greybox_enabled)
	_update_hint()


func _update_hint() -> void:
	$ModeHint.text = "G: view    1–5: map    T: glide (%s)" % (
		"slow start" if _slow_entry else "original")


func _create_artwork() -> void:
	var shell := game
	var current_session := shell.session
	var floor_apertures := shell._floor_apertures
	var exit_aperture := shell._exit_aperture
	var forage_time := shell._forage_time
	var held_keys := shell._held_steering_keys.duplicate()
	var victory_modulate := shell._victory_shade.modulate
	var was_physics_processing := shell.is_physics_processing()
	presentation.reparent(self)
	remove_child(shell)
	var artwork: Variant = (load(Flow.FOREST_LEVELS[level_index]) as PackedScene).instantiate()
	game = artwork
	artwork.name = "Game"
	artwork.supplied_session = current_session
	artwork.set_physics_process(was_physics_processing)
	add_child(artwork)
	game._joystick.resume_drag(shell._joystick)
	shell.free()
	game.next_level_requested.connect(_advance_level)
	presentation.reparent(game)
	presentation.game = game
	game._forage_time = forage_time
	game._held_steering_keys.assign(held_keys)
	game._victory_shade.modulate = victory_modulate
	game._set_floor_apertures(floor_apertures)
	game._set_exit_aperture(exit_aperture)
	artwork._sync_world_art()
	game._refresh_joystick_hint()


func _advance_level(index: int) -> void:
	get_tree().set_meta(Flow.LEVEL_SELECTION, index)
	_open_level.call_deferred(index)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_G:
		_greybox_enabled = not _greybox_enabled
		presentation.set_enabled(_greybox_enabled)
	elif event.physical_keycode == KEY_T:
		_slow_entry = not _slow_entry
		game.session.slow_entry_preview = _slow_entry
		_update_hint()
	elif event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
		_open_level(event.physical_keycode - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()
