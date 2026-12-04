extends Node2D
## Standalone steering demo and the scene embedded in the Debug viewport.

const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const TurnBody := preload("res://game/sluice/presentation/body/route_body.gd")
const Layout := preload("res://game/sluice/sluice_turn_layout.gd")
const Playback := preload("res://game/sluice/sluice_turn_playback.gd")
const Motion := preload("res://game/sluice/sluice_movement.gd")
const PoseRenderer := preload("res://game/sluice/presentation/sluice_pose_renderer.gd")
const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Guides := preload("res://game/sluice/presentation/turn_guides.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const View := Layout.View
const PANEL_SIZE := Layout.PANEL_SIZE
const VIEWPORT_SIZE := Layout.VIEWPORT_SIZE
const PLAY_ORIGIN := Layout.PLAY_ORIGIN
const COMPARISON_LEFT := Layout.COMPARISON_LEFT
const COMPARISON_RIGHT := Layout.COMPARISON_RIGHT
const LABEL := Color("ffe0aa")

@export var route: Routes.Id = Routes.Id.DOWN_LEFT
@export var bandana_color := Color("e09139"):
	set(value):
		bandana_color = value
		if is_node_ready():
			_bandana_picker.color = value
			renderer.set_bandana_color(value)

var embedded_preview := false
var texture_loader: Callable = ResourceLoader.load
var view := View.ENTRY
var moving: bool:
	get:
		return _playback.moving
var turn_queued: bool:
	get:
		return _playback.turn_queued
var tail_clear: bool:
	get:
		return _playback.tail_clear()
var _playback: Playback
var _movement := Motion.Mode.SMOOTH
var _references: RefCounted
var _board: Texture2D
var _live_reference := false
var _debug_available := false

@onready var renderer: PoseRenderer = $SnakePose
@onready var _guide_view: SubViewport = $GuideViewport
@onready var _guides: Guides = $GuideViewport/Guides
@onready var _play_guides: Sprite2D = $PlayGuides
@onready var _comparison_guides: Sprite2D = $ComparisonGuides
@onready var _timeline: HSlider = $TurnFrame
@onready var _bandana_picker: ColorPickerButton = $BandanaColor


func _ready() -> void:
	if not embedded_preview:
		var window := get_window()
		window.content_scale_size = VIEWPORT_SIZE
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
		if window.size != VIEWPORT_SIZE:
			window.size = VIEWPORT_SIZE
	_board = texture_loader.call(Art.BOARD_PATH) as Texture2D
	renderer.setup(route, bandana_color, texture_loader)
	_playback = Playback.new(TurnBody.START, renderer.exit_station(), TurnBody.BODY_LENGTH,
		renderer.finish_station())
	_debug_available = SceneFlow.supports_debug()
	if _debug_available:
		_create_guides()
	_create_controls()
	set_view(View.PLAY)


func _physics_process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	if view != View.PLAY or not moving:
		return
	_playback.advance(delta)
	if moving:
		renderer.advance_face(delta)
	else:
		renderer.reset_face()
	_update_pose()


func pause() -> void:
	_playback.pause()
	queue_redraw()


func seek_frame(frame: float) -> void:
	if view != View.PLAY:
		return
	_playback.seek(frame)
	renderer.reset_face()
	_update_pose()


func _update_pose() -> void:
	var displayed := _playback.display_station(_movement) if view == View.PLAY else _playback.station
	var cel := _playback.head_cel(displayed) if view == View.PLAY else (Routes.Cel.EXIT if view == View.EXIT else Routes.Cel.ENTRY)
	renderer.render_pose(displayed, cel, _playback.station)
	if view == View.PLAY:
		if _debug_available:
			_guides.show_pose(renderer.board_point(renderer.pose.ground),
				renderer.board_direction(renderer.pose.forward), renderer.gaze_direction())
		_timeline.set_value_no_signal(_playback.current_frame())
	queue_redraw()


func set_movement(movement: Motion.Mode) -> void:
	_movement = movement
	_update_pose()


func set_wobble(wobble: PoseRenderer.Wobble.Mode) -> void:
	renderer.wobble_mode = wobble
	_update_pose()


func steer(direction: String) -> void:
	if view != View.PLAY:
		return
	_playback.steer(direction, renderer.entry_facing(), renderer.exit_facing())
	queue_redraw()


func show_live_reference(enabled: bool) -> void:
	_live_reference = enabled
	var guides := renderer.configure_view(view, enabled, Layout.reference_offset(reference_facing(view)))
	if _debug_available:
		_guides.rail = guides.path
		if guides.has("socket"):
			_guides.show_pose(guides.socket, guides.direction, guides.direction)
		_play_guides.position = Vector2(PLAY_ORIGIN if view == View.PLAY else COMPARISON_LEFT)
	set_guides_visible(true)
	_update_pose()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(VIEWPORT_SIZE)), Color("322322"))
	if _playback == null:
		return
	if view == View.PLAY:
		_draw_play()
	else:
		_references.draw_comparison(self, view, _live_reference)


func _create_guides() -> void:
	_guide_view.size = PANEL_SIZE
	_guide_view.transparent_bg = true
	_guide_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if renderer.entry_facing() == "left" or route == Routes.Id.UP_RIGHT:
		_guides.legend_offset.x = PANEL_SIZE.x - 160
	if renderer.entry_facing() == "up":
		# Keep the legend clear of both the incoming column and the top exit row.
		_guides.legend_offset.y = PANEL_SIZE.y - 60
	_guides.keep_up_arrows_on_board = renderer.turns_up() or renderer.entry_facing() == "up"
	for sprite in [_play_guides, _comparison_guides]:
		sprite.texture = _guide_view.get_texture()
		sprite.centered = false
	_comparison_guides.position = Vector2(COMPARISON_RIGHT)


func _create_controls() -> void:
	_timeline.position = Vector2(PLAY_ORIGIN) + Vector2(55, 500)
	_timeline.size = Vector2(326, 24)
	_timeline.max_value = _playback.last_frame()
	_timeline.step = 1.0
	_timeline.tooltip_text = "Select a frame. Press %s to play from there, or R to reset." % renderer.exit_facing().capitalize()
	_timeline.value_changed.connect(seek_frame)
	_timeline.drag_started.connect(pause)
	_timeline.drag_ended.connect(func(_changed: bool) -> void: _timeline.release_focus())
	_bandana_picker.position = Vector2(214, 12)
	_bandana_picker.size = Vector2(40, 24)
	_bandana_picker.edit_alpha = false
	_bandana_picker.color = bandana_color
	_bandana_picker.tooltip_text = "Change the bandana color for every pose."
	_bandana_picker.color_changed.connect(func(color: Color) -> void: bandana_color = color)


func _unhandled_key_input(event: InputEvent) -> void:
	if embedded_preview or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_F1:
		get_viewport().set_input_as_handled()
		SceneFlow.open_debug(get_tree(), route)
		return
	for route_id in Routes.ROUTES:
		if event.physical_keycode == SceneFlow.SHORTCUTS[route_id]:
			get_viewport().set_input_as_handled()
			SceneFlow.open_demo(get_tree(), route_id)
			return
	match event.physical_keycode:
		KEY_1:
			set_view(View.ENTRY)
		KEY_2:
			set_view(View.EXIT)
		KEY_3:
			if view != View.PLAY:
				show_live_reference(not _live_reference)
		KEY_P:
			set_view(View.PLAY)
		KEY_B:
			renderer.set_bandana_visible(not renderer.bandana_visible())
		KEY_R:
			if view == View.PLAY:
				reset()
		_:
			for direction in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction]):
					steer(direction)
					get_viewport().set_input_as_handled()
					break
			return
	get_viewport().set_input_as_handled()


func set_view(next: Layout.View) -> void:
	if next != View.PLAY and _references == null:
		if not _debug_available:
			return
		var reference_script := load(SceneFlow.REFERENCE_BOARD) as Script
		_references = reference_script.new(route, texture_loader)
	view = next
	renderer.reset_face()
	_timeline.visible = view == View.PLAY
	_bandana_picker.visible = view == View.PLAY
	show_live_reference(false)


func set_guides_visible(active: bool) -> void:
	_play_guides.visible = active and _debug_available and not embedded_preview
	_comparison_guides.visible = _play_guides.visible and view != View.PLAY


func reset() -> void:
	seek_frame(0.0)


func play() -> void:
	steer(renderer.exit_facing())


func station() -> float:
	return _playback.station


func current_frame() -> int:
	return _playback.current_frame()


func last_frame() -> int:
	return _playback.last_frame()


func has_finished() -> bool:
	return _playback.has_finished()


func guides_visible() -> bool:
	return _play_guides.visible


func guide_texture() -> Texture2D:
	return _guide_view.get_texture()


func guide_socket() -> Vector2:
	return _guides._socket


func floor_texture() -> Texture2D:
	return _board


func floor_image() -> Image:
	return _board.get_image().get_region(Rect2i(Vector2i.ZERO, PANEL_SIZE))


func up_reference_name() -> String:
	return "up-east-lane" if route in [Routes.Id.RIGHT_UP, Routes.Id.UP_LEFT] else "up"


func reference_facing(target: Layout.View) -> String:
	return renderer.entry_facing() if target == View.ENTRY else renderer.exit_facing()


func _draw_play() -> void:
	draw_texture_rect_region(_board, Rect2(Vector2(PLAY_ORIGIN), Vector2(PANEL_SIZE)),
		Rect2(Vector2.ZERO, Vector2(PANEL_SIZE)))
	_label(Vector2(142, 29), "Bandana", 15)
	_label(Vector2(PLAY_ORIGIN.x, 30), "%s · native 1×" % Routes.title(Routes.ROUTES[route]), 19)
	var play_key: String = Steering.ARROWS[renderer.exit_facing()]
	var status := "%s Play    R Reset" % play_key
	if _playback.has_finished():
		status = "Tail clear    R Reset"
	elif moving:
		status = "Playing    R Reset"
	_label(Vector2(PLAY_ORIGIN.x + 338, 30), status, 15)
	_label(Vector2(PLAY_ORIGIN.x, 565), "Frame", 15)
	_label(Vector2(PLAY_ORIGIN.x + 394, 565), "%d / %d" % [_timeline.value, _timeline.max_value], 15)
	var row := 70
	for route_id in Routes.ROUTES:
		var turn: Dictionary = Routes.ROUTES[route_id]
		_label(Vector2(780, row), "%s  %s" % [OS.get_keycode_string(SceneFlow.SHORTCUTS[route_id]), Routes.title(turn)], 15)
		row += 23
	_label(Vector2(780, 261), "B  Toggle bandana", 15)


func _label(at: Vector2, value: String, size: int) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, LABEL)
