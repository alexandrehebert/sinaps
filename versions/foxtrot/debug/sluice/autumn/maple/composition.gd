extends "res://debug/sluice/autumn/maple/forest_layer.gd"
## One board-space composition. Children are ordinary editable Godot scenes.
const Session := preload("res://game/sluice/play/sluice_session.gd")
const SOIL := preload("res://debug/sluice/autumn/maple/sprites/soil.png")
const ORIGIN := Vector2(301, 280)
const VIEW := Vector2i(1410, 1118)
@onready var gate := $Grounded/Shrine/Exit
func bind_board(session: Session) -> void:
	gate.position = Vector2(Session.cell_center(session.door_cell).x, 0)
	$Grounded/Shrine/GiantMaple.position = gate.position
	$Grounded/Shrine/SillRoots.position = gate.position
	var stones := {
		Session.Forage.Item.BERRIES: $Offerings/Berries,
		Session.Forage.Item.PEAR: $Offerings/Pear,
		Session.Forage.Item.CRABAPPLE: $Offerings/Apple,
	}
	for cell: Vector2i in session.forage_altars:
		stones[session.forage_altars[cell]].position = Session.cell_center(cell)

func advance(seconds: float, opening: float) -> void:
	gate.set_opening(opening)
	apply_wind(seconds)
