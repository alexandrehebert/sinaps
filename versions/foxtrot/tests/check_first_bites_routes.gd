extends SceneTree
## Check pickup identity, persistent altar positions and a complete route after restart.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND


func _initialize() -> void:
	var session := Session.new(false, false, false, false, false, Session.IntroLevel.FORAGE)
	var cells := [Vector2i(3, 2), Vector2i(6, 6), Vector2i(9, 2)]
	for run_seed in [0, 42, 1234]:
		session._rng.seed = run_seed
		session.reset()
		if session.placed_forage.size() != 3 or session.forage_altars != session.placed_forage \
				or not _check_route(session, cells):
			push_error("First Bites placement or route failed for seed %d." % run_seed)
			quit(1)
			return
	print("PASS: First Bites keeps fixed altars on restart and has a complete winning route.")
	quit()


func _check_route(session: Session, cells: Array) -> bool:
	for index in cells.size():
		var cell: Vector2i = cells[index]
		if not session.allows_forage(cell) or session.cells.has(cell):
			return false
		if session.placed_forage.get(cell) != Session.FIRST_BITES_FOOD[index]:
			return false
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
