extends SceneTree
## Verify the travelling wave, bounded lift and attachment on the actual rig.
const Organic := preload("res://presentation/charlie2d/head_led_organic_motion.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Height := preload("res://presentation/charlie2d/head_led_height_profile.gd")

var failures := PackedStringArray()

func _initialize() -> void:
	call_deferred("run")

func check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)

func run() -> void:
	var min_offset := INF
	var max_offset := -INF
	var max_derivative_error := 0.0
	for travel in range(40, 400, 3):
		for along in range(4, 144, 3):
			var center := Organic.sample(along, 144, travel)
			var ahead := Organic.sample(along + 0.01, 144, travel)
			var behind := Organic.sample(along - 0.01, 144, travel)
			var measured := (float(ahead.offset_px) - float(behind.offset_px)) / 0.02
			max_derivative_error = maxf(max_derivative_error, absf(measured - float(center.derivative)))
			min_offset = minf(min_offset, center.offset_px)
			max_offset = maxf(max_offset, center.offset_px)
	check(min_offset < -2.0 and max_offset > 2.0, "straight travel pushes the body visibly to both sides")
	check(max_derivative_error < 0.001, "tail driver receives the actual local body slope")

	var rig := Rig.new()
	root.add_child(rig)
	var path := Path.new()
	path.configure(Routes.cells(0), 144)
	rig.configure(path)
	var min_lift := INF
	var max_lift := -INF
	var minimum_area := INF
	var poses := 0
	var triangles := 0
	for lift in [0.0, 6.0, 12.0]:
		rig.head_lift_px = lift
		for route in Routes.count():
			for cells in Routes.LENGTHS:
				var length := float(cells) * Path.CELL_SIZE
				path.configure(Routes.cells(route), length, 72.0, Routes.meals(route, length))
				check(path.issues.is_empty(), "route and growth configure")
				for i in range(33):
					path.seek(path.duration * float(i) / 32.0)
					rig.refresh()
					poses += 1
					var height: float = rig.effective_head_lift_px
					check(height >= 0.0 and height <= 12.0 and absf(height - lift) <= 1.25, "head bob stays inside the lift limits")
					if lift == 6.0:
						min_lift = minf(min_lift, height)
						max_lift = maxf(max_lift, height)
					check(rig.head_position.distance_to(path.sample(path.body_length).position) < 0.0001, "head remains led by the logical path")
					check(rig.drawn_head_position.distance_to(rig.body_sections[-1].position) < 0.0001, "neck meets the bobbing head")
					for section in rig.body_sections:
						if float(section.along) <= rig.body_length - Height.rise_length(rig.body_length):
							check(section.height_px == 0.0, "body and tail behind the neck stay grounded")
						if float(section.along) >= rig.body_length - 24.0:
							check(section.organic_offset_px == 0.0, "skull overlap has no lateral drift")
					for j in range(0, rig.indices.size(), 3):
						var a := rig.vertices[rig.indices[j]]
						var b := rig.vertices[rig.indices[j+1]]
						var c := rig.vertices[rig.indices[j+2]]
						var area := (b-a).cross(c-a)
						minimum_area = minf(minimum_area, area)
						triangles += 1
						check(is_finite(area) and area > 0.00001, "projected body stays unfolded")
	check(min_lift < 5.3 and max_lift > 6.7, "default skull rises and dips during travel")

	rig.head_lift_px = 6.0
	path.seek(path.duration)
	rig.refresh()
	check(rig.effective_head_lift_px == 6.0, "head is at its resting lift at the route end")
	path.seek(0.85)
	path.set_paused(true)
	rig.refresh()
	var held := rig.vertices.duplicate()
	var head := rig.drawn_head_position
	path.advance(0.5)
	rig.refresh()
	check(held == rig.vertices and head == rig.drawn_head_position, "pause holds both motions exactly")
	path.seek(1.4)
	rig.refresh()
	path.seek(0.85)
	rig.refresh()
	check(held == rig.vertices and head == rig.drawn_head_position, "seek reconstructs both motions exactly")
	rig.organic_enabled = false
	rig.refresh()
	check(rig.effective_head_lift_px == 6.0, "motion toggle restores fixed head lift")
	for section in rig.body_sections:
		check(section.organic_offset_px == 0.0 and section.organic_width_scale == 1.0, "motion toggle restores the unmodulated body")

	for failure in failures:
		push_error(failure)
	print("%s slither: %d poses, %d triangles, minimum area %.6f; body %.3f to %.3f px, lift %.3f to %.3f px; derivative error %.8f" % [
		"PASS" if failures.is_empty() else "FAIL", poses, triangles, minimum_area,
		min_offset, max_offset, min_lift, max_lift, max_derivative_error
	])
	quit(0 if failures.is_empty() else 1)
