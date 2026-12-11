extends RefCounted
## Maps a cell's elapsed fraction to its displayed travel fraction.

enum Mode { SMOOTH, QUICK, SNAP }

const CELL_SIZE := 62.0
const LABELS := ["Smooth glide", "Quick glide", "Hard snap"]


static func fraction_at(elapsed: float, mode: Mode) -> float:
	match mode:
		Mode.QUICK:
			# Ease from 1.5× to 0.5× the average speed over one cell.
			return elapsed * (1.5 - 0.5 * elapsed)
		Mode.SNAP:
			return 0.0
		_:
			return elapsed


static func slow_entry_fraction_at(elapsed: float) -> float:
	return elapsed - 0.5 * sin(TAU * elapsed) / TAU
