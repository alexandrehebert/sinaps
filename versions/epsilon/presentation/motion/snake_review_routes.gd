extends RefCounted
## Deterministic routes cover each ordered turn without steering a gameplay snake.

const ROUTES := [
	[Vector2i(3, 3), Vector2i(10, 3), Vector2i(10, 8), Vector2i(3, 8), Vector2i(3, 3), Vector2i(7, 3)],
	[Vector2i(3, 8), Vector2i(10, 8), Vector2i(10, 3), Vector2i(3, 3), Vector2i(3, 8), Vector2i(7, 8)],
	[Vector2i(3, 8), Vector2i(3, 3), Vector2i(7, 3), Vector2i(7, 8), Vector2i(10, 8), Vector2i(10, 4)],
]
const MEALS := [
	[Vector2i(8, 3), Vector2i(10, 6), Vector2i(6, 8), Vector2i(3, 5)],
	[Vector2i(8, 8), Vector2i(10, 5), Vector2i(6, 3), Vector2i(3, 6)],
	[Vector2i(3, 4), Vector2i(5, 3), Vector2i(7, 6), Vector2i(10, 6)],
]
const FOOD_IDS := ["rosehip", "blueberry", "slug_amber", "rosehip"]


static func cells(index: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	result.assign(ROUTES[index])
	return result


static func rail_at_cell(curve: Curve2D, cell: Vector2i) -> float:
	var center := (Vector2(cell) + Vector2(0.5, 0.5)) * 48.0
	var best := INF
	var distance := 0.0
	# Select the first ordered occurrence; a repeat would receive a separate index.
	for step in range(ceili(curve.get_baked_length() * 2.0) + 1):
		var along := minf(step * 0.5, curve.get_baked_length())
		var error := curve.sample_baked(along, true).distance_squared_to(center)
		if error < best:
			best = error
			distance = along
	return distance
