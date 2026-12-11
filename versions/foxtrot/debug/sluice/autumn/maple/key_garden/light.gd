@tool
extends Node2D
## A pool of light on the underlying material. No captured background.
@export var radius := 64.0
@export var aspect := 1.0
@export var intensity := 0.4
func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, aspect))
	for step in range(24, 0, -1):
		draw_circle(Vector2.ZERO, radius * step / 24.0, Color(1.0, 0.56, 0.10, intensity / 24.0))
