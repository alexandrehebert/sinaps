extends Node2D
## Local origin is the midpoint of the sill. The arch and posts never move.
@onready var left: Sprite2D = $Opening/Left
@onready var right: Sprite2D = $Opening/Right
var fraction := 0.0

func set_opening(progress: float) -> void:
	fraction = clampf(progress, 0.0, 1.0)
	var panel_width := float(left.texture.get_width())
	var travel := roundf(panel_width * fraction)
	left.position.x = panel_width * 0.5 - travel
	right.position.x = panel_width * 1.5 + travel
	$Shadow.self_modulate.a = 1.0 - 0.65 * fraction

