extends Node2D
## Level-specific weather shares the gameplay clock and board coordinates.

var _elapsed := 0.0


func restart(head: Vector2) -> void:
	_elapsed = 0.0
	_update_weather(head)


func advance(delta: float, head: Vector2) -> void:
	_elapsed += delta
	_update_weather(head)


func _update_weather(_head: Vector2) -> void:
	pass
