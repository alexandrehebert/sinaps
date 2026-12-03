extends RefCounted
## Head-led presentation rail. The front reference is the skull center, not a
## posterior neck socket. Geometry is analytic; Curve2D is only a visible guide.
## Every 90-degree turn begins/ends at the turning cell's border midpoints.

const CELL_SIZE := 48.0
const CORNER_RADIUS := CELL_SIZE * 0.5
const GROWTH_DISTANCE := CELL_SIZE
const SWALLOW_DELAY := 0.24
const BULGE_HALF_LENGTH := 19.0
const BULGE_AMOUNT := 0.16
const MAX_BULGE_AMOUNT := 0.25
const FINAL_HOLD_SECONDS := 2.0
const EPSILON := 0.00001

var curve := Curve2D.new()
var issues := PackedStringArray()
var cells: Array[Vector2i] = []
var segments: Array[Dictionary] = []
var turns: Array[Dictionary] = []
var foods: Array[Dictionary] = []
var events: Array[Dictionary] = []
var initial_length := 0.0
var route_length := 0.0
var maximum_travel := 0.0
var speed := 72.0
var duration := 0.0
var elapsed := 0.0
var travel := 0.0
var growth := 0.0
var body_length := 0.0
var front_distance := 0.0
var tail_distance := 0.0
var ingestion_count := 0
var playing := true
var finished := false
var _scheduled_foods: Array[Dictionary] = []


func configure(route_cells: Array[Vector2i], initial_body_length: float = 144.0, travel_speed: float = 72.0, meals: Array[Dictionary] = []) -> void:
	issues.clear()
	cells.assign(route_cells)
	_build_route()
	initial_length = clampf(initial_body_length, 0.0, route_length)
	if initial_body_length <= 0.0 or initial_body_length > route_length + EPSILON:
		issues.append("Initial tail-to-skull-center length must fit the route and be greater than zero.")
	if travel_speed <= 0.0:
		issues.append("Travel speed must be greater than zero.")
	speed = maxf(0.001, travel_speed)
	maximum_travel = maxf(0.0, route_length - initial_length)
	duration = maximum_travel / speed + FINAL_HOLD_SECONDS
	_scheduled_foods.clear()
	for index in meals.size():
		var food: Dictionary = meals[index].duplicate(true)
		var rail: float = food.get("rail_distance", -1.0)
		var contact: float = food.get("contact_distance", rail - 24.0)
		if rail < initial_length - EPSILON or rail > route_length + EPSILON or contact < initial_length - EPSILON or contact > route_length + EPSILON:
			issues.append("Scripted food/contact must be on the forward route: %s" % str(food.get("id", index)))
			continue
		food["id"] = str(food.get("id", "food-%d" % index))
		food["event_id"] = "%d:%s" % [index, food["id"]]
		food["rail_distance"] = rail
		food["contact_distance"] = contact
		food["position"] = sample_rail(rail)["position"]
		_scheduled_foods.append(food)
	_scheduled_foods.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["contact_distance"] < b["contact_distance"])
	var growth_end := initial_length
	for food: Dictionary in _scheduled_foods:
		food["growth_start"] = maxf(float(food["contact_distance"]), growth_end)
		growth_end = float(food["growth_start"]) + GROWTH_DISTANCE
	reset()


func _build_route() -> void:
	segments.clear()
	turns.clear()
	route_length = 0.0
	curve = Curve2D.new()
	curve.bake_interval = 0.5
	if cells.size() < 2:
		issues.append("The route requires at least two cell centers.")
		return
	var centers: Array[Vector2] = []
	for cell: Vector2i in cells:
		var point := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE
		if not centers.is_empty():
			var difference := point - centers[-1]
			if difference == Vector2.ZERO or (difference.x != 0.0 and difference.y != 0.0):
				issues.append("Consecutive waypoints must be distinct and cardinally connected.")
				return
		centers.append(point)
	# Validate before appending geometry, so invalid routes never expose half a rail.
	for index in range(1, centers.size() - 1):
		var incoming := (centers[index] - centers[index - 1]).normalized()
		var outgoing := (centers[index + 1] - centers[index]).normalized()
		if incoming.dot(outgoing) < -0.5:
			issues.append("Immediate reversals are rejected; use two legal turns in distinct cells.")
			return
	var cursor: Vector2 = centers[0]
	for index in range(1, centers.size() - 1):
		var corner: Vector2 = centers[index]
		var incoming := (corner - centers[index - 1]).normalized()
		var outgoing := (centers[index + 1] - corner).normalized()
		if incoming.dot(outgoing) > 0.5:
			continue
		var entry := corner - incoming * CORNER_RADIUS
		var exit := corner + outgoing * CORNER_RADIUS
		_add_line(cursor, entry)
		var entry_distance := route_length
		var center := entry + outgoing * CORNER_RADIUS
		var turn_sign := signf(incoming.cross(outgoing))
		var length := CORNER_RADIUS * PI * 0.5
		segments.append({"kind": "arc", "start": entry, "end": exit,
			"start_distance": route_length, "end_distance": route_length + length,
			"length": length, "center": center, "radius": CORNER_RADIUS,
			"incoming": incoming, "outgoing": outgoing, "turn_sign": turn_sign,
			"start_angle": (entry - center).angle()})
		route_length += length
		turns.append({"cell": cells[index], "entry": entry, "exit": exit,
			"incoming": incoming, "outgoing": outgoing,
			"entry_distance": entry_distance, "exit_distance": route_length,
			"center": center, "radius": CORNER_RADIUS, "turn_sign": turn_sign})
		cursor = exit
	_add_line(cursor, centers[-1])
	# The guide approximates arcs in short straight pieces. Runtime samples the
	# analytic segments above, never this curve's baked interpolation or length.
	var guide_steps := maxi(1, ceili(route_length / 1.5))
	for index in guide_steps + 1:
		curve.add_point(sample_rail(route_length * float(index) / float(guide_steps))["position"])


func _add_line(start: Vector2, end: Vector2) -> void:
	var length := start.distance_to(end)
	if length <= EPSILON:
		return
	segments.append({"kind": "line", "start": start, "end": end,
		"start_distance": route_length, "end_distance": route_length + length,
		"length": length, "tangent": (end - start) / length})
	route_length += length


func reset() -> void:
	elapsed = 0.0
	playing = true
	_rebuild_state()


func set_paused(paused: bool) -> void:
	playing = not paused


func advance(delta: float) -> void:
	if not playing or finished or not issues.is_empty() or delta <= 0.0:
		return
	elapsed = minf(duration, elapsed + delta)
	_rebuild_state()


func seek(time: float) -> void:
	elapsed = clampf(time, 0.0, duration)
	_rebuild_state()


func _rebuild_state() -> void:
	travel = minf(maximum_travel, elapsed * speed)
	front_distance = initial_length + travel
	growth = 0.0
	foods.clear()
	events.clear()
	for scheduled: Dictionary in _scheduled_foods:
		var food := scheduled.duplicate(true)
		var accepted: bool = front_distance + EPSILON >= float(food["contact_distance"])
		food["visible"] = not accepted
		food["accepted"] = accepted
		foods.append(food)
		if not accepted:
			continue
		var accepted_at: float = (float(food["contact_distance"]) - initial_length) / speed
		growth += clampf(front_distance - float(food["growth_start"]), 0.0, GROWTH_DISTANCE)
		events.append({"id": food["event_id"], "food_id": food["id"],
			"rail_distance": food["rail_distance"], "position": food["position"],
			"contact_distance": food["contact_distance"], "time": accepted_at,
			"growth_start": food["growth_start"]})
	body_length = initial_length + growth
	tail_distance = front_distance - body_length
	ingestion_count = events.size()
	finished = elapsed >= duration


func sample(distance_from_tail: float) -> Dictionary:
	var along := clampf(distance_from_tail, 0.0, body_length)
	var rail_distance := tail_distance + along
	var state := sample_rail(rail_distance)
	var amount := 0.0
	for event: Dictionary in events:
		var anchor: float = event["rail_distance"]
		if elapsed - float(event["time"]) < SWALLOW_DELAY or tail_distance > anchor + BULGE_HALF_LENGTH * 2.0:
			continue
		var envelope := smoothstep(0.0, 48.0, along) * smoothstep(0.0, 18.0, body_length - along)
		amount += BULGE_AMOUNT * exp(-pow((rail_distance - anchor) / BULGE_HALF_LENGTH, 2.0)) * envelope
	state["distance"] = along
	state["material_distance"] = rail_distance
	state["width_scale"] = 1.0 + minf(MAX_BULGE_AMOUNT, amount)
	return state


func sample_rail(distance: float) -> Dictionary:
	var bounded := clampf(distance, 0.0, route_length)
	if segments.is_empty():
		return {"position": Vector2.ZERO, "tangent": Vector2.RIGHT,
			"normal": Vector2.DOWN, "rail_distance": bounded}
	var selected: Dictionary = segments[-1]
	for segment: Dictionary in segments:
		if bounded <= float(segment["end_distance"]) + EPSILON:
			selected = segment
			break
	var local := clampf(bounded - float(selected["start_distance"]), 0.0, float(selected["length"]))
	var position: Vector2
	var tangent: Vector2
	if selected["kind"] == "line":
		tangent = selected["tangent"]
		position = Vector2(selected["start"]) + tangent * local
	else:
		var radians := local / CORNER_RADIUS
		var turn_sign: float = selected["turn_sign"]
		tangent = Vector2(selected["incoming"]).rotated(turn_sign * radians)
		var angle := float(selected["start_angle"]) + turn_sign * radians
		position = Vector2(selected["center"]) + Vector2.from_angle(angle) * CORNER_RADIUS
		if local <= EPSILON:
			position = selected["start"]
			tangent = selected["incoming"]
		elif float(selected["length"]) - local <= EPSILON:
			position = selected["end"]
			tangent = selected["outgoing"]
	return {"position": position, "tangent": tangent,
		"normal": Vector2(-tangent.y, tangent.x), "rail_distance": bounded}


func active_bulges() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in events:
		if elapsed - float(event["time"]) >= SWALLOW_DELAY and tail_distance <= float(event["rail_distance"]) + BULGE_HALF_LENGTH * 2.0:
			result.append(event.duplicate(true))
	return result


func report() -> Dictionary:
	return {"elapsed": elapsed, "travel": travel, "growth": growth,
		"body_length": body_length, "front_distance": front_distance,
		"tail_distance": tail_distance, "ingestion_count": ingestion_count,
		"events": events.duplicate(true), "foods": foods.duplicate(true),
		"playing": playing, "finished": finished,
		"head_reference": "skull_center", "corner_radius": CORNER_RADIUS,
		"route_length": route_length, "turns": turns.duplicate(true)}
