extends RefCounted
## Cell-centered V6 review route. Straight runs meet quarter arcs inside the corner cells.

const CELL_SIZE := 48.0
const CORNER_RADIUS := 20.0
const QUARTER_CIRCLE_HANDLE := 0.55228475
const ROUTE_CELLS := [Vector2i(2, 8), Vector2i(3, 8), Vector2i(3, 4), Vector2i(6, 4), Vector2i(6, 6)]


static func build(splice: Vector2) -> Curve2D:
	var route := Curve2D.new()
	route.bake_interval = 1.0
	var centers: Array[Vector2] = []
	for cell: Vector2i in ROUTE_CELLS:
		centers.append((Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE)
	centers.append(splice)
	route.add_point(centers[0])
	for index in range(1, centers.size() - 1):
		var corner := centers[index]
		var incoming := (corner - centers[index - 1]).normalized()
		var outgoing := (centers[index + 1] - corner).normalized()
		# Straight runs use cell-center axes. Only the corner cell contains an arc.
		route.add_point(corner - incoming * CORNER_RADIUS, Vector2.ZERO, incoming * CORNER_RADIUS * QUARTER_CIRCLE_HANDLE)
		route.add_point(corner + outgoing * CORNER_RADIUS, -outgoing * CORNER_RADIUS * QUARTER_CIRCLE_HANDLE)
	route.add_point(splice)
	return route

