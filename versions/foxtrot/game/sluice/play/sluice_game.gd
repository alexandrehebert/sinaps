extends Node2D
## The player keeps this board, session, and snake until they leave Game.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

var session := Session.new()

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _score: Label = $Score
@onready var _status: Label = $Status


func _ready() -> void:
	var window := get_window()
	window.content_scale_size = Vector2i(528, 568)
	window.size = window.content_scale_size
	snake.setup(session)
	snake.render_pose()
	_refresh_status()
	queue_redraw()


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	if session.phase != Session.Phase.RUNNING:
		return
	var last_score := session.score
	session.advance(delta)
	snake.render_pose()
	if last_score != session.score or session.phase != Session.Phase.RUNNING:
		_refresh_status()
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_R:
			session.reset()
			snake.render_pose()
			queue_redraw()
		KEY_SPACE:
			session.toggle_pause()
		KEY_F1:
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())
			return
		_:
			for direction in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction]):
					session.steer(CONTROLS[direction])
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
	if session.fruit == Session.NO_FRUIT:
		return
	var at := (_board.position + Session.cell_center(session.fruit)).round()
	draw_rect(Rect2(at + Vector2(-8, 1), Vector2(18, 10)), Color("733a294f"))
	draw_rect(Rect2(at + Vector2(-8, -5), Vector2(16, 12)), Color("772f25"))
	draw_rect(Rect2(at + Vector2(-6, -7), Vector2(12, 15)), Color("b54e2d"))
	draw_rect(Rect2(at + Vector2(-5, -5), Vector2(10, 9)), Color("eb7040"))
	draw_rect(Rect2(at + Vector2(-4, -4), Vector2(3, 3)), Color("ffd176"))
	draw_rect(Rect2(at + Vector2(0, -10), Vector2(6, 3)), Color("73934b"))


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
