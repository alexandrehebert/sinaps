extends RefCounted
## Distance-based test rail. This is presentation, not the Snake simulation.

var points := PackedVector2Array()
var distances := PackedFloat32Array()
var length := 0.0


func _init() -> void:
	# Cell-center rectangle, 48px grid, with controlled 90-degree corners.
	var left := 120.0
	var right := 456.0
	var top := 168.0
	var bottom := 456.0
	var radius := 18.0
	points.append(Vector2(left + radius, top))
	_line(Vector2(right - radius, top))
	_arc(Vector2(right - radius, top + radius), -PI / 2, 0, radius)
	_line(Vector2(right, bottom - radius))
	_arc(Vector2(right - radius, bottom - radius), 0, PI / 2, radius)
	_line(Vector2(left + radius, bottom))
	_arc(Vector2(left + radius, bottom - radius), PI / 2, PI, radius)
	_line(Vector2(left, top + radius))
	_arc(Vector2(left + radius, top + radius), PI, PI * 1.5, radius)
	distances.append(0)
	for index in range(1, points.size()):
		length += points[index].distance_to(points[index - 1])
		distances.append(length)


func _line(destination: Vector2) -> void:
	var start := points[-1]
	var steps := maxi(1, ceili(start.distance_to(destination) / 2))
	for index in range(1, steps + 1):
		points.append(start.lerp(destination, float(index) / steps))


func _arc(pivot: Vector2, start: float, end: float, radius: float) -> void:
	for index in range(1, 25):
		var angle := lerpf(start, end, float(index) / 24)
		points.append(pivot + Vector2(cos(angle), sin(angle)) * radius)


func sample(distance: float) -> Dictionary:
	var target := fposmod(distance, length)
	var low := 0
	var high := distances.size() - 1
	while high - low > 1:
		var middle := (low + high) / 2
		if distances[middle] <= target:
			low = middle
		else:
			high = middle
	var span := maxf(0.0001, distances[high] - distances[low])
	var fraction := (target - distances[low]) / span
	var previous_index := low - 1 if low > 0 else points.size() - 2
	var next_index := high + 1 if high < points.size() - 1 else 1
	var first_tangent := (points[mini(low + 1, points.size() - 1)] - points[previous_index]).normalized()
	var second_tangent := (points[next_index] - points[maxi(0, high - 1)]).normalized()
	var tangent := first_tangent.lerp(second_tangent, fraction).normalized()
	return {"position": points[low].lerp(points[high], fraction), "tangent": tangent, "normal": Vector2(-tangent.y, tangent.x)}


func body_samples(front: float, body_length: float, socket: Vector2, heading: Vector2, time: float, bulge_back: float, tail_joint: float, wave := true) -> Dictionary:
	var result := PackedVector2Array()
	var normals := PackedVector2Array()
	var offsets := PackedFloat32Array()
	var widths := PackedFloat32Array()
	var blend_length := 45.0
	var blend_start := sample(front - blend_length)
	var steps := ceili(body_length / 2)
	for index in range(steps + 1):
		var along := body_length * float(index) / steps
		var remaining := body_length - along
		var sampled := sample(front - remaining)
		var position: Vector2 = sampled["position"]
		if remaining <= blend_length:
			# A Hermite bridge preserves both endpoint position AND tangent.
			var t := 1.0 - remaining / blend_length
			var t2 := t * t
			var t3 := t2 * t
			position = (2 * t3 - 3 * t2 + 1) * blend_start["position"] + (t3 - 2 * t2 + t) * blend_start["tangent"] * blend_length + (-2 * t3 + 3 * t2) * socket + (t3 - t2) * heading * blend_length
		if wave:
			var envelope := clampf(along / 36, 0, 1) * smoothstep(blend_length, 80, remaining)
			position += sampled["normal"] * sin(along / 46 - time * 2.4) * 0.85 * envelope
		result.append(position)
		offsets.append(along)
		var width := 1.0
		if bulge_back >= 0:
			var amplitude := 0.16 * exp(-pow((remaining - bulge_back) / 19, 2))
			# Taper the digestion expansion as it reaches the painted tail tip.
			width += amplitude * clampf(along / maxf(1, tail_joint), 0, 1)
		widths.append(width)
	# Stable endpoint tangent matches the shared body/head socket exactly.
	result[-1] = socket
	for index in result.size():
		var tangent := heading if index == result.size() - 1 else (result[mini(result.size() - 1, index + 1)] - result[maxi(0, index - 1)]).normalized()
		normals.append(Vector2(-tangent.y, tangent.x))
	return {"points": result, "normals": normals, "along": offsets, "width_scale": widths, "length": body_length}
