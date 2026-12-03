extends RefCounted
## A five-cell train on one orthogonal rail. Only the two corner tiles round off.

const CELL := 24.0
const BOARD_ORIGIN := Vector2(96, 42)
const CORNER_CELL := Vector2i(6, 4)
const BODY_CELLS := 5
const TRAVEL_CELLS := 4
const CORNER_RADIUS := 10.0
const BODY_SAMPLES := 64
const TAIL_BEND := 1
const HEAD_BEND := 5


static func pose(incoming: Vector2i, outgoing: Vector2i, progress: float) -> Dictionary:
	assert(absi(incoming.x) + absi(incoming.y) == 1)
	assert(absi(outgoing.x) + absi(outgoing.y) == 1)
	assert(incoming.x * outgoing.x + incoming.y * outgoing.y == 0)
	var corner := CORNER_CELL
	var first_bend := corner - incoming * TRAVEL_CELLS
	var route: Array[Vector2i] = [first_bend - outgoing, first_bend,
		corner - incoming * 3, corner - incoming * 2, corner - incoming, corner,
		corner + outgoing, corner + outgoing * 2, corner + outgoing * 3]
	var travel := clampf(progress, 0.0, 1.0) * CELL * TRAVEL_CELLS
	var body_span := CELL * (BODY_CELLS - 1)
	var points := PackedVector2Array()
	points.resize(BODY_SAMPLES + 1)
	for sample in range(BODY_SAMPLES + 1):
		var distance := travel + body_span * float(sample) / BODY_SAMPLES
		points[sample] = _rail_point(route, distance)

	var first_cell := roundi(travel / CELL)
	var cells := route.slice(first_cell, first_cell + BODY_CELLS)
	# A small look-ahead lets the skull lead the body without displacing the neck.
	var heading := _head_heading(Vector2(incoming), Vector2(outgoing), travel + body_span + 2.0)
	return {"points": points, "heading": heading, "travel": travel, "cells": cells,
		"tail_cell": cells[0], "head_cell": cells[-1]}


static func cell_center(cell: Vector2i) -> Vector2:
	return BOARD_ORIGIN + (Vector2(cell) + Vector2(0.5, 0.5)) * CELL


static func _rail_point(route: Array[Vector2i], distance: float) -> Vector2:
	# The two identical arcs are four cells apart. As the head enters one,
	# the tail leaves the other, so the rounded body keeps its physical length.
	for bend: int in [TAIL_BEND, HEAD_BEND]:
		var offset := distance - bend * CELL
		if absf(offset) <= CORNER_RADIUS:
			var center := cell_center(route[bend])
			var incoming := Vector2(route[bend] - route[bend - 1])
			var outgoing := Vector2(route[bend + 1] - route[bend])
			var angle := _arc_angle(offset)
			var circle_center := center + (outgoing - incoming) * CORNER_RADIUS
			return circle_center + (incoming * sin(angle) - outgoing * cos(angle)) * CORNER_RADIUS
	var segment := mini(floori(distance / CELL), route.size() - 2)
	var fraction := distance / CELL - segment
	return cell_center(route[segment]).lerp(cell_center(route[segment + 1]), fraction)


static func _arc_angle(offset: float) -> float:
	return clampf((offset + CORNER_RADIUS) / (2.0 * CORNER_RADIUS), 0.0, 1.0) * PI / 2.0


static func _head_heading(incoming: Vector2, outgoing: Vector2, distance: float) -> Vector2:
	var angle := _arc_angle(distance - HEAD_BEND * CELL)
	return incoming * cos(angle) + outgoing * sin(angle)
