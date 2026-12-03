extends "res://tests/test_neck_shoulder.gd"
## Check newly exposed geometry against the actual runtime shoulder mask.

var actual_clip_origin := Vector2.ZERO
var held_join_samples := 0
var fit_boundary_pairs := 0
var largest_fit_step := 0.0
var largest_edge_step := 0.0
var worst_edge: Dictionary = {}


func _run() -> void:
	var motion := Motion.new()
	motion.configure(Routes.cells(0))
	var rig := Rig.new()
	root.add_child(rig)
	rig.configure(motion)
	_check(rig.issues.is_empty(), "belly/jaw regression loads the live rig")
	if rig.issues.is_empty():
		_check_art_coverage(motion, rig)
		_check_motion_geometry(motion, rig)
	rig.queue_free()
	print("Belly/jaw measurements · %d poses, %d width sections, %d held material joins, %d exposed folds with the runtime clip origin; %d frame/growth pairs, largest fit/edge steps %.6f / %.6f" % [inspected_poses, normal_samples, held_join_samples, visible_fold_samples, fit_boundary_pairs, largest_fit_step, largest_edge_step])
	print("Covered geometric folds: %d; largest geometry position/width steps %.6f px / %.6f" % [geometric_fold_samples, largest_position_step, largest_temporal_width_step])
	print("Largest active ventral boundary change: ", JSON.stringify(worst_edge))
	if failures.is_empty():
		print("PASS belly/jaw · actual masked opaque geometry, held tail/body material boundary and continuous uploaded ventral fit through frame/growth crossovers")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_sections(rig: Node2D) -> void:
	# The previous test's authored_socket−4 assumption predates the forward
	# jaw-root continuation. Read the same clip origin the GPU receives.
	actual_clip_origin = rig.body_strip.material.get_shader_parameter("shoulder_socket")
	super._check_sections(rig)
	var body_arrays: Array = rig.body_strip.mesh.surface_get_arrays(0)
	var tail_arrays: Array = rig.tail_strip.mesh.surface_get_arrays(0)
	var body_colors: PackedColorArray = body_arrays[Mesh.ARRAY_COLOR]
	var tail_colors: PackedColorArray = tail_arrays[Mesh.ARRAY_COLOR]
	_check(body_colors[0].a < 0.00001 and body_colors[1].a < 0.00001,
		"new ventral fitting leaves the held tail/body material boundary untouched")
	for color in tail_colors:
		_check(color.a < 0.00001, "the new ventral fit never recolors the held tail")
	held_join_samples += 1


func _check_time_pair(motion: RefCounted, rig: Node2D, time: float) -> void:
	super._check_time_pair(motion, rig, time)
	motion.seek(time - 0.00002)
	rig.refresh()
	var before_fit: float = rig.body_strip.material.get_shader_parameter("throat_fit")
	var before_edge: float = rig.body_strip.material.get_shader_parameter("throat_edge")
	motion.seek(time + 0.00002)
	rig.refresh()
	var after_fit: float = rig.body_strip.material.get_shader_parameter("throat_fit")
	var after_edge: float = rig.body_strip.material.get_shader_parameter("throat_edge")
	var fit_step := absf(after_fit - before_fit)
	var edge_step := absf(after_edge - before_edge)
	largest_fit_step = maxf(largest_fit_step, fit_step)
	if maxf(before_fit, after_fit) > 0.001 and edge_step > largest_edge_step:
		largest_edge_step = edge_step
		worst_edge = {"seconds": time, "length": motion.initial_length, "before_fit": before_fit, "after_fit": after_fit, "before_edge": before_edge, "after_edge": after_edge}
	_check(fit_step < 0.005 and (maxf(before_fit, after_fit) <= 0.001 or edge_step < 0.02),
		"uploaded ventral strength and boundary cannot jump at authored-frame or growth crossovers")
	fit_boundary_pairs += 1


func _exposed_triangle(points: Array, head: Image, to_source: Transform2D, _authored_world: Vector2, heading: Vector2) -> bool:
	for i in range(1, 9):
		for j in range(1, 10 - i):
			var world: Vector2 = Vector2(points[0]) * (float(i) / 10.0) + Vector2(points[1]) * (float(j) / 10.0) + Vector2(points[2]) * (1.0 - float(i + j) / 10.0)
			# A half-pixel margin excludes the almost transparent end of the
			# four-pixel tuck, rather than the whole old authored overlap.
			if (world - actual_clip_origin).dot(heading) >= -0.5:
				continue
			var source := Vector2i((to_source * world).floor())
			if not Rect2i(Vector2i.ZERO, head.get_size()).has_point(source) or head.get_pixelv(source).a < 0.1:
				return true
	return false
