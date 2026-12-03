extends RefCounted
## Forecast heading over a short section of rail, weighted toward the neck.

const LOOK_DISTANCE := 24.0
const SAMPLE_COUNT := 6
const MAX_LEAD := PI * 24.0 / 180.0
const LEAD_EASE := PI * 4.0 / 180.0


static func direction(station: float, current: Vector2, tangent_at: Callable) -> Vector2:
	var previous_angle := current.angle()
	var accumulated_turn := 0.0
	var weighted_turn := 0.0
	var weight_sum := 0.0
	for sample in range(SAMPLE_COUNT):
		var distance := LOOK_DISTANCE * float(sample + 1) / SAMPLE_COUNT
		var tangent: Vector2 = tangent_at.call(station + distance)
		var angle := tangent.angle()
		# Add the short step between adjacent samples. This keeps clockwise
		# and counterclockwise contributions signed through the angle seam.
		accumulated_turn += angle_difference(previous_angle, angle)
		previous_angle = angle
		var weight := float(SAMPLE_COUNT - sample)
		weighted_turn += accumulated_turn * weight
		weight_sum += weight
	var lead := weighted_turn / weight_sum
	var magnitude := absf(lead)
	var ease_start := MAX_LEAD - LEAD_EASE
	if magnitude > ease_start:
		# Ease the angular speed to zero at the look-ahead limit.
		var phase := minf((magnitude - ease_start) / (2.0 * LEAD_EASE), 1.0)
		magnitude = ease_start + LEAD_EASE * phase * (2.0 - phase)
	return current.rotated(signf(lead) * magnitude)
