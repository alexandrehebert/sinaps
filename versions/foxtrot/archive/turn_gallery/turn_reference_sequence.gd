extends RefCounted
## Advance one previous pose by a fixed distance along the five-cell rail.

const Path = preload("res://archive/turn_gallery/turn_gallery_path.gd")
const STEP_DISTANCE := 1.0
const TURN_DISTANCE := Path.CELL * Path.TRAVEL_CELLS

static func build(incoming: Vector2i, outgoing: Vector2i) -> Array[Dictionary]:
	var frames: Array[Dictionary] = [Path.pose(incoming, outgoing, 0.0)]
	while not is_equal_approx(frames[-1].travel, TURN_DISTANCE):
		var previous := frames[-1]
		var travel := minf(previous.travel + STEP_DISTANCE, TURN_DISTANCE)
		var next := Path.pose(incoming, outgoing, travel / TURN_DISTANCE)
		frames.append(next)
	return frames
