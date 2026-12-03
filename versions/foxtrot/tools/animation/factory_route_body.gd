extends "res://game/sluice/presentation/body/curved_turn_body.gd"
## Continuous native playback of the planner's line and quarter-circle rail.

var _route_sections: Array = []
var _section_ends := PackedFloat64Array()
var _route_turns: Array = []
var _route_guide := PackedVector2Array()
var _route_start := 0.0
var _route_end := 0.0


func configure_route(plan: Dictionary) -> void:
	_route_turns = plan.turns
	_route_start = plan.poses[0].station
	_route_end = plan.poses[-1].station
	for section in plan.sections:
		_route_sections.append({
			"station": section.station,
			"length": section.length,
			"origin": _vector(section.origin),
			"incoming": _vector(section.incoming),
			"outgoing": _vector(section.outgoing),
		})
		_section_ends.append(section.station + section.length)
	for point in plan.rail_path:
		_route_guide.append(_vector(point))


func guide_path() -> PackedVector2Array:
	return _route_guide


func _travel_distance(progress: float) -> float:
	return lerpf(_route_start, _route_end, clampf(progress, 0.0, 1.0))


func _rail_point(distance: float) -> Vector2:
	var section := _section_at(distance)
	var local := clampf(distance - section.station, 0.0, section.length)
	if section.outgoing == Vector2.ZERO:
		return section.origin + section.incoming * local
	var phase := local / float(section.length) * PI / 2.0
	var radius: float = section.length / (PI / 2.0)
	return section.origin + radius * (section.incoming * sin(phase) + section.outgoing * (1.0 - cos(phase)))


func _rail_tangent(distance: float) -> Vector2:
	var section := _section_at(distance)
	var forward: Vector2 = section.incoming
	if section.outgoing == Vector2.ZERO:
		return forward
	var phase := clampf((distance - section.station) / float(section.length), 0.0, 1.0) * PI / 2.0
	return forward * cos(phase) + section.outgoing * sin(phase)


func _section_at(distance: float) -> Dictionary:
	return _route_sections[mini(_section_ends.bsearch(distance), _section_ends.size() - 1)]


func corner_at(station: float) -> int:
	for index in range(_route_turns.size() - 1):
		if station <= _route_turns[index].end_station + 0.00001:
			return index
	return _route_turns.size() - 1


func gaze_direction(progress: float, _travel_direction: Vector2) -> Vector2:
	return _gaze_at(_travel_distance(progress))


func _gaze_at(station: float) -> Vector2:
	var turn: Dictionary = _route_turns[corner_at(station)]
	var travel := _local_yaw(turn, station)
	var future := 0.0
	for step in range(1, 7):
		var distance := station + float(turn.lookahead) * step / 6.0
		future += _local_yaw(turn, distance) * (7 - step)
	var lead := future / 21.0 - travel
	# Keep the same gaze model as animation_route.py without forecasting
	# into a later bend, whose sweep may have the opposite sign.
	if lead > 20.0:
		var fraction := minf((lead - 20.0) / 8.0, 1.0)
		lead = 20.0 + 4.0 * fraction * (2.0 - fraction)
	return Vector2.from_angle(deg_to_rad(float(turn.entry_degrees) + turn.sense * (travel + lead)))


func _local_yaw(turn: Dictionary, station: float) -> float:
	return 90.0 * clampf(inverse_lerp(turn.bend_entry_station, turn.bend_exit_station, station), 0.0, 1.0)


func _neck_seating(station: float, forward: Vector2) -> Vector2:
	var west := maxf(-_gaze_at(station).x, 0.0)
	var diagonal := smoothstep(0.12, 0.63, west) * (1.0 - smoothstep(0.93, 1.0, west))
	var profile := smoothstep(0.72, 1.0, -forward.x)
	return Vector2(-8.0, -3.0) * diagonal + Vector2.UP * 5.0 * profile


func _texture_bend_angle(station: float) -> float:
	var angle := 0.0
	for turn in _route_turns:
		var outside := maxf(turn.bend_entry_station - station, station - turn.bend_exit_station)
		var phase := deg_to_rad(_local_yaw(turn, station)) - PI / 4.0
		angle += turn.sense * phase * (1.0 - smoothstep(0.0, TEXTURE_BLEND_LENGTH, outside))
	return angle * TEXTURE_BEND_COMPENSATION


func _vector(point: Array) -> Vector2:
	return Vector2(point[0], point[1])
