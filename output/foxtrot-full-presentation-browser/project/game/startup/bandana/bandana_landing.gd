extends Control

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Style := preload("res://game/startup/bandana/startup_style.gd")
const Art := preload("res://game/sluice/presentation/sluice_art.gd")

# The four back markings share the same 16 × 12 pixel grid.
const SWATCH_SHAPES := {
	"gold": [
		".......##.......",
		"......####......",
		".....######.....",
		"....########....",
		"..############..",
		".##############.",
		".##############.",
		"..############..",
		"....########....",
		".....######.....",
		"......####......",
		".......##.......",
	],
	"coral": [
		"................",
		"....####........",
		"..########.###..",
		".##############.",
		".##############.",
		"..#############.",
		"...###########..",
		".....########...",
		"......######....",
		"......#####.....",
		".......###......",
		"................",
	],
	"cyan": [
		".#####..........",
		".#######........",
		"..########......",
		"....########....",
		"......########..",
		"........#######.",
		"........#######.",
		"......########..",
		"....########....",
		"..########......",
		".#######........",
		".#####..........",
	],
	"ivory": [
		"..#..........#..",
		".###........###.",
		"#####......#####",
		".###...##...###.",
		"..#...####...#..",
		".....######.....",
		"....########....",
		"..#..######..#..",
		".###..####..###.",
		"#####..##..#####",
		".###........###.",
		"..#..........#..",
	],
}
const SWATCH_PIXEL := Vector2(2, 2)

var _selected := Bandanas.DEFAULT

@onready var _portrait: TextureRect = %Portrait
@onready var _choices: HBoxContainer = %Choices
@onready var _next: Button = %Next


func _ready() -> void:
	Style.fit_window(get_window())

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
		choice.add_theme_color_override("font_color", Style.CREAM)
		choice.add_theme_color_override("font_pressed_color", Style.CREAM)
		choice.add_theme_color_override("font_hover_color", Style.CREAM)
		choice.add_theme_stylebox_override("normal", Style.style(Color("143038"), Color("45605b"), 1, 29))
		choice.add_theme_stylebox_override("hover", Style.style(Color("1c3d42"), dye, 1, 29))
		choice.add_theme_stylebox_override("pressed", Style.style(Color("28464a"), Style.GOLD, 2, 29))
		choice.add_theme_stylebox_override("hover_pressed", Style.style(Color("28464a"), Style.GOLD, 2, 29))
		choice.add_theme_stylebox_override("focus", Style.focus_style())
		choice.draw.connect(_draw_swatch.bind(choice, index))
		choice.pressed.connect(_select.bind(index))
		_choices.add_child(choice)

	for index in _choices.get_child_count():
		var choice := _choices.get_child(index) as Button
		choice.focus_neighbor_left = choice.get_path_to(_choices.get_child(posmod(index - 1, _choices.get_child_count())))
		choice.focus_neighbor_right = choice.get_path_to(_choices.get_child((index + 1) % _choices.get_child_count()))
		choice.focus_neighbor_bottom = choice.get_path_to(_next)

	Style.style_action(_next)
	_next.pressed.connect(_open_levels)
	_select(get_tree().get_meta(Bandanas.SELECTION, Bandanas.saved_index()))
	_choices.get_child(_selected).grab_focus(true)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		if SceneFlow.supports_debug():
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())


func _select(index: int) -> void:
	_selected = index
	var choice := _choices.get_child(index) as Button
	choice.set_pressed_no_signal(true)
	_next.focus_neighbor_top = _next.get_path_to(choice)
	var profile := Bandanas.profile_id(index)
	_portrait.texture = load(Art.profile_path(profile, "portrait.png")) as Texture2D


func _open_levels() -> void:
	var tree := get_tree()
	tree.set_meta(Bandanas.SELECTION, _selected)
	tree.change_scene_to_file.call_deferred(SceneFlow.LEVEL_SELECT)


func _draw_swatch(button: Button, index: int) -> void:
	var center := Vector2(button.size.x * 0.5, 26)
	var dye: Color = Bandanas.COLORS[index]
	var shadow := dye.darkened(0.26)
	var rows: Array = SWATCH_SHAPES[Bandanas.profile_id(index)]
	var width: int = rows[0].length()
	var origin := (center - Vector2(width, rows.size()) * SWATCH_PIXEL * 0.5).round()
	for y in rows.size():
		for x in width:
			if rows[y][x] == "#":
				var exposed_edge: bool = y == rows.size() - 1 or rows[y + 1][x] == "."
				var color := shadow if exposed_edge else dye
				button.draw_rect(Rect2(origin + Vector2(x, y) * SWATCH_PIXEL, SWATCH_PIXEL), color)
	if Bandanas.SHOW_MOTIFS:
		button.draw_texture_rect_region(Bandanas.MOTIF_ATLAS, Rect2(center - Vector2(9, 9), Vector2(18, 18)),
			Rect2(index * 32, 0, 32, 32), Bandanas.MOTIF_INKS[index])
	if button.button_pressed:
		var marker := Vector2(button.size.x - 19, 15)
		button.draw_polyline(PackedVector2Array([
			marker + Vector2(-5, 0), marker + Vector2(-1, 4), marker + Vector2(5, -4),
		]), Style.CREAM, 2, true)
