extends "res://game/sluice/presentation/body/snake_body_mesh.gd"
## Rounded grid lanes with curvature that rises and falls through each elbow.

const TurnGaze = preload("res://game/sluice/presentation/body/turn_gaze.gd")
const TURN_SPAN := 30.0
const CURVATURE_RAMP := 0.20
const ARC_SAMPLES := 160
const PACE_SAMPLES := 216
const TURN_APPROACH := 12.0
const CORNER_SLOWDOWN := 0.20
const LOWER_LANE_Y := 411.0
const TEXTURE_BLEND_LENGTH := 34.0
const TEXTURE_BEND_COMPENSATION := 0.72

@export var south_west := false
@export var include_east_approach := false

var _arc_points := PackedVector2Array()
var _time_samples := PackedFloat32Array()
var _curve_length := 0.0
var _left_entry := 0.0
var _left_exit := 0.0
var _right_entry := 0.0
var _right_exit := 0.0
var _lower_entry := 0.0
var _lower_exit := 0.0
var curvature_ramp := CURVATURE_RAMP
var _clip_start := 0.0
var _clip_end := 0.0


func _neck_profile(forward: Vector2) -> float:
	return smoothstep(0.12, 0.92, absf(forward.x))


func _neck_seating(station: float, forward: Vector2) -> Vector2:
	# The diagonal west head leads the body, so its cuff sits inside
	# the rail. Move the end of the skin under it during anticipation.
	var gaze := TurnGaze.direction(station, forward, _rail_tangent)
	var west := maxf(-gaze.x, 0.0)
	var diagonal := smoothstep(0.12, 0.63, west) * (1.0 - smoothstep(0.93, 1.0, west))
	var profile := 0.0 if match_profile_neck else smoothstep(0.72, 1.0, -forward.x)
	return Vector2(-8.0, -3.0) * diagonal + Vector2.UP * 5.0 * profile


func _texture_bend_angle(station: float) -> float:
	var angle := _bend_phase(station, _right_entry)
	angle -= _bend_phase(station, _left_entry)
	if south_west:
		angle += _bend_phase(station, _lower_entry)
	return angle * TEXTURE_BEND_COMPENSATION


func _bend_phase(station: float, entry: float) -> float:
	var local := station - entry
	var angle := _turn_angle(clampf(local / _curve_length, 0.0, 1.0)) - PI / 4.0
	var outside := maxf(-local, local - _curve_length)
	return angle * (1.0 - smoothstep(0.0, TEXTURE_BLEND_LENGTH, outside))


func _travel_distance(progress: float) -> float:
	if _arc_points.is_empty():
		_prepare_rail()
	var time := clampf(progress, 0.0, 1.0) * _time_samples[-1]
	var next := clampi(_time_samples.bsearch(time), 1, PACE_SAMPLES)
	var fraction := inverse_lerp(_time_samples[next - 1], _time_samples[next], time)
	var sample := float(next - 1) + fraction
	return lerpf(_clip_start, _clip_end, sample / PACE_SAMPLES)


func gaze_direction(progress: float, travel_direction: Vector2) -> Vector2:
	return TurnGaze.direction(_travel_distance(progress), travel_direction, _rail_tangent)


func guide_path() -> PackedVector2Array:
	var start := _travel_distance(0.0) - BODY_LENGTH
	var span := _clip_end - start
	var segments := ceili(span / 4.0)
	var points := PackedVector2Array()
	for index in range(segments + 1):
		points.append(_rail_point(start + span * float(index) / segments))
	return points


func _rail_point(distance: float) -> Vector2:
	if distance < _left_entry:
		return Vector2(LEFT_X, distance)
	if distance <= _left_exit:
		var point := _arc_point(distance - _left_entry)
		return Vector2(LEFT_X + point.y, _left_entry + point.x)
	if distance < _right_entry:
		return Vector2(LEFT_X + TURN_SPAN + distance - _left_exit, LANE_Y)
	if distance <= _right_exit:
		return Vector2(RIGHT_X - TURN_SPAN, LANE_Y) + _arc_point(distance - _right_entry)
	if south_west and distance >= _lower_entry:
		if distance <= _lower_exit:
			var point := _arc_point(distance - _lower_entry)
			return Vector2(RIGHT_X - point.y, LOWER_LANE_Y - TURN_SPAN + point.x)
		return Vector2(RIGHT_X - TURN_SPAN - (distance - _lower_exit), LOWER_LANE_Y)
	return Vector2(RIGHT_X, LANE_Y + TURN_SPAN + distance - _right_exit)


func _rail_tangent(distance: float) -> Vector2:
	if south_west and distance > _lower_entry:
		if distance >= _lower_exit:
			return Vector2.LEFT
		return Vector2.DOWN.rotated(_turn_angle((distance - _lower_entry) / _curve_length))
	if distance <= _left_entry or distance >= _right_exit:
		return Vector2.DOWN
	if distance < _left_exit:
		var angle := _turn_angle((distance - _left_entry) / _curve_length)
		return Vector2(sin(angle), cos(angle))
	if distance <= _right_entry:
		return Vector2.RIGHT
	return Vector2.from_angle(_turn_angle((distance - _right_entry) / _curve_length))


func _prepare_rail() -> void:
	_arc_points.append(Vector2.ZERO)
	for index in range(ARC_SAMPLES):
		var midpoint := (float(index) + 0.5) / ARC_SAMPLES
		var tangent := Vector2.from_angle(_turn_angle(midpoint))
		_arc_points.append(_arc_points[-1] + tangent / ARC_SAMPLES)

	# Symmetric headings cover the same horizontal and vertical distance.
	_curve_length = TURN_SPAN / _arc_points[-1].x
	for index in range(_arc_points.size()):
		_arc_points[index] *= _curve_length
	_arc_points[-1] = Vector2(TURN_SPAN, TURN_SPAN)

	_left_entry = LANE_Y - TURN_SPAN
	_left_exit = _left_entry + _curve_length
	_right_entry = _left_exit + RIGHT_X - LEFT_X - 2.0 * TURN_SPAN
	_right_exit = _right_entry + _curve_length
	_clip_start = _left_exit + 300.0 - (LEFT_X + TURN_SPAN)
	_clip_end = _right_exit + 405.0 - (LANE_Y + TURN_SPAN)
	_lower_entry = _right_exit + LOWER_LANE_Y - LANE_Y - 2.0 * TURN_SPAN
	_lower_exit = _lower_entry + _curve_length
	if south_west:
		if not include_east_approach:
			_clip_start = _right_exit + 314.0 - (LANE_Y + TURN_SPAN)
		_clip_end = _lower_exit + RIGHT_X - TURN_SPAN - 218.0

	_time_samples.append(0.0)
	var distance_per_sample := (_clip_end - _clip_start) / PACE_SAMPLES
	for index in range(PACE_SAMPLES):
		var station := _clip_start + (float(index) + 0.5) * distance_per_sample
		_time_samples.append(_time_samples[-1] + distance_per_sample / _pace_at(station))


func _arc_point(distance: float) -> Vector2:
	var sample := clampf(distance / _curve_length, 0.0, 1.0) * ARC_SAMPLES
	var lower := mini(floori(sample), ARC_SAMPLES - 1)
	return _arc_points[lower].lerp(_arc_points[lower + 1], sample - lower)


func _turn_angle(fraction: float) -> float:
	# This integrates curvature, using a cosine ramp at both ends and a
	# constant-curvature middle. The integral is normalized to a quarter turn.
	var near_end := minf(fraction, 1.0 - fraction)
	var travelled := near_end - curvature_ramp / 2.0
	if near_end < curvature_ramp:
		var phase := PI * near_end / curvature_ramp
		travelled = (near_end - curvature_ramp * sin(phase) / PI) / 2.0
	var angle := PI / 2.0 * travelled / (1.0 - curvature_ramp)
	return angle if fraction <= 0.5 else PI / 2.0 - angle


func _pace_at(station: float) -> float:
	if south_west and (not include_east_approach or station > _lower_entry - TURN_APPROACH):
		return _corner_pace(station, _lower_entry, _lower_exit)
	return _corner_pace(station, _right_entry, _right_exit)


func _corner_pace(station: float, entry: float, exit: float) -> float:
	# Ease down toward the middle and return to straight-line pace with zero slope.
	var phase := clampf(inverse_lerp(entry - TURN_APPROACH, exit + TURN_APPROACH, station), 0.0, 1.0)
	var ease := sin(PI * phase)
	return 1.0 - CORNER_SLOWDOWN * ease * ease
