extends Node2D
## Motes and drips on the Game clock, drawn beneath the actors.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const FIRST_DRIP_SECONDS := 2.8
const DRIP_INTERVALS: Array[float] = [9.7, 12.3, 8.4]
const RIPPLE_SECONDS := 0.42
const RIPPLE_CENTER := Vector2(430.0, 434.0)
const MOTE_COLOR := Color("ffe3a1")
const RIPPLE_COLOR := Color("d0bfd3")

var session: Session
var vortex_visuals: VortexDeformation.State
var _time := 0.0
var _next_drip := FIRST_DRIP_SECONDS
var _last_drip := -RIPPLE_SECONDS
var _interval := 0


func advance(delta: float) -> void:
	_time += delta
	if _time >= _next_drip:
		_last_drip = _time
		_next_drip = _time + DRIP_INTERVALS[_interval]
		_interval = (_interval + 1) % DRIP_INTERVALS.size()
	queue_redraw()


func _draw() -> void:
	_draw_mote(Vector2(42, 68), Vector2(58, -21), 8.3, 2.9, 0.5, 2.0)
	_draw_mote(Vector2(153, 143), Vector2(49, -26), 11.6, 2.4, 6.3, 1.0)

	var progress := (_time - _last_drip) / RIPPLE_SECONDS
	if progress >= 1.0:
		return
	var radius := lerpf(2.0, 10.0, progress)
	var color := RIPPLE_COLOR
	color.a = 0.42 * (1.0 - progress)
	for pixel in 8:
		var direction := Vector2.from_angle(TAU * pixel / 8.0)
		var point := (RIPPLE_CENTER + direction * Vector2(radius, radius * 0.46)).round()
		draw_set_transform_matrix(VortexDeformation.stretch_about(session, vortex_visuals, point))
		draw_rect(Rect2(point, Vector2.ONE), color)


func _draw_mote(start: Vector2, travel: Vector2, period: float, duration: float,
		offset: float, size: float) -> void:
	var progress := fposmod(_time + offset, period) / duration
	if progress >= 1.0:
		return
	var point := (start + travel * progress + Vector2(0.0, 3.0 * sin(TAU * progress))).round()
	var color := MOTE_COLOR
	color.a = 0.52 * sin(PI * progress)
	draw_set_transform_matrix(VortexDeformation.stretch_about(session, vortex_visuals, point))
	draw_rect(Rect2(point, Vector2(size, 1.0)), color)
