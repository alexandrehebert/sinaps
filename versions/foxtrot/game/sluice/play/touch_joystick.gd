extends Node2D
## A finger or the left mouse button anchors the stick until release.

signal pointer_started
signal direction_changed(direction: Vector2i)

const BASE_RADIUS := 30.0
const HINT_RADIUS := BASE_RADIUS + 4.0
const GRIP_RADIUS := 10.0
const CIRCLE_POINTS := 64
const RIM_WIDTH := 8.0
const EDGE_WIDTH := 1.5
const EDGE_COLOR := Color(0.12, 0.13, 0.08, 0.76)
const RIM_COLOR := Color(0.56, 0.50, 0.27, 0.76)
const GRIP_COLOR := Color(0.62, 0.60, 0.35, 0.76)
const TRAVEL := 30.0
const DEAD_ZONE := 10.0
const NO_POINTER := -1
const MOUSE_POINTER := -2

var menu_buttons: Array[Button] = []
var placeholder: Node2D

var _pointer := NO_POINTER
var _offset := Vector2.ZERO
var _direction := Vector2i.ZERO

func _draw() -> void:
	# Draw the HUD directly so its transparent areas never sample the board's screen buffer.
	var edge_offset := (RIM_WIDTH - EDGE_WIDTH) * 0.5
	draw_arc(Vector2.ZERO, BASE_RADIUS + edge_offset, 0.0, TAU, CIRCLE_POINTS, EDGE_COLOR, EDGE_WIDTH)
	draw_arc(Vector2.ZERO, BASE_RADIUS - edge_offset, 0.0, TAU, CIRCLE_POINTS, EDGE_COLOR, EDGE_WIDTH)
	draw_arc(Vector2.ZERO, BASE_RADIUS, 0.0, TAU, CIRCLE_POINTS, RIM_COLOR, RIM_WIDTH - EDGE_WIDTH * 2.0)
	var grip := _offset.round()
	draw_circle(grip, GRIP_RADIUS - EDGE_WIDTH, GRIP_COLOR)
	draw_arc(grip, GRIP_RADIUS - EDGE_WIDTH * 0.5, 0.0, TAU, CIRCLE_POINTS, EDGE_COLOR, EDGE_WIDTH)


func _begin(index: int, at: Vector2) -> void:
	_pointer = index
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


func release() -> void:
	_pointer = NO_POINTER
	_offset = Vector2.ZERO
	queue_redraw()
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
	var delta := get_global_transform_with_canvas().affine_inverse() * at
	_offset = delta.limit_length(TRAVEL)
	queue_redraw()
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
