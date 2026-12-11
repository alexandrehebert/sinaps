extends "res://debug/sluice/autumn/maple/forest_layer.gd"

const Session := preload("res://game/sluice/play/sluice_session.gd")
const SOIL := preload("res://debug/sluice/autumn/maple/sprites/soil.png")
const ORIGIN := Vector2(425, 311)
const VIEW := Vector2i(1408, 1118)
@onready var gate := $Grounded/Gate
var _session: Session

func bind_board(session: Session) -> void:
	_session = session
	gate.position = Vector2(Session.cell_center(session.door_cell).x, 0)

func advance(seconds: float, opening: float) -> void:
	apply_wind(seconds)
	gate.set_opening(opening)
	var unlocked := _session.has_key or _session.is_door_opening() or _session.door_open
	for lamp in [$Grounded/WestLantern, $Grounded/EastLantern]:
		lamp.get_node("Light").modulate.a = 1.0 if unlocked else 0.36
