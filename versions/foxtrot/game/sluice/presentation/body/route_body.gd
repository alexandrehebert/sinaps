extends "res://game/sluice/presentation/body/curved_turn_body.gd"
## Live route geometry and the neck fit traced from the source artwork.

const Routes := preload("res://game/sluice/sluice_turn_routes.gd")

const ENTRY := Vector2(407.0, 382.0)
const RIGHT_DOWN_ENTRY := Vector2(377.0, 94.0)
const LEFT_DOWN_ENTRY := Vector2(121.0, 94.0)
const LEFT_UP_ENTRY := Vector2(121.0, 412.0)
const RIGHT_UP_ENTRY := Vector2(377.0, 412.0)
const START := -55.0
const CLEARANCE := 7.0
# Source Left contour sampled in pixels behind the neck socket. The y/z
# components are the lower and upper silhouette edges relative to the socket.
const LEFT_SHOULDER := [
	Vector3(0, 0, -26),
	Vector3(18, 6, -23),
	Vector3(34, 11, -21),
	Vector3(45, 15, -19),
	Vector3(51, 16, -19),
	Vector3(60, 18, -19),
	Vector3(66, 19, -19),
	Vector3(96, 19, -19),
]
# Native Right outline starts rising in the last 24 px. The lower
# silhouette climbs only about 5 px before the cloth covers it.
const RIGHT_COLLAR_LENGTH := 24.0
const RIGHT_BELLY_RISE := 5.0
const RIGHT_SHOULDER_RISE := 3.0
const RIGHT_COLLAR_OVERLAP := 2.0
const RIGHT_BEND_SETTLE_LENGTH := 16.0
const RIM_OUTSET := 2.0

var station := START
var uses_right_profile := false
var approach_x := 0.0
var goes_up := false
var from_up := false
var exits_right := false
var straight_up_reference := false
var finished_pose := false
var reference_rail: Curve2D

func _travel_distance(_progress: float) -> float:
	if straight_up_reference:
		return BODY_LENGTH
	if finished_pose:
		return finish_station()
	if reference_rail != null:
		return BODY_LENGTH
	return station

func exit_station() -> float:
	return _curve_length

func finish_station() -> float:
	return exit_station() + BODY_LENGTH + CLEARANCE

func up_entry_x() -> float:
	return 91.0 if exits_right else 407.0

func guide_path() -> PackedVector2Array:
	var start := START - BODY_LENGTH
	var span := finish_station() - start
	var segments := ceili(span / 3.0)
	var points := PackedVector2Array()
	for index in range(segments + 1):
		points.append(_rail_point(start + span * float(index) / segments))
	return points

func _rail_point(distance: float) -> Vector2:
	if reference_rail != null:
		return reference_rail.sample_baked(distance * reference_rail.get_baked_length() / BODY_LENGTH)
	if straight_up_reference:
		return Vector2(up_entry_x(), 375.0 - distance)
	if from_up:
		var start := Vector2(up_entry_x(), 124.0)
		var side := 1.0 if exits_right else -1.0
		if distance < 0.0:
			return start + Vector2.UP * distance
		var bend := _arc_point(distance)
		return start + Vector2(side * (bend.y + maxf(distance - exit_station(), 0.0)), -bend.x)
	if approach_x != 0.0:
		var entry := RIGHT_DOWN_ENTRY if approach_x > 0.0 else LEFT_DOWN_ENTRY
		if goes_up:
			entry = RIGHT_UP_ENTRY if approach_x > 0.0 else LEFT_UP_ENTRY
		var bend_axes := Vector2(approach_x, -1.0 if goes_up else 1.0)
		if distance < 0.0:
			return entry + Vector2(approach_x * distance, 0.0)
		return entry + _arc_point(distance) * bend_axes \
			+ Vector2(0, bend_axes.y) * maxf(distance - exit_station(), 0.0)
	if distance < 0.0:
		return ENTRY + Vector2.DOWN * distance
	if distance < exit_station():
		var bend := _arc_point(distance)
		return ENTRY + Vector2(-bend.y, bend.x)
	return ENTRY + Vector2(-TURN_SPAN - (distance - exit_station()), TURN_SPAN)

func _rail_tangent(distance: float) -> Vector2:
	if reference_rail != null:
		return (_rail_point(distance + 1.0) - _rail_point(distance - 1.0)).normalized()
	if straight_up_reference:
		return Vector2.UP
	if from_up:
		var angle := _turn_angle(clampf(distance / exit_station(), 0.0, 1.0))
		return Vector2(sin(angle) * (1.0 if exits_right else -1.0), -cos(angle))
	if approach_x != 0.0:
		return Vector2.from_angle(_turn_angle(clampf(distance / exit_station(), 0.0, 1.0))) \
			* Vector2(approach_x, -1.0 if goes_up else 1.0)
	if distance < 0.0:
		return Vector2.DOWN
	if distance >= exit_station():
		return Vector2.LEFT
	return Vector2.DOWN.rotated(_turn_angle(distance / exit_station()))

func _neck_seating(cursor: float, forward: Vector2) -> Vector2:
	if approach_x != 0.0 and reference_rail == null:
		var phase := cursor / exit_station()
		var reach := smoothstep(0.0, Routes.DIAGONAL_START, phase)
		var release := smoothstep(Routes.EXIT_START, 1.0, phase)
		if goes_up:
			return Vector2(4.0, -5.0).lerp(Vector2(3.0, -8.0), reach) \
				.lerp(Vector2(0.0, -3.0), release) * Vector2(approach_x, 1.0)
		var profile_seat := Vector2(4.0, -5.0) if approach_x < 0.0 else Vector2(5.0, -4.0)
		var diagonal_seat := Vector2(7.0, -6.0) if approach_x < 0.0 else Vector2(12.0, -6.0)
		return profile_seat.lerp(diagonal_seat, reach).lerp(Vector2(0.0, -3.0), release) * Vector2(approach_x, 1.0)
	if (from_up and reference_rail == null) or not uses_right_profile:
		return Vector2.ZERO
	return forward * RIGHT_COLLAR_OVERLAP * smoothstep(0.98, 1.0, -forward.x)

func _neck_profile(forward: Vector2) -> float:
	# Use the same rising neck as Down → Left while the Right head
	# leads the bend, then settle into the fitted straight collar.
	if reference_rail != null or approach_x != 0.0 or from_up:
		return 0.0
	var lift := super._neck_profile(forward)
	return lift * _right_bend_neck_weight() if uses_right_profile else lift

func _right_bend_neck_weight() -> float:
	if reference_rail != null:
		return 0.0
	var exit := exit_station()
	var leading := smoothstep(0.42, Routes.EXIT_START, station / exit)
	var settling := smoothstep(exit, exit + RIGHT_BEND_SETTLE_LENGTH, station)
	return leading * (1.0 - settling)

func _outer_edge(cursor: float, section: float, edge: Vector2) -> Vector2:
	if reference_rail != null or approach_x != 0.0 or from_up:
		return edge
	var exit := exit_station()
	var angle := clampf(section / exit, 0.0, 1.0) * PI / 2.0
	# Set the radius from the full horizontal width so the circle's
	# outgoing tangent is the straight body's edge at its natural width.
	var radius := TURN_SPAN + max_half_width
	var vertical_half_width := max_half_width - vertical_half_width_reduction
	var center := ENTRY + Vector2(vertical_half_width - radius, 0.0)
	var circle := center + Vector2.from_angle(angle) * radius
	circle.y += minf(section, 0.0)
	circle.x -= maxf(section - exit, 0.0)
	var weight := smoothstep(-12.0, 0.0, section)
	weight *= 1.0 - smoothstep(exit, exit + 22.0, section)
	weight *= smoothstep(0.0, 15.0, cursor - section)
	weight *= smoothstep(0.0, tail_taper_length, section - cursor + BODY_LENGTH)
	return edge.lerp(circle, weight)

func _neck_edge_offsets(behind: float, head: Vector2, head_direction: Vector2,
		section_direction: Vector2, edges_y: Vector2) -> Vector2:
	if approach_x != 0.0 and reference_rail == null:
		# Keep the profile level until the collar, then raise the lower
		# edge under the cloth. Release this fit into the tangent bend.
		var weight := 0.0 if finished_pose else 1.0 - smoothstep(0.0, Routes.DIAGONAL_START, station / exit_station())
		var collar := 1.0 - smoothstep(0.0, RIGHT_COLLAR_LENGTH, behind)
		var edges := Vector2(head.y - max_half_width - RIGHT_SHOULDER_RISE * collar,
			head.y + max_half_width - RIGHT_BELLY_RISE * collar)
		if approach_x < 0.0:
			edges = Vector2(edges.y, edges.x)
		return (edges - edges_y) * weight * (1.0 - smoothstep(20.0, 25.0, behind))
	if from_up and reference_rail == null:
		return Vector2.ZERO
	if uses_right_profile:
		# The base mesh only tapers within 25 px of the neck. Restore
		# full width there until the belly reaches the cloth overlap.
		if behind >= 25.0:
			return Vector2.ZERO
		var horizontal := smoothstep(0.98, 1.0, -section_direction.x)
		if reference_rail != null:
			behind *= reference_rail.get_baked_length() / BODY_LENGTH
		var into_collar := 1.0 - smoothstep(0.0, RIGHT_COLLAR_LENGTH, behind)
		var shoulder := RIGHT_SHOULDER_RISE * into_collar * smoothstep(0.0, 8.0, behind)
		var belly := RIGHT_BELLY_RISE * into_collar
		var fitted_edges := Vector2(head.y + max_half_width - belly,
			head.y - max_half_width - shoulder)
		return (fitted_edges - edges_y) * horizontal * (1.0 - _right_bend_neck_weight())
	var profile_weight := smoothstep(0.65, 0.98, -head_direction.x)
	profile_weight *= smoothstep(0.68, 0.98, -section_direction.x)
	if is_zero_approx(profile_weight):
		return Vector2.ZERO
	if reference_rail != null:
		behind *= reference_rail.get_baked_length() / BODY_LENGTH
	profile_weight *= 1.0 - smoothstep(72.0, 96.0, behind)
	if is_zero_approx(profile_weight):
		return Vector2.ZERO
	for index in range(1, LEFT_SHOULDER.size()):
		var next: Vector3 = LEFT_SHOULDER[index]
		if behind > next.x:
			continue
		var previous: Vector3 = LEFT_SHOULDER[index - 1]
		var section := previous.lerp(next, inverse_lerp(previous.x, next.x, behind))
		# The live outline extends out from the mesh. Keep it within
		# the measured silhouette instead of adding to its width.
		var fill_edges := Vector2(head.y + section.y + 1.0 - RIM_OUTSET,
			head.y + section.z + RIM_OUTSET)
		return (fill_edges - edges_y) * profile_weight
	return Vector2.ZERO
