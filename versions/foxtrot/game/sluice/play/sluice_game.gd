extends Node2D
## The player keeps this board, session, and snake until they leave Game.

signal debug_return_requested

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const StartupStyle := preload("res://game/startup/bandana/startup_style.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const PickupEffects := preload("res://game/sluice/play/sluice_pickup_effects.gd")
const ForageReactions := preload("res://game/sluice/play/sluice_forage_reactions.gd")
const PortalPools := preload("res://game/sluice/play/sluice_portal_pools.gd")
const UPRIGHT_ART := "res://game/sluice/play/sluice_portal_pair.tscn"
const MotionEffects := preload("res://game/sluice/play/sluice_motion_effects.gd")
const Ambience := preload("res://game/sluice/play/sluice_ambience.gd")
const LossFade := preload("res://game/sluice/play/sluice_loss_fade.gd")
const TouchJoystick := preload("res://game/sluice/play/touch_joystick.gd")
const OPEN_DOOR_COVER := preload("res://game/sluice/art/key-exit-v2/door-open-cover.png")
const DoorDust := preload("res://game/sluice/play/sluice_door_dust.gd")
const DOOR_PAVING := preload("res://game/sluice/art/key-exit-v2/door-paving.png")
const GAME_OVER_TITLE := preload("res://game/sluice/art/game-over-title.png")
const GAME_OVER_TITLE_FR := preload("res://game/sluice/art/game-over-title-fr.png")
const YOU_WIN_TITLE := preload("res://game/sluice/art/you-win-title.png")
const YOU_WIN_TITLE_FR := preload("res://game/sluice/art/you-win-title-fr.png")
const FORAGE := preload("res://game/sluice/art/sluice-forage-v2.png")
const FORAGE_SHADOWS := preload("res://game/sluice/art/sluice-forage-v2-shadows.png")
const FORAGE_ENTRANCES := preload("res://game/sluice/art/sluice-forage-entrances.png")
const ENTRANCE_SHADOWS := preload("res://game/sluice/art/sluice-forage-entrance-shadows.png")
const FORAGE_CEL := Vector2i(96, 96)
const FORAGE_ORDER := [0, 1, 12, 2, 3, 4, 5, 13, 6, 7, 8, 9, 14, 10, 11]
const ENTRANCE_FRAMES := 8
const ENTRANCE_SECONDS := 0.24
const INSECT_FIRST := 12
const INSECT_POSES := [
	[0, 0, 1, 0, 2, 0, 3, 0], # Scarab alternates steps with a brief wing-case lift.
	[0, 1, 2, 3, 2, 1],       # Moth opens and settles its wings.
	[0, 1, 0, 2, 0, 3, 3],    # Cricket holds its crouch before standing.
]
const INSECT_POSE_SECONDS := 0.16
const INSECT_REST_FRAMES := 6
const COMPACT_VIEW_SIZE := Vector2i(528, 568)
const CAMERA_EDGE_PADDING := 96.0
const HUD_MARGIN := 16.0
const JOYSTICK_GAP := 10.0
const JOYSTICK_CAPTION_GAP := 7.0
const JOYSTICK_MAX_SCALE := 2.5
const JOYSTICK_HINT_TRAVEL := TouchJoystick.TRAVEL * 0.72
const JOYSTICK_HINT_PRESS_SECONDS := 0.065
const JOYSTICK_HINT_RETURN_SECONDS := 0.155
const UPRIGHT_EXIT_NEAR_DISTANCE := Session.CELL_SIZE * 1.45
const UPRIGHT_EXIT_APERTURE_SECONDS := 0.32
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

@export var large_map := false
@export var upright_portals := false
@export var compact_portal_playtest := false
@export var extra_board_padding := Vector2i(72, 88)

var vortex_level := false
var session := Session.new()
var _forage_time := 0.0
var _mist_time := 0.0
var _has_hint_space := false
var _held_steering_keys: Dictionary[Key, Vector2i] = {}
var _joystick_hint_offset := Vector2.ZERO
var _joystick_hint_target := Vector2.ZERO
var _joystick_hint_tween: Tween
var _exit_aperture := 1.0
var _upright_art: Node2D
var _objective_angle := 0.0
var _displayed_fps := -1
var _next_level_index := -1

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _portals: PortalPools = $Board/Portals
@onready var _court_exit: Node2D = get_node_or_null("Board/CourtExit")
@onready var _door_opening: Sprite2D = get_node_or_null("Board/CourtExit/Door/Opening")
@onready var _inserted_key: Sprite2D = get_node_or_null("Board/CourtExit/Door/Keyhole/InsertedKey")
@onready var _door_dust: DoorDust = get_node_or_null("Board/CourtExit/Door/Dust")
@onready var _floor: TextureRect = $Floor
@onready var _floor_material: ShaderMaterial = _floor.material
@onready var _ambience: Ambience = $Board/Ambience
@onready var _pickup_effects: PickupEffects = $Board/PickupClip/PickupEffects
@onready var _motion_effects: MotionEffects = $Board/MotionEffects
@onready var _forage: Sprite2D = $Board/ForageOutline/Forage
@onready var _forage_shadow: Sprite2D = $Board/ForageShadow
@onready var _forage_flecks: Sprite2D = $Board/ForageFlecks
@onready var _forage_reactions: ForageReactions = $Board/ForageReactionClip/ForageReactions
@onready var _levels: Button = $Levels
@onready var _objective: Label = $Objective
@onready var _score: Label = $Score
@onready var _fps: Label = $FrameRate
@onready var _status: Label = $Status
@onready var _run_result: VBoxContainer = $RunResult
@onready var _result_art: TextureRect = $RunResult/HeadingArt
@onready var _result_heading: Label = $RunResult/HeadingText
@onready var _result_reason: Label = $RunResult/Reason
@onready var _next_level: Button = $RunResult/NextLevel
@onready var _joystick_hint: Node2D = $JoystickHint
@onready var _joystick_caption: Label = $JoystickHint/Caption
@onready var _joystick: TouchJoystick = $TouchJoystick
@onready var _loss_fade: LossFade = $LossFade
@onready var _victory_shade: ColorRect = $VictoryShade


func _ready() -> void:
	# The standard Sluice layouts use the upright arches.
	vortex_level = get_meta(&"vortex_level", false)
	upright_portals = not vortex_level and (upright_portals or (not large_map and not compact_portal_playtest))
	session = Session.new(large_map, upright_portals, vortex_level, get_meta(&"sluice_level", false))
	if vortex_level:
		$Title.text = "sinaps · Vortex Pass"
		_floor_material.set_shader_parameter(&"chasm", Vector2(Session.CHASM_START, Session.CHASM_END))
	elif compact_portal_playtest:
		$Title.text = "sinaps · Floor portal playtest"
	elif large_map:
		$Title.text = "sinaps · Upright portals" if upright_portals else "sinaps · Large map"
	var window := get_window()
	if get_viewport() == window:
		var extra_tiles := Vector2i.ZERO if vortex_level else session.board_size - Session.BOARD_SIZE
		window.content_scale_size = COMPACT_VIEW_SIZE + Vector2i(Vector2(extra_tiles) * Session.CELL_SIZE) \
			+ 2 * extra_board_padding
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	_board.size = Vector2(session.board_size) * Session.CELL_SIZE
	_board.clip_contents = extra_board_padding == Vector2i.ZERO
	_floor.texture = Art.BOARD
	_floor_material.set_shader_parameter(&"board_cells", Vector2(session.board_size))
	if session.sluice_level:
		_floor_material.set_shader_parameter(&"stepped_arena", true)
		_floor_material.set_shader_parameter(&"arena_spans", PackedVector2Array(Session.SLUICE_ARENA_SPANS))
		var fog_random := RandomNumberGenerator.new()
		fog_random.randomize()
		_floor_material.set_shader_parameter(&"courtyard_fog_seed", fog_random.randf_range(0.0, 128.0))
	_portals.blue.position = Session.cell_center(session.blue_pool)
	_portals.amber.position = Session.cell_center(session.amber_pool)
	if upright_portals:
		var blue := Vector2(session.blue_pool) + Vector2(0.5, 0.5)
		var amber := Vector2(session.amber_pool) + Vector2(0.5, 0.5)
		_floor_material.set_shader_parameter(&"vortex_centers", Vector4(blue.x, blue.y, amber.x, amber.y))
		_floor_material.set_shader_parameter(&"upright_refraction", true)
	else:
		_portals.bind_floor(_floor_material, Session.CELL_SIZE)
	if _court_exit != null:
		_floor_material.set_shader_parameter(&"door_paving", DOOR_PAVING)
		_floor_material.set_shader_parameter(&"door_paving_origin", Vector2(session.door_cell) - Vector2.RIGHT)
		var key := _court_exit.get_node("Key") as Sprite2D
		key.transform = _stretch_prop(Session.cell_center(session.key_cell)) * key.transform
		var door := _court_exit.get_node("Door") as Node2D
		door.transform = _stretch_prop(session.door_ground()) * door.transform
	_ambience.session = session
	_motion_effects.session = session
	_pickup_effects.setup(_score, session)
	_forage_reactions.session = session
	session.forage_collected.connect(_on_forage_collected)
	session.forage_disturbed.connect(_on_forage_disturbed)
	_levels.visible = get_viewport() == window and not large_map and not compact_portal_playtest
	_levels.pressed.connect(_open_levels)
	if _levels.visible:
		_next_level_index = SceneFlow.next_level_index(scene_file_path)
	if _next_level_index >= 0:
		StartupStyle.style_action(_next_level)
		_next_level.pressed.connect(SceneFlow.open_level.bind(get_tree(), _next_level_index))
	_objective.draw.connect(_draw_objective_arrow)
	_joystick.menu_buttons = [_levels, _next_level]
	_joystick.placeholder = _joystick_hint
	_joystick_hint.draw.connect(_draw_joystick_hint)
	_joystick.visibility_changed.connect(_refresh_joystick_hint)
	_joystick.pointer_started.connect(_on_pointer_started)
	_joystick.direction_changed.connect(_steer)
	snake.setup(session, Bandanas.current_index(get_tree()))
	if _court_exit != null:
		var keyhole := _court_exit.get_node("Door/Keyhole") as Marker2D
		snake.set_keyhole(_board.get_global_transform().affine_inverse() * keyhole.get_global_transform())
		_inserted_key.offset.x = -floorf(_inserted_key.texture.get_width() * 0.5)
	_refresh_court_exit()
	if upright_portals:
		_portals.hide()
		var upright_scene := load(UPRIGHT_ART) as PackedScene
		_upright_art = upright_scene.instantiate()
		_board.add_child(_upright_art)
		_board.move_child(_upright_art, _portals.get_index())
		_upright_art.place(_portals.blue.position, _portals.amber.position)
		snake.set_upright_cover(_upright_art.blue, _upright_art.amber)
	snake.render_pose()
	get_viewport().size_changed.connect(_layout_view)
	_run_result.resized.connect(_layout_result)
	_layout_view()
	_forage_flecks.texture = FORAGE_ENTRANCES
	_forage_shadow.self_modulate = GroundShadow.TINT
	_setup_forage_clip()
	_refresh_forage()


func _refresh_court_exit() -> void:
	if _court_exit != null:
		var key: Sprite2D = _court_exit.get_node("Key")
		var locked: Sprite2D = _court_exit.get_node("Door/Locked")
		var open: Sprite2D = _court_exit.get_node("Door/Open")
		_door_opening.visible = session.is_door_opening()
		key.visible = not (session.has_key or session.door_open or _door_opening.visible)
		locked.visible = not (session.door_open or _door_opening.visible)
		open.visible = session.door_open
		_set_prop_cover("key", key, Session.cell_center(session.key_cell).y)
		var door := open if session.door_open else locked
		var cover := OPEN_DOOR_COVER if session.door_open else null
		if _door_opening.visible:
			door = _door_opening
			cover = locked.texture
		_set_prop_cover("door", door, session.door_ground().y, cover)
		_animate_court_exit()


func _animate_court_exit() -> void:
	var insertion := session.door_use_progress()
	_inserted_key.visible = insertion >= Session.DOOR_HOP_CONTACT and insertion < 0.99
	if _inserted_key.visible:
		var feed := smoothstep(0.82, 0.99, insertion)
		var frames := _inserted_key.vframes
		_inserted_key.frame = mini(floori(feed * frames), frames - 1)
	var lift := session.door_opening_progress()
	_door_dust.sample_lift(lift)
	if _door_opening.visible:
		var frame_count := _door_opening.hframes * _door_opening.vframes
		_door_opening.frame = mini(floori(lift * frame_count), frame_count - 1)


func _set_prop_cover(prop: String, sprite: Sprite2D, ground_y: float, cover: Texture2D = null) -> void:
	var bounds := Rect2()
	var sampling := Transform2D.IDENTITY
	if sprite.visible:
		var relative := _board.get_global_transform().affine_inverse() * sprite.get_global_transform()
		var rect := sprite.get_rect()
		bounds = relative * rect
		var uv := Transform2D(Vector2.RIGHT / rect.size.x, Vector2.DOWN / rect.size.y,
			-rect.position / rect.size)
		sampling = uv * relative.affine_inverse()
	snake.set_prop_cover(prop, sprite, bounds, ground_y, cover, sampling)
	if prop == "forage" and _upright_art != null:
		var behind := sprite.visible and ground_y < _portals.blue.position.y
		var arch_index := _upright_art.get_index()
		var forage_index := sprite.get_parent().get_index()
		var flecks_index := _forage_flecks.get_index()
		if behind and arch_index < flecks_index:
			_board.move_child(_upright_art, flecks_index)
		elif not behind and arch_index > forage_index:
			_board.move_child(_upright_art, forage_index)
		_upright_art.set_forage_cover(sprite, Rect2() if behind else bounds, sampling)


func _advance_exit_aperture(delta: float) -> void:
	if _upright_art == null:
		return
	var target := 1.0
	if not session.portal_crossing_pending():
		var center := _portals.amber.position
		var tail := session.tail_station()
		var head := session.head_station()
		var samples := maxi(1, ceili((head - tail) / (Session.CELL_SIZE * 0.25)))
		# Include the trail so the upright arch waits for the tail to pass.
		for index in range(samples + 1):
			var station := lerpf(tail, head, float(index) / samples)
			if session.point_at(station).distance_to(center) <= UPRIGHT_EXIT_NEAR_DISTANCE:
				target = 0.0
				break
	_set_exit_aperture(move_toward(_exit_aperture, target, delta / UPRIGHT_EXIT_APERTURE_SECONDS))


func _set_exit_aperture(aperture: float) -> void:
	if _upright_art == null or _exit_aperture == aperture:
		return
	_exit_aperture = aperture
	_upright_art.set_amber_aperture(aperture)
	_floor_material.set_shader_parameter(&"refraction_exit_aperture", aperture)
	snake.update_upright_exit_cover(_upright_art.amber, _upright_art.amber_has_depth(),
		_upright_art.amber_next, _upright_art.amber_blend)


func _layout_view() -> void:
	var view_size := get_viewport_rect().size
	var gutter := (view_size - _board.size) * 0.5
	_floor.size = view_size
	_position_board()
	var mask_bounds := Rect2(Vector2.ZERO, view_size) if vortex_level else _board.get_rect()
	_loss_fade.layout(view_size, mask_bounds, _board.position)
	_victory_shade.size = view_size

	$Title.position = Vector2(HUD_MARGIN, HUD_MARGIN)
	$Version.position = $Title.position + Vector2(0.0, $Title.size.y)
	_levels.position = Vector2((view_size.x - _levels.size.x) * 0.5, HUD_MARGIN * 0.5).round()
	_score.position = Vector2(view_size.x - HUD_MARGIN - _score.size.x, HUD_MARGIN + 1.0)
	_fps.position = Vector2(view_size.x - HUD_MARGIN - _fps.size.x, _score.position.y + _score.size.y + 2.0)
	_status.position = Vector2(HUD_MARGIN, view_size.y - HUD_MARGIN - _status.get_minimum_size().y)
	_objective.position = _status.position + Vector2(23.0, -27.0)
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
		offset = (view_size * 0.5 - _camera_focus()).clamp(centered - travel, centered + travel)
	_board.position = offset.floor()
	var uv_origin := _board.position / view_size
	var uv_size := _board.size / view_size
	_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))


func _camera_focus() -> Vector2:
	var station := session.head_station()
	var head := session.point_at(station)
	var depth := session.portal_sink_at(station)
	if depth <= 0.0:
		return head
	var pool := session.blue_pool if head.x < Session.CHASM_START * Session.CELL_SIZE else session.amber_pool
	# Hold the vortex in frame during the spiral. Jump banks when Charlie
	# disappears at the throat, then ease back to following his head.
	return head.lerp(Session.cell_center(pool), smoothstep(0.0, 0.30, depth))


func _refresh_objective() -> void:
	_objective.visible = vortex_level and session.phase in [Session.Phase.READY, Session.Phase.RUNNING, Session.Phase.PAUSED]
	if not _objective.visible:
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
	_joystick_hint.queue_redraw()


func _draw_joystick_hint() -> void:
	var stick_scale := _joystick.scale.x
	var radius := TouchJoystick.BASE_RADIUS * stick_scale
	var grip_radius := TouchJoystick.GRIP_RADIUS * stick_scale
	_joystick_hint.draw_circle(Vector2.ZERO, TouchJoystick.HINT_RADIUS * stick_scale,
		Color(0.09, 0.06, 0.05, 0.43), true, -1.0, true)
	_joystick_hint.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64,
		Color(0.88, 0.71, 0.43, 0.55), 2.0 * stick_scale, true)
	_joystick_hint.draw_circle(_joystick_hint_offset * stick_scale, grip_radius,
		Color(0.88, 0.71, 0.43, 0.36), true, -1.0, true)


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
	_joystick_hint.queue_redraw()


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
	elif what == NOTIFICATION_TRANSLATION_CHANGED and _run_result.visible:
		_refresh_status()


func _process(_delta: float) -> void:
	var fps := roundi(Engine.get_frames_per_second())
	if fps != _displayed_fps:
		_displayed_fps = fps
		_fps.text = tr("%d FPS") % fps


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var last_phase := session.phase
	if last_phase != Session.Phase.PAUSED:
		_pickup_effects.advance(delta)
		_forage_reactions.advance(delta)
		_motion_effects.advance(delta)
	if last_phase == Session.Phase.LOST:
		_loss_fade.advance(delta)
	if last_phase == Session.Phase.EXITING:
		session.advance(delta)
		snake.render_pose()
		if session.phase == Session.Phase.WON:
			_refresh_status()
		return
	if last_phase == Session.Phase.WON:
		_victory_shade.modulate.a = move_toward(_victory_shade.modulate.a, 1.0, delta / LossFade.FADE_SECONDS)
		if snake.is_eating():
			snake.advance_face(delta)
			snake.render_pose()
	if last_phase != Session.Phase.READY and last_phase != Session.Phase.RUNNING:
		# Finish an upright portal transition even if Charlie stops mid-animation.
		if upright_portals and _exit_aperture > 0.0 and _exit_aperture < 1.0:
			_advance_exit_aperture(delta)
		return
	_mist_time += delta
	_floor_material.set_shader_parameter(&"mist_time", _mist_time)
	_ambience.advance(delta)
	snake.advance_face(delta)

	var had_key := session.has_key
	var was_door_open := session.door_open
	var last_score := session.score
	var last_fruit := session.fruit
	var last_forage_index := session.forage_index()
	var last_frame := _forage_frame()
	var had_entrance := _forage_time < ENTRANCE_SECONDS
	_forage_time += delta
	if last_phase == Session.Phase.RUNNING:
		var previous_tail := session.tail_station()
		session.advance(delta)
		if not had_key and session.has_key:
			snake.lift_key()
		if had_key != session.has_key or was_door_open != session.door_open:
			_refresh_court_exit()
		elif _court_exit != null and (had_key or session.is_door_opening()):
			_animate_court_exit()
		if vortex_level:
			_position_board()
			_refresh_objective()
		_advance_exit_aperture(delta)
		_motion_effects.track_tail(previous_tail)
		if session.phase in [Session.Phase.LOST, Session.Phase.EXITING]:
			snake.reset_face()
		if session.phase != Session.Phase.RUNNING:
			_joystick.release()
		snake.render_pose()
		if session.phase == Session.Phase.LOST:
			_loss_fade.begin(snake.loss_focus_path(), _board.position)
			_motion_effects.impact(session.collision_point(), session.collision_direction(),
				session.collision != Session.Collision.TAIL)
	if _upright_art != null:
		_upright_art.animate(session.portal_contacts(), session.upright_crossing_pulse(),
			session.upright_reflection_progress())
	else:
		_portals.animate(delta, session.portal_contacts(), session.portal_approach_field(),
			session.portal_outflow_is_blue())
	var forage_changed := last_forage_index != session.forage_index() or last_fruit != session.fruit
	if forage_changed:
		_forage_time = 0.0
	if last_score != session.score or last_phase != session.phase or had_key != session.has_key \
			or was_door_open != session.door_open:
		_refresh_status()
	if had_entrance or last_frame != _forage_frame() or forage_changed:
		_refresh_forage()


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


func _on_pointer_started() -> void:
	if session.phase in [Session.Phase.LOST, Session.Phase.WON]:
		_restart()


func _restart() -> void:
	session.reset()
	if vortex_level:
		_position_board()
	_set_exit_aperture(1.0)
	if _upright_art != null:
		_upright_art.animate(Vector2.ZERO)
	else:
		_portals.animate(0.0)
	_refresh_court_exit()
	_reset_joystick_hint()
	_loss_fade.hide()
	_pickup_effects.reset()
	_forage_reactions.reset()
	_motion_effects.reset()
	snake.reset_face()
	_forage_time = 0.0
	snake.render_pose()
	_refresh_forage()
	_refresh_status()


func _steer(direction: Vector2i) -> void:
	var previous_phase := session.phase
	if session.steer(direction) or session.phase != previous_phase:
		snake.render_pose()
	_refresh_status()


func _on_forage_collected(cell: Vector2i, direction: Vector2i, pickup_index: int) -> void:
	snake.start_bite()
	var item: int = FORAGE_ORDER[pickup_index % FORAGE_ORDER.size()]
	_pickup_effects.play(Session.cell_center(cell), Vector2(direction), item)


func _on_forage_disturbed(cell: Vector2i, direction: Vector2i, pickup_index: int) -> void:
	var item: int = FORAGE_ORDER[pickup_index % FORAGE_ORDER.size()]
	_forage_reactions.play(cell, direction, item, item >= INSECT_FIRST)


func _setup_forage_clip() -> void:
	if upright_portals:
		return
	var blue := Session.cell_center(session.blue_pool)
	var amber := Session.cell_center(session.amber_pool)
	var centers := Vector4(blue.x, blue.y, amber.x, amber.y)
	var outline := _forage.get_parent() as CanvasGroup
	var ink := (outline.material as ShaderMaterial).duplicate() as ShaderMaterial
	outline.material = ink
	ink.set_shader_parameter("clip_forage_portals", true)
	ink.set_shader_parameter("forage_portal_centers", centers)
	ink.set_shader_parameter("forage_portal_half_cell", Session.CELL_SIZE * 0.5)
	for sprite: Sprite2D in [_forage, _forage_shadow, _forage_flecks]:
		var material := ShaderMaterial.new()
		material.shader = preload("res://game/sluice/play/sluice_forage_clip.gdshader")
		material.set_shader_parameter("forage_portal_centers", centers)
		material.set_shader_parameter("forage_portal_half_cell", Session.CELL_SIZE * 0.5)
		sprite.material = material


func _stretch_prop(at: Vector2) -> Transform2D:
	var stretch := session.portal_stretch(at)
	stretch.origin = at
	return stretch


func _refresh_forage() -> void:
	_forage.visible = session.allows_forage(session.fruit)
	_forage_shadow.visible = _forage.visible
	_forage_flecks.visible = _forage.visible and _forage_time < ENTRANCE_SECONDS
	if not _forage.visible:
		_set_prop_cover("forage", _forage, 0.0)
		return
	var center := Session.cell_center(session.fruit).round()
	_forage.transform = _stretch_prop(center)
	if _forage_flecks.visible:
		var item: int = FORAGE_ORDER[session.forage_index() % FORAGE_ORDER.size()]
		var frame := mini(floori(_forage_time * ENTRANCE_FRAMES / ENTRANCE_SECONDS), ENTRANCE_FRAMES - 1)
		_forage.texture = FORAGE_ENTRANCES
		_forage_shadow.texture = ENTRANCE_SHADOWS
		_forage.region_rect = Rect2(Vector2i(frame, item) * FORAGE_CEL, FORAGE_CEL)
		_forage_flecks.transform = _forage.transform
		_forage_flecks.region_rect = Rect2(Vector2i(ENTRANCE_FRAMES + frame, item) * FORAGE_CEL, FORAGE_CEL)
	else:
		_forage.texture = FORAGE
		_forage_shadow.texture = FORAGE_SHADOWS
		_forage.region_rect = Rect2(_forage_frame() * FORAGE_CEL, FORAGE_CEL)
	_forage_shadow.transform = _forage.transform
	_forage_shadow.position = center + GroundShadow.DIRECTION * GroundShadow.PROP_DROP
	_forage_shadow.region_rect = _forage.region_rect
	if not upright_portals:
		for sprite: Sprite2D in [_forage, _forage_shadow, _forage_flecks]:
			var pose := sprite.transform
			var material := sprite.material as ShaderMaterial
			material.set_shader_parameter("sprite_origin", pose.origin)
			material.set_shader_parameter("sprite_basis", Vector4(pose.x.x, pose.x.y, pose.y.x, pose.y.y))
	_set_prop_cover("forage", _forage, _forage.position.y)


func _forage_frame() -> Vector2i:
	var item: int = FORAGE_ORDER[session.forage_index() % FORAGE_ORDER.size()]
	@warning_ignore("integer_division")
	var row := item / 4
	if item < INSECT_FIRST:
		return Vector2i(item % 4, row)
	var poses: Array = INSECT_POSES[item - INSECT_FIRST]
	var idle_time := maxf(0.0, _forage_time - ENTRANCE_SECONDS)
	var frame := floori(idle_time / INSECT_POSE_SECONDS) % (poses.size() + INSECT_REST_FRAMES)
	var pose: int = poses[frame] if frame < poses.size() else poses[0]
	return Vector2i(pose, 3 + item - INSECT_FIRST)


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
					reason = "Find the key to open the exit"
				Session.Collision.EXIT_FRAME:
					reason = "Hit the door frame"
			_show_result("Game Over", GAME_OVER_TITLE, GAME_OVER_TITLE_FR, reason)
		Session.Phase.EXITING:
			_status.text = ""
		Session.Phase.WON:
			var goal := "Reached the exit" if session.door_cell != Session.NO_FRUIT else "Board filled"
			_show_result("You Win", YOU_WIN_TITLE, YOU_WIN_TITLE_FR, goal)
	if not vortex_level and session.door_cell != Session.NO_FRUIT \
			and session.phase in [Session.Phase.READY, Session.Phase.RUNNING]:
		var objective := "Collect the key and reach the exit"
		if session.door_open or session.is_door_opening():
			objective = "Enter the exit"
		elif session.has_key:
			objective = "Bring the key to the door"
		_status.text = "%s   ·   %s" % [tr(_status.text), tr(objective)]


func _show_result(title: String, artwork: Texture2D, french_artwork: Texture2D, reason: String) -> void:
	var localized_title := tr(title)
	var french := TranslationServer.get_locale().get_slice("_", 0) == "fr"
	_result_art.texture = french_artwork if french else artwork
	_result_art.accessibility_name = localized_title
	_result_art.visible = french or localized_title == title
	_result_heading.text = title
	_result_heading.visible = not _result_art.visible
	_result_reason.text = reason
