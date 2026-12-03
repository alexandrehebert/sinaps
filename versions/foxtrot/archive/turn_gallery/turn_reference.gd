extends "res://archive/turn_gallery/turn_gallery.gd"
## Review the complete chronological B frame lists on the existing grid stage.

const Sequence = preload("res://archive/turn_gallery/turn_reference_sequence.gd")
const FPS := 24.0
const END_HOLD := 8
var frame_index := 0
var turn_index := 0
var show_anchors := false
var sequences: Array = []
var _accumulator := 0.0
var _hold_frames := 0

func _ready() -> void:
	for turn in TURNS:
		sequences.append(Sequence.build(DIRECTIONS[turn.x], DIRECTIONS[turn.y]))
	super._ready()
	$Controls.text = "← → Frame    ↑ ↓ Turn    Space Pause    R Replay    B Cloth    G Grid    A Anchors"

func _process(delta: float) -> void:
	if paused:
		return
	_accumulator += delta
	while _accumulator >= 1.0 / FPS:
		_accumulator -= 1.0 / FPS
		var count: int = sequences[turn_index].size()
		if frame_index < count - 1:
			show_frame(turn_index, frame_index + 1)
		elif _hold_frames < END_HOLD:
			_hold_frames += 1
		else:
			_hold_frames = 0
			show_frame(posmod(turn_index + 1, sequences.size()), 0)

# The base stage initializes the floor and calls seek. Playback uses indexed frames.
func seek(index: int, _seconds: float) -> void:
	show_frame(index, 0)

func show_frame(turn: int, frame: int) -> void:
	if turn != turn_index:
		_hold_frames = 0
	turn_index = turn
	frame_index = clampi(frame, 0, sequences[turn].size() - 1)
	frame_pose = sequences[turn][frame_index]
	snake.update_pose(frame_pose.points, frame_pose.heading, frame_pose.travel, dressed)
	var headings := TURNS[turn]
	title.text = "%d / %d   %s → %s     Frame %02d / %02d" % [turn + 1, TURNS.size(),
		DIRECTION_NAMES[headings.x], DIRECTION_NAMES[headings.y], frame_index + 1, sequences[turn].size()]
	queue_redraw()
	$Anchors.queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_LEFT:
			paused = true
			show_frame(turn_index, frame_index - 1)
		KEY_RIGHT:
			paused = true
			show_frame(turn_index, frame_index + 1)
		KEY_UP:
			show_frame(posmod(turn_index - 1, sequences.size()), 0)
		KEY_DOWN:
			show_frame(posmod(turn_index + 1, sequences.size()), 0)
		KEY_R:
			_hold_frames = 0
			_accumulator = 0.0
			paused = false
			show_frame(turn_index, 0)
		KEY_B:
			dressed = not dressed
			show_frame(turn_index, frame_index)
		KEY_G:
			show_grid = not show_grid
			queue_redraw()
		KEY_A:
			show_anchors = not show_anchors
			$Anchors.queue_redraw()
		KEY_SPACE:
			paused = not paused
		_:
			return
	get_viewport().set_input_as_handled()

func draw_anchors() -> void:
	if not show_anchors:
		return
	var wrap: Dictionary = snake.pose_report().bandana
	if wrap.is_empty():
		return
	$Anchors.draw_line(wrap.triangle_root, wrap.knot_root, Color("fff4cc"), 1.0)
	$Anchors.draw_circle(wrap.triangle_root, 2.0, Color("ffab49"))
	$Anchors.draw_circle(wrap.knot_root, 2.0, Color("8ee6ee"))
