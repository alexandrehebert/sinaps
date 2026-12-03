extends SceneTree
## Independent silhouette and differential regressions for the shoulder join.

const Rig := preload("res://presentation/snake_rig.gd")
const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Routes := preload("res://presentation/motion/snake_review_routes.gd")
var failures := PackedStringArray()
var covered_samples := 0
var inspected_poses := 0
var normal_samples := 0
var endpoint_samples := 0
var visible_fold_samples := 0
var geometric_fold_samples := 0
var fold_reports: Array[Dictionary] = []
var context: Dictionary = {}
var worst_fold: Dictionary = {}
var smallest_fold_radius := INF
var smallest_bend_scale := 1.0
var smallest_exposed_bend_scale := 1.0
var bend_report: Dictionary = {}
var largest_width_step := 0.0
var width_step_report: Dictionary = {}
var largest_normal_error := 0.0
var largest_endpoint_error := 0.0
var largest_authored_error := 0.0
var projected_frame_diagnostic := false
var continuity_pairs := 0
var largest_position_step := 0.0
var largest_temporal_width_step := 0.0
var largest_covered_width_step := 0.0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _run() -> void:
	projected_frame_diagnostic = OS.get_cmdline_user_args().has("--projected-frame-diagnostic")
	if projected_frame_diagnostic:
		print("DIAGNOSTIC projected-frame candidate: centerline/width-normal disagreement is reported, not treated as a Frenet-frame contract")
	var motion := Motion.new()
	motion.configure(Routes.cells(0))
	var rig := Rig.new()
	root.add_child(rig)
	rig.configure(motion)
	_check(rig.issues.is_empty(), "shoulder regression loads registered artwork")
	if rig.issues.is_empty():
		_check_art_coverage(motion, rig)
		_check_motion_geometry(motion, rig)
	rig.queue_free()
	print("Shoulder measurements · %d opaque head/neck coverage samples, %d poses, %d actual width-normal samples; max normal/end tangent errors %.5f/%.5f degrees, authored-transform error %.6f px, %d folded visible-width triangles" % [covered_samples, inspected_poses, normal_samples, largest_normal_error, largest_endpoint_error, largest_authored_error, visible_fold_samples])
	print("Geometric folds before skull occlusion: %d; sample states: %s" % [geometric_fold_samples, JSON.stringify(fold_reports)])
	print("Tightest exposed fold: %s" % JSON.stringify(worst_fold))
	print("Minimum bend scales · all %.4f, exposed-center %.4f; narrowest state %s" % [smallest_bend_scale, smallest_exposed_bend_scale, JSON.stringify(bend_report)])
	print("Largest exposed neck-start width step %.5f · %s" % [largest_width_step, JSON.stringify(width_step_report)])
	print("Temporal continuity · %d boundary/crossover pairs; max nominal neck point/exposed width steps %.6f px / %.6f; covered-end width change %.6f" % [continuity_pairs, largest_position_step, largest_temporal_width_step, largest_covered_width_step])
	if failures.is_empty():
		print("PASS neck shoulder · full-width skull coverage, unchanged head direction timing and authored paintings, derivative-aligned width sections, matched endpoint tangents and no visible-width foldovers")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_art_coverage(motion: RefCounted, rig: Node2D) -> void:
	_check(rig.views.size() == 32, "the full authored turnaround has shoulder coverage")
	for entry: Dictionary in rig.views:
		var angle: float = entry["angle"]
		var axis := Vector2.from_angle(angle)
		var normal := Vector2(-axis.y, axis.x)
		var socket := Rig.point(entry["socket"])
		_check(entry.has("authored_socket"), "calibrated socket preserves the original source landmark")
		# Check the actual source alpha, independently of the calibration report.
		# A 28 px opaque interior is within the 30 px rendered body envelope;
		# sampling the old right-up sockets fails by more than ten pixels.
		for field in ["closed_texture", "open_texture"]:
			var image: Image = entry[field].get_image()
			for sample in 57:
				var across := float(sample) * 0.5 - 14.0
				var point := Vector2i((socket + normal * across).floor())
				_check(Rect2i(Vector2i.ZERO, image.get_size()).has_point(point) and image.get_pixelv(point).a >= 0.85,
					"the full-width neck seats inside opaque skull paint · " + str(entry["id"]))
				covered_samples += 1
		# The shoulder calibration must not change the authored painting or turn
		# the head earlier. At an authored heading, its source transform is identity.
		var center := Vector2(330, 318)
		var curve := Curve2D.new()
		curve.bake_interval = 0.5
		curve.add_point(center - axis * motion.initial_length)
		curve.add_point(center + axis * 100.0)
		motion.curve = curve
		motion.seek(0.0)
		rig.refresh()
		var anchor := Rig.point(entry["anchor"])
		for source in [Rig.point(entry["authored_socket"]), Rig.point(entry["mouth"]), socket, anchor]:
			var actual: Vector2 = rig.map_head_point(source, entry)
			var expected: Vector2 = rig.head_position + source - anchor
			var error := actual.distance_to(expected)
			largest_authored_error = maxf(largest_authored_error, error)
			_check(error < 0.002, "calibrated shoulder leaves the authored skull pixels at their original positions")


func _check_motion_geometry(motion: RefCounted, rig: Node2D) -> void:
	for count in [1, 2, 3, 6]:
		for route in 3:
			motion.configure(Routes.cells(route), float(count) * 48.0)
			for step in 101:
				motion.seek(motion.duration * float(step) / 100.0)
				rig.refresh()
				context = {"length": count, "route": route, "seconds": motion.elapsed}
				_check_heading(motion, rig)
				_check_sections(rig)
				_check_endpoints(motion, rig)
				inspected_poses += 1
			_check_boundaries(motion, rig)
	_check_growth_crossover(motion, rig)


func _key_at_time(motion: RefCounted, rig: Node2D, time: float) -> String:
	motion.seek(time)
	var front: Dictionary = motion.sample(motion.body_length)
	var lead: float = maxf(0.0, Rig.SKULL_JOIN + 12.0 - motion.initial_length)
	var head: Vector2 = Vector2(front["position"]) + Vector2(front["tangent"]) * lead
	var seat: Vector2 = motion.sample(motion.body_length + lead - Rig.HEAD_SEAT)["position"]
	return str(rig.face_view_at((head - seat).angle())["id"])


func _check_boundaries(motion: RefCounted, rig: Node2D) -> void:
	var last := _key_at_time(motion, rig, 0.0)
	var duration: float = motion.maximum_travel / motion.speed
	for step in range(1, ceili(duration / 0.01) + 1):
		var time := minf(duration, float(step) * 0.01)
		var key := _key_at_time(motion, rig, time)
		if key == last:
			continue
		var low := maxf(0.0, time - 0.01)
		var high := time
		for search in 18:
			var mid := (low + high) * 0.5
			if _key_at_time(motion, rig, mid) == last:
				low = mid
			else:
				high = mid
		_check_time_pair(motion, rig, (low + high) * 0.5)
		last = key


func _check_time_pair(motion: RefCounted, rig: Node2D, time: float) -> void:
	motion.seek(time - 0.00002)
	rig.refresh()
	var start: float = rig.neck_curve_start
	var end: float = rig.head_distance + rig.skull_socket.x
	var samples: Array[Dictionary] = []
	for index in 17:
		var along := lerpf(start, end, float(index) / 16.0)
		var state: Dictionary = rig._neck_path(along)
		samples.append({"along": along, "position": state["position"], "width": state["width_scale"], "covered_end": along >= end - 0.02})
	motion.seek(time + 0.00002)
	rig.refresh()
	for sample in samples:
		var state: Dictionary = rig._neck_path(sample["along"])
		var position_step := Vector2(sample["position"]).distance_to(state["position"])
		var width_step := absf(float(sample["width"]) - float(state["width_scale"]))
		largest_position_step = maxf(largest_position_step, position_step)
		if sample["covered_end"]:
			# The straight overlap resets its section beneath the fully painted
			# skull. Its width jump is hidden by the head-linked alpha tuck.
			largest_covered_width_step = maxf(largest_covered_width_step, width_step)
		else:
			largest_temporal_width_step = maxf(largest_temporal_width_step, width_step)
		_check(position_step < 0.02 and (sample["covered_end"] or width_step < 0.005), "exposed neck geometry cannot pop when authored frames or the growth clamp change")
	continuity_pairs += 1


func _check_growth_crossover(motion: RefCounted, rig: Node2D) -> void:
	var meals: Array[Dictionary] = [{"id": "growth-join", "rail_distance": 144.0, "contact_distance": 120.0}]
	for route in 3:
		motion.configure(Routes.cells(route), 48.0, 72.0, meals)
		rig.refresh()
		var initial_head_distance: float = rig.head_distance
		var crossover_growth: float = rig.tail_join + Rig.NECK_START - initial_head_distance
		var time: float = (120.0 - motion.initial_length + crossover_growth) / motion.speed
		_check_time_pair(motion, rig, time)


func _check_heading(motion: RefCounted, rig: Node2D) -> void:
	var front: Dictionary = motion.sample(motion.body_length)
	var lead: float = maxf(0.0, Rig.SKULL_JOIN + 12.0 - motion.initial_length)
	var head: Vector2 = Vector2(front["position"]) + Vector2(front["tangent"]) * lead
	var seat: Vector2 = motion.sample(motion.body_length + lead - Rig.HEAD_SEAT)["position"]
	var expected := (head - seat).normalized()
	_check(Vector2(rig.heading).distance_to(expected) < 0.0001 and Vector2(rig.head_position).distance_to(head) < 0.0001,
		"shoulder fitting does not alter the original head direction timing or position")


func _check_sections(rig: Node2D) -> void:
	var arrays: Array = rig.body_strip.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var start: float = rig.neck_curve_start
	var end: float = rig.neck_tip_distance
	var body_index := 0
	var previous: Dictionary = {}
	var skin: Image = rig.body_texture.get_image()
	var entry: Dictionary = rig.art[rig.view_key]
	var head: Image = entry["open_texture" if rig.jaw_open else "closed_texture"].get_image()
	var to_world: Transform2D = Transform2D(rig.heading.angle(), rig.head_position) * rig._head_paint_transform(entry)
	var to_source := to_world.affine_inverse()
	var authored_world := to_world * Rig.point(entry["authored_socket"])
	for section: Dictionary in rig.sections:
		var along: float = section["along"]
		if along < rig.tail_join or along > end:
			continue
		var first := Vector2(vertices[body_index * 2].x, vertices[body_index * 2].y)
		var second := Vector2(vertices[body_index * 2 + 1].x, vertices[body_index * 2 + 1].y)
		_check(absf(uvs[body_index * 2].x * Rig.EastArt.BODY_WIDTH + rig.tail_join - along) < 0.0001 and uvs[body_index * 2].y == 0.0 and uvs[body_index * 2 + 1].y == 1.0,
			"shoulder geometry preserves the body material phase and transverse texture coordinates")
		body_index += 1
		if along < start:
			continue
		var before: Vector2 = rig._neck_path(along - 0.025)["position"]
		var after: Vector2 = rig._neck_path(along + 0.025)["position"]
		var measured := (after - before).normalized()
		var width_axis := (second - first).normalized()
		var error := rad_to_deg(asin(clampf(absf(width_axis.dot(measured)), 0.0, 1.0)))
		largest_normal_error = maxf(largest_normal_error, error)
		_check(measured.is_finite() and measured.length() > 0.99 and (projected_frame_diagnostic or error < 1.0),
			"actual rendered neck width is perpendicular to its measured centerline")
		normal_samples += 1
		# Inspect the opaque interior width rather than the transparent outer
		# rows of the 56 px source canvas. Reversing a triangle here folds skin.
		var center := first.lerp(second, 30.0 / 56.0)
		var bend_scale := float(section.get("bend_scale", 1.0))
		smallest_bend_scale = minf(smallest_bend_scale, bend_scale)
		var source_center := Vector2i((to_source * center).floor())
		var head_covered := Rect2i(Vector2i.ZERO, head.get_size()).has_point(source_center) and head.get_pixelv(source_center).a > 0.5
		if (center - authored_world).dot(rig.heading) < -4.0 and not head_covered and bend_scale < smallest_exposed_bend_scale:
			smallest_exposed_bend_scale = bend_scale
			bend_report = context.duplicate()
			bend_report.merge({"along": along, "curvature": section.get("curvature", 0.0), "scale": bend_scale})
		var column := floori(fposmod(along - rig.tail_join + 16.0, float(skin.get_width())))
		var first_opaque := 56
		var last_opaque := -1
		for row in 56:
			if skin.get_pixel(column, row).a > 0.9:
				first_opaque = mini(first_opaque, row)
				last_opaque = maxi(last_opaque, row)
		var low := first.lerp(second, float(first_opaque) / 56.0)
		var high := first.lerp(second, float(last_opaque + 1) / 56.0)
		if not previous.is_empty() and center.distance_to(previous["center"]) > 0.001:
			var a: Vector2 = previous["low"]
			var b: Vector2 = previous["high"]
			var triangle_a := (b - a).cross(low - a)
			var triangle_b := (high - b).cross(low - b)
			if triangle_a > 0.01 or triangle_b > 0.01:
				geometric_fold_samples += 1
				var exposed := false
				if triangle_a > 0.01:
					exposed = _exposed_triangle([a, b, low], head, to_source, authored_world, rig.heading)
				if triangle_b > 0.01:
					exposed = exposed or _exposed_triangle([b, high, low], head, to_source, authored_world, rig.heading)
				visible_fold_samples += int(exposed)
				var turn_angle := absf(Vector2(previous["normal"]).angle_to(width_axis))
				var radius := center.distance_to(previous["center"]) / maxf(turn_angle, 0.00001)
				if exposed and radius < smallest_fold_radius:
					smallest_fold_radius = radius
					worst_fold = context.duplicate()
					worst_fold.merge({"along": along, "radius": radius, "center": [center.x, center.y], "head": [rig.head_position.x, rig.head_position.y], "heading": [rig.heading.x, rig.heading.y], "body_socket": [rig.body_socket.x, rig.body_socket.y], "socket_distance": rig.head_distance + rig.skull_socket.x})
				if fold_reports.size() < 12:
					var item := context.duplicate()
					item.merge({"along": along, "head_distance": rig.head_distance, "calibrated_socket_distance": rig.head_distance + rig.skull_socket.x, "center": [center.x, center.y], "areas": [triangle_a, triangle_b], "exposed_before_skull_tuck": exposed})
					fold_reports.append(item)
				_check(not exposed, "the opaque neck width does not fold through itself in exposed skin before the skull")
		previous = {"center": center, "low": low, "high": high, "along": along, "normal": width_axis}


func _exposed_triangle(points: Array, head: Image, to_source: Transform2D, authored_world: Vector2, heading: Vector2) -> bool:
	# Conservatively flag folds before the tuck can hide them, and outside
	# opaque skull paint. Geometry hidden under the skull is not visible skin.
	for i in range(1, 9):
		for j in range(1, 10 - i):
			var world: Vector2 = Vector2(points[0]) * (float(i) / 10.0) + Vector2(points[1]) * (float(j) / 10.0) + Vector2(points[2]) * (1.0 - float(i + j) / 10.0)
			if (world - authored_world).dot(heading) >= -4.0:
				continue
			var source := Vector2i((to_source * world).floor())
			if not Rect2i(Vector2i.ZERO, head.get_size()).has_point(source) or head.get_pixelv(source).a < 0.1:
				return true
	return false


func _check_endpoints(motion: RefCounted, rig: Node2D) -> void:
	var start: float = rig.neck_curve_start
	var socket: float = rig.head_distance + rig.skull_socket.x
	var rail_tangent: Vector2 = motion.sample(start)["tangent"]
	var start_derivative: Vector2 = Vector2(rig._neck_path(start + 0.025)["position"]) - Vector2(rig._neck_path(start)["position"])
	var socket_derivative: Vector2 = Vector2(rig._neck_path(socket)["position"]) - Vector2(rig._neck_path(socket - 0.025)["position"])
	var start_error := absf(rad_to_deg(start_derivative.normalized().angle_to(rail_tangent)))
	var end_error := absf(rad_to_deg(socket_derivative.normalized().angle_to(rig.heading)))
	largest_endpoint_error = maxf(largest_endpoint_error, maxf(start_error, end_error))
	_check(start_error < 1.0 and end_error < 1.0, "the neck centerline enters along the rail tangent and exits along the skull axis")
	_check(Vector2(rig._neck_path(socket)["position"]).distance_to(rig.body_socket) < 0.001, "the measured centerline reaches the calibrated skull socket")
	if start > rig.tail_join:
		var before_width: float = rig._neck_path(start - 0.001)["width_scale"]
		var after_width: float = rig._neck_path(start + 0.001)["width_scale"]
		var step := absf(before_width - after_width)
		if step > largest_width_step:
			largest_width_step = step
			width_step_report = context.duplicate()
			width_step_report["along"] = start
		_check(step < 0.01, "bend compression joins the exposed body without a width step")
	endpoint_samples += 1
