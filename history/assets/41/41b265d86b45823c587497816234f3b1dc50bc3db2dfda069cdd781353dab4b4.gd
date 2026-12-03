extends Control
## Browser-sized controls around an unchanged 744 × 764 review canvas.

const StaticReview := preload("res://presentation/arena_review_v4.tscn")
const MotionReview := preload("res://presentation/arena_motion_review.tscn")
const ART_RECT := Rect2i(228, 68, 744, 764)

var review: Node2D
var board_view := SubViewport.new()
var board_image := TextureRect.new()
var layout := VBoxContainer.new()
var toolbar := GridContainer.new()
var mode_picker := OptionButton.new()
var language_picker := OptionButton.new()
var pause_button := Button.new()
var restart_button := Button.new()
var grid_button := CheckButton.new()
var shadows_button := CheckButton.new()
var title := Label.new()
var status := Label.new()
var motion_mode := false
var issues := PackedStringArray()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("221822")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layout)
	layout.add_theme_constant_override("separation", 8)
	layout.add_child(title)
	title.add_theme_font_size_override("font_size", 22)
	layout.add_child(toolbar)
	toolbar.add_theme_constant_override("h_separation", 8)
	toolbar.add_theme_constant_override("v_separation", 6)
	for control: Control in [mode_picker, language_picker, pause_button, restart_button, grid_button, shadows_button]:
		control.custom_minimum_size = Vector2(0, 44)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		toolbar.add_child(control)
	mode_picker.item_selected.connect(func(index: int) -> void: set_motion_mode(index == 1))
	language_picker.add_item("English")
	language_picker.add_item("Français")
	language_picker.item_selected.connect(func(index: int) -> void: set_language("fr" if index == 1 else "en"))
	language_picker.select(1 if TranslationServer.get_locale().begins_with("fr") else 0)
	pause_button.pressed.connect(toggle_pause)
	restart_button.pressed.connect(restart)
	grid_button.toggled.connect(func(enabled: bool) -> void: review.set_grid(enabled))
	shadows_button.button_pressed = true
	shadows_button.toggled.connect(func(enabled: bool) -> void: review.set_shadows(enabled))
	board_view.size = ART_RECT.size
	board_view.disable_3d = true
	board_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(board_view)
	board_image.texture = board_view.get_texture()
	board_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	board_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(board_image)
	layout.add_child(status)
	status.custom_minimum_size.y = 48
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	get_window().focus_exited.connect(pause_for_focus_loss)
	layout.minimum_size_changed.connect(_apply_layout_bounds)
	resized.connect(_fit_layout)
	set_motion_mode(false)
	_fit_layout()
	if issues.is_empty():
		print("Web review ready · locale=" + TranslationServer.get_locale())
		if OS.has_feature("web"):
			_notify_browser_ready.call_deferred()
	else:
		push_error("Web review resource failure: " + str(issues))
		if OS.has_feature("web"):
			JavaScriptBridge.eval("window.dispatchEvent(new Event('sinaps-review-failed'))")


func _notify_browser_ready() -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	JavaScriptBridge.eval("window.dispatchEvent(new Event('sinaps-review-ready'))")


func _fit_layout() -> void:
	toolbar.columns = 6 if size.x >= 800 else (3 if size.x >= 620 else (2 if size.x >= 360 else 1))
	title.add_theme_font_size_override("font_size", 20 if size.x < 360 else 22)
	status.custom_minimum_size.y = 24 if size.y < 500 else 48
	_apply_layout_bounds()


func _apply_layout_bounds() -> void:
	# Reapply after translated text or column changes alter container minimums.
	# Otherwise a previous portrait minimum can survive a landscape resize.
	layout.position = Vector2(12, 12)
	layout.size = (size - Vector2(24, 24)).max(Vector2.ONE)


func set_motion_mode(enabled: bool) -> void:
	if review != null:
		board_view.remove_child(review)
		review.queue_free()
	motion_mode = enabled
	review = (MotionReview if enabled else StaticReview).instantiate()
	board_view.add_child(review)
	# The native scenes set their own window scale. The browser wrapper uses
	# viewport pixels for readable controls and crops only the original art panel.
	get_window().content_scale_size = Vector2i.ZERO
	review.position = -Vector2(ART_RECT.position)
	review.set_clean_capture()
	review.set_process_unhandled_key_input(false)
	issues = review.issues.duplicate()
	if not enabled:
		review._select_review_mode(3)
	review.set_grid(grid_button.button_pressed)
	review.set_shadows(shadows_button.button_pressed)
	_refresh_labels()


func set_language(locale: String) -> void:
	TranslationServer.set_locale(locale)
	language_picker.select(1 if locale.begins_with("fr") else 0)
	_refresh_labels()


func toggle_pause() -> void:
	if motion_mode and issues.is_empty():
		review.set_motion_paused(review.motion.playing)
		_refresh_labels()


func restart() -> void:
	if motion_mode and issues.is_empty():
		review.reset_motion()
		_refresh_labels()


func pause_for_focus_loss() -> void:
	if motion_mode and issues.is_empty():
		review.set_motion_paused(true)
		_refresh_labels()


func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_for_focus_loss()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or review == null:
		return
	match event.keycode:
		KEY_SPACE: toggle_pause()
		KEY_R: restart()
		KEY_G: grid_button.button_pressed = not grid_button.button_pressed
		KEY_O: shadows_button.button_pressed = not shadows_button.button_pressed


func _process(_delta: float) -> void:
	if review != null:
		_refresh_status()


func _refresh_labels() -> void:
	title.text = "SINAPS · " + tr("Twilight Forest")
	mode_picker.clear()
	mode_picker.add_item(tr("Static review"))
	mode_picker.add_item(tr("Motion study"))
	mode_picker.select(1 if motion_mode else 0)
	mode_picker.tooltip_text = tr("Review mode")
	language_picker.tooltip_text = tr("Language")
	grid_button.text = tr("Grid")
	shadows_button.text = tr("Shadows")
	restart_button.text = tr("Restart")
	pause_button.disabled = not motion_mode or not issues.is_empty()
	restart_button.disabled = pause_button.disabled
	if motion_mode and issues.is_empty():
		review._refresh_motion()
	_refresh_status()


func _refresh_status() -> void:
	if not issues.is_empty():
		status.text = tr("The review could not load. Reload to try again.")
		return
	pause_button.text = tr("Pause") if not motion_mode or review.motion.playing else tr("Resume")
	if motion_mode:
		status.text = review._status.text.replace("\n", " · ")
	else:
		status.text = tr("Fixed visual reference")
