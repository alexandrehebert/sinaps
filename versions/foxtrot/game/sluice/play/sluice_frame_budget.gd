extends RefCounted
## Opt-in release check for the cadence of Godot's rendered gameplay frames.

const TARGET_FPS := 60.0
const FRAME_DEADLINE_USEC := 18000 # 16.67 ms plus timer and refresh jitter.
const SAMPLE_USEC := 30000000
const MIN_MOVING_USEC := 15000000

var _started := 0
var _previous_frame := 0
var _moving_usec := 0
var _was_moving := false
var _frames := PackedInt32Array()


func reset() -> void:
	_started = 0
	_previous_frame = 0
	_moving_usec = 0
	_was_moving = false
	_frames.clear()


func sample(now: int, moving: bool) -> Dictionary:
	if _started == 0:
		if moving:
			_started = now
			_previous_frame = now
			_was_moving = true
		return {}

	var interval := now - _previous_frame
	_previous_frame = now
	_frames.append(interval)
	if _was_moving:
		_moving_usec += interval
	_was_moving = moving
	var duration := now - _started
	if duration < SAMPLE_USEC:
		return {}

	var missed := 0
	for frame in _frames:
		if frame > FRAME_DEADLINE_USEC:
			missed += 1
	_frames.sort()
	var fps := _frames.size() * 1000000.0 / duration
	var enough_play := _moving_usec >= MIN_MOVING_USEC
	var result := {
		"status": ("PASS" if fps >= TARGET_FPS - 0.5 and missed == 0 else "FAIL") if enough_play else "INCOMPLETE",
		"fps": snappedf(fps, 0.01),
		"p99_ms": _frames[ceili(_frames.size() * 0.99) - 1] / 1000.0,
		"max_ms": _frames[-1] / 1000.0,
		"over_18_ms": missed,
		"frames": _frames.size(),
		"moving_seconds": snappedf(_moving_usec / 1000000.0, 0.01),
	}
	reset()
	return result
