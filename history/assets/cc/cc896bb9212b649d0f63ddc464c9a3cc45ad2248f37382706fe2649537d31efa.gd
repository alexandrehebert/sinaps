extends RefCounted
## A longer flexible rise supports a higher skull without compressing tight bends.
## One-cell stress fixtures retain a lower lift; the grounded tip is never raised.
const MAX_LIFT_PX := 12.0
const MAX_RISE_PX := 96.0
const LIFT_PER_LENGTH := 0.125

static func effective_lift(body_length: float, requested_lift: float) -> float:
	return clampf(requested_lift,0.0,minf(MAX_LIFT_PX,maxf(0.0,body_length)*LIFT_PER_LENGTH))

static func rise_length(body_length: float) -> float:
	return minf(MAX_RISE_PX,maxf(0.0,body_length))

static func height(along: float, body_length: float, requested_lift: float) -> float:
	var rise := rise_length(body_length)
	if rise<=0.0: return 0.0
	var u := clampf((along-(body_length-rise))/rise,0.0,1.0)
	return effective_lift(body_length,requested_lift)*u*u*(3.0-2.0*u)

static func derivative(along: float, body_length: float, requested_lift: float) -> float:
	var rise := rise_length(body_length)
	if rise<=0.0: return 0.0
	var u := clampf((along-(body_length-rise))/rise,0.0,1.0)
	return effective_lift(body_length,requested_lift)*6.0*u*(1.0-u)/rise
