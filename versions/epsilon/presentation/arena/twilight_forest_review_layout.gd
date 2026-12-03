extends RefCounted
## Art placement and measured edible volumes for the Twilight Forest review.

const ART_ROOT := "res://art/exports/arena-review-v4/"
const MOSS_FRAME := 32
const MOSS_ART := ART_ROOT + "moss/moss-atlas.png"
## Junctions between cells, indexed in the same order as the atlas.
const MOSS_JOINTS := [
	Vector2i(11, 4), Vector2i(5, 10), Vector2i(1, 5), Vector2i(5, 8),
	Vector2i(5, 11), Vector2i(1, 4), Vector2i(13, 11), Vector2i(13, 10),
]
# Main volume in each 48 × 48 frame of the twilight atlas. Leaves and feelers are outside the measurement.
const FOOD_BODY_RECTS := {
	"blueberry": Rect2i(10, 17, 24, 20),
	"rosehip": Rect2i(11, 17, 23, 18),
	"slug_amber": Rect2i(10, 20, 28, 12),
}
const FINISHED_FOOD_RECTS := {
	"blueberry": Rect2(5, 15, 39, 36),
	"rosehip": Rect2(10, 16, 32, 28),
	"slug_amber": Rect2(5, 22, 42, 20),
}
const WALL_PIECES := [
	{"file": "wall-1x1-a-v2.png", "label": "1 × 1 · A", "cells": [Vector2i(0, 0)]},
	{"file": "wall-2x1-a-v2.png", "label": "2 × 1 · A", "cells": [Vector2i(0, 0), Vector2i(1, 0)]},
	{"file": "wall-corner-left-v2.png", "label": "Left corner", "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]},
	{"file": "wall-1x1-b-v2.png", "label": "1 × 1 · B", "cells": [Vector2i(0, 0)]},
	{"file": "wall-2x1-b-v2.png", "label": "2 × 1 · B", "cells": [Vector2i(0, 0), Vector2i(1, 0)]},
	{"file": "wall-corner-right-v2.png", "label": "Right corner", "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)]},
]
const WALL_DEMO := {
	0: Vector2i(2, 1),
	1: Vector2i(8, 2),
	2: Vector2i(10, 8),
	3: Vector2i(2, 8),
	4: Vector2i(5, 10),
	5: Vector2i(11, 3),
}
