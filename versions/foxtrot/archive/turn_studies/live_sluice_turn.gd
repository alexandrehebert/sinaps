extends Node2D
## Render the east-to-south turn in the original reference panel at 1×.

const CELLS: Texture2D = preload("res://archive/art/runtime/sluice-b-exact-poses-v1.png")
const SOURCE_BOARD := preload("res://archive/turn_studies/study_board.gd")
const FLOOR: Texture2D = SOURCE_BOARD.ART
const ContactShadow = preload("res://archive/turn_studies/sluice_contact_shadow.gd")
const CANVAS := Vector2i(528, 568)
const PANEL := Vector2i(495, 495)
const PANEL_ORIGIN := Vector2(16, 38)
const TURN_TIME := 3.2
const STEP_TIME := 1.0 / 120.0

@export var playback_seconds := TURN_TIME

@onready var body = $Panel/Body
@onready var head = $Panel/Head
var _board: ImageTexture
var _shadow: ContactShadow
var _elapsed := 0.0
var _playing := true
var _first_tick := true
var _ground := Vector2.ZERO
var _yaw := 0.0

func _ready() -> void:
	var window := get_window()
	window.content_scale_size = CANVAS
	if window.size.x < CANVAS.x or window.size.y < CANVAS.y:
		window.size = CANVAS
	_board = _clean_board()
	_shadow = ContactShadow.new()
	$Panel.add_child(_shadow)
	$Panel.move_child(_shadow, 0)
	body.configure(CELLS)
	head.configure(CELLS, FLOOR)
	_show_pose()

func _process(delta: float) -> void:
	if _first_tick:
		_first_tick = false
		return
	if _playing:
		_elapsed = minf(playback_seconds, _elapsed + delta)
		_playing = _elapsed < playback_seconds
		_show_pose()

func _show_pose() -> void:
	var progress := _travel_progress(_elapsed / playback_seconds)
	var pose: Dictionary = body.set_travel(progress)
	_ground = pose.ground
	_yaw = _head_direction(progress, pose.forward).angle()
	_put_head_pose()
	_shadow.put_pose(pose.shadow, _ground, _yaw, head.turn_sheet != null)

func _put_head_pose() -> void:
	head.put_pose(_ground, _yaw)

func _travel_progress(phase: float) -> float:
	return phase

func _head_direction(_progress: float, travel_direction: Vector2) -> Vector2:
	return travel_direction

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_SPACE:
			_playing = not _playing and _elapsed < playback_seconds
		KEY_LEFT, KEY_RIGHT:
			_playing = false
			var direction := 1.0 if event.physical_keycode == KEY_RIGHT else -1.0
			_elapsed = clampf(_elapsed + STEP_TIME * direction, 0.0, playback_seconds)
			_show_pose()
		KEY_R:
			_elapsed = 0.0
			_first_tick = true
			_playing = true
			_show_pose()
		_:
			return
	get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(CANVAS)), Color("322322"))
	if _board == null:
		return
	draw_texture(_board, PANEL_ORIGIN)

func _clean_board() -> ImageTexture:
	return SOURCE_BOARD.clean()
