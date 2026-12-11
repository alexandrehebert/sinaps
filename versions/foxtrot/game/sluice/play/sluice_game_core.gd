extends Node2D
## Shared session, controls, camera and HUD; no current-world artwork.

signal debug_return_requested
signal next_level_requested(index: int)

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const StartupStyle := preload("res://game/startup/bandana/startup_style.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const ForestLevels := preload("res://game/sluice/play/sluice_forest_levels.gd")
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const FrameBudget := preload("res://game/sluice/play/sluice_frame_budget.gd")
const TouchJoystick := preload("res://game/sluice/play/touch_joystick.gd")
const Minimap := preload("res://game/sluice/play/sluice_minimap.gd")
const RunTiming := preload("res://game/sluice/play/sluice_run_timing.gd")
const ENTRANCE_SECONDS := 0.24
const COMPACT_VIEW_SIZE := Vector2i(528, 568)
# Fit Portal Crossing's width and the introductory boards' height at one scale.
const CAMPAIGN_VIEW_SIZE := Vector2i(1106, 876)
const CAMERA_EDGE_PADDING := 96.0
const HUD_MARGIN := 16.0
const JOYSTICK_GAP := 10.0
const JOYSTICK_CAPTION_GAP := 7.0
const JOYSTICK_MAX_SCALE := 2.5
const JOYSTICK_HINT_TRAVEL := TouchJoystick.TRAVEL * 0.72
const JOYSTICK_HINT_PRESS_SECONDS := 0.065
const JOYSTICK_HINT_RETURN_SECONDS := 0.155
const PORTAL_EXIT_NEAR_DISTANCE := Session.CELL_SIZE * 1.45
const PORTAL_EXIT_APERTURE_SECONDS := 0.32
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

@export var large_map := false
@export var upright_portals := false
@export var compact_portal_playtest := false
## Allow the amber floor vortex to send Charlie back to the blue vortex.
@export var bidirectional_vortices := false
@export var extra_board_padding := Vector2i(72, 88)
@export var map_rows := PackedStringArray()
@export var fruit_growth: int = 1
@export var single_map_fruit := false
@export var diagnostic_shell := false

var vortex_level := false
var session := Session.new()
var _vortex_visuals := VortexDeformation.State.new()
var _forage_time := 0.0
var _has_hint_space := false
var _held_steering_keys: Dictionary[Key, Vector2i] = {}
@onready var _hint_glass := TouchJoystick.Glass.new()
var _joystick_hint_offset := Vector2.ZERO
var _joystick_hint_target := Vector2.ZERO
var _joystick_hint_tween: Tween
var _exit_aperture := 1.0
var _floor_apertures := Vector2.ONE
var _objective_angle := 0.0
var _displayed_fps := -1
var _next_level_index := -1
var _last_board_layout := Rect2()
var _frame_budget: FrameBudget
var _snake_pose_pending := false
var _world_art_enabled := true
var supplied_session: Session

@onready var _board: Control = $Board
@onready var _floor: TextureRect = $Floor
@onready var _mobile_web := OS.has_feature("foxtrot_mobile_web")
@onready var _low_power := _mobile_web or "--low-power" in OS.get_cmdline_user_args()
@onready var _levels: Button = $Levels
@onready var _objective: Label = $Objective
@onready var _score: Label = $Score
@onready var _fps: Label = $FrameRate
@onready var _minimap: Minimap = $Minimap
@onready var _status: Label = $Status
@onready var _run_result: VBoxContainer = $RunResult
@onready var _result_art: TextureRect = $RunResult/HeadingArt
@onready var _result_heading: Label = $RunResult/HeadingText
@onready var _result_reason: Label = $RunResult/Reason
@onready var _restart_hint: Label = $RunResult/RestartHint
@onready var _next_level: Button = $RunResult/NextLevel
@onready var _joystick_hint: Node2D = $JoystickHint
@onready var _joystick_caption: Label = $JoystickHint/Caption
@onready var _joystick: TouchJoystick = $TouchJoystick
@onready var _victory_shade: ColorRect = $VictoryShade



func _ready() -> void:
	var intro := _initialize_session(Session.Forage.Habitat.FOREST)
	_world_art_enabled = false
	_ready_diagnostic_shell(intro)


func _initialize_session(habitat: int) -> Session.IntroLevel:
	ForestLevels.configure(self)
	vortex_level = get_meta(&"vortex_level", false)
	var intro: Session.IntroLevel = get_meta(&"intro_level", Session.IntroLevel.NONE)
	upright_portals = map_rows.is_empty() and intro == Session.IntroLevel.NONE and not vortex_level \
		and (upright_portals or (not large_map and not compact_portal_playtest))
	session = supplied_session if supplied_session != null else Session.new(large_map, upright_portals, vortex_level,
		get_meta(&"sluice_level", false), bidirectional_vortices, intro, get_meta(&"expanded_court", false),
		habitat, map_rows, fruit_growth, single_map_fruit)
	return intro


func _set_floor_apertures(apertures: Vector2) -> void:
	_floor_apertures = apertures
	_vortex_visuals.entry_aperture = apertures.x
	_vortex_visuals.exit_aperture = apertures.y


func _set_exit_aperture(aperture: float) -> void:
	_exit_aperture = aperture
	_vortex_visuals.exit_aperture = aperture


func _restart_world() -> void:
	_exit_aperture = 1.0
	_floor_apertures = Vector2.ONE
	if _vortex_visuals.painted_surface:
		_set_floor_apertures(Vector2.ZERO)
	if vortex_level:
		_position_board()


func _restart() -> void:
	session.reset()
	_vortex_visuals.entry_aperture = 1.0
	_vortex_visuals.exit_aperture = 1.0
	_restart_world()
	_reset_joystick_hint()
	_forage_time = 0.0
	_update_snake_pose()
	_presentation_refresh_forage()
	_refresh_status()


func set_world_art_enabled(enabled: bool) -> void:
	_world_art_enabled = enabled


func _update_snake_pose(_defer_pose := false) -> void:
	_snake_pose_pending = false
	_minimap.queue_redraw()


func _forage_frame() -> Vector2i:
	return Vector2i.ZERO


func _amber_seals() -> bool:
	return false


func _layout_world(_view_size: Vector2, _mask_bounds: Rect2) -> void:
	pass


func _layout_world_board(_view_size: Vector2) -> void:
	pass


func _presentation_begin_frame(_delta: float, _phase: Session.Phase, _playing: bool) -> void:
	pass


func _presentation_exiting(_delta: float) -> void:
	pass


func _presentation_won(_delta: float, _defer_pose: bool) -> void:
	pass


func _presentation_begin_playing(_delta: float) -> void:
	pass


func _presentation_after_advance(_delta: float, _had_key: bool, _was_door_open: bool, _was_door_opening: bool) -> void:
	pass


func _presentation_after_apertures(_previous_tail: float) -> void:
	pass


func _presentation_loss() -> void:
	pass


func _presentation_finish_playing(_delta: float) -> void:
	pass


func _presentation_refresh_forage() -> void:
	pass


func _ready_diagnostic_shell(intro: Session.IntroLevel) -> void:
	_vortex_visuals.painted_surface = session.has_floor_vortices
	if _vortex_visuals.painted_surface:
		_floor_apertures = Vector2.ZERO
		_vortex_visuals.entry_aperture = 0.0
		_vortex_visuals.exit_aperture = 0.0
	_setup_shared_board(intro)
	_minimap.set_palette(Color(0.57, 0.62, 0.37), Color(0.34, 0.4, 0.24))
	_setup_shared_controls()
	get_viewport().size_changed.connect(_on_viewport_size_changed, CONNECT_DEFERRED)
	_run_result.resized.connect(_layout_result)
	_layout_view()


func _setup_shared_board(intro: Session.IntroLevel) -> int:
	if vortex_level:
		$Title.text = "sinaps · Vortex Riff"
	elif compact_portal_playtest:
		$Title.text = "sinaps · Floor portal playtest"
	elif large_map:
		$Title.text = "sinaps · Upright portals" if upright_portals else "sinaps · Large map"
	elif scene_file_path == SceneFlow.THREEFOLD_GATE:
		$Title.text = "sinaps · Threefold Gate"
	var window := get_window()
	if get_viewport() == window:
		if intro != Session.IntroLevel.NONE or vortex_level:
			window.content_scale_size = CAMPAIGN_VIEW_SIZE
		else:
			var extra_tiles := session.board_size - Session.BOARD_SIZE
			window.content_scale_size = COMPACT_VIEW_SIZE + Vector2i(Vector2(extra_tiles) * Session.CELL_SIZE) \
				+ 2 * extra_board_padding
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	_board.size = Vector2(session.board_size) * Session.CELL_SIZE
	var bandana_index := Bandanas.current_index(get_tree())
	_minimap.setup(session, Bandanas.BODY_COLORS[bandana_index], Bandanas.COLORS[bandana_index])
	_board.clip_contents = extra_board_padding == Vector2i.ZERO
	return bandana_index


func _setup_shared_controls() -> void:
	_levels.visible = get_viewport() == get_window() and not large_map and not compact_portal_playtest
	_levels.pressed.connect(_open_levels)
	if _levels.visible:
		_next_level_index = SceneFlow.next_level_index(scene_file_path)
	if _mobile_web:
		_result_reason.add_theme_font_size_override(&"font_size", 25)
		_restart_hint.add_theme_font_size_override(&"font_size", 21)
		for label in [_result_reason, _restart_hint]:
			label.add_theme_constant_override(&"outline_size", 3)
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_next_level.add_theme_font_size_override(&"font_size", 24)
		_next_level.custom_minimum_size = Vector2(200, 54)
	if _next_level_index >= 0:
		StartupStyle.style_action(_next_level)
		_next_level.pressed.connect(_open_next_level)
	_objective.draw.connect(_draw_objective_arrow)
	_joystick.menu_buttons = [_levels, _next_level]
	_joystick.placeholder = _joystick_hint
	_joystick_hint.add_child(_hint_glass)
	_joystick.visibility_changed.connect(_refresh_joystick_hint)
	_joystick.pointer_started.connect(_on_pointer_started)
	_joystick.direction_changed.connect(_steer)
func _advance_exit_aperture(delta: float) -> void:
	if not session.has_portals or (not upright_portals
			and (session.bidirectional_vortices or _vortex_visuals.painted_surface)):
		return
	var target := 1.0
	if not session.crossing_pending(upright_portals):
		var exit_cell := session.amber_pool if upright_portals else session.amber_vortex
		var center := Session.cell_center(exit_cell)
		var tail := session.tail_station()
		var head := session.head_station()
		var samples := maxi(1, ceili((head - tail) / (Session.CELL_SIZE * 0.25)))
		# Keep the exit closed until the entire trailing body has passed.
		for index in range(samples + 1):
			var station := lerpf(tail, head, float(index) / samples)
			if session.point_at(station).distance_to(center) <= PORTAL_EXIT_NEAR_DISTANCE:
				target = 0.0
				break
	_set_exit_aperture(move_toward(_exit_aperture, target, delta / PORTAL_EXIT_APERTURE_SECONDS))


func _advance_floor_apertures(delta: float) -> void:
	if not _vortex_visuals.painted_surface and not _vortex_visuals.raised:
		return
	var amber_seals := _amber_seals()
	_set_floor_apertures(VortexDeformation.sample_apertures(session, _floor_apertures, delta, amber_seals))


func _on_viewport_size_changed() -> void:
	if is_inside_tree():
		_layout_view()


func _layout_view() -> void:
	var view_size := get_viewport_rect().size
	var gutter := (view_size - _board.size) * 0.5
	_floor.size = view_size
	_position_board()
	var mask_bounds := Rect2(Vector2.ZERO, view_size) if vortex_level else _board.get_rect()
	_layout_world(view_size, mask_bounds)
	_victory_shade.size = view_size

	$Title.position = Vector2(HUD_MARGIN, HUD_MARGIN)
	$Version.position = $Title.position + Vector2(0.0, $Title.size.y)
	_levels.position = Vector2((view_size.x - _levels.size.x) * 0.5, HUD_MARGIN * 0.5).round()
	_score.position = Vector2(view_size.x - HUD_MARGIN - _score.size.x, HUD_MARGIN + 1.0)
	_fps.position = Vector2(view_size.x - HUD_MARGIN - _fps.size.x, _score.position.y + _score.size.y + 2.0)
	var portrait := view_size.y > view_size.x
	var minimap_max := Vector2(332.0, 144.0) if portrait else Vector2(204.0, 92.0)
	minimap_max.x = minf(view_size.x * (0.32 if portrait else 0.24), minimap_max.x)
	_minimap.fit(minimap_max)
	var fps_height := _fps.get_theme_font(&"font").get_height(_fps.get_theme_font_size(&"font_size"))
	_minimap.position = Vector2(view_size.x - HUD_MARGIN - _minimap.size.x, _fps.position.y + fps_height + 7.0)
	_status.position = Vector2(HUD_MARGIN, view_size.y - HUD_MARGIN - _status.get_minimum_size().y)
	_objective.position = _status.position + Vector2(23.0, -27.0)
	if not session.pressure_plates.is_empty():
		_objective.position = $Version.position + Vector2(0.0, $Version.size.y + 8.0)
	_layout_result()

	_layout_joystick(view_size, gutter)
	_joystick.release()
	_refresh_status()


func _position_board() -> void:
	var view_size := _floor.size
	var centered := (view_size - _board.size) * 0.5
	var offset := centered
	if vortex_level:
		# Keep the corridor vertically centered whenever its full height fits.
		var travel := (Vector2(CAMERA_EDGE_PADDING, 0.0) - centered).max(Vector2.ZERO)
		offset = (view_size * 0.5 - RunPose.camera_focus(session)).clamp(centered - travel, centered + travel)
	var board_layout := Rect2(offset.floor(), view_size)
	if _last_board_layout == board_layout:
		return
	_last_board_layout = board_layout
	_board.position = board_layout.position
	_minimap.set_camera_rect(Rect2(-_board.position, view_size))
	_layout_world_board(view_size)


func _refresh_objective() -> void:
	var pressure_puzzle := not session.pressure_plates.is_empty()
	_objective.visible = (vortex_level or pressure_puzzle) \
		and session.phase in [Session.Phase.READY, Session.Phase.RUNNING, Session.Phase.PAUSED]
	if not _objective.visible:
		return
	if pressure_puzzle:
		if session.door_open or session.is_door_opening():
			_objective.text = "Enter the exit"
		elif session.score >= session.map_forage_count():
			_objective.text = "Hold all three plates at once"
		else:
			_objective.text = "Eat to grow, then hold all three plates"
		return
	var head := session.point_at(session.head_station())
	var target := session.blue_pool
	var instruction := "Enter the blue vortex"
	if head.x >= Session.CHASM_END * Session.CELL_SIZE:
		if session.has_key or session.door_open or session.is_door_opening():
			target = session.door_cell
			instruction = "Bring the key to the door" if session.has_key else "Enter the exit"
		else:
			target = session.key_cell
			instruction = "Find the key"
	var direction := Session.cell_center(target) - head
	_objective_angle = snappedf(direction.angle(), TAU / 8.0)
	_objective.text = instruction
	_objective.queue_redraw()


func _draw_objective_arrow() -> void:
	if not vortex_level:
		return
	var center := Vector2(-13.0, _objective.size.y * 0.5)
	var arrow := PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(1, -5),
		Vector2(7, 0), Vector2(1, 5)])
	for index in arrow.size():
		arrow[index] = center + arrow[index].rotated(_objective_angle)
	_objective.draw_polyline(arrow, _objective.get_theme_color(&"font_outline_color"), 5.0, true)
	_objective.draw_polyline(arrow, _objective.get_theme_color(&"font_color"), 2.0, true)


func _layout_result() -> void:
	_run_result.position = (get_viewport_rect().get_center() - _run_result.size * 0.5).round()


func _layout_joystick(view_size: Vector2, gutter: Vector2) -> void:
	var caption_space := JOYSTICK_CAPTION_GAP + _joystick_caption.get_minimum_size().y
	var radius_on_right := minf(gutter.x * 0.5, view_size.y * 0.5 - caption_space) - JOYSTICK_GAP
	var radius_below := (gutter.y - caption_space) * 0.5 - JOYSTICK_GAP
	var available_radius := maxf(radius_on_right, radius_below)
	if radius_on_right > radius_below:
		_joystick_hint.position = Vector2(view_size.x - gutter.x * 0.5, view_size.y * 0.5).round()
	else:
		_joystick_hint.position = Vector2(view_size.x * 0.5, view_size.y - (gutter.y + caption_space) * 0.5).round()
	_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS
	var stick_scale := clampf(available_radius / TouchJoystick.HINT_RADIUS, 1.0, JOYSTICK_MAX_SCALE)
	_joystick.scale = Vector2.ONE * stick_scale
	_joystick_caption.position.y = ceilf(TouchJoystick.HINT_RADIUS * stick_scale) + JOYSTICK_CAPTION_GAP
	TouchJoystick.fit_glass(_hint_glass, stick_scale, true)
	_hint_glass.move_grip(_joystick_hint_offset * stick_scale)


func _refresh_joystick_hint() -> void:
	var can_steer := session.phase in [Session.Phase.READY, Session.Phase.RUNNING]
	_joystick_hint.visible = _has_hint_space and can_steer and not _joystick.visible
	_joystick_caption.visible = session.phase == Session.Phase.READY
	if _joystick_hint.visible:
		var direction := Vector2i.ZERO
		if not _held_steering_keys.is_empty():
			direction = _held_steering_keys.values().back()
		_animate_joystick_hint(Vector2(direction) * JOYSTICK_HINT_TRAVEL)
	elif _joystick_hint_tween:
		_reset_joystick_hint()


func _animate_joystick_hint(target: Vector2) -> void:
	if target == _joystick_hint_target:
		return
	var previous_target := _joystick_hint_target
	_joystick_hint_target = target
	var finish_tap := target.is_zero_approx() and _joystick_hint_tween and _joystick_hint_tween.is_running()
	if _joystick_hint_tween:
		_joystick_hint_tween.kill()
	_joystick_hint_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var start := _joystick_hint_offset
	if finish_tap:
		# Finish the outward motion so a quick tap still registers visually.
		_joystick_hint_tween.tween_method(_set_joystick_hint_offset, start, previous_target,
			JOYSTICK_HINT_PRESS_SECONDS)
		start = previous_target
	var duration := JOYSTICK_HINT_RETURN_SECONDS if target.is_zero_approx() else JOYSTICK_HINT_PRESS_SECONDS
	_joystick_hint_tween.tween_method(_set_joystick_hint_offset, start, target, duration)


func _set_joystick_hint_offset(offset: Vector2) -> void:
	_joystick_hint_offset = offset
	_hint_glass.move_grip(offset * _joystick.scale.x)


func _reset_joystick_hint() -> void:
	if _joystick_hint_tween:
		_joystick_hint_tween.kill()
		_joystick_hint_tween = null
	_joystick_hint_target = Vector2.ZERO
	_set_joystick_hint_offset(Vector2.ZERO)


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_held_steering_keys.clear()
		_reset_joystick_hint()
		if _frame_budget != null:
			_frame_budget.reset()
	elif what == NOTIFICATION_TRANSLATION_CHANGED and _run_result.visible:
		_refresh_status()


func _process(_delta: float) -> void:
	if _snake_pose_pending:
		_update_snake_pose()
	var fps := roundi(Engine.get_frames_per_second())
	if fps != _displayed_fps:
		_displayed_fps = fps
		_fps.text = tr("%d FPS") % fps


func _sample_frame_budget() -> void:
	if not get_window().has_focus():
		_frame_budget.reset()
		return
	var moving := session.phase == Session.Phase.RUNNING or session.phase == Session.Phase.EXITING
	var result := _frame_budget.sample(Time.get_ticks_usec(), moving)
	if result.is_empty():
		return
	result["scene"] = scene_file_path.get_file().get_basename()
	result["viewport"] = str(Vector2i(get_viewport_rect().size))
	result["mobile_web"] = _mobile_web
	result["low_power"] = _low_power
	var report := JSON.stringify(result)
	print("Foxtrot frame budget: ", report)
	if OS.has_feature("web"):
		JavaScriptBridge.get_interface("window").foxtrotFrameBudget = report


func _physics_process(delta: float) -> void:
	step(delta, true)


func step(delta: float, defer_pose := false) -> void:
	var last_phase := session.phase
	var playing := last_phase == Session.Phase.READY or last_phase == Session.Phase.RUNNING
	_presentation_begin_frame(delta, last_phase, playing)
	if last_phase == Session.Phase.EXITING:
		session.advance(delta)
		_advance_floor_apertures(delta)
		_presentation_exiting(delta)
		_update_snake_pose(defer_pose)
		if session.phase == Session.Phase.WON:
			_refresh_status()
		return
	if last_phase == Session.Phase.WON:
		_victory_shade.modulate.a = move_toward(_victory_shade.modulate.a, 1.0, delta / RunTiming.FADE_SECONDS)
		_presentation_won(delta, defer_pose)
	if not playing:
		# Finish an interrupted transition. Pausing a floor crossing holds its currents.
		var finish_transition := upright_portals or last_phase != Session.Phase.PAUSED
		if finish_transition and _exit_aperture > 0.0 and _exit_aperture < 1.0:
			_advance_exit_aperture(delta)
		if last_phase != Session.Phase.PAUSED and _floor_apertures != Vector2.ZERO:
			_advance_floor_apertures(delta)
		return
	_presentation_begin_playing(delta)

	var had_key := session.has_key
	var was_door_open := session.door_open
	var was_door_opening := session.is_door_opening()
	var last_score := session.score
	var last_fruit := session.fruit
	var last_head := session.cells[0]
	var last_forage_index := session.forage_index()
	var last_forage_type := session.forage_type
	var last_frame := _forage_frame()
	var had_entrance := _forage_time < ENTRANCE_SECONDS
	_forage_time += delta
	if last_phase == Session.Phase.RUNNING:
		var previous_tail := session.tail_station()
		session.advance(delta)
		_presentation_after_advance(delta, had_key, was_door_open, was_door_opening)
		if vortex_level:
			_position_board()
			_refresh_objective()
		_advance_exit_aperture(delta)
		_advance_floor_apertures(delta)
		_presentation_after_apertures(previous_tail)
		if session.phase != Session.Phase.RUNNING:
			_joystick.release()
		# A loss needs the final pose immediately to build its focus mask.
		_update_snake_pose(defer_pose and session.phase != Session.Phase.LOST)
		if session.phase == Session.Phase.LOST:
			_presentation_loss()
	_presentation_finish_playing(delta)
	var forage_changed := last_forage_index != session.forage_index() or last_fruit != session.fruit \
		or last_forage_type != session.forage_type
	if forage_changed:
		_forage_time = 0.0
	if last_score != session.score or last_phase != session.phase or had_key != session.has_key \
			or was_door_open != session.door_open or was_door_opening != session.is_door_opening() \
			or (session.intro_level == Session.IntroLevel.PORTAL
				and last_head.x < session.chasm.x and session.cells[0].x >= session.chasm.y):
		_refresh_status()
	if had_entrance or last_frame != _forage_frame() or forage_changed:
		_presentation_refresh_forage()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if not event.pressed:
		if _held_steering_keys.erase(event.physical_keycode):
			_refresh_joystick_hint()
			get_viewport().set_input_as_handled()
		return
	if event.physical_keycode == KEY_ESCAPE:
		if get_viewport() != get_window():
			debug_return_requested.emit()
		elif _levels.visible:
			_open_levels()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	match event.physical_keycode:
		KEY_R:
			_joystick.release()
			_restart()
		KEY_SPACE:
			session.toggle_pause()
			_joystick.release()
			_refresh_status()
		KEY_F1:
			get_viewport().set_input_as_handled()
			if get_viewport() == get_window():
				SceneFlow.return_to_debug(get_tree())
			else:
				debug_return_requested.emit()
			return
		_:
			for direction_name in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction_name]):
					var direction: Vector2i = CONTROLS[direction_name]
					_held_steering_keys[event.physical_keycode] = direction
					_steer(direction)
					get_viewport().set_input_as_handled()
					return
			return
	get_viewport().set_input_as_handled()


func _open_levels() -> void:
	get_tree().change_scene_to_file.call_deferred(SceneFlow.LEVEL_SELECT)


func _open_next_level() -> void:
	if next_level_requested.get_connections().is_empty():
		SceneFlow.open_level(get_tree(), _next_level_index)
	else:
		next_level_requested.emit(_next_level_index)


func _on_pointer_started() -> void:
	if session.phase in [Session.Phase.LOST, Session.Phase.WON]:
		_restart()


func _steer(direction: Vector2i) -> void:
	var previous_phase := session.phase
	if session.steer(direction) or session.phase != previous_phase:
		_update_snake_pose()
	_refresh_status()


func _refresh_status() -> void:
	_score.text = tr("Score  %d") % session.score
	_refresh_joystick_hint()
	_refresh_objective()
	var won := session.phase == Session.Phase.WON
	if _victory_shade.visible != won:
		_victory_shade.modulate.a = 0.0
		_victory_shade.visible = won
	var finished := won or session.phase == Session.Phase.LOST
	_run_result.visible = finished
	_minimap.visible = not finished and session.phase != Session.Phase.EXITING
	_status.visible = not finished
	var show_next := won and _next_level_index >= 0
	if _next_level.visible != show_next:
		_next_level.visible = show_next
		if show_next:
			_next_level.grab_focus()
	match session.phase:
		Session.Phase.READY:
			_status.text = "Arrows / WASD to start" if _has_hint_space else "Drag or use Arrows / WASD to start"
		Session.Phase.RUNNING:
			_status.text = "Space Pause   ·   R Restart"
		Session.Phase.PAUSED:
			_status.text = "Paused   ·   Space Resume   ·   R Restart"
		Session.Phase.LOST:
			var reason := "Hit your tail"
			match session.collision:
				Session.Collision.WALL:
					reason = "Hit the wall"
				Session.Collision.LOCKED_EXIT:
					reason = "Eat three pieces of food to open the exit" if session.is_forage_objective() \
						else "Find the key to open the exit"
					if not session.pressure_plates.is_empty():
						reason = "Hold all three plates at once to open the exit"
				Session.Collision.EXIT_FRAME:
					reason = "Hit the door frame"
			_show_result("Game Over", false, reason)
		Session.Phase.EXITING:
			_status.text = ""
		Session.Phase.WON:
			var goal := "Reached the exit" if session.door_cell != Session.NO_FRUIT else "Board filled"
			_show_result("You Win", true, goal)
	if not vortex_level and session.door_cell != Session.NO_FRUIT \
			and session.pressure_plates.is_empty() \
			and session.phase in [Session.Phase.READY, Session.Phase.RUNNING]:
		var objective := "Collect the key and reach the exit"
		if session.door_open or session.is_door_opening():
			objective = "Enter the exit"
		elif session.has_key:
			objective = "Bring the key to the door"
		elif session.is_forage_objective():
			objective = tr("Food eaten %d/3") % session.score
		elif session.intro_level == Session.IntroLevel.PORTAL and session.cells[0].x < session.chasm.x:
			objective = "Take the portal to the key"
		_status.text = "%s   ·   %s" % [tr(_status.text), tr(objective)]


func _show_result(title: String, won: bool, reason: String) -> void:
	var localized_title := tr(title)
	var french := TranslationServer.get_locale().get_slice("_", 0) == "fr"
	var basename := "you-win-title" if won else "game-over-title"
	var suffix := "-fr" if french else ""
	_result_art.texture = load("res://game/sluice/art/%s%s.png" % [basename, suffix])
	_result_art.accessibility_name = localized_title
	_result_art.visible = french or localized_title == title
	_result_heading.text = title
	_result_heading.visible = not _result_art.visible
	_result_reason.text = reason
