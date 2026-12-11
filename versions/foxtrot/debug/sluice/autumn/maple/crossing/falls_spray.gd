extends Node2D
## Sparse native-pixel spray at the two impact points, above the painted foam.
const POOLS := [Vector2(110, 116), Vector2(110, 185)]
var _seconds := 0.0

func sample_time(seconds: float) -> void:
	_seconds = seconds
	queue_redraw()

func _draw() -> void:
	for tier in 2:
		for i in 7:
			var side := -1.0 if i % 2 == 0 else 1.0
			var period := 0.91 + fmod(i * 0.137 + tier * 0.197, 0.55)
			var tick := (_seconds + i * 0.347 + tier * 0.413) / period
			var age := fposmod(tick, 1.0) * period
			var jitter := sin(floor(tick) * 5.72 + i * 15.7 + tier)
			var duration := 0.36 + i % 3 * 0.037 + tier * 0.045
			if age >= duration:
				continue
			var u := age / duration
			var span := 9.0 + i % 4 * 2.2 + 2.0 * jitter + tier * 2.0
			var height := 4.8 + i % 3 * 2.0 + jitter + tier * 1.2
			var pos: Vector2 = POOLS[tier] + Vector2(side * (7.0 + i % 4 + span * u),
				-1.0 - 4.0 * height * u * (1.0 - u) + u * 1.5)
			var alpha := (0.55 + 0.20 * jitter) * smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.68, 1.0, u))
			var tint := Color(0.71, 0.91, 0.90, alpha)
			draw_rect(Rect2(pos.round(), Vector2(1, 2 if u < 0.35 else 1)), tint)
