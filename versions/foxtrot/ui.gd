extends Node2D

const INK := Color("#101c29")
const GOLD := Color("#efc380")
const PALE := Color("#c1d7d0")
const MUTED := Color("#83a39f")
const LINE := Color("#46635f")
const KEY_SIZE := 9


func _draw() -> void:
	var game = get_parent()
	_panel(Rect2(8, 7, 109, 17))
	_text(Vector2(15, 19), "SINAPS", 12, GOLD)
	_text(Vector2(66, 19), "FOXTROT", KEY_SIZE, MUTED)
	var mode: String = "REPLAY" if game.demo else "PLAY"
	if game.paused:
		mode = "PAUSED"
	elif game.lost:
		mode = "GAME OVER"
	elif game.won:
		mode = "BOARD CLEAR"
	var status := "%s   /   %02d FRUIT" % [mode, game.score]
	var status_width := ceilf(_width(status, KEY_SIZE)) + 14.0
	_panel(Rect2(472.0 - status_width, 7, status_width, 17))
	_text(Vector2(479.0 - status_width, 19), status, KEY_SIZE, GOLD if game.lost else PALE)

	var keyboard := [
		["ARROWS / WASD", "Steer"],
		["SPACE", "Pause"],
		["B", "Bandana"],
		["R", "Play"],
		["T", "Replay"]
	]
	var label_width := 0.0
	for group: Array in keyboard:
		label_width += _width(group[0], KEY_SIZE) + _width(group[1], KEY_SIZE) + 19.0
	label_width -= 15.0
	var x := floorf((480.0 - label_width) * 0.5)
	_panel(Rect2(x - 9.0, 275, ceilf(label_width) + 18.0, 17))
	for group: Array in keyboard:
		var key: String = group[0]
		_text(Vector2(x, 287), key, KEY_SIZE, GOLD)
		x += _width(key, KEY_SIZE) + 4.0
		_text(Vector2(x, 287), group[1], KEY_SIZE, PALE)
		x += _width(group[1], KEY_SIZE) + 15.0


func _width(value: String, size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _text(origin: Vector2, value: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _panel(rect: Rect2) -> void:
	draw_rect(rect, Color(INK, 0.9))
	draw_line(Vector2(rect.position.x, rect.end.y), rect.end, LINE)
