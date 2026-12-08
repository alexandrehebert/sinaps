extends SceneTree

const Joystick := preload("res://game/sluice/play/touch_joystick.gd")

class Probe extends Node:
	var touches := 0

	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			touches += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var probe := Probe.new()
	root.add_child(probe)
	var parent := Node2D.new()
	root.add_child(parent)
	var joystick := Joystick.new()
	parent.add_child(joystick)
	joystick.release()
	var event := InputEventScreenTouch.new()
	event.index = 4
	event.position = Vector2(100, 100)
	event.pressed = true
	root.push_input(event, true)
	print("joystick_visible=", joystick.visible, " unhandled_touch_count=", probe.touches)
	if not joystick.visible or probe.touches != 1:
		push_error("Joystick propagation diagnostic did not reproduce.")
		quit(1)
		return
	quit()
