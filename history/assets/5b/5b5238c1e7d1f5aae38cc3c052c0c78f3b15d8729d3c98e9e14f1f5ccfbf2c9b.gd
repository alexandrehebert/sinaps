extends SceneTree

const Path := preload("res://presentation/motion/snake_motion_path.gd")
const EPSILON := 0.002
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _straight(length: float = 144.0, meals: Array[Dictionary] = []) -> Path:
	var path := Path.new()
	path.configure([Vector2i(1, 5), Vector2i(13, 5)], length, 72.0, meals)
	_check(path.issues.is_empty(), "straight fixture is valid")
	return path


func _run() -> void:
	_check_headings_and_turns()
	_check_short_bodies()
	_check_growth_and_contact()
	_check_multiple_meals()
	_check_ordered_occurrence()
	_check_pause_seek_and_reset()
	_check_frame_rates()
	_check_invalid_input()
	if failures.is_empty():
		print("PASS directional snake motion path · cardinal and rounded routes, short lengths, contact, queued growth, concurrent fixed bulges, revisited cells, stopped hold, pause/reset/seek and 30/60/120 Hz")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_headings_and_turns() -> void:
	for heading: Vector2i in [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN]:
		var path := Path.new()
		path.configure([Vector2i(6, 6), Vector2i(6, 6) + heading * 5], 48.0)
		_check(path.issues.is_empty(), "all cardinal routes configure")
		for along in [0.0, 25.0, 120.0, 240.0]:
			var sample := path.sample_rail(along)
			_check(Vector2(sample["tangent"]).distance_to(Vector2(heading)) < EPSILON, "each authored heading follows its actual rail tangent")
			var expected: Vector2 = (Vector2(6, 6) + Vector2(0.5, 0.5)) * 48.0 + Vector2(heading) * along
			_check(Vector2(sample["position"]).distance_to(expected) < 0.1, "straight samples retain exact cell-center axes")
	# Every ordered 90-degree turn uses the same rounded construction. Test the
	# midpoint against geometry, including both clockwise and counterclockwise.
	for incoming: Vector2i in [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN]:
		for sign_value in [-1, 1]:
			var outgoing: Vector2i = Vector2i(-incoming.y, incoming.x) * sign_value
			var corner := Vector2i(6, 6)
			var turn := Path.new()
			turn.configure([corner - incoming * 2, corner, corner + outgoing * 2], 48.0)
			var midpoint := turn.sample_rail(turn.route_length * 0.5)
			var expected_tangent := Vector2(incoming + outgoing).normalized()
			_check(Vector2(midpoint["tangent"]).distance_to(expected_tangent) < 0.01, "all eight ordered turn midpoints face the angle bisector")
			var corner_center := (Vector2(corner) + Vector2(0.5, 0.5)) * 48.0
			_check(Vector2(midpoint["position"]).distance_to(corner_center) < 9.0, "all eight turn midpoints remain inside their corner cell")
	# S turns contain all four headings and both bend senses; the final extension
	# makes the head traverse every corner instead of keeping turns behind it.
	var route: Array[Vector2i] = [Vector2i(1, 8), Vector2i(3, 8), Vector2i(3, 3), Vector2i(9, 3), Vector2i(9, 7), Vector2i(6, 7), Vector2i(6, 10), Vector2i(12, 10), Vector2i(12, 2), Vector2i(5, 2), Vector2i(5, 0)]
	var turns: Array[Vector2i] = []
	turns.assign(route.slice(1, route.size() - 1))
	var path := Path.new()
	path.configure(route, 48.0)
	_check(path.issues.is_empty(), "S and U turns configure")
	var curved_count := 0
	var diagonal_signs := {}
	for index in range(ceili(path.route_length * 2.0) + 1):
		var sample := path.sample_rail(index * 0.5)
		var point: Vector2 = sample["position"]
		var tangent: Vector2 = sample["tangent"]
		var normal: Vector2 = sample["normal"]
		_check(point.is_finite() and absf(tangent.length() - 1.0) < EPSILON and absf(tangent.dot(normal)) < EPSILON, "dense section frames stay finite and orthonormal")
		var in_corner := false
		for cell in turns:
			in_corner = in_corner or Rect2(Vector2(cell) * 48.0, Vector2(48, 48)).has_point(point)
		if not in_corner:
			var axis_error := minf(absf(fposmod(point.x, 48.0) - 24.0), absf(fposmod(point.y, 48.0) - 24.0))
			_check(axis_error < 0.1 and minf(absf(tangent.x), absf(tangent.y)) < 0.01, "the route bends only inside designated corner cells")
		if absf(tangent.x) > 0.1 and absf(tangent.y) > 0.1:
			curved_count += 1
			diagonal_signs[Vector2i(signi(int(tangent.x * 100)), signi(int(tangent.y * 100)))] = true
	_check(curved_count > 100 and diagonal_signs.size() == 4, "rounded turns cover all tangent quadrants")


func _check_short_bodies() -> void:
	for length in [48.0, 96.0, 144.0]:
		var path := Path.new()
		path.configure([Vector2i(1, 8), Vector2i(3, 8), Vector2i(3, 3), Vector2i(9, 3), Vector2i(9, 9)], length)
		for frame in 400:
			path.advance(1.0 / 30.0)
			_check(absf(path.body_length - length) < EPSILON, "short bodies preserve their configured length without food")
			for along in [0.0, length * 0.5, length]:
				var sample := path.sample(along)
				_check(Vector2(sample["position"]).is_finite() and Vector2(sample["tangent"]).is_finite(), "one, two and three cell bodies remain finite through turns")
			_check(Vector2(path.sample(0.0)["position"]).distance_to(path.sample_rail(path.tail_distance)["position"]) < EPSILON, "short tail remains on the ordered history")
			_check(Vector2(path.sample(length)["position"]).distance_to(path.sample_rail(path.front_distance)["position"]) < EPSILON, "short head remains on the ordered history")


func _check_growth_and_contact() -> void:
	var path := _straight(144.0, [{"id": "rosehip", "rail_distance": 264.0}])
	path.advance((240.0 - 144.0) / path.speed - 0.01)
	_check(path.ingestion_count == 0 and path.foods[0]["visible"], "food remains until painted mouth contact")
	path.advance(0.01)
	_check(path.ingestion_count == 1 and not path.foods[0]["visible"], "contact emits one accepted event and hides food together")
	var held_tail := path.tail_distance
	var contact_front := path.front_distance
	for quarter in 4:
		path.advance(12.0 / path.speed)
		_check(absf(path.tail_distance - held_tail) < EPSILON, "a meal holds the tail for exactly one movement cell")
		_check(absf(path.front_distance - contact_front - (quarter + 1) * 12.0) < EPSILON, "the head keeps moving at normal speed through growth")
	_check(absf(path.growth - 48.0) < EPSILON, "one accepted meal adds exactly 48 pixels")
	path.advance(48.0 / path.speed)
	_check(absf(path.tail_distance - held_tail - 48.0) < EPSILON and path.ingestion_count == 1, "tail resumes immediately after growth without retriggering contact")
	var event: Dictionary = path.events[0]
	_check(is_equal_approx(event["rail_distance"], 264.0), "digestion retains the food's exact ordered rail occurrence")
	var anchor: Vector2 = path.sample_rail(264.0)["position"]
	_check(Vector2(path.sample(264.0 - path.tail_distance)["position"]).distance_to(anchor) < EPSILON, "the swallowed meal remains at the food position as the snake advances")
	_check(path.sample(264.0 - path.tail_distance)["width_scale"] > 1.1, "the body widens as it passes over swallowed food")
	path.advance(100.0)
	_check(path.finished and path.active_bulges().is_empty(), "bulges retire after the tail clears them")


func _check_multiple_meals() -> void:
	var path := _straight(144.0, [{"id": "a", "rail_distance": 240.0}, {"id": "b", "rail_distance": 252.0}])
	path.seek((216.0 - 144.0) / path.speed)
	var tail_before := path.tail_distance
	path.advance(96.0 / path.speed)
	_check(path.ingestion_count == 2 and absf(path.growth - 96.0) < EPSILON, "overlapping meals enqueue two complete growth cells")
	_check(absf(path.tail_distance - tail_before) < EPSILON, "queued meals retain the tail for both growth cells")
	_check(path.active_bulges().size() == 2, "both concurrent digestion events retain their own identity")
	var max_width := 1.0
	for index in range(ceili(path.body_length)):
		max_width = maxf(max_width, path.sample(index)["width_scale"])
	_check(max_width <= 1.25001 and max_width > 1.16, "concurrent bulges have bounded combined width")
	path.advance(24.0 / path.speed)
	_check(absf(path.tail_distance - tail_before - 24.0) < EPSILON, "queued growth releases the tail after its exact cost")
	# A short route keeps the bulges inside the stopped snake during its hold.
	var stopped := Path.new()
	stopped.configure([Vector2i(1, 5), Vector2i(8, 5)], 192.0, 72.0, [{"id": "near-end", "rail_distance": 288.0}])
	stopped.seek(stopped.maximum_travel / stopped.speed)
	var body_before: Array[Dictionary] = []
	for index in range(ceili(stopped.body_length)):
		body_before.append(stopped.sample(index))
	stopped.advance(1.5)
	for index in body_before.size():
		_check(stopped.sample(index) == body_before[index], "a stopped body and its bulge remain unchanged throughout the hold")
	_check(stopped.active_bulges().size() == 1, "stopping never expires a swallowed meal on idle time")


func _check_ordered_occurrence() -> void:
	var path := Path.new()
	path.configure([Vector2i(1, 5), Vector2i(5, 5), Vector2i(5, 1), Vector2i(1, 1), Vector2i(1, 5), Vector2i(5, 5)], 48.0)
	# Row 5 is revisited after a full lap. Select two rail occurrences at the
	# same cell, without deduplicating on their board position or food name.
	var first := 96.0
	var second := -1.0
	var target: Vector2 = path.sample_rail(first)["position"]
	for index in range(ceili(path.route_length)):
		if index > 400 and Vector2(path.sample_rail(index)["position"]).distance_to(target) < 0.6:
			second = index
			break
	_check(second > 0.0, "the repeated-cell fixture actually revisits the same board position")
	path.configure(path.cells.duplicate(), 48.0, 72.0, [{"id": "same", "rail_distance": first}, {"id": "same", "rail_distance": second}])
	path.seek((first - 48.0) / path.speed)
	_check(path.ingestion_count == 1 and path.foods[1]["visible"], "the first occurrence does not consume food on a later visit")
	path.seek((second - 48.0) / path.speed)
	_check(path.ingestion_count == 2 and path.events[0]["id"] != path.events[1]["id"], "repeated board cells retain distinct accepted event identities")
	_check(path.events[0]["rail_distance"] != path.events[1]["rail_distance"], "bulges retain their own path occurrence after revisiting a cell")


func _check_pause_seek_and_reset() -> void:
	var path := _straight(144.0, [{"id": "meal", "rail_distance": 264.0}])
	var initial := path.report()
	path.advance(1.5)
	path.set_paused(true)
	var paused := path.report()
	path.advance(99.0)
	_check(path.report() == paused, "pause freezes contact, growth, positions and the shared clock")
	path.set_paused(false)
	path.advance(0.25)
	_check(absf(path.elapsed - 1.75) < EPSILON, "resume advances only the new elapsed interval")
	path.seek(0.0)
	_check(path.report() == initial, "seeking backward reconstructs initial food and event state")
	path.advance(3.0)
	path.reset()
	_check(path.report() == initial, "restart restores all movement and effect state")
	path.advance(-1.0)
	_check(path.report() == initial, "negative elapsed intervals cannot rewind the fixture")


func _check_frame_rates() -> void:
	var reference := _straight(144.0, [{"id": "a", "rail_distance": 240.0}, {"id": "b", "rail_distance": 252.0}])
	reference.advance(3.0)
	for rate in [30, 60, 120]:
		var path := _straight(144.0, [{"id": "a", "rail_distance": 240.0}, {"id": "b", "rail_distance": 252.0}])
		for frame in range(rate * 3):
			path.advance(1.0 / rate)
		for key in ["front_distance", "tail_distance", "body_length", "growth"]:
			_check(absf(float(path.report()[key]) - float(reference.report()[key])) < EPSILON, "one time jump and %d Hz agree for %s" % [rate, key])
		_check(path.ingestion_count == 2 and path.events == reference.events, "event identity and accepted timing are independent of frame rate")


func _check_invalid_input() -> void:
	var path := Path.new()
	path.configure([Vector2i(1, 1), Vector2i(2, 2)])
	_check(not path.issues.is_empty(), "diagonal route segments fail explicitly")
	path.configure([Vector2i(1, 1), Vector2i(3, 1), Vector2i(1, 1)])
	_check(not path.issues.is_empty(), "immediate reversals fail explicitly")
