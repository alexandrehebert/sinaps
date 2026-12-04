extends Node2D
## Brief pickup flecks and score feedback on the same clock as Game.

const FLECK_SECONDS := 0.18
const SCORE_SECONDS := 0.12
const FLECK_ANGLES: Array[float] = [-1.55, -0.96, -0.43, 0.42, 1.15]
const FLECK_DISTANCES: Array[float] = [15.0, 23.0, 21.0, 24.0, 17.0]
const FLECK_SIZES: Array[float] = [2.0, 3.0, 2.0, 2.0, 3.0]
const GOLD := Color("ffdc84")
const LEAF := Color("b7bd6a")

class Burst:
	var center: Vector2
	var angle: float
	var color: Color
	var age := 0.0

	func _init(at: Vector2, heading: Vector2, tint: Color) -> void:
		center = at + heading * 29.0 + Vector2(0.0, -10.0)
		angle = heading.angle()
		color = tint


var _bursts: Array[Burst] = []
var _score: Label
var _score_color: Color
var _score_time := 0.0


func setup(score: Label) -> void:
	_score = score
	_score_color = score.get_theme_color(&"font_color")


func play(at: Vector2, heading: Vector2, tint: Color) -> void:
	_bursts.append(Burst.new(at, heading, tint))
	_score_time = SCORE_SECONDS
	_update_score_color()
	queue_redraw()


func advance(delta: float) -> void:
	if not _bursts.is_empty():
		for burst in _bursts:
			burst.age += delta
		while not _bursts.is_empty() and _bursts[0].age >= FLECK_SECONDS:
			_bursts.pop_front()
		queue_redraw()
	if _score_time > 0.0:
		_score_time = maxf(0.0, _score_time - delta)
		_update_score_color()


func reset() -> void:
	_bursts.clear()
	_score_time = 0.0
	_update_score_color()
	queue_redraw()


func _update_score_color() -> void:
	var amount := _score_time / SCORE_SECONDS
	_score.add_theme_color_override(&"font_color", _score_color.lerp(Color("fff8ce"), amount))


func _draw() -> void:
	for burst in _bursts:
		var progress := burst.age / FLECK_SECONDS
		var travel := 1.0 - (1.0 - progress) * (1.0 - progress)
		var colors := [burst.color, GOLD, burst.color, LEAF, burst.color]
		for index in FLECK_ANGLES.size():
			var direction := Vector2.from_angle(burst.angle + FLECK_ANGLES[index])
			var point := (burst.center + direction * (3.0 + FLECK_DISTANCES[index] * travel)).round()
			var color: Color = colors[index]
			color.a = 1.0 - smoothstep(0.36, 1.0, progress)
			draw_rect(Rect2(point, Vector2.ONE * FLECK_SIZES[index]), color)
		if progress < 0.3:
			var point := burst.center.round()
			var flash := Color(1.0, 0.94, 0.68, 1.0 - progress / 0.3)
			draw_rect(Rect2(point - Vector2(2, 0), Vector2(5, 1)), flash)
			draw_rect(Rect2(point - Vector2(0, 2), Vector2(1, 5)), flash)
