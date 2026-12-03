extends RefCounted
## Native pixel regions shared by the steering demo and the comparison tools.

enum View { ENTRY, EXIT, PLAY }

const PANEL_SIZE := Vector2i(495, 495)
const VIEWPORT_SIZE := Vector2i(1038, 576)
const COMPARISON_LEFT := Vector2i(16, 48)
const COMPARISON_RIGHT := Vector2i(527, 48)
const PLAY_ORIGIN := Vector2i(271, 48)


## Whole-pixel shifts from the original artwork onto the board centerlines.
static func reference_offset(facing: String) -> Vector2i:
	match facing:
		"right":
			return Vector2i(-3, -8)
		"down":
			return Vector2i(-3, 0)
		_:
			return Vector2i(-8, 10)
