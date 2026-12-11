extends "res://debug/sluice/autumn/maple/forest_layer.gd"

const Session := preload("res://game/sluice/play/sluice_session.gd")
const SOIL := preload("res://debug/sluice/autumn/maple/ridge/earth.webp")
const ORIGIN := Vector2(249, 221)
const VIEW := Vector2i(2730, 876)

func bind_board(session: Session) -> void:
	var bank_center := (session.chasm.x + session.chasm.y) * Session.CELL_SIZE * 0.5
	$Ravine.position = Vector2(bank_center, session.board_size.y * Session.CELL_SIZE * 0.5)
	$DistantCanopy.opening = $Ravine.transform * $Ravine.get_rect()
	# The original 12-frame shutter has its sill eight pixels below door_ground.
	$Grounded/Housing.position = session.door_ground() + Vector2.DOWN * 8

func dress_arrows(arrows: Node2D) -> void:
	for arrow: Sprite2D in arrows.get_children():
		arrow.visible = arrow.name in [&"BlueApproach", &"TurnToKey", &"TurnToExit"]
		if not arrow.visible:
			continue
		arrow.region_enabled = false
		match arrow.name:
			&"TurnToExit":
				arrow.texture = preload("res://debug/sluice/autumn/maple/ridge/arrow_north.png")
			&"TurnToKey":
				arrow.texture = preload("res://debug/sluice/autumn/maple/ridge/arrow_south.png")
			_:
				arrow.texture = preload("res://debug/sluice/autumn/maple/ridge/arrow_east.png")

func advance(seconds: float, _opening: float) -> void:
	apply_wind(seconds)
