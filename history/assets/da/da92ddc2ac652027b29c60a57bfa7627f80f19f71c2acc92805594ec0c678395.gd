extends RefCounted
## Deliberate presentation fixtures. These do not assert collision-valid gameplay.

const LENGTHS := [1, 2, 3, 6, 10]
const CASES := [
	{"id": "clockwise", "label": "Clockwise · every corner", "cells": [Vector2i(2,2),Vector2i(11,2),Vector2i(11,9),Vector2i(2,9),Vector2i(2,2),Vector2i(6,2)]},
	{"id": "counterclockwise", "label": "Counterclockwise · every corner", "cells": [Vector2i(2,9),Vector2i(11,9),Vector2i(11,2),Vector2i(2,2),Vector2i(2,9),Vector2i(6,9)]},
	{"id": "double_left", "label": "Two left turns · East → North → West", "cells": [Vector2i(1,9),Vector2i(10,9),Vector2i(10,4),Vector2i(2,4)]},
	{"id": "double_right", "label": "Two right turns · East → South → West", "cells": [Vector2i(1,2),Vector2i(10,2),Vector2i(10,8),Vector2i(2,8)]},
	{"id": "tight_s", "label": "Tight alternating S · one-cell spacing", "cells": [Vector2i(1,8),Vector2i(5,8),Vector2i(5,7),Vector2i(6,7),Vector2i(6,6),Vector2i(5,6),Vector2i(5,5),Vector2i(10,5),Vector2i(10,3)]},
	{"id": "compact_u", "label": "Compact U · adjacent rows", "cells": [Vector2i(1,9),Vector2i(9,9),Vector2i(9,8),Vector2i(2,8),Vector2i(2,4)]},
	{"id": "serpentine", "label": "Serpentine · repeated opposite turns", "cells": [Vector2i(1,2),Vector2i(11,2),Vector2i(11,4),Vector2i(2,4),Vector2i(2,6),Vector2i(11,6),Vector2i(11,8),Vector2i(2,8),Vector2i(2,10),Vector2i(11,10)]},
	{"id": "east", "label": "Straight East · near right boundary", "cells": [Vector2i(1,5),Vector2i(12,5)]},
	{"id": "west", "label": "Straight West · near left boundary", "cells": [Vector2i(12,6),Vector2i(1,6)]},
	{"id": "south", "label": "South approach · front view", "cells": [Vector2i(5,0),Vector2i(6,0),Vector2i(6,10)]},
	{"id": "north", "label": "North approach · rear view", "cells": [Vector2i(8,11),Vector2i(7,11),Vector2i(7,1)]},
	{"id": "growth", "label": "Growth hold · two queued events", "growth": true, "cells": [Vector2i(1,8),Vector2i(11,8),Vector2i(11,3),Vector2i(2,3),Vector2i(2,8),Vector2i(7,8)]},
]


static func count() -> int:
	return CASES.size()


static func cells(index: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	result.assign(CASES[clampi(index, 0, count()-1)].cells)
	return result


static func name_at(index: int) -> String:
	return str(CASES[clampi(index, 0, count()-1)].label)


static func id_at(index: int) -> String:
	return str(CASES[clampi(index, 0, count()-1)].id)


static func meals(index: int, initial_length_px: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if CASES[clampi(index,0,count()-1)].get("growth", false):
		for event in 2:
			var contact := initial_length_px + 96.0 + event * 24.0
			result.append({"id":"review-growth-%d" % event, "rail_distance":contact+24.0, "contact_distance":contact})
	return result
