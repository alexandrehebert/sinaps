extends RefCounted
## Quiet body wave plus a stronger irregular tail sway on the floor.
## Smooth seeded variation is deterministic; the logical trail never changes.
## Phase comes exclusively from travelled distance, so pause/seek are deterministic.
const WAVELENGTH_PX := 168.0
const TRAVEL_PERIOD_PX := 144.0
const BODY_AMPLITUDE_PX := 0.55
const TAIL_EXTRA_AMPLITUDE_PX := 0.20
const WIDTH_AMPLITUDE := 0.007
const TAIL_SWAY_PX := 5.0
const TailProfile := preload("res://presentation/charlie2d/head_led_tail_profile.gd")

# Return smoothstep and its derivative with respect to the input value.
static func _smooth(value: float, low: float, high: float) -> Vector2:
	if value <= low:
		return Vector2.ZERO
	if value >= high:
		return Vector2(1.0,0.0)
	var t := (value-low)/(high-low)
	return Vector2(t*t*(3.0-2.0*t),6.0*t*(1.0-t)/(high-low))

static func _lattice(index: float, seed: float) -> float:
	var value := sin(index*127.1+seed*311.7)*43758.5453
	return (value-floorf(value))*2.0-1.0

# Quintic interpolation gives smooth value, speed and acceleration at each knot.
# Return the value and its derivative with respect to the noise coordinate.
static func _noise(coordinate: float, seed: float) -> Vector2:
	var cell := floorf(coordinate)
	var t := coordinate-cell
	var a := _lattice(cell,seed)
	var delta := _lattice(cell+1.0,seed)-a
	var blend := t*t*t*(t*(t*6.0-15.0)+10.0)
	var slope := 30.0*t*t*(t-1.0)*(t-1.0)
	return Vector2(a+delta*blend,delta*slope)

static func sample(along: float, body_length: float, travel: float, ground_curvature: float = 0.0) -> Dictionary:
	if body_length <= 0.0:
		return {"offset_px":0.0,"derivative":0.0,"width_scale":1.0}
	var s := clampf(along,0.0,body_length)
	var tip := _smooth(s,0.0,24.0)
	# Keep the complete rear-skull overlap anchored, not merely the final point.
	var head := _smooth(body_length-s,24.0,64.0)
	var envelope := tip.x*head.x
	var envelope_derivative := tip.y*head.x-tip.x*head.y
	var tail := _smooth(s,24.0,96.0)
	var amplitude := BODY_AMPLITUDE_PX+TAIL_EXTRA_AMPLITUDE_PX*(1.0-tail.x)
	var amplitude_derivative := -TAIL_EXTRA_AMPLITUDE_PX*tail.y
	var moving := _smooth(maxf(travel,0.0),0.0,24.0).x
	# The caller supplies a smooth curvature estimate near corner boundaries.
	# A hard line/arc switch should not become a visible amplitude discontinuity.
	var corner_gain := 1.0/(1.0+pow(absf(ground_curvature)*30.0,2.0))
	var gain := moving*corner_gain
	var phase := TAU*(s/WAVELENGTH_PX-travel/TRAVEL_PERIOD_PX)
	var wave := sin(phase)
	var offset := gain*amplitude*envelope*wave
	# Local spatial derivative with curvature held fixed. A renderer varying
	# curvature along the trail should derive normals from final sample positions.
	var derivative := gain*((amplitude_derivative*envelope+amplitude*envelope_derivative)*wave+amplitude*envelope*cos(phase)*TAU/WAVELENGTH_PX)
	# Release the visible tip: its sideways motion is floor-plane displacement,
	# not elevation. Fade the extra motion into the quiet body before the neck.
	var span := TailProfile.taper_length(body_length)
	var fade := _smooth(s,0.0,span)
	var tail_envelope := (1.0-fade.x)*head.x
	var tail_envelope_derivative := -fade.y*head.x-(1.0-fade.x)*head.y
	var length_gain := _smooth(body_length,0.0,144.0).x
	var slow := _noise(travel/181.0,17.0)
	var irregular := _noise(travel/79.0+s/112.0,47.0)
	var tail_phase := TAU*(travel/112.0-s/184.0)+0.65*slow.x
	var tail_wave := 0.68*sin(tail_phase)+0.32*irregular.x
	var tail_wave_derivative := -0.68*cos(tail_phase)*TAU/184.0+0.32*irregular.y/112.0
	var tail_gain := TAIL_SWAY_PX*length_gain*gain
	offset+=tail_gain*tail_envelope*tail_wave
	derivative+=tail_gain*(tail_envelope_derivative*tail_wave+tail_envelope*tail_wave_derivative)
	var width := 1.0+WIDTH_AMPLITUDE*gain*envelope*sin(phase+0.6)
	return {"offset_px":offset,"derivative":derivative,"width_scale":width}
