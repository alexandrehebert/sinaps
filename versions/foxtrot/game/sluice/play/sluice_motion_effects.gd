extends Node2D
## Floor dust follows tail travel. Collision accents draw over the loss fade.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const DUST_SPACING := 16.0
const DUST_SECONDS := 0.30
const DUST_LIGHT := Color("bd9364")
const DUST_SHADE := Color("745140")
const WALL_SECONDS := 0.24
const BODY_SECONDS := 0.18
const IMPACT_ANGLES: Array[float] = [-1.28, -0.73, -0.24, 0.36, 0.91, 1.34]
const IMPACT_REACH: Array[float] = [24.0, 33.0, 19.0, 29.0, 22.0, 27.0]
const WALL_LIGHT := Color("ffe0a0")
const WALL_SHADE := Color("dc8d46")
const BODY_LIGHT := Color("e4dfa5")
const BODY_SHADE := Color("a5a06a")


class Puff:
	var origin: Vector2
	var drift: Vector2
	var age := 0.0

	func _init(at: Vector2, velocity: Vector2) -> void:
		origin = at
		drift = velocity


var session: Session
var vortex_visuals: VortexDeformation.State
var _puffs: Array[Puff] = []
var _dust_distance := 0.0
var _dust_side := 1.0
var _impact_center := Vector2.ZERO
var _impact_back := Vector2.ZERO
var _impact_age := WALL_SECONDS
var _impact_seconds := WALL_SECONDS
var _wall_impact := false

@onready var _impact_layer: Node2D = $Impact


func _ready() -> void:
	_impact_layer.draw.connect(_draw_impact)


func track_tail(previous_station: float) -> void:
	var station := session.tail_station()
	_dust_distance += station - previous_station
	if _dust_distance < DUST_SPACING:
		return
	# After a long frame, emit at the current tail instead of along stale rail.
	_dust_distance = fposmod(_dust_distance, DUST_SPACING)
	if session.portal_sink_at(station) > 0.0:
		return
	var forward := session.direction_at(station)
	var side := forward.orthogonal() * _dust_side
	var origin := session.point_at(station) - forward * 5.0 + side * 5.0
	_puffs.append(Puff.new(origin, -forward * 28.0 + side * 23.0 + Vector2.UP * 7.0))
	_dust_side *= -1.0
	queue_redraw()


func impact(at: Vector2, direction: Vector2, wall: bool) -> void:
	_impact_center = at
	_impact_back = -direction
	_wall_impact = wall
	_impact_seconds = WALL_SECONDS if wall else BODY_SECONDS
	_impact_age = 0.0
	_impact_layer.queue_redraw()


func advance(delta: float) -> void:
	if not _puffs.is_empty():
		for puff in _puffs:
			puff.age += delta
		while not _puffs.is_empty() and _puffs.front().age >= DUST_SECONDS:
			_puffs.pop_front()
		queue_redraw()
	if _impact_age < _impact_seconds:
		_impact_age += delta
		_impact_layer.queue_redraw()


func reset() -> void:
	_puffs.clear()
	_dust_distance = 0.0
	_dust_side = 1.0
	_impact_age = _impact_seconds
	queue_redraw()
	_impact_layer.queue_redraw()


func _draw() -> void:
	for puff in _puffs:
		var t := puff.age / DUST_SECONDS
		var alpha := (1.0 - smoothstep(0.15, 1.0, t)) * 0.64
		var point := (puff.origin + puff.drift * puff.age).round()
		draw_set_transform_matrix(VortexDeformation.stretch_about(session, vortex_visuals, point))
		var spread := floorf(t * 4.0)
		draw_rect(Rect2(point + Vector2(-4 - spread, 0), Vector2(8 + spread * 2, 3)),
			Color(DUST_SHADE, alpha))
		draw_rect(Rect2(point + Vector2(-3, -2 - spread), Vector2(6, 4)),
			Color(DUST_LIGHT, alpha))
		draw_rect(Rect2(point + Vector2(6 + spread, -2 - spread), Vector2(2, 2)),
			Color(DUST_LIGHT, alpha * 0.7))


func _draw_impact() -> void:
	if _impact_age >= _impact_seconds:
		return
	_impact_layer.draw_set_transform_matrix(VortexDeformation.stretch_about(session, vortex_visuals, _impact_center))
	var t := _impact_age / _impact_seconds
	var travel := 1.0 - (1.0 - t) * (1.0 - t)
	var alpha := 1.0 - smoothstep(0.35, 1.0, t)
	var light := WALL_LIGHT if _wall_impact else BODY_LIGHT
	var shade := WALL_SHADE if _wall_impact else BODY_SHADE
	var reach := 1.0 if _wall_impact else 0.72
	if t < 0.28:
		var flash := (_impact_center + _impact_back * 3.0).round()
		var color := Color(light, 1.0 - t / 0.28)
		_impact_layer.draw_rect(Rect2(flash - Vector2(4, 1), Vector2(9, 3)), color)
		_impact_layer.draw_rect(Rect2(flash - Vector2(1, 4), Vector2(3, 9)), color)
	for index in IMPACT_ANGLES.size():
		var ray := _impact_back.rotated(IMPACT_ANGLES[index])
		var tip := (_impact_center + ray * (8.0 + IMPACT_REACH[index] * travel * reach)).round()
		var length := 1.0 + 7.0 * (1.0 - t) * reach
		_impact_layer.draw_line((tip - ray * length).round(), tip, Color(shade, alpha), 3.0)
		var size_px := 2.0 if index % 2 == 0 else 3.0
		_impact_layer.draw_rect(Rect2(tip - Vector2.ONE, Vector2.ONE * size_px), Color(light, alpha))
