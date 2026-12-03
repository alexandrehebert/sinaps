extends "res://archive/turn_studies/live_sluice_turn.gd"
## A soft start and finish for the alternate east-to-south turn.

const RAMP := 0.16
@onready var guides = $Guides

func _ready() -> void:
	super._ready()
	guides.rail = body.guide_path()
	guides.queue_redraw()

func _travel_progress(phase: float) -> float:
	# Integrate a smoothstep speed ramp so departure and arrival both settle
	# without a velocity jump. The middle of the route still keeps moving.
	if phase < RAMP:
		return _ramp_distance(phase)
	if phase > 1.0 - RAMP:
		return 1.0 - _ramp_distance(1.0 - phase)
	return (phase - RAMP * 0.5) / (1.0 - RAMP)

func _head_direction(progress: float, travel_direction: Vector2) -> Vector2:
	var direction: Vector2 = body.gaze_direction(progress, travel_direction)
	guides.show_pose(_ground, travel_direction, direction)
	return direction

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		guides.visible = not guides.visible
		guides.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_key_input(event)

func _ramp_distance(phase: float) -> float:
	var unit := phase / RAMP
	return RAMP * unit * unit * unit * (1.0 - 0.5 * unit) / (1.0 - RAMP)
