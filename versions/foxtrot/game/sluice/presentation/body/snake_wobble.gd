extends RefCounted
## Secondary motion sampled from travel so playback and scrubbing agree.

enum Mode { OFF, SMOOTH, RETRO }
const LABELS := ["Off", "Smooth", "Retro"]
const RETRO_HOLD_DISTANCE := 12.0 # About ten held poses per second at the default speed.
const SWAY_WAVELENGTH := 154.0
const SWAY_TRAVEL := 122.0

var idle_tail_offset := 0.0

var _mode := Mode.OFF
var _travel := 0.0
var _sway_phase := 0.0
var _motion_weight := 0.0
var _tail_flick := 0.0
var _forward := Vector2.ZERO


func sample(mode: Mode, travel: float, head: float, tail: float, tangent: Callable,
		initial_motion_weight := 0.0) -> void:
	_mode = mode
	if mode == Mode.OFF:
		return
	_travel = floorf(travel / RETRO_HOLD_DISTANCE) * RETRO_HOLD_DISTANCE if mode == Mode.RETRO else travel
	var held_back := travel - _travel
	var tail_sample := tail - held_back
	_forward = tangent.call(head - held_back)
	_sway_phase = TAU * fmod(_travel / SWAY_TRAVEL, 1.0)
	_motion_weight = lerpf(initial_motion_weight, 1.0, smoothstep(0.0, 45.0, _travel))
	# Sample the bend behind the tip to delay the outward flick and rebound.
	var outward: Vector2 = tangent.call(tail_sample - 30.0)
	var rebound: Vector2 = tangent.call(tail_sample - 54.0)
	_tail_flick = -15.0 * outward.cross(tangent.call(tail_sample - 8.0))
	_tail_flick += 8.0 * rebound.cross(tangent.call(tail_sample - 34.0))


func section_offset(direction: Vector2, behind_head: float, from_tail: float) -> Vector2:
	if _mode == Mode.OFF:
		return Vector2.ZERO
	var neck_release := smoothstep(52.0, 104.0, behind_head)
	var tip_weight := 1.0 - smoothstep(0.0, 58.0, from_tail)
	var wave := sin(_sway_phase - TAU * behind_head / SWAY_WAVELENGTH)
	var sway := wave * (3.75 + 2.0 * tip_weight)
	var offset := (sway + _tail_flick * tip_weight) * neck_release * _motion_weight
	if _mode == Mode.RETRO:
		offset *= 1.5
	return direction.orthogonal() * (offset + idle_tail_offset * tip_weight)


func bandana_flutter(horizontal_sign := 1.0) -> Vector2:
	if _mode == Mode.OFF:
		return Vector2.ZERO
	var wind := _travel * 0.09
	# Let the free cloth rise in a gust and fall back as it swings across the neck.
	var flutter := Vector2(-2.2 * _forward.x * horizontal_sign + 4.5 * sin(wind) + 1.2 * sin(wind * 2.17),
		-3.0 + 3.8 * sin(wind * 1.31 + 0.8))
	flutter *= smoothstep(0.0, 42.0, _travel)
	return (flutter * 1.25).round() if _mode == Mode.RETRO else flutter
