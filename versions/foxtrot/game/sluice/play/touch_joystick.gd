extends Node2D
## A finger or the left mouse button anchors the stick until release.

signal pointer_started
signal direction_changed(direction: Vector2i)

const Glass := preload("res://game/sluice/play/hud_glass.gd")
const HINT_RADIUS := 34.0
const TRAVEL := 30.0
const DEAD_ZONE := 10.0
const NO_POINTER := -1
const MOUSE_POINTER := -2

var menu_buttons: Array[Button] = []
var placeholder: Node2D

var _pointer := NO_POINTER
var _press_position := Vector2.ZERO
var _offset := Vector2.ZERO
var _direction := Vector2i.ZERO

@onready var _glass := Glass.new()


func _ready() -> void:
	add_child(_glass)
	fit_glass(_glass, 1.0, false)


static func fit_glass(panel: Glass, factor: float, idle: bool) -> void:
	var radius := HINT_RADIUS * factor
	panel.fit(Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2.0), radius, true, idle)


func _begin(index: int, at: Vector2) -> void:
	_pointer = index
	_press_position = at
	var parent := get_parent() as Node2D
	var to_local := parent.get_global_transform_with_canvas().affine_inverse()
	position = to_local * at
	if placeholder != null and placeholder.is_visible_in_tree():
		var center := to_local * placeholder.get_global_transform_with_canvas().origin
		var radius := HINT_RADIUS * scale.x
		if position.distance_squared_to(center) <= radius * radius:
			position = center
	show()
	pointer_started.emit()


# The lazy artwork swap replaces the HUD in the same viewport. Keep the
# existing drag without re-emitting pointer_started or repeating a turn.
func resume_drag(previous: Node2D) -> void:
	if previous._pointer == NO_POINTER:
		return
	_pointer = previous._pointer
	_press_position = previous._press_position
	position = previous.position
	_offset = previous._offset
	_direction = previous._direction
	show()
	_glass.move_grip(_offset.limit_length(HINT_RADIUS * 0.62))


func release() -> void:
	_pointer = NO_POINTER
	_offset = Vector2.ZERO
	_glass.move_grip(_offset.limit_length(HINT_RADIUS * 0.62))
	_direction = Vector2i.ZERO
	hide()


func _input(event: InputEvent) -> void:
	# Godot can synthesize mouse events from touches. Track the real touch only.
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and _pointer == NO_POINTER:
			if _over_menu(event.position):
				return
			_begin(event.index, event.position)
		elif event.index == _pointer and (event.canceled or not event.pressed):
			release()
		else:
			return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _pointer == NO_POINTER:
			if _over_menu(event.position):
				return
			_begin(MOUSE_POINTER, event.position)
		elif not event.pressed and _pointer == MOUSE_POINTER:
			release()
		else:
			return
	elif event is InputEventScreenDrag and event.index == _pointer:
		_drag(event.position)
	elif event is InputEventMouseMotion and _pointer == MOUSE_POINTER:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_drag(event.position)
		else:
			release()
	else:
		return
		get_viewport().set_input_as_handled()


func _over_menu(at: Vector2) -> bool:
	for button in menu_buttons:
		if button.is_visible_in_tree() and button.get_global_rect().has_point(at):
			return true
	return false


func _drag(at: Vector2) -> void:
	# The ring can snap to the placeholder. Steering stays relative to the press.
	var delta := get_global_transform_with_canvas().affine_inverse().basis_xform(at - _press_position)
	_offset = delta.limit_length(TRAVEL)
	_glass.move_grip(_offset.limit_length(HINT_RADIUS * 0.62))
	var direction := Vector2i.ZERO
	var local_dead_zone := DEAD_ZONE / scale.x
	if delta.length_squared() >= local_dead_zone * local_dead_zone:
		if absf(delta.x) > absf(delta.y):
			direction.x = int(signf(delta.x))
		else:
			direction.y = int(signf(delta.y))
	if direction == _direction:
		return
	_direction = direction
	if direction != Vector2i.ZERO:
		direction_changed.emit(direction)


func _notification(what: int) -> void:
	if is_node_ready() and what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		release()
