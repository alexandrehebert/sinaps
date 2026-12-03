extends RefCounted
## One flexible tail on the existing trail; this never adds occupied length.
## The taper occupies half a short snake, then eases to a two-cell maximum.
## Both the taper-length rule and the normalized width meet with C1 continuity.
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
	# A gentle pointed tip and a tangent-continuous join to the full-width body.
	# The renderer may retain a subpixel tip floor for stable triangulation.
	return t * t * (3.0 - 2.0 * t)
