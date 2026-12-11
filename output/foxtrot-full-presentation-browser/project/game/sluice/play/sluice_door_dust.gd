extends Node2D
## Small puffs where each stone jamb meets the paving.

const DUST := Color("d7a17e")
const GRIT := Color("f0c69d")
const FOOTING := Vector2(38.0, 7.0)
var _lift := 0.0


func sample_lift(lift: float) -> void:
	if _lift != lift:
		_lift = lift
		queue_redraw()


func _draw() -> void:
	for side in [-1, 1]:
		for grain in 5:
			var start := 0.33 + 0.045 * grain
			var age := inverse_lerp(start, start + 0.46, _lift)
			if age <= 0.0 or age >= 1.0:
				continue
			var across := FOOTING.x + float(grain % 3) * 3.0 + age * (9.0 + 2.0 * grain)
			var height := FOOTING.y + float(grain % 2) * 4.0 - sin(PI * age) * (4.0 + grain)
			var position_on_stone := Vector2(side * across, height).round()
			var tint := GRIT if grain % 3 == 0 else DUST
			tint.a = 0.85 * (1.0 - smoothstep(0.08, 1.0, age))
			var size := Vector2(2, 2) if grain % 3 == 0 else Vector2(4, 3)
			draw_rect(Rect2(position_on_stone - size * Vector2(0.5, 1.0), size), tint)
