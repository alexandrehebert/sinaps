extends Control
## Tools for inspecting the native render and the registered source poses.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Preview := preload("res://debug/sluice/sluice_debug_preview.gd")
const Motion := preload("res://game/sluice/sluice_movement.gd")
const DIFF_SHADER := preload("res://debug/sluice/sluice_debug_diff.gdshader")
const ComparisonExport := preload("res://debug/sluice/sluice_comparison_export.gd")
const PortalGame := preload("res://game/sluice/play/sluice_game.gd")
const Forage := preload("res://game/sluice/play/sluice_forage_catalog.gd")
const PORTAL_GAME_SCENE := preload("res://debug/sluice/sluice_large_map.tscn")
const PORTAL_GAME_SIZE := Vector2i(714, 672)
const Mode := Preview.Mode
const DEFAULT_BANDANA := Color("e09139")
const SPEEDS := [0.125, 0.25, 0.5, 1.0, 2.0, 4.0]
const ZOOMS := [0.0, 1.0, 2.0, 3.0]
const PANEL_TITLES := ["Artwork", "Static reconstruction", "Live Godot", "Pixel diff"]
const LAYOUTS := [[0, 1, 2, 3], [0, 2], [1, 2], [2, 3], [3]]
const FORAGE_COLUMNS := 7
const FORAGE_CARD_WIDTH := 124
const FORAGE_GAP := 8

var _route := Routes.Id.DOWN_LEFT
var _mode := Mode.PLAY
var _play_frame := 0
var _speed := 1.0
var _gain := 3.0
var _revision := 0
var _ready_to_render := false
var _playing := false
var _requested_game: Callable
var _portal_frame: Control
var _portal_container: SubViewportContainer
var _portal_button: Button
var _large_map_button: Button
var _forage_button: Button
var _forage_gallery: VBoxContainer
var _forage_grid: GridContainer
var _showing_upright := false
var _center: CenterContainer

var _route_picker: OptionButton
var _view_picker: OptionButton
var _layout_picker: OptionButton
var _zoom_picker: OptionButton
var _gain_picker: OptionButton
var _movement_picker: OptionButton
var _wobble_picker: OptionButton
var _timeline: HSlider
var _frame_label: Label
var _status: Label
var _play_button: Button
var _reload_art_button: Button
var _loop: CheckButton
var _guides: CheckButton
var _bandana: CheckButton
var _snake_picker: OptionButton
var _shadow: CheckButton
var _outline: CheckButton
var _cream: CheckButton
var _portals: CheckButton
var _key_exit_picker: OptionButton
var _color := ColorPickerButton.new()
var _grid := GridContainer.new()
var _cards: Array[VBoxContainer]
var _panels: Array[Control]
var _images: Array[TextureRect]
var _overlays: Array[TextureRect]
var _live_atlas := AtlasTexture.new()
var _diff_material := ShaderMaterial.new()
var _save_dialog := FileDialog.new()

@onready var _preview: Preview = $Preview
@onready var _scroll: ScrollContainer = $Shell/Workspace/PreviewScroll
@onready var _controls: VBoxContainer = $Shell/Workspace/Inspector/Controls


func _ready() -> void:
	var window := get_window()
	window.title = ProjectSettings.get_setting("application/config/name")
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if not Engine.is_embedded_in_editor():
		var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
		window.min_size = Vector2i(900, 620)
		if usable.has_area():
			window.size = usable.size - Vector2i(24, 56)
			window.position = usable.position + (usable.size - window.size) / 2
		else:
			window.size = Vector2i(1600, 1040)
	_route = SceneFlow.take_debug_route(get_tree())
	_diff_material.shader = DIFF_SHADER
	_live_atlas.atlas = _preview.get_texture()
	_live_atlas.filter_clip = true
	_diff_material.set_shader_parameter("live_texture", _preview.get_texture())
	_build_interface()
	_change_layout(0)
	_select_route(_route)


func _build_interface() -> void:
	var header := _row(_controls)
	_text(header, "Debug", 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var compact_game := _button(header, "Game", _return_to_game)
	compact_game.tooltip_text = "Play the compact board with the upright blue and orange portals."
	_large_map_button = _button(header, "Play large map", _open_large_map)
	_large_map_button.tooltip_text = "Play the full 11 × 8 board with the floor portals, key, and exit (F2)."
	var playtests := _row(_controls)
	_portal_button = _button(playtests, "Play upright portals", _toggle_upright_preview)
	_button(playtests, "Biome court", _open_biome_court).name = "BiomeCourtButton"
	_forage_button = _button(playtests, "Forage gallery", _toggle_forage_gallery)
	_forage_button.name = "ForageGalleryButton"
	_status = _text(_controls, "", 13)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 42
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var view := _section("View")
	var navigation := _row(view)
	_route_picker = OptionButton.new()
	for route in Routes.ROUTES:
		_route_picker.add_item(Routes.title(Routes.ROUTES[route]), route)
	_route_picker.item_selected.connect(func(index: int) -> void:
		_route_picker.release_focus()
		_select_route(_route_picker.get_item_id(index)))
	navigation.add_child(_route_picker)
	_view_picker = _options(navigation, ["Playback", "Compare entry", "Compare 45°", "Compare exit"], _pick_mode)
	_view_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var comparison := _row(view)
	_layout_picker = _options(comparison, ["Four panels", "Artwork / Live", "Static / Live", "Live / Diff", "Diff only"], _change_layout)
	_layout_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zoom_picker = _options(comparison, ["Fit", "1×", "2×", "3×"], _change_layout)
	var diff := _row(view)
	_text(diff, "Diff gain")
	_gain_picker = _options(diff, ["1×", "3×", "8×", "16×"], _select_gain)
	_gain_picker.select(1)

	var playback := _section("Playback")
	var transport := _row(playback)
	_play_button = _button(transport, "Play", _toggle_playback)
	_play_button.custom_minimum_size.x = 64
	_button(transport, "Reset", _reset)
	_button(transport, "−1", func() -> void: _step(-1))
	_button(transport, "+1", func() -> void: _step(1))
	_loop = _toggle(transport, "Loop", false, _ignore_toggle)
	var motion := _row(playback)
	_text(motion, "Speed")
	var speed_picker := _options(motion, ["⅛×", "¼×", "½×", "1×", "2×", "4×"], _select_speed)
	speed_picker.select(3)
	_movement_picker = _options(motion, Motion.LABELS, _select_movement)
	_movement_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_movement_picker.name = "Movement"
	_movement_picker.tooltip_text = "Movement style for route playback. All styles use the selected speed."
	var scrub := _row(playback)
	_timeline = HSlider.new()
	_timeline.name = "PlaybackFrame"
	_timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timeline.custom_minimum_size.x = 105
	_timeline.step = 1
	_timeline.value_changed.connect(func(value: float) -> void: _seek(roundi(value)))
	_timeline.drag_ended.connect(func(_changed: bool) -> void: _timeline.release_focus())
	scrub.add_child(_timeline)
	_frame_label = _text(scrub, "", 14)
	_frame_label.custom_minimum_size.x = 122

	var appearance := _section("Layers")
	var layers := _row(appearance)
	_guides = _toggle(layers, "Guides", true, _set_guide_visibility)
	_shadow = _toggle(layers, "Shadow", true, _toggle_layer)
	_outline = _toggle(layers, "Outline", true, _toggle_layer)
	_outline.tooltip_text = "Show the generated body and head outline"
	layers = _row(appearance)
	_bandana = _toggle(layers, "Bandana", true, _toggle_layer)
	_color.color = DEFAULT_BANDANA
	_color.edit_alpha = false
	_color.custom_minimum_size.x = 42
	_color.tooltip_text = "Bandana color for the live render"
	_color.color_changed.connect(func(_color_value: Color) -> void: _apply_layers())
	_color.popup_closed.connect(_color.release_focus)
	layers.add_child(_color)
	_cream = _toggle(layers, "Cream", true, _toggle_layer)
	var snake_row := _row(appearance)
	_text(snake_row, "Snake", 14)
	_snake_picker = _options(snake_row, Bandanas.NAMES, _select_snake)
	_snake_picker.select(Bandanas.DEFAULT)
	_button(_row(appearance), "Reset layers", _reset_layers)

	var preview := _section("Preview")
	var preview_settings := _row(preview)
	_portals = _toggle(preview_settings, "Portals", true, _preview.set_portals_visible)
	_portals.tooltip_text = "Show the upright blue and orange portals in the playback board's side lane."
	_text(preview_settings, "Wobble")
	_wobble_picker = _options(preview_settings, Preview.Wobble.LABELS, _select_wobble)
	_wobble_picker.name = "Wobble"
	_wobble_picker.select(_preview.wobble_mode)
	_wobble_picker.tooltip_text = "Body, tail, and bandana motion. Retro holds each pose for several frames."
	preview_settings = _row(preview)
	_text(preview_settings, "Key and exit")
	_key_exit_picker = _options(preview_settings, ["Hidden", "Key on floor", "Key carried", "Door open"], _preview.set_key_exit_state)
	_key_exit_picker.select(Preview.KeyExit.FLOOR)
	_key_exit_picker.tooltip_text = "Preview the pickup, Charlie carrying the key, and the open exit on the playback board."

	var actions := _row(_controls)
	_reload_art_button = _button(actions, "Reload art", _reload_art)
	_reload_art_button.tooltip_text = "Read saved PNGs again and keep the selected turn and frame."
	_button(actions, "Export PNG", _request_export)

	_center = CenterContainer.new()
	_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_center)
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 10)
	_center.add_child(_grid)
	for index in range(PANEL_TITLES.size()):
		_add_panel(index)
	_images[3].material = _diff_material
	_scroll.resized.connect(_fit_panels)
	_save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_save_dialog.filters = PackedStringArray(["*.png ; PNG image"])
	_save_dialog.file_selected.connect(_save_png)
	add_child(_save_dialog)


func _add_panel(index: int) -> void:
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 4)
	_grid.add_child(card)
	_text(card, PANEL_TITLES[index], 15)
	var panel := Control.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(_inspect_pixel.bind(panel))
	card.add_child(panel)
	_cards.append(card)
	_panels.append(panel)
	_images.append(_panel_texture(panel))
	_overlays.append(_panel_texture(panel))


func _panel_texture(panel: Control) -> TextureRect:
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return image


func _select_route(route: Routes.Id) -> void:
	_route = route
	_play_frame = 0
	_route_picker.select(_route_picker.get_item_index(route))
	_preview.use_route(route)
	_timeline.max_value = _preview.last_frame()
	_pick_mode(_mode)


func _pick_mode(mode: Mode) -> void:
	_show_mode(mode)


func _reload_art() -> void:
	if not _ready_to_render:
		return
	var resume := _playing and not _preview.finished()
	_preview.reload_art(_route)
	_show_mode(_mode, resume, true)


func _show_mode(mode: Mode, resume := false, reloaded_art := false) -> void:
	_revision += 1
	var revision := _revision
	_ready_to_render = false
	_playing = false
	_mode = mode
	_view_picker.select(mode)
	_preview.pause()
	_status.text = "Rendering native pose…"
	_sync_transport()
	_apply_layers()
	if not await _preview.show_mode(mode, _play_frame) or revision != _revision:
		return
	_ready_to_render = true
	_live_atlas.region = Rect2(_preview.native_region)
	_diff_material.set_shader_parameter("live_origin", Vector2(_preview.native_region.position) / Vector2(_preview.size))
	_diff_material.set_shader_parameter("live_span", Vector2(_preview.native_region.size) / Vector2(_preview.size))
	_images[0].texture = _preview.artwork
	_images[1].texture = _preview.reconstruction
	_images[2].texture = _live_atlas
	_images[3].texture = _preview.artwork
	for guides in _overlays:
		guides.texture = _preview.guides()
	_set_guide_visibility(_guides.button_pressed)
	_change_layout(0)
	_sync_transport()
	_show_status()
	if resume:
		_start_playback()
	if reloaded_art:
		var failures := _preview.art_reload_failures
		_reload_art_button.tooltip_text = "Art reloaded. The selected turn and frame are preserved."
		if not failures.is_empty():
			_reload_art_button.tooltip_text = "Kept previous art for unreadable or resized PNGs:\n" + "\n".join(failures)
		_status.text = ("Art reloaded" if failures.is_empty() else "Some art could not reload. Hover Reload art for details.") + "  ·  " + _status.text
	if _requested_game.is_valid():
		_open_game_when_ready.call_deferred()


func _change_layout(_index: int) -> void:
	var comparing := _mode != Mode.PLAY
	_layout_picker.disabled = not comparing
	_gain_picker.disabled = not comparing
	_portals.disabled = comparing
	_key_exit_picker.disabled = comparing
	var visible_panels: Array = LAYOUTS[_layout_picker.selected] if comparing else [2]
	_grid.columns = mini(2, visible_panels.size())
	for index in range(_cards.size()):
		_cards[index].visible = index in visible_panels
	_overlays[2].anchor_right = 1.0 if comparing else float(Preview.Game.PANEL_SIZE.x) / Preview.PLAYBACK_SIZE.x
	_fit_panels()


func _fit_panels() -> void:
	if _forage_gallery != null:
		_forage_grid.columns = clampi(floori((_scroll.size.x - 20) / (FORAGE_CARD_WIDTH + FORAGE_GAP)), 1, FORAGE_COLUMNS)
		return
	if _portal_frame != null:
		var native_size := Vector2(PORTAL_GAME_SIZE)
		var available := Vector2(_scroll.size - Vector2(22, 22)) / native_size
		var zoom := clampf(minf(available.x, available.y), 0.2, 1.0)
		_portal_frame.custom_minimum_size = (native_size * zoom).ceil()
		_portal_container.scale = Vector2.ONE * zoom
		return
	if _zoom_picker == null:
		return
	var native_size := Vector2(Preview.PLAYBACK_SIZE if _mode == Mode.PLAY else Preview.Game.PANEL_SIZE)
	var zoom: float = ZOOMS[_zoom_picker.selected]
	if zoom == 0.0:
		var count: int = 1 if _mode == Mode.PLAY else LAYOUTS[_layout_picker.selected].size()
		var columns := mini(2, count)
		var rows := ceili(float(count) / columns)
		var available := _scroll.size - Vector2(22, 22)
		var width := (available.x - (columns - 1) * 14) / columns
		var height := (available.y - (rows - 1) * 10) / rows - 25
		zoom = maxf(minf(width / native_size.x, height / native_size.y), 0.2)
	for panel in _panels:
		panel.custom_minimum_size = (native_size * zoom).floor()


func _physics_process(delta: float) -> void:
	if not _playing or not _ready_to_render:
		return
	if _preview.finished():
		if not _loop.button_pressed:
			_stop_playback()
			return
		_preview.seek(0)
		_preview.play()
	_preview.advance(delta * _speed)
	_play_frame = _preview.current_frame()
	_sync_transport()
	_show_status()


func _toggle_playback() -> void:
	if not _ready_to_render:
		return
	if _playing:
		_stop_playback()
	elif _mode != Mode.PLAY:
		_show_mode(Mode.PLAY, true)
	else:
		_start_playback()


func _start_playback() -> void:
	if _preview.finished():
		_preview.seek(0)
		_play_frame = 0
	_preview.play()
	_playing = true
	_sync_transport()
	_show_status()


func _stop_playback() -> void:
	_playing = false
	_preview.pause()
	_sync_transport()
	_show_status()


func _seek(frame: int) -> void:
	_play_frame = clampi(frame, 0, _preview.last_frame())
	if not _ready_to_render or _mode != Mode.PLAY:
		_show_mode(Mode.PLAY)
		return
	_preview.seek(_play_frame)
	_stop_playback()


func _step(direction: int) -> void:
	if _ready_to_render:
		_seek(_display_frame() + direction)


func _reset() -> void:
	_seek(0)


func _display_frame() -> int:
	match _mode:
		Mode.ENTRY:
			return 0
		Mode.DIAGONAL:
			return Preview.DIAGONAL_FRAME
		Mode.EXIT:
			return _preview.last_frame()
		_:
			return _play_frame


func _sync_transport() -> void:
	var frame := _display_frame()
	_timeline.set_value_no_signal(frame)
	match _mode:
		Mode.ENTRY:
			_frame_label.text = "Entry reference"
		Mode.EXIT:
			_frame_label.text = "Exit reference"
		_:
			_frame_label.text = "Frame %d / %d" % [frame, _preview.last_frame()]
	_play_button.text = "Pause" if _playing else "Play"
	_play_button.disabled = not _ready_to_render
	_reload_art_button.disabled = not _ready_to_render
	_movement_picker.disabled = _mode != Mode.PLAY
	_wobble_picker.disabled = _mode != Mode.PLAY
	_snake_picker.disabled = _mode != Mode.PLAY


func _show_status() -> void:
	if not _ready_to_render or _portal_container != null or _forage_gallery != null:
		return
	if _mode == Mode.PLAY:
		var state := "Tail clear" if _preview.finished() else ("Playing" if _playing else "Paused")
		_status.text = "%s  ·  Space play/pause  ·  [ / ] step  ·  F1 return to game" % state
	else:
		var registration := "Registered 45° pose" if _mode == Mode.DIAGONAL else "Registered artwork rail"
		_status.text = "%s  ·  %s  ·  Click a panel to inspect a pixel" % [registration, _preview.artwork_origin()]


func _select_speed(index: int) -> void:
	_speed = SPEEDS[index]


func _select_movement(index: int) -> void:
	_preview.set_movement(index as Motion.Mode)


func _select_wobble(index: int) -> void:
	_preview.set_wobble(index as Preview.Wobble.Mode)


func _select_snake(index: int) -> void:
	_color.color = Bandanas.COLORS[index]
	_apply_layers()


func _select_gain(index: int) -> void:
	var gains := [1.0, 3.0, 8.0, 16.0]
	_gain = gains[index]
	_diff_material.set_shader_parameter("gain", _gain)


func _set_guide_visibility(active: bool) -> void:
	for guides in _overlays:
		guides.visible = active


func _toggle_layer(_enabled: bool) -> void:
	_apply_layers()


func _ignore_toggle(_enabled: bool) -> void:
	pass


func _apply_layers() -> void:
	var index := _snake_picker.selected
	var profile: String = Bandanas.ART_PROFILES[index] if _mode == Mode.PLAY else ""
	var color := DEFAULT_BANDANA if _mode != Mode.PLAY and index != Bandanas.DEFAULT else _color.color
	_preview.set_bandana(_bandana.button_pressed, color, profile)
	_preview.set_layers(_shadow.button_pressed, _outline.button_pressed, _cream.button_pressed)


func _reset_layers() -> void:
	for toggle in [_guides, _bandana, _shadow, _outline, _cream, _portals]:
		toggle.set_pressed_no_signal(true)
	_color.color = Bandanas.COLORS[_snake_picker.selected]
	_set_guide_visibility(true)
	_preview.set_portals_visible(true)
	_apply_layers()


func _inspect_pixel(event: InputEvent, panel: Control) -> void:
	if not _ready_to_render or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var native_size := _preview.native_region.size
	var pixel := Vector2i((event.position / panel.size * Vector2(native_size)).floor())
	pixel = pixel.clamp(Vector2i.ZERO, native_size - Vector2i.ONE)
	var live := _preview.read_live().get_pixelv(pixel)
	var values := "%d, %d  ·  Live #%s" % [pixel.x, pixel.y, live.to_html(false)]
	if _mode != Mode.PLAY:
		var artwork := _preview.artwork.get_image().get_pixelv(pixel)
		var static_pixel := _preview.reconstruction.get_image().get_pixelv(pixel)
		var change := Vector3(artwork.r - live.r, artwork.g - live.g, artwork.b - live.b).abs()
		values += "  ·  Artwork #%s  ·  Static #%s  ·  Δ RGB %d / %d / %d" % [
			artwork.to_html(false), static_pixel.to_html(false),
			roundi(change.x * 255), roundi(change.y * 255), roundi(change.z * 255)]
	_status.text = values


func _request_export() -> void:
	if not _ready_to_render:
		return
	if _playing:
		_stop_playback()
	_save_dialog.current_file = "foxtrot-%s-%s.png" % [Routes.ROUTES[_route].name, Mode.keys()[_mode].to_lower()]
	_save_dialog.popup_centered_ratio(0.78)


func _save_png(path: String) -> void:
	var image := export_image()
	var result := image.save_png(path)
	_status.text = "Saved %s" % path.get_file() if result == OK else "Could not save %s" % path.get_file()


func export_image() -> Image:
	var live := _preview.read_live()
	var guide := _preview.guides().get_image() if _guides.button_pressed else null
	if _mode == Mode.PLAY:
		return ComparisonExport.playback(live, guide)
	return ComparisonExport.comparison(_preview.artwork.get_image(), _preview.reconstruction.get_image(),
		live, guide, _gain)


func _open_large_map() -> void:
	_toggle_portal_board(false)


func _toggle_upright_preview() -> void:
	_toggle_portal_board(true)


func _toggle_portal_board(upright: bool) -> void:
	_close_forage_gallery()
	if _portal_container != null:
		var same_board := _showing_upright == upright
		_close_portal_board()
		if same_board:
			return

	_stop_playback()
	_showing_upright = upright
	_portal_frame = Control.new()
	_center.add_child(_portal_frame)
	_portal_container = SubViewportContainer.new()
	_portal_container.name = "UprightPortalBoard" if upright else "FloorPortalBoard"
	_portal_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portal_container.focus_mode = Control.FOCUS_ALL
	var viewport := SubViewport.new()
	viewport.size = PORTAL_GAME_SIZE
	_portal_container.add_child(viewport)
	_portal_frame.add_child(_portal_container)

	var game := PORTAL_GAME_SCENE.instantiate() as PortalGame
	game.upright_portals = upright
	game.debug_return_requested.connect(_close_portal_board, CONNECT_DEFERRED)
	viewport.add_child(game)
	_grid.hide()
	_fit_panels()
	var active_button := _portal_button if upright else _large_map_button
	active_button.text = "Back to turn demos"
	_status.text = "Enter blue from below or either side." if upright else "Enter either portal from any side."
	_status.text += " Arrow keys or WASD steer. F1 returns to the turn demo."
	_set_demo_controls_visible(false)
	_portal_container.grab_focus()


func _close_portal_board() -> void:
	if _portal_frame == null:
		return
	_center.remove_child(_portal_frame)
	_portal_frame.queue_free()
	_portal_frame = null
	_portal_container = null
	_grid.show()
	_portal_button.text = "Play upright portals"
	_large_map_button.text = "Play large map"
	_set_demo_controls_visible(true)
	_fit_panels()
	_show_status()


func _toggle_forage_gallery() -> void:
	if _forage_gallery != null:
		_close_forage_gallery()
		return
	_close_portal_board()
	_stop_playback()
	_grid.hide()
	_set_demo_controls_visible(false)
	_forage_button.text = "Close gallery"
	_status.text = "All %d food pickups · F1 or Esc returns to the turn demo." % Forage.Item.COUNT

	_forage_gallery = VBoxContainer.new()
	_forage_gallery.name = "ForageGallery"
	_forage_gallery.add_theme_constant_override("separation", 12)
	_center.add_child(_forage_gallery)
	_text(_forage_gallery, "Forage gallery", 24)
	_forage_grid = GridContainer.new()
	_forage_grid.add_theme_constant_override("h_separation", FORAGE_GAP)
	_forage_grid.add_theme_constant_override("v_separation", FORAGE_GAP)
	_forage_gallery.add_child(_forage_grid)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("22272e")
	card_style.set_corner_radius_all(7)
	card_style.content_margin_bottom = 6
	for item in Forage.Item.COUNT:
		var card := PanelContainer.new()
		card.custom_minimum_size.x = FORAGE_CARD_WIDTH
		card.add_theme_stylebox_override("panel", card_style)
		_forage_grid.add_child(card)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 0)
		card.add_child(content)
		var region := AtlasTexture.new()
		region.atlas = PortalGame.FORAGE
		region.region = Rect2(PortalGame.forage_idle_cel(item) * PortalGame.FORAGE_CEL, PortalGame.FORAGE_CEL)
		region.filter_clip = true
		var sprite := TextureRect.new()
		sprite.texture = region
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		sprite.custom_minimum_size.y = 88
		content.add_child(sprite)
		var name_label := _text(content, Forage.Item.keys()[item].capitalize(), 12)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fit_panels()


func _close_forage_gallery() -> void:
	if _forage_gallery == null:
		return
	_center.remove_child(_forage_gallery)
	_forage_gallery.queue_free()
	_forage_gallery = null
	_forage_grid = null
	_forage_button.text = "Forage gallery"
	_grid.show()
	_set_demo_controls_visible(true)
	_fit_panels()
	_show_status()


func _set_demo_controls_visible(active: bool) -> void:
	for index in range(_status.get_index() + 1, _controls.get_child_count()):
		(_controls.get_child(index) as Control).visible = active


func _return_to_game() -> void:
	_requested_game = SceneFlow.open_game
	_open_game_when_ready.call_deferred()


func _open_biome_court() -> void:
	_requested_game = SceneFlow.open_biome_court
	_open_game_when_ready.call_deferred()


func _open_game_when_ready() -> void:
	if _requested_game.is_valid() and _ready_to_render:
		var open_game := _requested_game
		_requested_game = Callable()
		open_game.call(get_tree(), _route)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if _portal_container != null or _forage_gallery != null:
		if event.physical_keycode in [KEY_F1, KEY_ESCAPE]:
			if _forage_gallery != null:
				_close_forage_gallery.call_deferred()
			else:
				_close_portal_board.call_deferred()
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_F2:
			_open_large_map.call_deferred()
			get_viewport().set_input_as_handled()
		return
	for route in Routes.ROUTES:
		if event.physical_keycode == SceneFlow.SHORTCUTS[route]:
			_select_route(route)
			get_viewport().set_input_as_handled()
			return
	match event.physical_keycode:
		KEY_F1:
			get_viewport().set_input_as_handled()
			_return_to_game()
			return
		KEY_F2:
			_open_large_map()
		KEY_SPACE:
			_toggle_playback()
		KEY_BRACKETLEFT:
			_step(-1)
		KEY_BRACKETRIGHT:
			_step(1)
		KEY_R:
			_reset()
		KEY_1:
			_pick_mode(Mode.ENTRY)
		KEY_2:
			_pick_mode(Mode.EXIT)
		KEY_3:
			_pick_mode(Mode.DIAGONAL)
		KEY_P:
			_pick_mode(Mode.PLAY)
		KEY_G:
			_guides.button_pressed = not _guides.button_pressed
		KEY_B:
			_bandana.button_pressed = not _bandana.button_pressed
		_:
			return
	get_viewport().set_input_as_handled()


func _section(title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("22272e")
	style.set_corner_radius_all(7)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	_controls.add_child(panel)
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)
	panel.add_child(section)
	_text(section, title, 16)
	return section


func _row(parent: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	return row


func _button(parent: Control, label: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.pressed.connect(func() -> void:
		button.release_focus()
		action.call())
	parent.add_child(button)
	return button


func _options(parent: Control, labels: Array, action: Callable) -> OptionButton:
	var options := OptionButton.new()
	for label in labels:
		options.add_item(label)
	options.item_selected.connect(func(index: int) -> void:
		options.release_focus()
		action.call(index))
	parent.add_child(options)
	return options


func _toggle(parent: Control, label: String, selected: bool, action: Callable) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.text = label
	toggle.button_pressed = selected
	toggle.toggled.connect(func(active: bool) -> void:
		toggle.release_focus()
		action.call(active))
	parent.add_child(toggle)
	return toggle


func _text(parent: Control, value: String, size_px := 14) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size_px)
	parent.add_child(label)
	return label
