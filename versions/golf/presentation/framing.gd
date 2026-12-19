extends RefCounted
## All distances are in viewport pixels except for cell coordinates.
## Portrait scale depends on the available screen, never the current room.

const MARGIN := .325
const PORTRAIT_SPAN := Vector2(7.8, 9.65)

static func cell_size(view: Vector2, cells: Vector2, portrait: bool, follow: bool, classic := false) -> float:
	if classic:
		if follow:
			var span := PORTRAIT_SPAN if view.y >= view.x else Vector2(PORTRAIT_SPAN.y, PORTRAIT_SPAN.x)
			return minf(view.x / span.x, view.y / span.y)
		# Reserve half a cell outside each edge for the wall impact ring.
		return minf(view.x / (cells.x + 1), view.y / (cells.y + 1))
	var span := cells + Vector2.ONE * (2 * MARGIN)
	if portrait and follow:
		span = PORTRAIT_SPAN
	return minf(view.x / span.x, view.y / span.y)

static func origin(view: Vector2, cells: Vector2, unit: float, board) -> Vector2:
	var middle := (view - cells * unit) * .5
	var margin := .5 if board.world.classic else MARGIN
	var travel := (Vector2.ONE * (margin * unit) - middle).max(Vector2.ZERO)
	if travel == Vector2.ZERO:
		return middle.round()
	var start := Vector2(board.previous.head)
	var end := Vector2(board.snapshot.head)
	# Interpolate the two bounded camera positions. This also keeps a portal
	# traversal continuous and honors a collision's stopped animation fraction.
	var center := (cells - Vector2.ONE) * .5
	var a := ((center - start) * unit).clamp(-travel, travel)
	var b := ((center - end) * unit).clamp(-travel, travel)
	var t: float = board.t
	if start.distance_squared_to(end) > 1:
		if board.world.patrol_hit and board.world.breaks.get(0) == board.world.impact:
			return middle + a
		t = smoothstep(.15, .85, t)
	return middle + a.lerp(b, t)
