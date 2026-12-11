extends SceneTree
## Check a complete route for every layout allowed by the current food placement rules.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND


func _initialize() -> void:
	var session := Session.new(false, false, false, false, false, Session.IntroLevel.FORAGE)
	var checked := 0
	for outer_north in [true, false]:
		var outer_rows := range(1, 4) if outer_north else range(5, 7)
		var middle_rows := range(5, 7) if outer_north else range(1, 4)
		for x1 in range(3, 5):
			for y1 in outer_rows:
				for x2 in range(6, 8):
					for y2 in middle_rows:
						for x3 in range(9, 11):
							for y3 in outer_rows:
								var cells := [Vector2i(x1, y1), Vector2i(x2, y2), Vector2i(x3, y3)]
								if not _check_route(session, cells):
									push_error("First Bites route failed for fruit cells %s." % [cells])
									quit(1)
									return
								checked += 1
	if checked != 240:
		push_error("Expected 240 First Bites layouts; checked %d." % checked)
		quit(1)
		return
	print("PASS: all 240 First Bites fruit layouts have a complete winning route.")
	quit()


func _check_route(session: Session, cells: Array) -> bool:
	session.reset()
	session.placed_forage.clear()
	for index in cells.size():
		var cell: Vector2i = cells[index]
		if not session.allows_forage(cell) or session.cells.has(cell):
			return false
		session.placed_forage[cell] = Session.FIRST_BITES_FOOD[index]
	session.forage_altars.assign(session.placed_forage)
	for cell: Vector2i in cells:
		_move(session, Vector2i.RIGHT, cell.x - session.cells[0].x)
		var vertical := cell.y - session.cells[0].y
		_move(session, Vector2i(0, signi(vertical)), absi(vertical))
		if session.phase != Session.Phase.RUNNING or session.cells[0] != cell:
			return false
	if session.score != 3 or not session.placed_forage.is_empty():
		return false
	_move(session, Vector2i.RIGHT, session.board_size.x - 1 - session.cells[0].x)
	_move(session, Vector2i.UP, session.cells[0].y)
	_move(session, Vector2i.LEFT, session.cells[0].x - session.door_cell.x)
	if session.phase != Session.Phase.RUNNING or session.cells[0] != session.door_cell + Vector2i.DOWN:
		return false
	_move(session, Vector2i.UP, 1)
	session.advance(Session.DOOR_EXIT_SECONDS + Session.DOOR_OPEN_SECONDS)
	return session.phase == Session.Phase.WON


func _move(session: Session, direction: Vector2i, tiles: int) -> void:
	if tiles > 0:
		session.steer(direction)
		session.advance(STEP * tiles)
