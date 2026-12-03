extends Control
## Full assembled-frame art study. There is no deforming or separately fitted anatomy.

const MANIFEST_PATH := "res://art/exports/charlie-2d-master-v1/manifest.json"
const ART_DIRECTORY := "res://art/exports/charlie-2d-master-v1/"
const BACKGROUND := Color("28232e")

var manifest: Dictionary = {}
var frames: Array[Texture2D] = []
var frame_size := Vector2i(320, 320)
var frame_spacing := 6.0
var fps := 12.0
var base_speed := 72.0
var speed := 72.0
var travel_distance := 0.0
var paused := false
var loop := false
var viewport := SubViewport.new()
var sprite := Sprite2D.new()
var status := Label.new()
var speed_picker: OptionButton
var scrub := HSlider.new()
var play_button: Button
var native_view := TextureRect.new()
var enlarged_view := TextureRect.new()
var errors := PackedStringArray()
var _updating_controls := false


func _ready() -> void:
	get_window().content_scale_size = Vector2i(1200, 1040)
	_load_art()
	_build_viewport()
	_build_ui()
	refresh()


func _load_art() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		errors.append("Missing assembled artwork manifest.")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not parsed is Dictionary:
		errors.append("Artwork manifest must be a JSON object.")
		return
	manifest = parsed
	var dimensions: Array = manifest.get("frame_size", [320, 320])
	frame_size = Vector2i(int(dimensions[0]), int(dimensions[1]))
	fps = float(manifest.get("fps", 12.0))
	frame_spacing = float(manifest.get("frame_spacing_px", 6.0))
	base_speed = fps * frame_spacing
	speed = base_speed
	if fps <= 0.0 or frame_spacing <= 0.0:
		errors.append("Frame timing and travel spacing must be positive.")
		return
	for frame: Dictionary in manifest.get("frames", []):
		var path := ART_DIRECTORY + str(frame.get("file", ""))
		var texture := load(path) as Texture2D
		if texture == null:
			errors.append("Cannot load assembled frame: " + path)
			continue
		if Vector2i(texture.get_size()) != frame_size:
			errors.append("Frame has a different canvas: " + path)
		frames.append(texture)
	if frames.is_empty():
		errors.append("No assembled frames are available.")


func _build_viewport() -> void:
	viewport.name = "AssembledArtViewport"
	viewport.size = frame_size
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	var background := ColorRect.new()
	background.size = Vector2(frame_size)
	background.color = BACKGROUND
	viewport.add_child(background)
	sprite.name = "CompletePaintedCharlie"
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	viewport.add_child(sprite)


func _label(text: String, size_px: int = 16, color: Color = Color("e8e2d7")) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size_px)
	result.modulate = color
	return result


func _button(text: String, callback: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.pressed.connect(callback)
	return result


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color("17141d")
	add_child(background)
	var ui := VBoxContainer.new()
	ui.position = Vector2(24, 18)
	ui.add_theme_constant_override("separation", 10)
	add_child(ui)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 32)
	ui.add_child(header)
	var introduction := VBoxContainer.new()
	header.add_child(introduction)
	introduction.add_child(_label("CHARLIE / 2D TURN STUDY", 25))
	introduction.add_child(_label("Complete painted poses · fixed camera · bare neck", 16, Color("b9c4ab")))
	var reference_column := VBoxContainer.new()
	header.add_child(reference_column)
	reference_column.add_child(_label("Original artwork reference", 14))
	var reference := TextureRect.new()
	var reference_path := str(manifest.get("reference", "res://art/exports/arena-review-v4/charlie-east-finish-v1.png"))
	var reference_texture := load(reference_path) as Texture2D
	if reference_texture != null:
		reference.texture = reference_texture
		reference.custom_minimum_size = reference_texture.get_size()
		reference.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reference_column.add_child(reference)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	ui.add_child(controls)
	play_button = _button("Pause", toggle_playback)
	controls.add_child(play_button)
	controls.add_child(_button("Restart", restart))
	controls.add_child(_button("Previous frame", func() -> void: step_frame(-1)))
	controls.add_child(_button("Next frame", func() -> void: step_frame(1)))
	var loop_button := CheckButton.new()
	loop_button.text = "Repeat study"
	loop_button.toggled.connect(func(value: bool) -> void: loop = value)
	controls.add_child(loop_button)
	speed_picker = OptionButton.new()
	for rate in [0.25, 0.5, 1.0, 2.0]:
		speed_picker.add_item("%s× speed" % str(rate))
	speed_picker.select(2)
	speed_picker.item_selected.connect(func(index: int) -> void: set_speed(base_speed * [0.25, 0.5, 1.0, 2.0][index]))
	controls.add_child(speed_picker)
	scrub.custom_minimum_size = Vector2(960, 24)
	scrub.min_value = 0.0
	scrub.max_value = maxf(1.0, total_distance())
	scrub.step = 0.01
	scrub.value_changed.connect(func(value: float) -> void:
		if not _updating_controls:
			set_paused(true)
			seek_distance(value)
	)
	ui.add_child(scrub)
	ui.add_child(status)
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation", 24)
	ui.add_child(views)
	for factor in [1, 2]:
		var column := VBoxContainer.new()
		column.add_child(_label("Actual game pixels / 1×" if factor == 1 else "Pixel inspection / 2×", 14))
		var screen := native_view if factor == 1 else enlarged_view
		screen.texture = viewport.get_texture()
		screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		screen.custom_minimum_size = Vector2(frame_size * factor)
		screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		screen.stretch_mode = TextureRect.STRETCH_SCALE
		column.add_child(screen)
		views.add_child(column)
	ui.add_child(_label("Art prototype: one authored movement. Direction coverage, reusable pieces and live steering remain later steps.", 14, Color("b5a8bd")))
	ui.add_child(_label("Space: pause/play · Left/Right: one painted frame · Home: restart", 14, Color("b5a8bd")))


func total_distance() -> float:
	return float(frames.size()) * frame_spacing


func duration() -> float:
	return total_distance() / maxf(speed, 0.001)


func frame_count() -> int:
	return frames.size()


func current_frame() -> int:
	if frames.is_empty():
		return -1
	return clampi(int(floor(travel_distance / frame_spacing + 0.000001)), 0, frames.size() - 1)


func seek(time_seconds: float) -> void:
	seek_distance(maxf(time_seconds, 0.0) * speed)


func seek_distance(distance_px: float) -> void:
	if loop and total_distance() > 0.0:
		travel_distance = fposmod(distance_px, total_distance())
	else:
		travel_distance = clampf(distance_px, 0.0, total_distance())
	refresh()


func set_speed(pixels_per_second: float) -> void:
	speed = maxf(0.001, pixels_per_second)
	if speed_picker != null:
		var multipliers := [0.25, 0.5, 1.0, 2.0]
		for index in multipliers.size():
			if is_equal_approx(speed, base_speed * float(multipliers[index])):
				speed_picker.select(index)
	refresh()


func set_paused(value: bool) -> void:
	paused = value
	refresh()


func toggle_playback() -> void:
	if paused and not loop and travel_distance >= total_distance():
		restart()
	else:
		set_paused(not paused)


func restart() -> void:
	travel_distance = 0.0
	paused = false
	refresh()


func step_frame(direction: int) -> void:
	paused = true
	seek_distance(float(clampi(current_frame() + direction, 0, frames.size() - 1)) * frame_spacing)


func _process(delta: float) -> void:
	if paused or frames.is_empty():
		return
	seek_distance(travel_distance + maxf(delta, 0.0) * speed)
	if not loop and travel_distance >= total_distance():
		set_paused(true)


func refresh() -> void:
	var index := current_frame()
	if index >= 0:
		sprite.texture = frames[index]
	_updating_controls = true
	scrub.set_value_no_signal(travel_distance)
	_updating_controls = false
	play_button.text = "Play" if paused else "Pause"
	if errors.is_empty():
		status.text = "Painted frame %02d / %02d   ·   travel %.1f px   ·   %.1f fps at normal speed" % [index + 1, frames.size(), travel_distance, fps]
	else:
		status.text = " / ".join(errors)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SPACE:
			toggle_playback()
		KEY_LEFT:
			step_frame(-1)
		KEY_RIGHT:
			step_frame(1)
		KEY_HOME:
			restart()
