extends RefCounted
## Local upright neck: most body remains at ground height.
## Cross sections are lifted vertically without rolling the ground ribbon.
const MAX_LIFT_PX := 12.0
const MAX_RISE_PX := 32.0
const LIFT_PER_LENGTH := 0.25

static func effective_lift(body_length: float, requested_lift: float) -> float:
	return clampf(requested_lift,0.0,minf(MAX_LIFT_PX,maxf(0.0,body_length)*LIFT_PER_LENGTH))

static func rise_length(body_length: float) -> float:
	return minf(MAX_RISE_PX,maxf(0.0,body_length)*0.75)

static func height(along: float, body_length: float, requested_lift: float) -> float:
	var rise := rise_length(body_length)
	if rise<=0.0: return 0.0
	var x := clampf(along-(body_length-rise),0.0,rise)
	var ramp := rise*2.0/15.0
	var integral := x-ramp*0.5
	if x<ramp: integral=x*x/(2.0*ramp)
	elif x>rise-ramp:
		var remaining := rise-x
		integral=rise-ramp-remaining*remaining/(2.0*ramp)
	return effective_lift(body_length,requested_lift)*integral/(rise-ramp)

static func derivative(along: float, body_length: float, requested_lift: float) -> float:
	var rise := rise_length(body_length)
	if rise<=0.0: return 0.0
	var x := clampf(along-(body_length-rise),0.0,rise)
	var ramp := rise*2.0/15.0
	return effective_lift(body_length,requested_lift)*minf(1.0,minf(x,rise-x)/ramp)/(rise-ramp)
