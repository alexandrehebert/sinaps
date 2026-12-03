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

const DIAGONAL_START := 0.25
const EXIT_START := 0.625
const ROUTES := {
	Id.DOWN_LEFT: {
		"name": "down-left", "shortcut": KEY_7,
		"scene": "res://sluice_source_milestone.tscn",
		"facings": ["down", "down-left", "left"],
	},
	Id.DOWN_RIGHT: {
		"name": "down-right", "shortcut": KEY_8,
		"scene": "res://sluice_source_down_right.tscn",
		"facings": ["down", "down-right", "right"],
	},
	Id.RIGHT_DOWN: {
		"name": "right-down", "shortcut": KEY_9,
		"scene": "res://sluice_source_right_down.tscn",
		"facings": ["right", "down-right", "down"],
	},
	Id.LEFT_DOWN: {
		"name": "left-down", "shortcut": KEY_0,
		"scene": "res://sluice_source_left_down.tscn",
		"facings": ["left", "down-left", "down"],
	},
	Id.LEFT_UP: {
		"name": "left-up", "shortcut": KEY_6,
		"scene": "res://sluice_source_left_up.tscn",
		"facings": ["left", "up-left", "up"],
	},
	Id.RIGHT_UP: {
		"name": "right-up", "shortcut": KEY_5,
		"scene": "res://sluice_source_right_up.tscn",
		"facings": ["right", "up-right", "up"],
	},
	Id.UP_LEFT: {
		"name": "up-left", "shortcut": KEY_4,
		"scene": "res://sluice_source_up_left.tscn",
		"facings": ["up", "up-left", "left"],
	},
	Id.UP_RIGHT: {
		"name": "up-right", "shortcut": KEY_M,
		"scene": "res://sluice_source_up_right.tscn",
		"facings": ["up", "up-right", "right"],
	},
}
const DIRECTION_KEYS := {
	"left": KEY_LEFT, "right": KEY_RIGHT, "down": KEY_DOWN, "up": KEY_UP,
}
const WASD := {KEY_A: KEY_LEFT, KEY_D: KEY_RIGHT, KEY_S: KEY_DOWN, KEY_W: KEY_UP}
const ARROWS := {"left": "←", "right": "→", "down": "↓", "up": "↑"}
const GAZE := {
	"up": Vector2.UP, "down": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT,
	"up-left": Vector2(-0.70710678, -0.70710678),
	"up-right": Vector2(0.70710678, -0.70710678),
	"down-left": Vector2(-0.70710678, 0.70710678),
	"down-right": Vector2(0.70710678, 0.70710678),
}


static func title(turn: Dictionary) -> String:
	return "%s → %s" % [turn.facings[0].capitalize(), turn.facings[2].capitalize()]
