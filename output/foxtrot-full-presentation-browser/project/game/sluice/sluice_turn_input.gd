extends RefCounted
## Steering bindings and keyboard hints shared by the demo and capture checks.

const DIRECTION_KEYS := {
	"left": KEY_LEFT, "right": KEY_RIGHT, "down": KEY_DOWN, "up": KEY_UP,
}
const STEERING_ACTIONS := {
	"left": &"steer_left", "right": &"steer_right", "down": &"steer_down", "up": &"steer_up",
}
const ARROWS := {"left": "←", "right": "→", "down": "↓", "up": "↑"}
