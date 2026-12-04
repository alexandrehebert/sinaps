extends Node2D
## The player keeps this board, session, and snake until they leave Game.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const PickupEffects := preload("res://game/sluice/play/sluice_pickup_effects.gd")
const Ambience := preload("res://game/sluice/play/sluice_ambience.gd")
const LossFade := preload("res://game/sluice/play/sluice_loss_fade.gd")
const TouchJoystick := preload("res://game/sluice/play/touch_joystick.gd")
const FORAGE := preload("res://game/sluice/art/sluice-forage-v2.png")
const FORAGE_CEL := Vector2i(96, 96)
const FORAGE_ORDER := [0, 1, 12, 2, 3, 4, 5, 13, 6, 7, 8, 9, 14, 10, 11]
const FORAGE_COLORS := [
	Color("ed4e2e"), Color("705a9b"), Color("ffc347"), Color("aa4b6f"),
	Color("f0d4a7"), Color("dc345a"), Color("52b49c"), Color("994c7e"),
	Color("b9623a"), Color("ed5b7f"), Color("e89b35"), Color("eaddad"),
	Color("9caa67"), Color("ad7591"), Color("d89840"),
]
const INSECT_FIRST := 12
const INSECT_POSES := [
	[0, 0, 1, 0, 2, 0, 3, 0], # Scarab alternates steps with a brief wing-case lift.
	[0, 1, 2, 3, 2, 1],       # Moth opens and settles its wings.
	[0, 1, 0, 2, 0, 3, 3],    # Cricket holds its crouch before standing.
]
const INSECT_POSE_SECONDS := 0.16
const INSECT_REST_FRAMES := 6
const COMPACT_VIEW_SIZE := Vector2i(528, 568)
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

@export var extra_board_padding := Vector2i(72, 88)

var session := Session.new()
var _forage_time := 0.0
var _mist_time := 0.0

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _floor: TextureRect = $Board/Floor
@onready var _floor_material: ShaderMaterial = _floor.material
@onready var _ambience: Ambience = $Board/Ambience
@onready var _pickup_effects: PickupEffects = $Board/PickupClip/PickupEffects
@onready var _forage: Sprite2D = $Board/ForageOutline/Forage
@onready var _score: Label = $Score
@onready var _status: Label = $Status
@onready var _joystick: TouchJoystick = $TouchJoystick
@onready var _loss_fade: LossFade = $LossFade


func _ready() -> void:
	var window := get_window()
	window.content_scale_size = COMPACT_VIEW_SIZE + 2 * extra_board_padding
	window.size = window.content_scale_size
	var padding := Vector2(extra_board_padding)
	_board.position += padding
	_board.size = Vector2(Session.BOARD_SIZE) * Session.CELL_SIZE
	_board.clip_contents = extra_board_padding == Vector2i.ZERO
	$Title.position.x += padding.x
	_score.position.x += padding.x
	_status.position += Vector2(padding.x, 2.0 * padding.y)
	_floor.texture = Art.BOARD
	if extra_board_padding != Vector2i.ZERO:
		var view_size := Vector2(window.content_scale_size)
		var board_bounds := _board.get_rect()
		_floor.offset_left = -board_bounds.position.x
		_floor.offset_top = -board_bounds.position.y
		_floor.offset_right = view_size.x - board_bounds.end.x
		_floor.offset_bottom = view_size.y - board_bounds.end.y
		var uv_origin := board_bounds.position / view_size
		var uv_size := board_bounds.size / view_size
		_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))
	_pickup_effects.setup(_score)
	session.forage_collected.connect(_on_forage_collected)
	_joystick.pointer_started.connect(_on_pointer_started)
	_joystick.direction_changed.connect(_steer)
	snake.setup(session)
	snake.render_pose()
	_refresh_status()
	_forage.texture = FORAGE
	_refresh_forage()


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var last_phase := session.phase
	if last_phase != Session.Phase.PAUSED:
		_pickup_effects.advance(delta)
	if last_phase == Session.Phase.LOST:
		_loss_fade.advance(delta)
	if last_phase != Session.Phase.READY and last_phase != Session.Phase.RUNNING:
		return
	_mist_time += delta
	_floor_material.set_shader_parameter(&"mist_time", _mist_time)
	_ambience.advance(delta)
	snake.advance_face(delta)

	var last_score := session.score
	var last_frame := _forage_frame()
	_forage_time += delta
	if last_phase == Session.Phase.RUNNING:
		session.advance(delta)
		if session.phase != Session.Phase.RUNNING:
			snake.reset_face()
			_joystick.release()
		snake.render_pose()
		if session.phase == Session.Phase.LOST:
			_loss_fade.begin(snake.loss_focus_path(), get_window().content_scale_size)
	if last_score != session.score:
		_forage_time = 0.0
	if last_score != session.score or last_phase != session.phase:
		_refresh_status()
	if last_frame != _forage_frame() or last_score != session.score:
		_refresh_forage()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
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
			SceneFlow.return_to_debug(get_tree())
			return
		_:
			for direction in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction]):
					_steer(CONTROLS[direction])
					get_viewport().set_input_as_handled()
					return
			return
	get_viewport().set_input_as_handled()


func _on_pointer_started() -> void:
	if session.phase in [Session.Phase.LOST, Session.Phase.WON]:
		_restart()


func _restart() -> void:
	session.reset()
	_loss_fade.hide()
	_pickup_effects.reset()
	snake.reset_face()
	_forage_time = 0.0
	snake.render_pose()
	_refresh_forage()
	_refresh_status()


func _steer(direction: Vector2i) -> void:
	if session.steer(direction):
		snake.render_pose()
	_refresh_status()


func _draw() -> void:
	var view_size := Vector2(COMPACT_VIEW_SIZE + 2 * extra_board_padding)
	draw_rect(Rect2(Vector2.ZERO, view_size), Color("322322"))


func _on_forage_collected(cell: Vector2i, direction: Vector2i, pickup_index: int) -> void:
	var item: int = FORAGE_ORDER[pickup_index % FORAGE_ORDER.size()]
	_pickup_effects.play(Session.cell_center(cell), Vector2(direction), FORAGE_COLORS[item])


func _refresh_forage() -> void:
	_forage.visible = session.fruit != Session.NO_FRUIT
	if not _forage.visible:
		return
	_forage.position = Session.cell_center(session.fruit).round()
	_forage.region_rect = Rect2(_forage_frame() * FORAGE_CEL, FORAGE_CEL)


func _forage_frame() -> Vector2i:
	var item: int = FORAGE_ORDER[session.score % FORAGE_ORDER.size()]
	@warning_ignore("integer_division")
	var row := item / 4
	if item < INSECT_FIRST:
		return Vector2i(item % 4, row)
	var poses: Array = INSECT_POSES[item - INSECT_FIRST]
	var frame := floori(_forage_time / INSECT_POSE_SECONDS) % (poses.size() + INSECT_REST_FRAMES)
	var pose: int = poses[frame] if frame < poses.size() else poses[0]
	return Vector2i(pose, 3 + item - INSECT_FIRST)


func _refresh_status() -> void:
	_score.text = "Score  %d" % session.score
	match session.phase:
		Session.Phase.READY:
			_status.text = "Drag anywhere or use Arrows / WASD to start"
		Session.Phase.RUNNING:
			_status.text = "Space Pause   ·   R Restart"
		Session.Phase.PAUSED:
			_status.text = "Paused   ·   Space Resume   ·   R Restart"
		Session.Phase.LOST:
			var reason := "Hit the wall" if session.collision == Session.Collision.WALL else "Hit your tail"
			_status.text = "%s   ·   Click, tap, or press R to restart" % reason
		Session.Phase.WON:
			_status.text = "Board filled   ·   Click, tap, or press R to play again"
