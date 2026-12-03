extends RefCounted
## One flexible tail on the existing trail; this never adds occupied length.
## The taper occupies half a short snake, then eases to a two-cell maximum.
## The tip has a finite opening slope; the full-width join is tangent-continuous.
const CELL_SIZE := 48.0
const SHORT_TRANSITION := CELL_SIZE * 3.0
const LONG_TRANSITION := CELL_SIZE * 5.0
const MAX_TAPER := CELL_SIZE * 2.0

static func taper_length(body_length: float) -> float:
	var length := maxf(body_length, 0.0)
	if length <= SHORT_TRANSITION:
		return length * 0.5
	if length >= LONG_TRANSITION:
		return MAX_TAPER
	# Match the short-length slope (0.5), then smoothly reach a zero slope.
	# At 3/4/5 cells this produces 72/90/96 px, with no growth-tick jumps.
	var t := (length - SHORT_TRANSITION) / (LONG_TRANSITION - SHORT_TRANSITION)
	return CELL_SIZE * 1.5 + CELL_SIZE * t - CELL_SIZE * 0.5 * t * t

static func width_scale(along: float, body_length: float) -> float:
	var taper := taper_length(body_length)
	if taper <= 0.0:
		return 0.0
	var t := clampf(along / taper, 0.0, 1.0)
	# Open immediately from one true point rather than a near-flat hairline.
	# f(0)=0, f'(0)=1, f(1)=1, f'(1)=0.
	return t + t * t - t * t * t

static func floor_offset(taper_scale: float, half_width: float, tangent: Vector2) -> float:
	# In profile, keep the shrinking underside at the full tube's floor line.
	# Dorsal views hide this vertical cross-section and need no screen-Y shift.
	return half_width * (1.0-taper_scale) * tangent.x * tangent.x
