extends RefCounted
## Causal damped lag of the tail behind an occupied body section.
## Replay a fixed time lattice of body-heading changes, so seeking and frame
## order cannot change the response. A stopped input decays; pause holds time.
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const TailProfile := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
const STEP := 1.0/60.0
const HISTORY_SECONDS := 3.0
const FREQUENCY := 11.0
const DAMPING := 0.52
const MAX_OFFSET_PX := 7.0

# Residual error after a unit step in the body's target heading/offset.
# Starts at -1 (lag), crosses zero (catch-up) then fades through a soft recoil.
static func residual(age: float) -> float:
	var decay := DAMPING*FREQUENCY
	var frequency := FREQUENCY*sqrt(1.0-DAMPING*DAMPING)
	return -exp(-decay*age)*(cos(frequency*age)+decay/frequency*sin(frequency*age))

static func _input(path, time: float) -> Vector2:
	var travel: float = minf(path.maximum_travel,maxf(0.0,time)*path.speed)
	var front: float = path.initial_length+travel
	var length: float = path.initial_length
	# Reconstruct the same accepted growth history without seeking/mutating path.
	for event: Dictionary in path.events:
		length+=clampf(front-float(event.growth_start),0.0,path.GROWTH_DISTANCE)
	var root := TailProfile.taper_length(length)
	var distance := front-length+root
	var lo: Dictionary = path.sample_rail(maxf(front-length,distance-12.0))
	var hi: Dictionary = path.sample_rail(minf(front,distance+12.0))
	var delta := minf(front,distance+12.0)-maxf(front-length,distance-12.0)
	var curvature := Vector2(lo.tangent).angle_to(Vector2(hi.tangent))/maxf(delta,0.001)
	# Body-only sampling: no recursion or tail response feeds its own driver.
	var body := Organic.sample(root,length,travel,curvature)
	# Use the occupied 24px body chord, not an instantaneous rail tangent.
	# This eases the driver across a line/arc boundary instead of stepping its
	# angular speed, and never samples beyond either end of the occupied body.
	var axis := Vector2(hi.position)-Vector2(lo.position)
	return Vector2(axis.angle()+atan(float(body.derivative)),float(body.offset_px))

static func response(path) -> float:
	if path==null or path.elapsed<=0.0 or not path.issues.is_empty(): return 0.0
	var now: float = path.elapsed
	var first := maxi(0,floori((now-HISTORY_SECONDS)/STEP))
	var last := floori(now/STEP)
	var previous := _input(path,float(first)*STEP)
	var lag := Vector2.ZERO
	# Midpoint timing of each tiny input increment gives a smooth response and
	# bounded work, including opposite turns, growth holds and route-end settling.
	for index in range(first+1,last+2):
		var time := minf(float(index)*STEP,now)
		var before := float(index-1)*STEP
		if time<=before: continue
		var current := _input(path,time)
		var change := Vector2(wrapf(current.x-previous.x,-PI,PI),current.y-previous.y)
		lag+=change*residual(now-(before+time)*0.5)
		previous=current
	var lever := minf(14.0,TailProfile.taper_length(path.body_length)*0.35)
	# Smooth limit avoids a hard clipping corner in tight/short route fixtures.
	return MAX_OFFSET_PX*tanh((lever*lag.x+lag.y)/MAX_OFFSET_PX)
