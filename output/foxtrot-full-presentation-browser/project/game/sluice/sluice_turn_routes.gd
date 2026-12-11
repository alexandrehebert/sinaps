extends RefCounted
## Routes in the order shown in the live turn menu.

# These values are serialized by the route scenes.
enum Id {
	DOWN_LEFT = 0,
	DOWN_RIGHT = 1,
	RIGHT_DOWN = 2,
	LEFT_DOWN = 3,
	LEFT_UP = 4,
	RIGHT_UP = 5,
	UP_LEFT = 6,
	UP_RIGHT = 7,
}

enum Cel { ENTRY, EARLY, DIAGONAL, LATE, EXIT }

const DIAGONAL_START := 0.25
const EXIT_START := 0.625
const ROUTES := {
	Id.DOWN_LEFT: {
		"name": "down-left",
		"facings": ["down", "down-left", "left"],
	},
	Id.DOWN_RIGHT: {
		"name": "down-right",
		"facings": ["down", "down-right", "right"],
	},
	Id.RIGHT_DOWN: {
		"name": "right-down",
		"facings": ["right", "down-right", "down"],
	},
	Id.LEFT_DOWN: {
		"name": "left-down",
		"facings": ["left", "down-left", "down"],
	},
	Id.LEFT_UP: {
		"name": "left-up",
		"facings": ["left", "up-left", "up"],
	},
	Id.RIGHT_UP: {
		"name": "right-up",
		"facings": ["right", "up-right", "up"],
	},
	Id.UP_LEFT: {
		"name": "up-left",
		"facings": ["up", "up-left", "left"],
	},
	Id.UP_RIGHT: {
		"name": "up-right",
		"facings": ["up", "up-right", "right"],
	},
}
const GAZE := {
	"up": Vector2.UP, "down": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT,
	"up-left": Vector2(-0.70710678, -0.70710678),
	"up-right": Vector2(0.70710678, -0.70710678),
	"down-left": Vector2(-0.70710678, 0.70710678),
	"down-right": Vector2(0.70710678, 0.70710678),
}


static func inbetween_facing(entry: String, exit: String, cel: Cel) -> String:
	# Both directions through a quadrant share its profile-side and vertical-side art.
	var horizontal_entry := entry in ["left", "right"]
	var horizontal := entry if horizontal_entry else exit
	var vertical := exit if horizontal_entry else entry
	var near_profile := (cel == Cel.EARLY) == horizontal_entry
	return "%s-%s-%s" % [horizontal, vertical, "early" if near_profile else "late"]


static func title(turn: Dictionary) -> String:
	return "%s → %s" % [turn.facings[0].capitalize(), turn.facings[2].capitalize()]
