extends RefCounted
## One flexible tail on the existing trail; this never adds occupied length.
## The taper occupies half a short snake, then eases to a two-cell maximum.
## A short rounded end replaces the last needle; the remaining taper is unchanged.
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

static func tip_trim(body_length: float) -> float:
	# Presentation only: remove the last six native pixels on normal lengths.
	# Scale down continuously on compact tails; never change occupied length.
	return minf(6.0,taper_length(body_length)*0.08)

static func _original_width(t: float) -> float:
	return t + t*t - t*t*t

static func width_scale(along: float, body_length: float) -> float:
	var taper := taper_length(body_length)
	if taper <= 0.0:
		return 0.0
	var trim := tip_trim(body_length)
	if along <= trim: return 0.0
	var join := trim*2.0
	var t := clampf(along/taper,0.0,1.0)
	if along >= join: return _original_width(t)
	# Fit squared radius, then take its root: a rounded nose opens promptly,
	# unlike a pointed linear taper that rasterizes as a long one-pixel line.
	# Match the original width AND derivative at the end of this local cap.
	var u := (along-trim)/trim
	var join_t := join/taper
	var radius := _original_width(join_t)
	var slope := (1.0+2.0*join_t-3.0*join_t*join_t)/taper
	var squared_slope := 2.0*radius*slope*trim
	var squared_radius := radius*radius*(2.0*u-u*u)+squared_slope*(u*u*u-u*u)
	return sqrt(maxf(0.0,squared_radius))

static func floor_scale(along: float, body_length: float) -> float:
	var taper := taper_length(body_length)
	if taper<=0.0: return 0.0
	var trim := tip_trim(body_length)
	if along<=trim: return 0.0
	var t := clampf(along/taper,0.0,1.0)
	if along>=trim*2.0: return _original_width(t)
	# Seat the rounded cap with a finite-slope centerline. Using the square
	# root silhouette here made the first fan fold on tight one-cell bends.
	# The cap's underside may round below this reference by less than 1px.
	return _original_width(t)-_original_width(trim/taper)*(1.0-smoothstep(trim,trim*2.0,along))

static func floor_offset(taper_scale: float, half_width: float, tangent: Vector2) -> float:
	# In profile, keep the shrinking underside at the full tube's floor line.
	# Dorsal views hide this vertical cross-section and need no screen-Y shift.
	return half_width * (1.0-taper_scale) * tangent.x * tangent.x
