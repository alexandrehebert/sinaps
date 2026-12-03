extends Node2D
## The player keeps this board, session, and snake until they leave Game.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const FORAGE := preload("res://game/sluice/art/sluice-forage-v2.png")
const FORAGE_CEL := Vector2i(96, 96)
const FORAGE_ORDER := [0, 1, 12, 2, 3, 4, 5, 13, 6, 7, 8, 9, 14, 10, 11]
const INSECT_FIRST := 12
const INSECT_POSES := [
	[0, 0, 1, 0, 2, 0, 3, 0], # Scarab alternates steps with a brief wing-case lift.
	[0, 1, 2, 3, 2, 1],       # Moth opens and settles its wings.
	[0, 1, 0, 2, 0, 3, 3],    # Cricket holds its crouch before standing.
]
const INSECT_POSE_SECONDS := 0.16
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

var session := Session.new()
var _forage_time := 0.0

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _forage: Sprite2D = $Board/ForageOutline/Forage
@onready var _score: Label = $Score
@onready var _status: Label = $Status


func _ready() -> void:
	var window := get_window()
	window.content_scale_size = Vector2i(528, 568)
	window.size = window.content_scale_size
	snake.setup(session)
	snake.render_pose()
	_refresh_status()
	_forage.texture = FORAGE
	_clip_outline_to_board(_forage.get_parent().material)
	_refresh_forage()


func _clip_outline_to_board(ink: ShaderMaterial) -> void:
	var bounds := _board.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, _board.size)
	# CanvasGroup can draw its rim past the Control's child clip.
	ink.set_shader_parameter("clip_rect", Vector4(bounds.position.x, bounds.position.y, bounds.end.x, bounds.end.y))


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	if session.phase == Session.Phase.READY or session.phase == Session.Phase.RUNNING:
		snake.advance_face(delta)
	if session.phase != Session.Phase.RUNNING:
		return
	var last_score := session.score
	var last_frame := _forage_frame()
	session.advance(delta)
	if session.phase != Session.Phase.RUNNING:
		snake.reset_face()
	snake.render_pose()
	if last_score != session.score:
		_forage_time = 0.0
	else:
		_forage_time += delta
	if last_score != session.score or session.phase != Session.Phase.RUNNING:
		_refresh_status()
	if last_frame != _forage_frame() or last_score != session.score:
		_refresh_forage()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_R:
			session.reset()
			snake.reset_face()
			_forage_time = 0.0
			snake.render_pose()
			_refresh_forage()
		KEY_SPACE:
			session.toggle_pause()
		KEY_F1:
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())
			return
		_:
			for direction in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction]):
					if session.steer(CONTROLS[direction]):
						snake.render_pose()
					_refresh_status()
					get_viewport().set_input_as_handled()
					return
			return
	_refresh_status()
	get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 528, 568), Color("322322"))
	if _board == null:
		return
	draw_texture(Art.BOARD, _board.position)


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
	var frame := floori(_forage_time / INSECT_POSE_SECONDS) % poses.size()
	return Vector2i(poses[frame], 3 + item - INSECT_FIRST)


func _refresh_status() -> void:
	_score.text = "Score  %d" % session.score
	match session.phase:
		Session.Phase.READY:
			_status.text = "Arrows / WASD to start"
		Session.Phase.RUNNING:
			_status.text = "Space Pause   ·   R Restart"
		Session.Phase.PAUSED:
			_status.text = "Paused   ·   Space Resume   ·   R Restart"
		Session.Phase.LOST:
			var reason := "Hit the wall" if session.collision == Session.Collision.WALL else "Hit your tail"
			_status.text = "%s   ·   R Restart" % reason
		Session.Phase.WON:
			_status.text = "Board filled   ·   R Play again"
