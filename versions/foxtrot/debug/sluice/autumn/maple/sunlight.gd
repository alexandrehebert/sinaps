@tool
extends Node2D
## A local shaft of light through the branches. All positions are relative to the gap.
@export var sunlight := Color(1.0, 0.54, 0.16)

func _draw() -> void:
	for ray in [Vector3(-36, 24, 0.08), Vector3(6, 8, 0.17), Vector3(32, 36, 0.11),
			Vector3(84, 5, 0.13), Vector3(107, 16, 0.06)]:
		var top := Vector2(ray.x, 0)
		var foot := top + Vector2(222, 397)
		var span := Vector2(ray.y, 0)
		var lit := Color(sunlight, ray.z * 1.65)
		var clear := Color(sunlight, 0.0)
		draw_polygon([top, top + span, foot + span * 2, foot], [lit, lit, clear, clear])
	for radius in range(110,0,-5):
		draw_circle(Vector2(35, 38), radius, Color(sunlight, 0.014))

