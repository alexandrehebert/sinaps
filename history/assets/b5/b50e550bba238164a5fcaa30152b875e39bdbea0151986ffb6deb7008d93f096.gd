extends RefCounted
## Shared ordered rail, consumption events and movement clock for the directional rig.
## This presentation fixture accepts scripted meals; gameplay must supply accepted events.

const CELL_SIZE := 48.0
const CORNER_RADIUS := 20.0
const QUARTER_CIRCLE_HANDLE := 0.55228475
const GROWTH_DISTANCE := CELL_SIZE
const SWALLOW_DELAY := 0.24
const BULGE_HALF_LENGTH := 19.0
const BULGE_AMOUNT := 0.16
const MAX_BULGE_AMOUNT := 0.25
const FINAL_HOLD_SECONDS := 2.0

var curve := Curve2D.new()
var issues := PackedStringArray()
var cells: Array[Vector2i] = []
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
	curve = _build_route(route_cells)
	route_length = curve.get_baked_length()
	initial_length = clampf(initial_body_length, 0.0, route_length)
	if initial_body_length <= 0.0 or initial_body_length > route_length:
		issues.append("Initial body length must fit the route and be greater than zero.")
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
		if rail < initial_length or rail > route_length or contact < initial_length or contact > route_length:
			issues.append("Food must have its rail occurrence and contact on the forward route: %s" % str(food.get("id", index)))
			continue
		food["id"] = str(food.get("id", "food-%d" % index))
		# An index is retained even when IDs or board cells repeat.
		food["event_id"] = "%d:%s" % [index, food["id"]]
		food["rail_distance"] = rail
		food["contact_distance"] = contact
		food["position"] = sample_rail(rail)["position"]
		_scheduled_foods.append(food)
	_scheduled_foods.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["contact_distance"] < b["contact_distance"])
	var growth_end := initial_length
	for food: Dictionary in _scheduled_foods:
		food["growth_start"] = maxf(food["contact_distance"], growth_end)
		growth_end = food["growth_start"] + GROWTH_DISTANCE
	reset()


func _build_route(route_cells: Array[Vector2i]) -> Curve2D:
	var result := Curve2D.new()
	result.bake_interval = 0.5
	if route_cells.size() < 2:
		issues.append("The route requires at least two cell centers.")
		return result
	var centers: Array[Vector2] = []
	for cell: Vector2i in route_cells:
		var point := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE
		if not centers.is_empty():
			var difference := point - centers[-1]
			if difference == Vector2.ZERO:
				issues.append("Consecutive route cells must differ.")
				return result
			if difference.x != 0.0 and difference.y != 0.0:
				issues.append("Route waypoints must be cardinally connected.")
				return result
		centers.append(point)
	result.add_point(centers[0])
	for index in range(1, centers.size() - 1):
		var corner := centers[index]
		var incoming := (corner - centers[index - 1]).normalized()
		var outgoing := (centers[index + 1] - corner).normalized()
		if incoming.dot(outgoing) < -0.5:
			issues.append("Immediate reversals need a separate transit path.")
			return Curve2D.new()
		if incoming.dot(outgoing) > 0.5:
			continue
		result.add_point(corner - incoming * CORNER_RADIUS, Vector2.ZERO, incoming * CORNER_RADIUS * QUARTER_CIRCLE_HANDLE)
		result.add_point(corner + outgoing * CORNER_RADIUS, -outgoing * CORNER_RADIUS * QUARTER_CIRCLE_HANDLE)
	result.add_point(centers[-1])
	return result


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
		var accepted: bool = front_distance + 0.000001 >= float(food["contact_distance"])
		food["visible"] = not accepted
		food["accepted"] = accepted
		foods.append(food)
		if not accepted:
			continue
		var accepted_at: float = (float(food["contact_distance"]) - initial_length) / speed
		growth += clampf(front_distance - float(food["growth_start"]), 0.0, GROWTH_DISTANCE)
		events.append({
			"id": food["event_id"], "food_id": food["id"],
			"rail_distance": food["rail_distance"], "position": food["position"],
			"contact_distance": food["contact_distance"], "time": accepted_at,
			"growth_start": food["growth_start"],
		})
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
	var bounded := clampf(distance, 0.0, curve.get_baked_length())
	var transform := Transform2D.IDENTITY
	if curve.point_count > 1:
		transform = curve.sample_baked_with_rotation(bounded, true)
	var tangent := transform.x.normalized()
	return {"position": transform.origin, "tangent": tangent, "normal": tangent.orthogonal() * -1.0, "rail_distance": bounded}


func active_bulges() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in events:
		if elapsed - float(event["time"]) >= SWALLOW_DELAY and tail_distance <= float(event["rail_distance"]) + BULGE_HALF_LENGTH * 2.0:
			result.append(event.duplicate(true))
	return result


func report() -> Dictionary:
	return {
		"elapsed": elapsed, "travel": travel, "growth": growth,
		"body_length": body_length, "front_distance": front_distance,
		"tail_distance": tail_distance, "ingestion_count": ingestion_count,
		"events": events.duplicate(true), "foods": foods.duplicate(true),
		"playing": playing, "finished": finished,
	}
