extends RefCounted
## Presentation time in seconds. Moving actors still follow the simulation tick.
const FEEDBACK := .12
const RETURN := .18
const PAGE := .24
const ZOOM := .32
const RESULT := .45
const EFFECT := .54
const POINTER := 1.6
const FLOAT := 2.4
const BREATH := 4.0

# Retarget from the current position, settling with zero velocity.
static func settle(t: float) -> float:
	return 1.0 - pow(1.0-clampf(t,0.0,1.0),3)

static func blink(time: float, period: float, peak: float) -> float:
	var distance := absf(fposmod(time-peak+period*.5,period)-period*.5)
	return 1.0-smoothstep(.025,.135,distance)

static func fade(phase: float) -> float:
	return 1.0-smoothstep(.15,1.0,phase)
