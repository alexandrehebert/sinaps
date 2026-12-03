extends Node2D
## Native sprite review scene. No gameplay rules or player movement are implemented.

const ATLAS_PATH := "res://art/exports/pilot/charlie-atlas.png"
const MANIFEST_PATH := "res://art/exports/pilot/charlie-atlas.json"
const BASE_TILE := 32.0
var tile_size := 32.0
const GRID_SIZE := Vector2i(10, 10)
const BANDANA_COLORS := [Color("e87264"), Color("e8bc58"), Color("63c5de"), Color("eee6cc")]
const BANDANA_NAMES := ["Coral", "Gold", "Cyan", "Ivory"]
const FOOD_NAMES := ["food_cricket", "food_beetle", "food_fish", "food_banana"]
const FoodLibrary = preload("res://presentation/food_library.gd")

var atlas: Texture2D
var atlas_size := Vector2.ZERO
var frames: Dictionary = {}
var cases: Array[Dictionary] = []
var selected_case := 0
var bandana_index := 0
var expression := "idle"
var show_grid := true
var show_anchors := false
var wave_enabled := true
var digestion_enabled := true
var paused := false
var slow_motion := false
var clock := 0.0
var issues := PackedStringArray()
var _frame_meshes: Array[ArrayMesh] = []
var _status: Label
var _pause_button: Button
var _case_picker: OptionButton
var food_library := FoodLibrary.new()
var biome_index := 0
var food_index := 0
var original_food := false
var _food_picker: OptionButton
var _biome_picker: OptionButton
var _food_assets: Dictionary = {}
var _food_status: Label


static func required_frame_names() -> PackedStringArray:
	var names := PackedStringArray(["body_h", "body_v", "corner_ne", "corner_nw", "corner_se", "corner_sw"])
	for direction in ["n", "e", "s", "w"]:
		for state in ["idle", "bite", "tongue", "blink"]:
			names.append("head_%s_%s" % [direction, state])
		names.append("tail_" + direction)
		names.append("bandana_" + direction)
	for food in FOOD_NAMES:
		names.append(food)
	return names


static func build_cases() -> Array[Dictionary]:
	return [
		{"label": "North", "path": [Vector2i(4, 7), Vector2i(4, 6), Vector2i(4, 5), Vector2i(4, 4)], "facing": "n"},
		{"label": "East", "path": [Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)], "facing": "e"},
		{"label": "South", "path": [Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4), Vector2i(4, 5)], "facing": "s"},
		{"label": "West", "path": [Vector2i(7, 4), Vector2i(6, 4), Vector2i(5, 4), Vector2i(4, 4)], "facing": "w"},
		{"label": "L-shaped route", "path": [Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(4, 5), Vector2i(4, 4), Vector2i(4, 3)], "facing": "n"},
		{"label": "U-shaped route", "path": [Vector2i(2, 6), Vector2i(2, 5), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(4, 5), Vector2i(4, 6)], "facing": "s"},
		{"label": "S-shaped route", "path": [Vector2i(2, 7), Vector2i(2, 6), Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(5, 4), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3)], "facing": "e"},
		{"label": "One cell", "path": [Vector2i(4, 4)], "facing": "e"},
		{"label": "Two cells", "path": [Vector2i(3, 4), Vector2i(4, 4)], "facing": "e"},
		{"label": "Three cells", "path": [Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4)], "facing": "e"},
	]


static func direction_name(direction: Vector2i) -> String:
	if direction == Vector2i.UP:
		return "n"
	if direction == Vector2i.RIGHT:
		return "e"
	if direction == Vector2i.DOWN:
		return "s"
	return "w"


static func body_frame(previous_port: Vector2i, next_port: Vector2i) -> String:
	if previous_port.y == 0 and next_port.y == 0:
		return "body_h"
	if previous_port.x == 0 and next_port.x == 0:
		return "body_v"
	var vertical := "n" if previous_port.y < 0 or next_port.y < 0 else "s"
	var horizontal := "e" if previous_port.x > 0 or next_port.x > 0 else "w"
	return "corner_" + vertical + horizontal


static func validate_manifest(manifest: Dictionary, image_size: Vector2i) -> PackedStringArray:
	var errors := PackedStringArray()
	var manifest_tile := int(manifest.get("cell_size", 0))
	if manifest_tile not in [32, 48]:
		errors.append("cell_size must be 32 or 48.")
	if not manifest.get("frames", {}) is Dictionary:
		errors.append("frames must be a dictionary.")
		return errors
	var entries: Dictionary = manifest.get("frames", {})
	for name in required_frame_names():
		if not entries.has(name) or not entries[name] is Dictionary:
			errors.append("Missing frame: " + name)
			continue
		var entry: Dictionary = entries[name]
		var rect: Variant = entry.get("rect", [])
		var anchor: Variant = entry.get("anchor", [])
		if not rect is Array or rect.size() != 4:
			errors.append("Invalid rectangle: " + name)
			continue
		if float(rect[2]) != manifest_tile or float(rect[3]) != manifest_tile:
			errors.append("Frame size differs from cell_size: " + name)
		if float(rect[0]) < 0 or float(rect[1]) < 0 or float(rect[0]) + float(rect[2]) > image_size.x or float(rect[1]) + float(rect[3]) > image_size.y:
			errors.append("Frame outside atlas: " + name)
		if not anchor is Array or anchor.size() != 2:
			errors.append("Invalid anchor: " + name)
		elif float(anchor[0]) != manifest_tile / 2.0 or float(anchor[1]) != manifest_tile / 2.0:
			errors.append("Anchor differs from cell center: " + name)
	return errors


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cases = build_cases()
	_load_assets()
	_build_ui()
	_select_biome(0)
	queue_redraw()


func _load_assets() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		issues.append("Missing atlas. Generate art/exports/pilot/charlie-atlas.json and .png.")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not parsed is Dictionary:
		issues.append("Invalid JSON manifest.")
		return
	atlas = FoodLibrary.read_texture(ATLAS_PATH)
	if atlas == null:
		issues.append("Missing or unreadable atlas PNG.")
		return
	issues.append_array(validate_manifest(parsed, Vector2i(atlas.get_size())))
	if not issues.is_empty():
		return
	tile_size = float(parsed["cell_size"])
	atlas_size = atlas.get_size()
	frames = parsed["frames"]


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 16)
	layer.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var title := Label.new()
	title.text = "SINAPS · sprite lab"
	title.add_theme_font_size_override("font_size", 21)
	column.add_child(title)
	var row := HFlowContainer.new()
	column.add_child(row)
	_case_picker = OptionButton.new()
	for entry in cases:
		_case_picker.add_item(entry["label"])
	_case_picker.item_selected.connect(func(index: int) -> void:
		selected_case = index
		clock = 0.0
		queue_redraw())
	row.add_child(_case_picker)
	var face_picker := OptionButton.new()
	for label in ["Idle", "Bite", "Tongue", "Blink"]:
		face_picker.add_item(label)
	face_picker.item_selected.connect(func(index: int) -> void:
		expression = ["idle", "bite", "tongue", "blink"][index]
		clock = 0.0
		queue_redraw())
	row.add_child(face_picker)
	var cloth_picker := OptionButton.new()
	for label in BANDANA_NAMES:
		cloth_picker.add_item(label)
	cloth_picker.item_selected.connect(func(index: int) -> void:
		bandana_index = index
		queue_redraw())
	row.add_child(cloth_picker)
	_pause_button = Button.new()
	_pause_button.text = "Pause"
	_pause_button.pressed.connect(_toggle_pause)
	row.add_child(_pause_button)
	_add_toggle(row, "Slow motion ×0.25", false, func(value: bool) -> void: slow_motion = value)
	_add_toggle(row, "Grid", true, func(value: bool) -> void:
		show_grid = value
		queue_redraw())
	_add_toggle(row, "Anchors", false, func(value: bool) -> void:
		show_anchors = value
		queue_redraw())
	_add_toggle(row, "Body wave", true, func(value: bool) -> void:
		wave_enabled = value
		queue_redraw())
	_add_toggle(row, "Digestion", true, func(value: bool) -> void:
		digestion_enabled = value
		queue_redraw())
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "T = %d px · body %.1f px · head %.1f × %.1f px · Space to pause" % [int(tile_size), tile_size * 14.0 / BASE_TILE, tile_size * 26.0 / BASE_TILE, tile_size * 20.0 / BASE_TILE]
	if not issues.is_empty():
		_status.text = "\n".join(issues)
		_status.modulate = Color("ff9d93")
	column.add_child(_status)
	var help_label := Label.new()
	help_label.text = "Visual review with a fixed route"
	help_label.modulate = Color("a5bac6")
	column.add_child(help_label)
	var food_row := HFlowContainer.new()
	column.add_child(food_row)
	_biome_picker = OptionButton.new()
	for biome in food_library.biomes:
		_biome_picker.add_item(str(biome["name"]))
	_biome_picker.item_selected.connect(_select_biome)
	food_row.add_child(_biome_picker)
	_food_picker = OptionButton.new()
	_food_picker.item_selected.connect(func(index: int) -> void:
		food_index = index
		queue_redraw())
	food_row.add_child(_food_picker)
	_add_toggle(food_row, "Compare with v1", false, func(value: bool) -> void:
		original_food = value
		_select_biome(biome_index))
	var gallery_button := Button.new()
	gallery_button.text = "View all eight foods"
	gallery_button.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://presentation/food_lab.tscn"))
	food_row.add_child(gallery_button)
	_food_status = Label.new()
	_food_status.add_theme_font_size_override("font_size", 13)
	column.add_child(_food_status)


func _select_biome(index: int) -> void:
	if index < 0 or index >= food_library.biomes.size():
		return
	biome_index = index
	_food_assets = food_library.load_biome_by_id(food_library.biomes[index]["id"], original_food)
	if _food_picker == null:
		return
	_biome_picker.select(index)
	_food_picker.clear()
	for food in food_library.biomes[index]["foods"]:
		_food_picker.add_item(str(food["name"]))
	_food_picker.select(food_index)
	_food_status.text = "Plain review background · " + str(_food_assets.get("path", "Missing atlas")).trim_prefix("res://")
	queue_redraw()


func _add_toggle(parent: Control, label: String, value: bool, action: Callable) -> void:
	var toggle := CheckButton.new()
	toggle.text = label
	toggle.button_pressed = value
	toggle.toggled.connect(action)
	parent.add_child(toggle)


func _toggle_pause() -> void:
	paused = not paused
	_pause_button.text = "Resume" if paused else "Pause"


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not paused:
		clock += delta * (0.25 if slow_motion else 1.0)
		queue_redraw()


func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color("101d29"))
	if atlas == null or cases.is_empty():
		return
	_frame_meshes.clear()
	var available := Vector2(maxf(1.0, viewport_size.x - 32), maxf(1.0, viewport_size.y - 280))
	var zoom := maxf(1.0, floorf(minf(available.x / (GRID_SIZE.x * tile_size), available.y / (GRID_SIZE.y * tile_size))))
	var world_size := Vector2(GRID_SIZE) * tile_size
	var origin := Vector2(roundf((viewport_size.x - world_size.x * zoom) / 2), 250)
	draw_set_transform(origin, 0.0, Vector2.ONE * zoom)
	_draw_grid()
	var entry: Dictionary = cases[selected_case]
	var path: Array = entry["path"]
	_draw_food(path[-1], entry["facing"])
	_draw_snake(path, entry["facing"])
	draw_set_transform(Vector2.ZERO)


func _draw_grid() -> void:
	for y in GRID_SIZE.y:
		for x in GRID_SIZE.x:
			var position := Vector2(x, y) * tile_size
			var color: Color = food_library.palette(biome_index)[(x + y) % 2]
			draw_rect(Rect2(position, Vector2.ONE * tile_size), color)
			if show_grid:
				draw_rect(Rect2(position, Vector2.ONE * tile_size), Color("52717d"), false, 1.0)
			if show_anchors:
				draw_circle(position + Vector2.ONE * (tile_size / 2.0), 1.0, Color("9caab1"))


func _draw_food(head: Vector2i, facing: String) -> void:
	var direction: Vector2i = {"n": Vector2i.UP, "e": Vector2i.RIGHT, "s": Vector2i.DOWN, "w": Vector2i.LEFT}[facing]
	var cell := head + direction
	if cell.x < 0 or cell.y < 0 or cell.x >= GRID_SIZE.x or cell.y >= GRID_SIZE.y:
		return
	if _food_assets.is_empty() or food_library.biomes.is_empty():
		return
	var food: Dictionary = food_library.biomes[biome_index]["foods"][food_index]
	var region: Array = _food_assets["frames"][food["id"]]["rect"]
	draw_texture_rect_region(_food_assets["texture"], Rect2(Vector2(cell) * tile_size, Vector2.ONE * tile_size), Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3])))


func _draw_snake(path: Array, facing: String) -> void:
	var digest_position := fmod(clock * 1.5, maxf(1.0, path.size() - 1.0))
	for index in path.size():
		var frame_name: String
		if index == path.size() - 1:
			continue
		elif index == 0:
			var backward: Vector2i = path[0] - path[1]
			frame_name = "tail_" + direction_name(backward)
		else:
			frame_name = body_frame(path[index - 1] - path[index], path[index + 1] - path[index])
		var distance_from_head := float(path.size() - 1 - index)
		var bulge := maxf(0.0, 1.0 - absf(distance_from_head - digest_position)) if digestion_enabled else 0.0
		var phase := clock * 3.0 - float(index) * 0.8
		_draw_frame(frame_name, Vector2(path[index]) * tile_size, true, phase, bulge)
	var head_position := Vector2(path[-1]) * tile_size
	if path.size() > 1:
		_draw_neck_under_head(head_position, facing)
	var active_expression := expression
	# A held expression still returns to the exact idle anchor once per cycle.
	if expression == "bite" and fmod(clock, 1.25) > 0.48:
		active_expression = "idle"
	elif expression == "tongue" and fmod(clock, 2.4) > 0.55:
		active_expression = "idle"
	elif expression == "blink" and fmod(clock, 2.0) > 0.12:
		active_expression = "idle"
	_draw_frame("head_%s_%s" % [facing, active_expression], head_position, false, 0.0, 0.0)
	var heading: Vector2i = {"n": Vector2i.UP, "e": Vector2i.RIGHT, "s": Vector2i.DOWN, "w": Vector2i.LEFT}[facing]
	var collar_position := head_position - Vector2(heading) * tile_size * 0.28
	_draw_frame("bandana_" + facing, collar_position, false, 0.0, 0.0, BANDANA_COLORS[bandana_index])
	if show_anchors:
		for cell in path:
			var anchor := Vector2(cell) * tile_size + Vector2.ONE * (tile_size / 2.0)
			draw_line(anchor - Vector2(3, 0), anchor + Vector2(3, 0), Color("fce7af"), 1.0)
			draw_line(anchor - Vector2(0, 3), anchor + Vector2(0, 3), Color("fce7af"), 1.0)


func _draw_neck_under_head(position: Vector2, facing: String) -> void:
	# Head silhouette fits inside one cell; join its rear to the neighboring
	# body port with a clipped half-body, hidden beneath the face and bandana.
	var body_name := "body_h" if facing in ["e", "w"] else "body_v"
	if not frames.has(body_name):
		return
	var data: Array = frames[body_name]["rect"]
	var local := Rect2(Vector2.ZERO, Vector2.ONE * tile_size)
	if facing in ["e", "w"]:
		local.size.x *= 0.5
		if facing == "w":
			local.position.x = tile_size * 0.5
	else:
		local.size.y *= 0.5
		if facing == "n":
			local.position.y = tile_size * 0.5
	var source := Rect2(Vector2(float(data[0]), float(data[1])) + local.position, local.size)
	draw_texture_rect_region(atlas, Rect2(position + local.position, local.size), source, Color.WHITE, false, true)


func _draw_frame(frame_name: String, position: Vector2, deform: bool, phase: float, bulge: float, tint := Color.WHITE) -> void:
	if not frames.has(frame_name):
		return
	var rect_data: Array = frames[frame_name]["rect"]
	var source := Rect2(float(rect_data[0]), float(rect_data[1]), float(rect_data[2]), float(rect_data[3]))
	if not deform or (not wave_enabled and bulge == 0.0):
		draw_texture_rect_region(atlas, Rect2(position, Vector2.ONE * tile_size), source, tint, false, true)
		return
	# Subdivide the image, keeping all boundary ports fixed. Only interior pixels
	# deform, so adjacent body frames never separate when the wave travels.
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	const SUBDIVISIONS := 8
	for y in range(SUBDIVISIONS + 1):
		for x in range(SUBDIVISIONS + 1):
			var fraction := Vector2(float(x), float(y)) / float(SUBDIVISIONS)
			var local := fraction * tile_size
			var envelope := sin(PI * fraction.x) * sin(PI * fraction.y)
			if bulge > 0.0:
				local += (local - Vector2.ONE * (tile_size / 2.0)) * 0.5 * bulge * envelope
			if wave_enabled:
				var amount := (tile_size / BASE_TILE) * 2.0 * sin(phase) * envelope * (1.0 - 0.5 * bulge)
				if frame_name == "body_h":
					local.y += amount
				elif frame_name == "body_v":
					local.x += amount
				else:
					local += Vector2.ONE * amount * 0.5
			vertices.append(Vector3(position.x + local.x, position.y + local.y, 0.0))
			uvs.append((source.position + fraction * source.size) / atlas_size)
	for y in SUBDIVISIONS:
		for x in SUBDIVISIONS:
			var a := y * (SUBDIVISIONS + 1) + x
			var b := a + 1
			var c := a + SUBDIVISIONS + 1
			var d := c + 1
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_frame_meshes.append(mesh) # Keep resources alive until the deferred draw finishes.
	draw_mesh(mesh, atlas, Transform2D.IDENTITY, tint)
