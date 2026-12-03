extends Node2D
## Uses the actual exported textures. These are review swatches, not world art.

const FoodLibrary = preload("res://presentation/food_library.gd")
var library := FoodLibrary.new()
var biome_index := 0
var enlargement := 3
var background_index := 0
var show_grid := true
var _current: Dictionary = {}
var _original: Dictionary = {}
var _status: Label
var _head: Texture2D
var _head_region := Rect2()
var _biome_picker: OptionButton


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_ui()
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/pilot/charlie-atlas.json"))
	_head = FoodLibrary.read_texture("res://art/exports/pilot/charlie-atlas.png")
	if _head != null:
		var region: Array = manifest["frames"]["head_e_idle"]["rect"]
		_head_region = Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3]))
	select_biome(0)
	get_viewport().size_changed.connect(queue_redraw)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	layer.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var title := Label.new()
	title.text = "SINAPS · food by biome"
	title.add_theme_font_size_override("font_size", 25)
	column.add_child(title)
	var row := HFlowContainer.new()
	column.add_child(row)
	_biome_picker = OptionButton.new()
	for biome in library.biomes:
		_biome_picker.add_item(str(biome["name"]))
	_biome_picker.item_selected.connect(select_biome)
	row.add_child(_biome_picker)
	var zoom := OptionButton.new()
	for label in ["Detail ×2", "Detail ×3", "Detail ×4"]:
		zoom.add_item(label)
	zoom.select(1)
	zoom.item_selected.connect(func(index: int) -> void:
		enlargement = index + 2
		queue_redraw())
	row.add_child(zoom)
	var backgrounds := OptionButton.new()
	for label in ["Biome preview floor", "Dark background", "Light background"]:
		backgrounds.add_item(label)
	backgrounds.item_selected.connect(func(index: int) -> void:
		background_index = index
		queue_redraw())
	row.add_child(backgrounds)
	var grid := CheckButton.new()
	grid.text = "Grid"
	grid.button_pressed = true
	grid.toggled.connect(func(value: bool) -> void:
		show_grid = value
		queue_redraw())
	row.add_child(grid)
	var back := Button.new()
	back.text = "View with Charlie"
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://presentation/sprite_lab.tscn"))
	row.add_child(back)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 13)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	var help := Label.new()
	help.text = "Top: current sprite enlarged. Bottom: v1, current, and Charlie’s head at 48 px."
	column.add_child(help)


func select_biome(index: int) -> void:
	if index < 0 or index >= library.biomes.size():
		return
	biome_index = index
	if _biome_picker != null:
		_biome_picker.select(index)
	var biome_id: String = library.biomes[index]["id"]
	_current = library.load_biome_by_id(biome_id)
	_original = library.load_biome_by_id(biome_id, true)
	if _status != null:
		_status.text = str(_current.get("path", "Missing atlas")).trim_prefix("res://")
		if not library.issues.is_empty():
			_status.text = "\n".join(library.issues)
	queue_redraw()


func _swatches() -> Array:
	if background_index == 1:
		return [Color("171f28"), Color("1b2530")]
	if background_index == 2:
		return [Color("dbddd2"), Color("e6e5da")]
	return library.palette(biome_index)


func _draw() -> void:
	draw_rect(get_viewport_rect(), Color("101d29"))
	if _current.is_empty() or _original.is_empty():
		return
	var font := ThemeDB.fallback_font
	var foods: Array = library.biomes[biome_index]["foods"]
	var card_width := floorf((get_viewport_rect().size.x - 56.0) / 4.0)
	var colors := _swatches()
	for index in foods.size():
		var origin := Vector2(16 + (index % 4) * (card_width + 8), 175 + (index / 4) * 325)
		draw_rect(Rect2(origin, Vector2(card_width, 312)), Color("20313d"))
		draw_string(font, origin + Vector2(12, 27), str(foods[index]["name"]), HORIZONTAL_ALIGNMENT_LEFT, card_width - 24, 17, Color("f3e2bb"))
		var big_size := 48.0 * enlargement
		var big_origin := origin + Vector2(floorf((card_width - big_size) / 2), 43)
		_draw_grid(big_origin, Vector2.ONE * big_size, colors, 48.0 * enlargement)
		_draw_food(_current, str(foods[index]["id"]), big_origin, big_size)
		var line_origin := origin + Vector2(floorf((card_width - 168) / 2), 244)
		for column in 3:
			var cell_origin := line_origin + Vector2(column * 56, 0)
			_draw_grid(cell_origin, Vector2.ONE * 48, colors, 48)
			if column < 2:
				_draw_food(_original if column == 0 else _current, str(foods[index]["id"]), cell_origin, 48)
			elif _head != null:
				draw_texture_rect_region(_head, Rect2(cell_origin, Vector2.ONE * 48), _head_region)
		for column in 3:
			draw_string(font, line_origin + Vector2(column * 56, -6), ["v1", "current", "Charlie"][column], HORIZONTAL_ALIGNMENT_LEFT, 54, 12, Color("b9c6c8"))
	draw_string(font, Vector2(20, 860), "Plain backgrounds for sprite review. Textured scenery and animation have separate reviews.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b4c4c8"))


func _draw_grid(origin: Vector2, size: Vector2, colors: Array, cell: float) -> void:
	draw_rect(Rect2(origin, size), colors[0])
	if show_grid:
		draw_rect(Rect2(origin, size), colors[1].lightened(0.25), false, 1)
		draw_line(origin + Vector2(cell / 2, cell / 2 - 3), origin + Vector2(cell / 2, cell / 2 + 3), colors[1], 1)
		draw_line(origin + Vector2(cell / 2 - 3, cell / 2), origin + Vector2(cell / 2 + 3, cell / 2), colors[1], 1)


func _draw_food(assets: Dictionary, key: String, position: Vector2, size: float) -> void:
	var rect: Array = assets["frames"][key]["rect"]
	draw_texture_rect_region(assets["texture"], Rect2(position, Vector2.ONE * size), Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3])))
