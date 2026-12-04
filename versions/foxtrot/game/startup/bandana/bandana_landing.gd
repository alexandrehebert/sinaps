extends Control

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const VIEW_SIZE := Vector2i(600, 730)
const CREAM := Color("fae7b7")
const GOLD := Color("c69554")

var _selected := Bandanas.DEFAULT

@onready var _portrait: TextureRect = %Portrait
@onready var _choices: HBoxContainer = %Choices
@onready var _play: Button = %Play


func _ready() -> void:
	var window := get_window()
	window.content_scale_size = VIEW_SIZE
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL

	var group := ButtonGroup.new()
	for index in Bandanas.NAMES.size():
		var choice := Button.new()
		var dye: Color = Bandanas.COLORS[index]
		choice.name = Bandanas.NAMES[index]
		choice.text = Bandanas.NAMES[index]
		if Bandanas.SHOW_MOTIFS:
			choice.tooltip_text = Bandanas.MOTIFS[index]
		choice.custom_minimum_size = Vector2(118, 84)
		choice.toggle_mode = true
		choice.button_group = group
		choice.add_theme_font_size_override("font_size", 19)
		choice.add_theme_color_override("font_color", CREAM)
		choice.add_theme_color_override("font_pressed_color", CREAM)
		choice.add_theme_color_override("font_hover_color", CREAM)
		choice.add_theme_stylebox_override("normal", _style(Color("143038"), Color("45605b"), 1, 29))
		choice.add_theme_stylebox_override("hover", _style(Color("1c3d42"), dye, 1, 29))
		choice.add_theme_stylebox_override("pressed", _style(Color("28464a"), GOLD, 2, 29))
		choice.add_theme_stylebox_override("hover_pressed", _style(Color("28464a"), GOLD, 2, 29))
		choice.add_theme_stylebox_override("focus", _focus_style())
		choice.draw.connect(_draw_swatch.bind(choice, index))
		choice.pressed.connect(_select.bind(index))
		_choices.add_child(choice)

	for index in _choices.get_child_count():
		var choice := _choices.get_child(index) as Button
		choice.focus_neighbor_left = choice.get_path_to(_choices.get_child(posmod(index - 1, _choices.get_child_count())))
		choice.focus_neighbor_right = choice.get_path_to(_choices.get_child((index + 1) % _choices.get_child_count()))
		choice.focus_neighbor_bottom = choice.get_path_to(_play)

	_play.add_theme_stylebox_override("normal", _style(Color("803e42"), GOLD, 2))
	_play.add_theme_stylebox_override("hover", _style(Color("994c4c"), CREAM, 2))
	_play.add_theme_stylebox_override("pressed", _style(Color("693336"), GOLD, 2))
	_play.add_theme_stylebox_override("focus", _focus_style())
	_play.pressed.connect(_start_game)
	_select(Bandanas.saved_index())
	_choices.get_child(_selected).grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		if SceneFlow.supports_debug():
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())


func _select(index: int) -> void:
	_selected = index
	_choices.get_child(index).set_pressed_no_signal(true)
	_play.focus_neighbor_top = _play.get_path_to(_choices.get_child(index))
	_portrait.material.set_shader_parameter("original_cloth", index == Bandanas.DEFAULT)
	_portrait.material.set_shader_parameter("dye_color", Bandanas.COLORS[index])
	Bandanas.apply_motif(_portrait.material, index)


func _start_game() -> void:
	var tree := get_tree()
	Bandanas.confirm(tree, _selected)
	# Let the button finish handling its input before the menu leaves the tree.
	tree.change_scene_to_file.call_deferred(SceneFlow.PLAYER_SCENE)


func _draw_swatch(button: Button, index: int) -> void:
	var center := Vector2(button.size.x * 0.5, 26)
	var points := PackedVector2Array([
		center + Vector2(0, -12), center + Vector2(18, 0),
		center + Vector2(0, 12), center + Vector2(-18, 0),
	])
	button.draw_colored_polygon(points, Bandanas.COLORS[index])
	if Bandanas.SHOW_MOTIFS:
		button.draw_texture_rect_region(Bandanas.MOTIF_ATLAS, Rect2(center - Vector2(9, 9), Vector2(18, 18)),
			Rect2(index * 32, 0, 32, 32), Bandanas.MOTIF_INKS[index])
	if button.button_pressed:
		var marker := Vector2(button.size.x - 19, 15)
		button.draw_polyline(PackedVector2Array([
			marker + Vector2(-5, 0), marker + Vector2(-1, 4), marker + Vector2(5, -4),
		]), CREAM, 2, true)


func _focus_style() -> StyleBoxFlat:
	var style := _style(Color.TRANSPARENT, CREAM, 2)
	style.draw_center = false
	style.set_expand_margin_all(3)
	return style


func _style(fill: Color, edge: Color, border: int, top_padding := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(9)
	style.content_margin_top = top_padding
	return style
