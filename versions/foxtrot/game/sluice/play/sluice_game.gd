extends Node2D
## The player keeps this board, session, and snake until they leave Game.

signal debug_return_requested

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const PickupEffects := preload("res://game/sluice/play/sluice_pickup_effects.gd")
const PortalPools := preload("res://game/sluice/play/sluice_portal_pools.gd")
const UPRIGHT_ART := "res://game/sluice/play/sluice_portal_pair.tscn"
const MotionEffects := preload("res://game/sluice/play/sluice_motion_effects.gd")
const Ambience := preload("res://game/sluice/play/sluice_ambience.gd")
const LossFade := preload("res://game/sluice/play/sluice_loss_fade.gd")
const TouchJoystick := preload("res://game/sluice/play/touch_joystick.gd")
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
const HUD_MARGIN := 16.0
const JOYSTICK_GAP := 10.0
const JOYSTICK_CAPTION_GAP := 7.0
const JOYSTICK_MAX_SCALE := 2.5
const JOYSTICK_HINT_RADIUS := TouchJoystick.BASE_RADIUS + 4.0
const JOYSTICK_HINT_TRAVEL := TouchJoystick.TRAVEL * 0.72
const JOYSTICK_HINT_PRESS_SECONDS := 0.065
const JOYSTICK_HINT_RETURN_SECONDS := 0.155
const EXIT_CLOSE_DISTANCE := Session.CELL_SIZE * 1.12
const EXIT_OPEN_DISTANCE := Session.CELL_SIZE * 1.85
const EXIT_APERTURE_SECONDS := 0.22
const UPRIGHT_EXIT_NEAR_DISTANCE := Session.CELL_SIZE * 1.45
const UPRIGHT_EXIT_APERTURE_SECONDS := 0.32
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

@export var large_map := false
@export var upright_portals := false
@export var compact_portal_playtest := false
@export var extra_board_padding := Vector2i(72, 88)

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

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _portals: PortalPools = $Board/Portals
@onready var _court_exit: Node2D = get_node_or_null("Board/CourtExit")
@onready var _floor: TextureRect = $Floor
@onready var _floor_material: ShaderMaterial = _floor.material
@onready var _ambience: Ambience = $Board/Ambience
@onready var _pickup_effects: PickupEffects = $Board/PickupClip/PickupEffects
@onready var _motion_effects: MotionEffects = $Board/MotionEffects
@onready var _forage: Sprite2D = $Board/ForageOutline/Forage
@onready var _forage_shadow: Sprite2D = $Board/ForageShadow
@onready var _forage_flecks: Sprite2D = $Board/ForageFlecks
@onready var _score: Label = $Score
@onready var _status: Label = $Status
@onready var _game_over: VBoxContainer = $GameOver
@onready var _game_over_reason: Label = $GameOver/Reason
@onready var _joystick_hint: Node2D = $JoystickHint
@onready var _joystick_caption: Label = $JoystickHint/Caption
@onready var _joystick: TouchJoystick = $TouchJoystick
@onready var _loss_fade: LossFade = $LossFade


func _ready() -> void:
	# The regular compact board always uses the upright arches.
	upright_portals = upright_portals or (not large_map and not compact_portal_playtest)
	session = Session.new(large_map, upright_portals)
	if compact_portal_playtest:
		$Title.text = "Foxtrot · Floor portal playtest"
	elif large_map:
		$Title.text = "Foxtrot · Upright portals" if upright_portals else "Foxtrot · Large map"
	var window := get_window()
	if get_viewport() == window:
		var extra_tiles := session.board_size - Session.BOARD_SIZE
		window.content_scale_size = COMPACT_VIEW_SIZE + Vector2i(Vector2(extra_tiles) * Session.CELL_SIZE) \
			+ 2 * extra_board_padding
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	_board.size = Vector2(session.board_size) * Session.CELL_SIZE
	_board.clip_contents = extra_board_padding == Vector2i.ZERO
	_floor.texture = Art.BOARD
	_floor_material.set_shader_parameter(&"board_cells", Vector2(session.board_size))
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
		_court_exit.get_node("Key").position = Session.cell_center(session.key_cell)
		var door := _court_exit.get_node("Door") as Node2D
		door.position = Session.cell_center(session.door_cell)
	_pickup_effects.setup(_score)
	session.forage_collected.connect(_on_forage_collected)
	_joystick_hint.draw.connect(_draw_joystick_hint)
	_joystick.visibility_changed.connect(_refresh_joystick_hint)
	_joystick.pointer_started.connect(_on_pointer_started)
	_joystick.direction_changed.connect(_steer)
	snake.setup(session, Bandanas.current_index(get_tree()))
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
	_game_over.resized.connect(_layout_game_over)
	_layout_view()
	_forage_flecks.texture = FORAGE_ENTRANCES
	_forage_shadow.self_modulate = GroundShadow.TINT
	_refresh_forage()


func _refresh_court_exit() -> void:
	if _court_exit != null:
		var key: Sprite2D = _court_exit.get_node("Key")
		var locked: Sprite2D = _court_exit.get_node("Door/Locked")
		var open: Sprite2D = _court_exit.get_node("Door/Open")
		key.visible = not session.has_key
		locked.visible = not session.has_key
		open.visible = session.has_key
		_set_prop_cover("key", key, Session.cell_center(session.key_cell).y)
		_set_prop_cover("door", open if session.has_key else locked, Session.cell_center(session.door_cell).y)


func _set_prop_cover(prop: String, sprite: Sprite2D, ground_y: float) -> void:
	var bounds := Rect2()
	if sprite.visible:
		var relative := _board.get_global_transform().affine_inverse() * sprite.get_global_transform()
		bounds = relative * sprite.get_rect()
	snake.set_prop_cover(prop, sprite, bounds, ground_y)
	if prop == "forage" and _upright_art != null:
		var behind := sprite.visible and ground_y < _portals.blue.position.y
		var arch_index := _upright_art.get_index()
		var forage_index := sprite.get_parent().get_index()
		var flecks_index := _forage_flecks.get_index()
		if behind and arch_index < flecks_index:
			_board.move_child(_upright_art, flecks_index)
		elif not behind and arch_index > forage_index:
			_board.move_child(_upright_art, forage_index)
		_upright_art.set_forage_cover(sprite, Rect2() if behind else bounds)


func _advance_exit_aperture(delta: float) -> void:
	var target := 1.0
	if not session.portal_crossing_pending():
		var center := _portals.amber.position
		var tail := session.tail_station()
		var head := session.head_station()
		var samples := maxi(1, ceili((head - tail) / (Session.CELL_SIZE * 0.25)))
		var distance := EXIT_OPEN_DISTANCE
		# Include the trail so the pool waits for the tail to pass.
		for index in range(samples + 1):
			var station := lerpf(tail, head, float(index) / samples)
			distance = minf(distance, session.point_at(station).distance_to(center))
			if distance <= EXIT_CLOSE_DISTANCE:
				break
		if upright_portals:
			target = 0.0 if distance <= UPRIGHT_EXIT_NEAR_DISTANCE else 1.0
		else:
			target = smoothstep(EXIT_CLOSE_DISTANCE, EXIT_OPEN_DISTANCE, distance)
	var duration := UPRIGHT_EXIT_APERTURE_SECONDS if upright_portals else EXIT_APERTURE_SECONDS
	_set_exit_aperture(move_toward(_exit_aperture, target, delta / duration))


func _set_exit_aperture(aperture: float) -> void:
	if _exit_aperture == aperture:
		return
	_exit_aperture = aperture
	if _upright_art != null:
		_upright_art.set_amber_aperture(aperture)
		_floor_material.set_shader_parameter(&"refraction_exit_aperture", aperture)
		snake.update_upright_exit_cover(_upright_art.amber, _upright_art.amber_has_depth(),
			_upright_art.amber_next, _upright_art.amber_blend)
	else:
		_portals.set_amber_aperture(smoothstep(0.0, 1.0, aperture))


func _layout_view() -> void:
	var view_size := get_viewport_rect().size
	var gutter := (view_size - _board.size) * 0.5
	_board.position = gutter.floor()
	_floor.size = view_size
	var uv_origin := _board.position / view_size
	var uv_size := _board.size / view_size
	_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))
	_loss_fade.layout(view_size, _board.get_rect())

	$Title.position = Vector2(HUD_MARGIN, HUD_MARGIN)
	_score.position = Vector2(view_size.x - HUD_MARGIN - _score.size.x, HUD_MARGIN + 1.0)
	_status.position = Vector2(HUD_MARGIN, view_size.y - HUD_MARGIN - _status.get_minimum_size().y)
	_layout_game_over()

	_layout_joystick(view_size, gutter)
	_joystick.release()
	_refresh_status()


func _layout_game_over() -> void:
	_game_over.position = (get_viewport_rect().get_center() - _game_over.size * 0.5).round()


func _layout_joystick(view_size: Vector2, gutter: Vector2) -> void:
	var caption_space := JOYSTICK_CAPTION_GAP + _joystick_caption.get_minimum_size().y
	var radius_on_right := minf(gutter.x * 0.5, view_size.y * 0.5 - caption_space) - JOYSTICK_GAP
	var radius_below := (gutter.y - caption_space) * 0.5 - JOYSTICK_GAP
	var available_radius := maxf(radius_on_right, radius_below)
	if radius_on_right > radius_below:
		_joystick_hint.position = Vector2(view_size.x - gutter.x * 0.5, view_size.y * 0.5).round()
	else:
		_joystick_hint.position = Vector2(view_size.x * 0.5, view_size.y - (gutter.y + caption_space) * 0.5).round()
	_has_hint_space = available_radius >= JOYSTICK_HINT_RADIUS
	var stick_scale := clampf(available_radius / JOYSTICK_HINT_RADIUS, 1.0, JOYSTICK_MAX_SCALE)
	_joystick.scale = Vector2.ONE * stick_scale
	_joystick_caption.position.y = ceilf(JOYSTICK_HINT_RADIUS * stick_scale) + JOYSTICK_CAPTION_GAP
	_joystick_hint.queue_redraw()


func _draw_joystick_hint() -> void:
	var stick_scale := _joystick.scale.x
	var radius := TouchJoystick.BASE_RADIUS * stick_scale
	var grip_radius := TouchJoystick.GRIP_RADIUS * stick_scale
	_joystick_hint.draw_circle(Vector2.ZERO, JOYSTICK_HINT_RADIUS * stick_scale,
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
	if is_node_ready() and what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_held_steering_keys.clear()
		_reset_joystick_hint()


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var last_phase := session.phase
	if last_phase != Session.Phase.PAUSED:
		_pickup_effects.advance(delta)
		_motion_effects.advance(delta)
	if last_phase == Session.Phase.LOST:
		_loss_fade.advance(delta)
	if last_phase == Session.Phase.WON and snake.is_eating():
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
	var last_score := session.score
	var last_frame := _forage_frame()
	var had_entrance := _forage_time < ENTRANCE_SECONDS
	_forage_time += delta
	if last_phase == Session.Phase.RUNNING:
		var previous_tail := session.tail_station()
		session.advance(delta)
		_advance_exit_aperture(delta)
		_motion_effects.track_tail(session, previous_tail)
		if session.phase == Session.Phase.LOST:
			snake.reset_face()
		if session.phase != Session.Phase.RUNNING:
			_joystick.release()
		snake.render_pose()
		if session.phase == Session.Phase.LOST:
			_loss_fade.begin(snake.loss_focus_path())
			_motion_effects.impact(session.collision_point(), session.collision_direction(),
				session.collision != Session.Collision.TAIL)
	if _upright_art != null:
		_upright_art.animate(session.portal_contacts(), session.upright_crossing_pulse(),
			session.upright_inlet_reflection())
	else:
		_portals.animate(delta, session.portal_contacts(), session.portal_approach_field())
	if had_key != session.has_key:
		_refresh_court_exit()
	if last_score != session.score:
		_forage_time = 0.0
	if last_score != session.score or last_phase != session.phase or had_key != session.has_key:
		_refresh_status()
	if had_entrance or last_frame != _forage_frame() or last_score != session.score:
		_refresh_forage()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if not event.pressed:
		if _held_steering_keys.erase(event.physical_keycode):
			_refresh_joystick_hint()
			get_viewport().set_input_as_handled()
		return
	if event.physical_keycode == KEY_ESCAPE and get_viewport() != get_window():
		get_viewport().set_input_as_handled()
		debug_return_requested.emit()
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


func _on_pointer_started() -> void:
	if session.phase in [Session.Phase.LOST, Session.Phase.WON]:
		_restart()


func _restart() -> void:
	session.reset()
	_set_exit_aperture(1.0)
	if _upright_art != null:
		_upright_art.animate(Vector2.ZERO)
	else:
		_portals.animate(0.0)
	_refresh_court_exit()
	_reset_joystick_hint()
	_loss_fade.hide()
	_pickup_effects.reset()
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


func _refresh_forage() -> void:
	_forage.visible = session.fruit != Session.NO_FRUIT
	_forage_shadow.visible = _forage.visible
	_forage_flecks.visible = _forage.visible and _forage_time < ENTRANCE_SECONDS
	if not _forage.visible:
		_set_prop_cover("forage", _forage, 0.0)
		return
	_forage.position = Session.cell_center(session.fruit).round()
	if _forage_flecks.visible:
		var item: int = FORAGE_ORDER[session.score % FORAGE_ORDER.size()]
		var frame := mini(floori(_forage_time * ENTRANCE_FRAMES / ENTRANCE_SECONDS), ENTRANCE_FRAMES - 1)
		_forage.texture = FORAGE_ENTRANCES
		_forage_shadow.texture = ENTRANCE_SHADOWS
		_forage.region_rect = Rect2(Vector2i(frame, item) * FORAGE_CEL, FORAGE_CEL)
		_forage_flecks.position = _forage.position
		_forage_flecks.region_rect = Rect2(Vector2i(ENTRANCE_FRAMES + frame, item) * FORAGE_CEL, FORAGE_CEL)
	else:
		_forage.texture = FORAGE
		_forage_shadow.texture = FORAGE_SHADOWS
		_forage.region_rect = Rect2(_forage_frame() * FORAGE_CEL, FORAGE_CEL)
	_forage_shadow.position = _forage.position + GroundShadow.DIRECTION * GroundShadow.PROP_DROP
	_forage_shadow.region_rect = _forage.region_rect
	_set_prop_cover("forage", _forage, _forage.position.y)


func _forage_frame() -> Vector2i:
	var item: int = FORAGE_ORDER[session.score % FORAGE_ORDER.size()]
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
	_score.text = "Score  %d" % session.score
	_refresh_joystick_hint()
	var lost := session.phase == Session.Phase.LOST
	_game_over.visible = lost
	_status.visible = not lost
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
			_game_over_reason.text = reason
		Session.Phase.WON:
			var goal := "Reached the exit" if large_map else "Board filled"
			_status.text = "%s   ·   Click, tap, or press R to play again" % goal
	if large_map and session.phase in [Session.Phase.READY, Session.Phase.RUNNING]:
		_status.text += "   ·   " + ("Key collected · Reach the open exit" if session.has_key else "Collect the key and reach the exit")
