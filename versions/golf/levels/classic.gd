extends RefCounted

# Multipliers relative to the campaign clock. Each of the first 30 pickups adds 0.02×.
const BASE_PACE := {"default": 1.0, "forest": 1.15, "circuit": 1.30, "reef": 1.45, "glacier": 1.60, "volcano": 1.75}

static func pace(biome: String, length: int) -> float:
	return BASE_PACE[biome] + clampi(length - 3, 0, 30) * 0.02

const ROWS := [
	"............",
	"............",
	"............",
	"............",
	"............",
	"..ooH...f...",
	"............",
	"............",
	"............",
	"............",
]

static func arena(seed_value: int) -> Dictionary:
	return {
		"classic": true, "seed": seed_value, "title": "Classic",
		"hint": "Eat fruit. Avoid the edges and your tail.",
		"rows": ROWS.duplicate(), "dir": Vector2i.RIGHT,
	}
