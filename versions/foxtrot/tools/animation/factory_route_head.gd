extends "res://archive/turn_studies/live_sluice_head.gd"
## Use the painted keys in their authored order for either signed sweep.

var socket := Vector2i.ZERO
var entry_yaw := 0.0
var sense := 1.0


func _cel_socket() -> Vector2i:
	return socket


func put_pose(ground: Vector2, yaw: float) -> void:
	super.put_pose(ground, sense * angle_difference(entry_yaw, yaw))
