extends "res://game/sluice/play/sluice_game.gd"

const WINDOW_SIZE := Vector2i(1440, 1220)
const BIOME_NAMES := ["Forest", "Desert", "Snow", "Volcanic", "Urban", "Sea", "Tropical", "Temple"]
const BIOMES := [
	preload("res://game/sluice/art/biomes/forest.tres"),
	preload("res://game/sluice/art/biomes/desert.tres"),
	preload("res://game/sluice/art/biomes/snow.tres"),
	preload("res://game/sluice/art/biomes/volcanic.tres"),
	preload("res://game/sluice/art/biomes/urban.tres"),
	preload("res://game/sluice/art/biomes/sea.tres"),
	preload("res://game/sluice/art/biomes/tropical.tres"),
	preload("res://game/sluice/art/biomes/temple.tres"),
]

@onready var _biome_picker: OptionButton = $BiomePicker


func _ready() -> void:
	biome = BIOMES[0]
	for biome_name: String in BIOME_NAMES:
		_biome_picker.add_item("Biome: %s" % biome_name)
	_biome_picker.select(0)
	_biome_picker.item_selected.connect(_preview_biome)
	super._ready()
	_joystick.menu_buttons.append(_biome_picker)
	var window := get_window()
	if get_viewport() == window and not OS.has_feature("web"):
		window.title = "sinaps · Sluice Court Playtest"
		var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
		if usable.has_area():
			window.size = WINDOW_SIZE.min(usable.size - Vector2i(24, 56))
			window.position = usable.position + (usable.size - window.size) / 2
		else:
			window.size = WINDOW_SIZE


func _layout_view() -> void:
	super._layout_view()
	const GAP := 8.0
	var row_width := _biome_picker.size.x + GAP + _levels.size.x
	var left := roundf((get_viewport_rect().size.x - row_width) * 0.5)
	_biome_picker.position = Vector2(left, _levels.position.y)
	_levels.position.x = left + _biome_picker.size.x + GAP


func _style_biome_floor() -> void:
	_floor_material.set_shader_parameter(&"use_ground_painting", biome.court_ground_texture != null)
	_floor_material.set_shader_parameter(&"ground_painting", biome.court_ground_texture)
	super._style_biome_floor()
	_floor_material.set_shader_parameter(&"has_court_edge_paint", biome.court_edge_paint != null)
	_floor_material.set_shader_parameter(&"court_edge_paint", biome.court_edge_paint)
	_floor_material.set_shader_parameter(&"ground_painting_origin", biome.court_ground_origin)
	_floor_material.set_shader_parameter(&"ground_painting_backdrop", biome.court_ground_backdrop)


func _preview_biome(index: int) -> void:
	biome = BIOMES[index]
	session.use_forage_habitat(biome.forage_habitat)
	_forage_time = 0.0
	_forage_reactions.reset()
	_pickup_effects.reset()
	_style_biome_floor()
	_style_biome_portals()
	_refresh_forage()
	_style_biome_exit(_court_exit.get_node("Door"))
	_refresh_exit_masks()
	_refresh_court_exit()
	snake.render_pose()
