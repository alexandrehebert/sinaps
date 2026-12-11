extends Control

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const Style := preload("res://game/startup/bandana/startup_style.gd")

var _selected := 0

@onready var _scroll: ScrollContainer = %LevelScroll
@onready var _levels: VBoxContainer = %Levels
@onready var _back: Button = %Back
@onready var _play: Button = %Play


func _ready() -> void:
	Style.fit_window(get_window())
	var group := ButtonGroup.new()
	for index in _levels.get_child_count():
		var choice := _levels.get_child(index) as Button
		var next := _levels.get_child(index + 1) if index + 1 < _levels.get_child_count() else _play
		choice.focus_neighbor_bottom = choice.get_path_to(next)
		if index > 0:
			choice.focus_neighbor_top = choice.get_path_to(_levels.get_child(index - 1))
		choice.toggle_mode = true
		choice.button_group = group
		_style_choice(choice)
		choice.pressed.connect(_select.bind(index))

	_style_choice(_back)
	Style.style_action(_play)
	_back.pressed.connect(_go_back)
	_play.pressed.connect(_start_game)
	var previous: int = get_tree().get_meta(Flow.LEVEL_SELECTION, 0)
	_select(previous if previous >= 0 and previous < Flow.LEVELS.size() else 0)
	var selected := _levels.get_child(_selected) as Button
	selected.grab_focus()
	_scroll.ensure_control_visible.call_deferred(selected)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_ESCAPE:
			_go_back()
		KEY_F1:
			if not Flow.supports_debug():
				return
			Flow.return_to_debug(get_tree())
		_:
			return
	get_viewport().set_input_as_handled()


func _select(index: int) -> void:
	_selected = index
	var choice := _levels.get_child(index) as Button
	choice.set_pressed_no_signal(true)
	_play.focus_neighbor_top = _play.get_path_to(choice)
	_back.focus_neighbor_top = _back.get_path_to(choice)


func _go_back() -> void:
	var tree := get_tree()
	tree.set_meta(Flow.LEVEL_SELECTION, _selected)
	tree.change_scene_to_file.call_deferred(Flow.LANDING)


func _start_game() -> void:
	var tree := get_tree()
	Bandanas.confirm(tree, Bandanas.current_index(tree))
	Flow.open_level(tree, _selected)


func _style_choice(button: Button) -> void:
	button.add_theme_color_override("font_color", Style.CREAM)
	button.add_theme_color_override("font_pressed_color", Style.CREAM)
	button.add_theme_color_override("font_hover_color", Style.CREAM)
	button.add_theme_stylebox_override("normal", Style.style(Color("143038"), Color("45605b"), 1))
	button.add_theme_stylebox_override("hover", Style.style(Color("1c3d42"), Style.GOLD, 1))
	button.add_theme_stylebox_override("pressed", Style.style(Color("28464a"), Style.GOLD, 2))
	button.add_theme_stylebox_override("hover_pressed", Style.style(Color("28464a"), Style.GOLD, 2))
	button.add_theme_stylebox_override("focus", Style.focus_style())
