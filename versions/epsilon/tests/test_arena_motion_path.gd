extends SceneTree

const MotionPath := preload("res://presentation/arena_motion_path.gd")
const SPLICE := Vector2(412, 312)
const EPSILON := 0.001
const CORNER_CELLS := [Vector2i(3, 8), Vector2i(3, 4), Vector2i(6, 4), Vector2i(6, 6)]
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _new_path() -> MotionPath:
	var path := MotionPath.new()
	path.configure(SPLICE)
	return path


func _run() -> void:
	_check_grid_route()
	_check_growth_and_geometry()
	_check_growth_hold_and_resume()
	_check_stationary_digestion()
	_check_tail_passes_food()
	_check_pause_and_reset()
	_check_frame_rates_and_time_jumps()
	if failures.is_empty():
		print("PASS arena motion path · grid-centered rail and rounded turns, single ingestion, 48 px growth, board-fixed bulge, stopped hold, tail clearance, pause/reset and 30/60/120 Hz")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _inside_turn_cell(point: Vector2) -> bool:
	for cell: Vector2i in CORNER_CELLS:
		if Rect2(Vector2(cell) * 48.0, Vector2(48, 48)).has_point(point):
			return true
	return false


func _check_grid_route() -> void:
	var path := _new_path()
	_check(Vector2(path.sample(0.0)["position"]).distance_to(Vector2(120, 408)) < 0.1,
		"the tail starts at the center of cell (2, 8)")
	var straight_counts := [0, 0, 0, 0, 0]
	var curved_count := 0
	for step in range(ceili(path.curve.get_baked_length() * 2.0) + 1):
		var state: Dictionary = path.sample_rail(step * 0.5)
		var point: Vector2 = state["position"]
		var tangent: Vector2 = state["tangent"]
		_check(point.is_finite() and tangent.is_finite() and absf(tangent.length() - 1.0) < 0.001,
			"dense route samples have finite positions and unit tangents")
		if _inside_turn_cell(point):
			curved_count += int(absf(tangent.x) > 0.05 and absf(tangent.y) > 0.05)
		else:
			var grid_error := minf(absf(fposmod(point.x, 48.0) - 24.0), absf(fposmod(point.y, 48.0) - 24.0))
			_check(grid_error < 0.1 and minf(absf(tangent.x), absf(tangent.y)) < 0.01,
				"outside turn cells the route follows a cardinal cell-center axis")
		if point.x < 140.0:
			straight_counts[0] += 1
			_check(absf(point.y - 408.0) < 0.1, "the tail approach follows row 8 centers")
		if point.x < 200.0 and point.y > 244.0 and point.y < 378.0:
			straight_counts[1] += 1
			_check(absf(point.x - 168.0) < 0.1, "the left vertical body follows column 3 centers")
		if point.x > 198.0 and point.x < 282.0:
			straight_counts[2] += 1
			_check(absf(point.y - 216.0) < 0.1, "the upper body follows row 4 centers")
		if point.x > 250.0 and point.y > 244.0 and point.y < 280.0:
			straight_counts[3] += 1
			_check(absf(point.x - 312.0) < 0.1, "the right vertical body follows column 6 centers")
		if point.x > 340.0:
			straight_counts[4] += 1
			_check(absf(point.y - 312.0) < 0.1, "the head approach follows row 6 centers")
	for count: int in straight_counts:
		_check(count > 20, "dense route sampling covers every long straight section")
	_check(curved_count > 20, "turns remain rounded within their corner cells")


func _check_growth_and_geometry() -> void:
	var path := _new_path()
	var saw_growth := false
	var saw_body_bulge := false
	var disappearance_count := 0
	var previous_food := true
	var tail_when_eating := -1.0
	var previous_travel := 0.0
	var previous_growth := 0.0
	var previous_peak := INF
	var step := 1.0 / 60.0
	for frame in range(ceili(path.duration / step) + 1):
		path.advance(step)
		var tail: Dictionary = path.sample(0.0)
		var front: Dictionary = path.sample(path.body_length)
		var expected_tail: Dictionary = path.sample_rail(path.tail_distance)
		var expected_front: Dictionary = path.sample_rail(path.front_distance)
		_check(Vector2(tail["position"]).distance_to(expected_tail["position"]) < EPSILON,
			"the tail stays on its shared rail")
		_check(Vector2(front["position"]).distance_to(expected_front["position"]) < EPSILON,
			"the body front stays on the shared splice")
		_check(Vector2(front["position"]).distance_to(SPLICE + Vector2.RIGHT * path.travel) < 0.10,
			"the splice advances continuously east")
		_check(Vector2(front["tangent"]).distance_to(Vector2.RIGHT) < EPSILON,
			"the fitted East head has an east-facing splice")
		_check(absf(path.front_distance - path.tail_distance - path.body_length) < EPSILON,
			"tail, front and growth describe one continuous length")
		_check(path.travel >= previous_travel and path.growth >= previous_growth,
			"movement and growth never reverse")
		_check(path.travel - previous_travel <= path.speed * step + EPSILON,
			"the presentation clock does not skip ahead")
		if previous_food and not path.food_visible:
			disappearance_count += 1
		if path.ingestion_count > 0 and tail_when_eating < 0.0:
			tail_when_eating = path.tail_distance
		if path.growth > 0.01 and path.growth < MotionPath.GROWTH_DISTANCE - 0.01:
			saw_growth = true
			_check(absf(path.tail_distance - tail_when_eating) < EPSILON,
				"the tail waits while the one-cell growth is added")
		_check(is_equal_approx(tail["width_scale"], 1.0) and is_equal_approx(front["width_scale"], 1.0),
			"digestion preserves the tail tip and fitted head cross-sections")
		var peak_width := 1.0
		var peak_distance := path.body_length
		for sample_index in range(1, ceili(path.body_length / 3.0)):
			var along := minf(sample_index * 3.0, path.body_length)
			var section: Dictionary = path.sample(along)
			var tangent: Vector2 = section["tangent"]
			var normal: Vector2 = section["normal"]
			_check(Vector2(section["position"]).is_finite() and absf(tangent.dot(normal)) < EPSILON,
				"each body section has a finite position and perpendicular axes")
			if section["width_scale"] > peak_width:
				peak_width = section["width_scale"]
				peak_distance = along
		if peak_width > 1.02:
			saw_body_bulge = true
			_check(peak_distance <= previous_peak + 4.0,
				"the digestive bulge progresses toward the tail")
			previous_peak = peak_distance
		previous_food = path.food_visible
		previous_travel = path.travel
		previous_growth = path.growth
	_check(disappearance_count == 1 and path.ingestion_count == 1,
		"one meal disappears once and emits one ingestion")
	_check(saw_growth and absf(path.growth - 48.0) < EPSILON,
		"one meal adds exactly one 48-pixel cell")
	_check(saw_body_bulge and path.digestion_distance() >= 0.0,
		"the short route ends with swallowed food still inside the body")
	_check(path.tail_distance - tail_when_eating >= 96.0 - EPSILON,
		"the tail travels at least two cells after the growth hold")
	var final_state: Dictionary = path.report()
	path.advance(100.0)
	_check(path.report() == final_state, "the completed study stays at its final frame")


func _check_growth_hold_and_resume() -> void:
	# Long approaches previously let the study end exactly when growth ended.
	for contact in [0.0, 26.0, 110.0]:
		for requested_travel in [72.0, 300.0]:
			var path := MotionPath.new()
			path.configure(SPLICE, contact, requested_travel)
			var cell_seconds := 48.0 / path.speed
			var contact_time: float = contact / path.speed
			path.advance(contact_time)
			var held_tail := path.tail_distance
			var contact_front := path.front_distance
			for quarter in 4:
				path.advance(cell_seconds * 0.25)
				_check(absf(path.tail_distance - held_tail) < EPSILON,
					"tail remains fixed for exactly the one-cell growth interval")
				_check(absf(path.front_distance - contact_front - (quarter + 1) * 12.0) < EPSILON,
					"the head keeps its normal speed throughout the growth hold")
			_check(absf(path.growth - 48.0) < EPSILON,
				"the growth hold creates one full cell")
			for resumed_cell in 2:
				var previous_tail := path.tail_distance
				var previous_front := path.front_distance
				path.advance(cell_seconds)
				_check(absf(path.tail_distance - previous_tail - 48.0) < EPSILON,
					"tail resumes full speed for each of the next two cells")
				_check(absf(path.front_distance - previous_front - 48.0) < EPSILON,
					"head and tail advance together after growth")
				_check(absf(path.growth - 48.0) < EPSILON,
					"post-growth movement preserves the new length")
			_check(path.tail_distance - held_tail >= 96.0 - EPSILON,
				"even a long food approach leaves two cells of resumed movement")


func _check_stationary_digestion() -> void:
	# Include an anchor ahead of first mouth contact, as in the actual painted head.
	for food_offset in [26.0, 92.0]:
		var path := MotionPath.new()
		path.configure(SPLICE, 26.0, 170.0, food_offset)
		var expected: Vector2 = SPLICE + Vector2.RIGHT * food_offset
		var checks := 0
		for frame in range(ceili(path.duration * 60.0) + 1):
			path.advance(1.0 / 60.0)
			var distance := path.digestion_distance()
			if distance < 0.0:
				continue
			var along := path.body_length - distance
			var position: Vector2 = path.sample(along)["position"]
			_check(position.distance_to(expected) < EPSILON,
				"the bulge stays at the food position during growth, movement and the final hold")
			checks += 1
		_check(checks > 120, "stationary digestion is sampled in motion and through the two-second stop")
		var stopped := path.digestion_distance()
		_check(stopped >= 0.0 and path.finished, "stopping does not consume or expire the bulge")
		path.advance(10.0)
		_check(path.digestion_distance() == stopped, "the final bulge never creeps toward a stopped tail")


func _check_tail_passes_food() -> void:
	var path := MotionPath.new()
	path.configure(SPLICE, 26.0, 1000.0)
	var saw_tail_bulge := false
	var step := 1.0 / 60.0
	for frame in range(ceili(path.duration / step) + 1):
		path.advance(step)
		if path.digestion_distance() < 0.0:
			continue
		var along := path.body_length - path.digestion_distance()
		if along > 0.0 and along < MotionPath.ComparisonPose.TAIL_LENGTH:
			saw_tail_bulge = saw_tail_bulge or path.sample(along)["width_scale"] > 1.02
	_check(saw_tail_bulge and path.digestion_distance() < 0.0,
		"the tail moves over the fixed food and clears its bulge on a long route")


func _check_pause_and_reset() -> void:
	var path := _new_path()
	var start: Dictionary = path.report()
	path.advance(1.5)
	path.set_paused(true)
	var paused: Dictionary = path.report()
	var section: Dictionary = path.sample(path.body_length * 0.5)
	path.advance(8.0)
	_check(path.report() == paused and path.sample(path.body_length * 0.5) == section,
		"pause freezes travel, growth, ingestion and the digestive bulge")
	path.set_paused(false)
	path.advance(0.25)
	_check(absf(path.elapsed - float(paused["elapsed"]) - 0.25) < EPSILON,
		"resume advances only the requested interval")
	path.reset()
	_check(path.report() == start, "reset restores food, growth, time and the initial pose")
	path.advance(-1.0)
	_check(path.report() == start, "a negative interval leaves the study at rest")


func _check_frame_rates_and_time_jumps() -> void:
	var states: Array[Dictionary] = []
	for rate in [30, 60, 120]:
		var path := _new_path()
		for frame in range(rate * 3):
			path.advance(1.0 / rate)
		states.append(path.report())
		_check(path.ingestion_count == 1 and not path.food_visible and absf(path.growth - 48.0) < EPSILON,
			"contact and growth complete at %d Hz" % rate)
	for state in states:
		for key in ["travel", "growth", "tail_distance", "front_distance", "body_length", "ingestion_time", "digestion_distance"]:
			_check(absf(float(state[key]) - float(states[0][key])) < EPSILON,
				"the shared state is independent of frame rate · " + key)
	var jumped := _new_path()
	jumped.advance(3.0)
	for key in ["travel", "growth", "tail_distance", "front_distance", "ingestion_time", "digestion_distance"]:
		_check(absf(float(jumped.report()[key]) - float(states[0][key])) < EPSILON,
			"a time jump crosses the accepted meal once · " + key)
	jumped.advance(jumped.duration + 10.0)
	_check(jumped.finished and jumped.ingestion_count == 1 and jumped.growth == 48.0
		and jumped.digestion_distance() >= 0.0, "a large step retains the food at the stopped final pose")
