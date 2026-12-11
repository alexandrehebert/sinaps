extends Node2D
## Screen-space guides for the rail, its tangent, and the intended head direction.

const TRAVEL := Color("8ceafa")
const GAZE := Color("ffe180")
const INK := Color("302418")
const TRACK := Color(1.0, 0.95, 0.79, 0.44)

var rail := PackedVector2Array()
var legend_offset := Vector2.ZERO
var keep_up_arrows_on_board := false
var _socket := Vector2.ZERO
var _travel := Vector2.RIGHT
var _gaze := Vector2.RIGHT

func show_pose(socket: Vector2, travel: Vector2, gaze: Vector2) -> void:
	_socket = socket
	_travel = travel
	_gaze = gaze
	if visible:
		queue_redraw()

func _draw() -> void:
	if rail.size() > 1:
		draw_polyline(rail, TRACK, 2.0)
	_draw_arrow(_gaze, 88.0, GAZE)
	_draw_arrow(_travel, 57.0, TRAVEL)
	draw_circle(_socket, 4.0, INK)
	draw_circle(_socket, 2.0, Color("fff5d9"))
	draw_rect(Rect2(Vector2(8, 8) + legend_offset, Vector2(144, 45)), Color(0.19, 0.14, 0.12, 0.91))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(17, 24) + legend_offset, "Travel %5.1f°" % rad_to_deg(_travel.angle()),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TRAVEL)
	draw_string(font, Vector2(17, 43) + legend_offset, "Gaze   %5.1f°" % rad_to_deg(_gaze.angle()),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GAZE)

func _draw_arrow(direction: Vector2, length: float, pigment: Color) -> void:
	if keep_up_arrows_on_board and direction.y < 0.0:
		length = minf(length, (_socket.y - 8.0) / -direction.y)
	var tip := _socket + direction * length
	var base := tip - direction * 10.0
	var wing := direction.orthogonal() * 5.0
	draw_line(_socket, base, INK, 5.0)
	draw_line(_socket, base, pigment, 2.0)
	draw_colored_polygon(PackedVector2Array([tip, base + wing, base - wing]), INK)
	draw_colored_polygon(PackedVector2Array([tip - direction * 2.0,
		base + wing * 0.65 + direction, base - wing * 0.65 + direction]), pigment)
