extends RefCounted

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
