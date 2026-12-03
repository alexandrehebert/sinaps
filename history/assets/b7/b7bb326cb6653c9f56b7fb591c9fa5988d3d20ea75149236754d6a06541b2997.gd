extends Node2D
## Review separately painted cardinal units at native size. No sprite is rotated,
## mirrored or independently resized here. Translation is an art-review preview.

const AssetLoader = preload("res://presentation/food_library.gd")
const DIRECTORY := "res://art/exports/directional-charlie-v1/"
const ORDER := ["e", "n", "s", "w"]
const LABELS := {"e": "East · right profile", "n": "North · back and crown", "s": "South · front view", "w": "West · left profile"}
const TILE := 48.0

var metadata: Dictionary = {}
var frames: Dictionary = {}
var textures: Dictionary = {}
var floor_textures: Array[Texture2D] = []
var issues := PackedStringArray()
var selected_direction := "e"
var comparison_mode := true
var show_grid := true
var translating := false
var paused := false
var slow_motion := false
var clock := 0.0
var _ui: CanvasLayer
var _status: Label
var _mode_picker: OptionButton
var _direction_picker: OptionButton
var _pause_button: Button
var _motion_toggle: CheckButton


static func heading_for(key: String) -> Vector2i:
	return {"e": Vector2i.RIGHT, "n": Vector2i.UP, "s": Vector2i.DOWN, "w": Vector2i.LEFT}.get(key, Vector2i.ZERO)


static func point(value: Variant) -> Vector2:
	if value is Array and value.size() == 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2(INF, INF)


static func validate_manifest(manifest: Dictionary) -> PackedStringArray:
	var result := PackedStringArray()
	if int(manifest.get("cell_size", 0)) != 48:
		result.append("Review tiles must measure 48 px.")
	var entries: Variant = manifest.get("directions", {})
	if not entries is Dictionary:
		result.append("directions must be a dictionary.")
		return result
	for key in ORDER:
		if not entries.has(key) or not entries[key] is Dictionary:
			result.append("Missing directional sprite: " + key)
			continue
		var frame: Dictionary = entries[key]
		if str(frame.get("image", "")).is_empty():
			result.append("Missing directional PNG: " + key)
		if point(frame.get("heading", [])) != Vector2(heading_for(key)):
			result.append("Inconsistent declared heading: " + key)
		for anchor_name in ["anchor", "mouth", "body_socket"]:
			if not point(frame.get(anchor_name, [])).is_finite():
				result.append("Missing anchor: " + key + "/" + anchor_name)
		var anchor := point(frame.get("anchor", []))
		var mouth := point(frame.get("mouth", []))
		var body := point(frame.get("body_socket", []))
		var heading := Vector2(heading_for(key))
		if anchor.is_finite() and mouth.is_finite() and (mouth - anchor).dot(heading) <= 0:
			result.append("The snout must be ahead of the anchor: " + key)
		if anchor.is_finite() and body.is_finite() and (body - anchor).dot(heading) >= 0:
			result.append("The body must be behind the anchor: " + key)
		if float(frame.get("scale", 0)) <= 0:
			result.append("Missing source scale: " + key)
	return result


func _ready() -> void:
	get_window().content_scale_size = Vector2i(1200, 900)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_load_assets()
	_build_ui()
	get_viewport().size_changed.connect(queue_redraw)
	queue_redraw()


func _load_assets() -> void:
	issues.clear()
	textures.clear()
	frames.clear()
	floor_textures.clear()
	var path := DIRECTORY + "manifest.json"
	if not FileAccess.file_exists(path):
		issues.append("Directional master pending: " + path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		issues.append("Unreadable directional manifest.")
		return
	metadata = parsed
	issues.append_array(validate_manifest(metadata))
	frames = metadata.get("directions", {})
	for key in ORDER:
		if not frames.has(key):
			continue
		var texture := AssetLoader.read_texture(DIRECTORY + str(frames[key].get("image", "")))
		if texture == null:
			issues.append("Unreadable sprite: " + key)
		else:
			textures[key] = texture
			var size := texture.get_size()
			for anchor_name in ["anchor", "mouth", "body_socket"]:
				var anchor := point(frames[key].get(anchor_name, []))
				if not Rect2(Vector2.ZERO, size).has_point(anchor):
					issues.append("Anchor outside canvas: " + key + "/" + anchor_name)
	for index in 4:
		var texture := AssetLoader.read_texture("res://art/exports/reference-terrain-v1/floor_%d.png" % index)
		if texture != null:
			floor_textures.append(texture)
	if floor_textures.size() != 4:
		issues.append("Four terrain tiles are required.")


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var row := HFlowContainer.new()
	row.position = Vector2(24, 91)
	row.size.x = 1152
	row.add_theme_constant_override("h_separation", 10)
	_ui.add_child(row)
	_mode_picker = OptionButton.new()
	_mode_picker.add_item("All four directions")
	_mode_picker.add_item("One direction")
	_mode_picker.item_selected.connect(func(index: int) -> void: set_comparison(index == 0))
	row.add_child(_mode_picker)
	_direction_picker = OptionButton.new()
	for key in ORDER:
		_direction_picker.add_item(LABELS[key])
	_direction_picker.item_selected.connect(func(index: int) -> void: set_direction(ORDER[index]))
	row.add_child(_direction_picker)
	var grid := CheckButton.new()
	grid.text = "Grid / anchors"
	grid.button_pressed = true
	grid.toggled.connect(set_grid)
	row.add_child(grid)
	_motion_toggle = CheckButton.new()
	_motion_toggle.text = "Move straight"
	_motion_toggle.toggled.connect(set_motion)
	row.add_child(_motion_toggle)
	_pause_button = Button.new()
	_pause_button.text = "Pause"
	_pause_button.pressed.connect(_toggle_pause)
	row.add_child(_pause_button)
	var slow := CheckButton.new()
	slow.text = "Slow motion"
	slow.toggled.connect(func(enabled: bool) -> void: slow_motion = enabled)
	row.add_child(slow)
	_status = Label.new()
	_status.position = Vector2(24, 126)
	_status.add_theme_font_size_override("font_size", 13)
	_status.text = "48 px tiles · proposed body width %.1f px · original art for each direction" % float(metadata.get("body_width", 0))
	if not issues.is_empty():
		_status.text = " | ".join(issues)
		_status.modulate = Color("ffada0")
	_ui.add_child(_status)


func set_direction(key: String) -> void:
	if not ORDER.has(key):
		return
	selected_direction = key
	clock = 0
	if _direction_picker != null:
		_direction_picker.select(ORDER.find(key))
	queue_redraw()


func set_comparison(enabled: bool) -> void:
	comparison_mode = enabled
	if _mode_picker != null:
		_mode_picker.select(0 if enabled else 1)
	queue_redraw()


func set_grid(enabled: bool) -> void:
	show_grid = enabled
	queue_redraw()


func set_motion(enabled: bool) -> void:
	translating = enabled
	if enabled:
		clock = 0.0
	if _motion_toggle != null:
		_motion_toggle.set_pressed_no_signal(enabled)
	queue_redraw()


func _toggle_pause() -> void:
	paused = not paused
	_pause_button.text = "Resume" if paused else "Pause"


func set_clean_capture() -> void:
	_ui.hide()


func _process(delta: float) -> void:
	if translating and not paused:
		clock += delta * (0.25 if slow_motion else 1.0)
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_RIGHT: set_direction("e")
		KEY_UP: set_direction("n")
		KEY_DOWN: set_direction("s")
		KEY_LEFT: set_direction("w")
		KEY_G: set_grid(not show_grid)
		KEY_SPACE: _toggle_pause()


func comparison_card(index: int) -> Rect2:
	return Rect2(Vector2(24 + (index % 2) * 584, 157 + (index / 2) * 346), Vector2(568, 330))


func picture_rect(index: int) -> Rect2:
	var card := comparison_card(index)
	return Rect2(card.position + Vector2(20, 48), Vector2(528, 264))


func draw_state(key: String, area: Rect2) -> Dictionary:
	if not textures.has(key) or not frames.has(key):
		return {}
	var texture: Texture2D = textures[key]
	var size := texture.get_size()
	var anchor := point(frames[key]["anchor"])
	var desired := area.get_center() - size * 0.5 + anchor
	var anchor_position := Vector2.ZERO
	for axis in 2:
		var minimum := area.position[axis] + anchor[axis]
		var maximum := area.end[axis] - size[axis] + anchor[axis]
		var low := ceili((minimum - area.position[axis] - TILE * 0.5) / TILE)
		var high := floori((maximum - area.position[axis] - TILE * 0.5) / TILE)
		var nearest := roundi((desired[axis] - area.position[axis] - TILE * 0.5) / TILE)
		var cell := clampi(nearest, low, high) if low <= high else nearest
		anchor_position[axis] = area.position[axis] + (cell + 0.5) * TILE
	# One forward cell, then hold. Do not show a snake reversing while facing forward.
	var motion := Vector2(heading_for(key)) * smoothstep(0.0, 4.0, clock) * TILE if translating else Vector2.ZERO
	return {"position": anchor_position - anchor + motion, "anchor_world": anchor_position + motion, "size": size, "rotation": 0.0, "flip_h": false, "flip_v": false, "scale": Vector2.ONE, "motion": motion}


func _draw() -> void:
	draw_rect(get_viewport_rect(), Color("211b2d"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 43), "SINAPS · Charlie’s directional art", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("f6dfb2"))
	draw_string(font, Vector2(24, 72), "Shared 48 px grid · head, neck, bandana and body painted for each view", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("c6b5c4"))
	if not issues.is_empty():
		draw_string(font, Vector2(24, 185), "\n".join(issues), HORIZONTAL_ALIGNMENT_LEFT, 1140, 18, Color("ffb29e"))
		return
	if comparison_mode:
		for index in ORDER.size():
			var key: String = ORDER[index]
			var card := comparison_card(index)
			draw_rect(card, Color("302538"))
			draw_string(font, card.position + Vector2(20, 28), LABELS[key], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("f5dfba"))
			_draw_unit(key, picture_rect(index))
			var size: Vector2 = textures[key].get_size()
			draw_string(font, card.position + Vector2(20, 326), "%d × %d px · PNG at native size" % [int(size.x), int(size.y)], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("b7a6b9"))
	else:
		var area := Rect2(Vector2(312, 194), Vector2.ONE * 576)
		draw_string(font, Vector2(312, 175), LABELS[selected_direction], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("f5dfba"))
		_draw_unit(selected_direction, area)
	draw_string(font, Vector2(24, 880), "Art study with moving poses. Animated joins, turns and jaw motion are pending.", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("c1afbe"))


func _draw_unit(key: String, area: Rect2) -> void:
	for row in ceili(area.size.y / TILE):
		for column in ceili(area.size.x / TILE):
			var size := Vector2(minf(TILE, area.size.x - column * TILE), minf(TILE, area.size.y - row * TILE))
			var destination := Rect2(area.position + Vector2(column, row) * TILE, size)
			var texture: Texture2D = floor_textures[posmod(column * 3 + row * 7 + column * row, 4)]
			draw_texture_rect_region(texture, destination, Rect2(Vector2.ZERO, size), Color(0.75, 0.75, 0.86))
			if show_grid:
				draw_rect(destination, Color(0.9, 0.8, 0.6, 0.35), false, 1)
	var state := draw_state(key, area)
	if state.is_empty():
		return
	# The original painted orientation is used verbatim, with translation only.
	draw_texture(textures[key], state["position"])
	if show_grid:
		var anchor: Vector2 = state["anchor_world"]
		var mouth: Vector2 = state["position"] + point(frames[key]["mouth"])
		var socket: Vector2 = state["position"] + point(frames[key]["body_socket"])
		draw_circle(anchor, 2, Color("fff0b1"))
		draw_circle(mouth, 2, Color("efb8e5"))
		draw_circle(socket, 2, Color("8bd9db"))
		draw_line(anchor, anchor + Vector2(heading_for(key)) * 20, Color("fff0b1"), 1)
