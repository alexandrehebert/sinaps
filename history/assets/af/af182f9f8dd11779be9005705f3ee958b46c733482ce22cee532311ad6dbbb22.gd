extends RefCounted
## Shared clock and path for the approved East-master presentation study.

const ComparisonPose := preload("res://presentation/arena_comparison_pose.gd")
const TRAVEL_SPEED := 72.0
const GROWTH_DISTANCE := StudyRoute.CELL_SIZE
const POST_GROWTH_DISTANCE := StudyRoute.CELL_SIZE * 2.0
const DIGESTION_SPEED := 66.0
const SWALLOW_DELAY := 0.24
const BULGE_HALF_LENGTH := 19.0
const BULGE_AMOUNT := 0.16
const FINAL_HOLD_SECONDS := 0.5
const StudyRoute := preload("res://presentation/motion/grid_study_route.gd")
const CELL_SIZE := StudyRoute.CELL_SIZE
const CORNER_RADIUS := StudyRoute.CORNER_RADIUS
const ROUTE_CELLS := StudyRoute.ROUTE_CELLS

var curve := Curve2D.new()
var initial_length := 0.0
var maximum_travel := 0.0
var contact_travel := 0.0
var speed := 0.0
var duration := 0.0
var elapsed := 0.0
var travel := 0.0
var growth := 0.0
var body_length := 0.0
var tail_distance := 0.0
var front_distance := 0.0
var ingestion_count := 0
var ingestion_time := -1.0
var food_visible := true
var playing := true
var finished := false


func configure(splice: Vector2, contact := 26.0, requested_travel := 72.0) -> void:
	contact_travel = maxf(0.0, contact)
	# Include two full steps after growth so the tail visibly resumes following.
	maximum_travel = maxf(requested_travel, contact_travel + GROWTH_DISTANCE + POST_GROWTH_DISTANCE)
	curve = grid_route(splice)
	initial_length = curve.get_baked_length()
	curve.add_point(splice + Vector2.RIGHT * maximum_travel)
	speed = TRAVEL_SPEED
	# Keep the final pose visible until the swallow has passed the tapered tail.
	duration = maxf(maximum_travel / speed, contact_travel / speed + SWALLOW_DELAY + (initial_length + GROWTH_DISTANCE + BULGE_HALF_LENGTH * 2.0) / DIGESTION_SPEED) + FINAL_HOLD_SECONDS
	reset()


static func grid_route(splice: Vector2) -> Curve2D:
	return StudyRoute.build(splice)


func reset() -> void:
	elapsed = 0.0
	travel = 0.0
	growth = 0.0
	body_length = initial_length
	tail_distance = 0.0
	front_distance = initial_length
	ingestion_count = 0
	ingestion_time = -1.0
	food_visible = true
	playing = true
	finished = false


func set_paused(paused: bool) -> void:
	playing = not paused


func advance(delta: float) -> void:
	if not playing or finished or initial_length <= 0.0 or delta <= 0.0:
		return
	elapsed = minf(duration, elapsed + delta)
	travel = minf(maximum_travel, speed * elapsed)
	if ingestion_count == 0 and travel >= contact_travel:
		ingestion_count = 1
		ingestion_time = contact_travel / speed
		food_visible = false
	growth = minf(GROWTH_DISTANCE, maxf(0.0, travel - contact_travel)) if ingestion_count > 0 else 0.0
	body_length = initial_length + growth
	tail_distance = travel - growth
	front_distance = initial_length + travel
	finished = elapsed >= duration


func digestion_distance() -> float:
	if ingestion_time < 0.0:
		return -1.0
	var age := elapsed - ingestion_time - SWALLOW_DELAY
	if age < 0.0:
		return -1.0
	# Follow body material from the neck at swallowing time. Measuring only from
	# the moving head lets growth drag the bulge forward when head speed is higher.
	var swallow_length := initial_length + minf(GROWTH_DISTANCE, SWALLOW_DELAY * speed)
	var distance := body_length - swallow_length + age * DIGESTION_SPEED
	return distance if distance <= body_length + BULGE_HALF_LENGTH * 2.0 else -1.0


func sample(distance_from_tail: float) -> Dictionary:
	var along := clampf(distance_from_tail, 0.0, body_length)
	var point := sample_rail(tail_distance + along)
	var width := 1.0
	var bulge := digestion_distance()
	if bulge >= 0.0:
		var remaining := body_length - along
		var spread := exp(-pow((remaining - bulge) / BULGE_HALF_LENGTH, 2.0))
		var envelope := smoothstep(0.0, ComparisonPose.TAIL_LENGTH, along) * smoothstep(0.0, 18.0, remaining)
		width += BULGE_AMOUNT * spread * envelope
	point["distance"] = along
	point["material_distance"] = tail_distance + along
	point["width_scale"] = width
	return point


func sample_rail(distance: float) -> Dictionary:
	var bounded := clampf(distance, 0.0, curve.get_baked_length())
	var transform := curve.sample_baked_with_rotation(bounded, true)
	var tangent := transform.x.normalized()
	if bounded >= initial_length:
		tangent = Vector2.RIGHT
	return {
		"position": transform.origin,
		"tangent": tangent,
		"normal": tangent.orthogonal() * -1,
		"rail_distance": bounded,
	}


func report() -> Dictionary:
	return {
		"elapsed": elapsed,
		"travel": travel,
		"growth": growth,
		"body_length": body_length,
		"tail_distance": tail_distance,
		"front_distance": front_distance,
		"ingestion_count": ingestion_count,
		"ingestion_time": ingestion_time,
		"food_visible": food_visible,
		"digestion_distance": digestion_distance(),
		"playing": playing,
		"finished": finished,
	}
