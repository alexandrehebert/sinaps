extends RefCounted
## Fixed-speed playback of one route, in pixels along its rail.

const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const SPEED := 119.0

var station: float
var moving := false
var turn_queued := false
var _start_station: float
var _exit_station: float
var _tail_clear_station: float
var _finish_station: float
var _distance_per_frame := SPEED / Engine.physics_ticks_per_second


func _init(start: float, exit: float, body_length: float, finish: float) -> void:
	_start_station = start
	_exit_station = exit
	_tail_clear_station = exit + body_length
	_finish_station = finish
	station = start


func steer(direction: String, entry_facing: String, exit_facing: String) -> void:
	if direction == exit_facing and not has_finished():
		turn_queued = true
		moving = true
	elif direction == entry_facing and station < 0.0:
		moving = true


func advance(delta: float) -> void:
	var limit := _finish_station if turn_queued else 0.0
	station = minf(station + SPEED * delta, limit)
	moving = station < limit


func pause() -> void:
	moving = false


func seek(frame: float) -> void:
	pause()
	station = minf(_start_station + clampf(frame, 0.0, last_frame()) * _distance_per_frame, _finish_station)
	turn_queued = station > 0.0


func head_cel() -> int:
	var progress := station / _exit_station
	if progress >= Routes.EXIT_START:
		return 2
	if progress >= Routes.DIAGONAL_START:
		return 1
	return 0


func current_frame() -> int:
	return last_frame() if has_finished() else roundi((station - _start_station) / _distance_per_frame)


func last_frame() -> int:
	return ceili((_finish_station - _start_station) / _distance_per_frame)


func tail_clear() -> bool:
	return station >= _tail_clear_station


func has_finished() -> bool:
	return station >= _finish_station
