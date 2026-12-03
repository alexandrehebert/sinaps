extends SceneTree
## Independent checks inspect the actual rendered arrays and source paint.
## Geometry and pixel diagnostics do not establish artistic approval.

const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const RIG_PATH := "res://presentation/charlie2d/perspective_rig_2d.gd"
const ROUTES_PATH := "res://presentation/charlie2d/perspective_routes.gd"
const WORKSHOP_PATH := "res://presentation/charlie2d/perspective_workshop.gd"
const OUTPUT := "res://art/previews/round-42-charlie-2d-perspective/"
var failures := PackedStringArray()
var checks := 0
var poses := 0
var triangles := 0
var reversed_triangles := 0
var degenerate_triangles := 0
var largest_port_error := 0.0
var largest_section_error := 0.0
var smallest_area := INF
var seen_views: Dictionary = {}
var seen_turns: Dictionary = {}
var source_diagnostics: Array[Dictionary] = []
var terminal_sweep_diagnostics: Dictionary = {}
var context: Dictionary = {}
var RigScript: GDScript
var RouteScript: GDScript


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition and not failures.has(message):
		failures.append(message)


func _run() -> void:
	RigScript = load(RIG_PATH)
	RouteScript = load(ROUTES_PATH)
	_check(RigScript != null and RouteScript != null, "new renderer and route fixtures load")
	if RigScript == null or RouteScript == null:
		_finish()
		return
	var motion := Motion.new()
	motion.configure(RouteScript.cells(0), 144.0)
	var rig: Node2D = RigScript.new()
	root.add_child(rig)
	rig.configure(motion)
	_check(rig.issues.is_empty(), "renderer loads the full registered perspective artwork")
	var run_workshop: bool = rig.issues.is_empty()
	if rig.issues.is_empty():
		_check_art(rig)
		_check_route_matrix(motion, rig)
		_check_heading_boundaries(rig)
		_check_growth(motion, rig)
	rig.free()
	await process_frame
	if run_workshop:
		await _check_workshop()
	_finish()


func _finish() -> void:
	var report := {
		"checks": checks, "poses": poses, "actual_triangle_examinations": triangles,
		"reversed_triangles": reversed_triangles, "degenerate_triangles": degenerate_triangles,
		"smallest_signed_double_area": smallest_area if is_finite(smallest_area) else 0.0,
		"largest_rendered_port_to_rail_error_px": largest_port_error,
		"largest_section_center_to_rail_error_px": largest_section_error,
		"seen_authored_views": seen_views.keys(), "seen_ordered_cardinal_turns": seen_turns.keys(),
		"source_paint_diagnostics": source_diagnostics, "failures": Array(failures),
		"quantized_terminal_coverage": terminal_sweep_diagnostics,
		"limits": "Port, mesh, direction selection, clock and source-pixel coverage checks are independent of the renderer report. Color counts and source moments are diagnostics; they do not prove true yaw, likeness, eye visibility, continuous scale flow, collision clearance or artistic approval."
	}
	var suffix := "v2"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="):
			suffix = argument.trim_prefix("--revision=")
	var path := OUTPUT + "independent-checks-" + suffix + ".json"
	if not FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify(report, "\t") + "\n")
	else:
		print("Independent JSON report already exists; preserving " + path)
	for failure in failures:
		push_error(failure)
	print("%s Charlie 2D perspective independent · %d checks, %d poses, %d actual triangles, %d reversed/%d degenerate, port error %.8f px, %d authored views and %d ordered turns" % ["PASS" if failures.is_empty() else "FAIL", checks, poses, triangles, reversed_triangles, degenerate_triangles, largest_port_error, seen_views.size(), seen_turns.size()])
	quit(0 if failures.is_empty() else 1)


func _point(value: Variant) -> Vector2:
	if value is Vector2:
		return value
	return Vector2(float(value[0]), float(value[1]))


func _check_art(rig: Node2D) -> void:
	_check(rig.views.size() >= 16, "the complete authored turnaround has at least sixteen views")
	_check(rig.front_sprite.get_child_count() == 0 and rig.get_child_count() == 2, "one whole front and one body/tail mesh contain no separate face, jaw or garment nodes")
	var distinct := {}
	var previous := -1.0
	for entry: Dictionary in rig.views:
		var angle := float(entry.angle)
		_check(angle > previous and angle < TAU, "authored views are strictly ordered through one full turn")
		previous = angle
		rig.set_pose_override(angle, 144.0)
		rig.refresh()
		var sprite: Sprite2D = rig.front_sprite
		_check(sprite.rotation == 0.0 and sprite.scale == Vector2.ONE and not sprite.flip_h and not sprite.flip_v,
			"painted front is neither rotated, mirrored nor deformed")
		_check(sprite.texture != null, "each selected direction has actual front artwork")
		if sprite.texture == null:
			continue
		var image: Image = sprite.texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		distinct[hash(image.get_data())] = true
		var port := _point(entry.port)
		var axis := Vector2.from_angle(angle)
		var normal := Vector2(-axis.y, axis.x)
		var rendered_half_width := Vector2(rig.vertices[-4]).distance_to(Vector2(rig.vertices[-3])) * 0.5
		var actual_end: Vector2 = (Vector2(rig.vertices[-2]) + Vector2(rig.vertices[-1])) * 0.5 - rig.front_sprite.position
		var covered := 0
		var near_cap_covered := 0
		for step in 55:
			var across := lerpf(-rendered_half_width + 1.0, rendered_half_width - 1.0, float(step) / 54.0)
			var at := Vector2i((actual_end + normal * across).floor())
			if Rect2i(Vector2i.ZERO, image.get_size()).has_point(at) and image.get_pixelv(at).a >= 0.8:
				covered += 1
			var near_at := Vector2i((port + axis * 1.0 + normal * across).floor())
			if Rect2i(Vector2i.ZERO, image.get_size()).has_point(near_at) and image.get_pixelv(near_at).a >= 0.8:
				near_cap_covered += 1
		_check(covered == 55, "actual source paint covers the actual overlapping mesh terminal interior · " + str(entry.id))
		var pigment_count := 0
		var cream_count := 0
		var amber_count := 0
		var sum := Vector2.ZERO
		for y in image.get_height():
			for x in image.get_width():
				var color := image.get_pixel(x, y)
				if color.a < 0.9:
					continue
				pigment_count += 1
				sum += Vector2(x + 0.5, y + 0.5)
				cream_count += int(color.r > 0.35 and color.r - color.g > 0.025 and color.r - color.g < 0.25 and color.g - color.b > 0.005 and color.g - color.b < 0.25)
				amber_count += int(color.r > 0.45 and color.r > color.g * 1.15 and color.g > 0.18 and color.b < color.g * 0.85)
		var centroid := sum / maxf(1.0, float(pigment_count))
		var relative := centroid - port
		_check(pigment_count > 300 and relative.dot(axis) > 4.0,
			"actual painted front lies forward of its registered port · " + str(entry.id))
		source_diagnostics.append({"id": entry.id, "angle_degrees": rad_to_deg(angle), "opaque_paint_pixels": pigment_count,
			"cream_candidate_pixels": cream_count, "amber_candidate_pixels": amber_count, "terminal_coverage_samples": covered, "near_cap_one_px_coverage_diagnostic": near_cap_covered, "actual_mesh_port_half_width": rendered_half_width,
			"source_centroid_from_port_along": relative.dot(axis), "source_centroid_from_port_transverse": relative.dot(normal)})
	_check(distinct.size() == rig.views.size(), "every authored direction uses a distinct image")
	rig.clear_pose_override()


func _check_route_matrix(motion: RefCounted, rig: Node2D) -> void:
	_check(RouteScript.count() >= 8, "review exposes a substantial route matrix rather than one canned turn")
	for route_index in RouteScript.count():
		var cells: Array[Vector2i] = RouteScript.cells(route_index)
		for i in range(1, cells.size() - 1):
			var incoming := Vector2(cells[i] - cells[i - 1]).normalized()
			var outgoing := Vector2(cells[i + 1] - cells[i]).normalized()
			if absf(incoming.cross(outgoing)) > 0.5:
				seen_turns["%d,%d>%d,%d" % [roundi(incoming.x), roundi(incoming.y), roundi(outgoing.x), roundi(outgoing.y)]] = true
		for length in [1, 2, 3, 6, 10]:
			var meals: Array[Dictionary] = RouteScript.meals(route_index, float(length) * 48.0)
			motion.configure(cells, float(length) * 48.0, 72.0, meals)
			_check(motion.issues.is_empty(), "advertised route/length loads · %s · %d cells · %s" % [RouteScript.id_at(route_index), length, str(motion.issues)])
			if not motion.issues.is_empty():
				continue
			rig.clear_pose_override()
			for sample in 97:
				motion.seek(motion.maximum_travel / motion.speed * float(sample) / 96.0)
				rig.refresh()
				context = {"route": RouteScript.id_at(route_index), "length": length, "time": motion.elapsed}
				_check_pose(motion, rig)
	_check(seen_turns.size() == 8, "route fixtures cover all eight ordered cardinal 90-degree turns")
	_check(seen_views.size() >= 16, "sampled routes exercise the complete range of view directions")


func _check_pose(motion: RefCounted, rig: Node2D) -> void:
	poses += 1
	seen_views[str(rig.view_key)] = true
	var expected: Dictionary = motion.sample(motion.body_length)
	var port_error := Vector2(rig.head_position).distance_to(expected.position)
	largest_port_error = maxf(largest_port_error, port_error)
	_check(port_error < 0.001, "head/front port follows the actual shared rail")
	_check(Vector2(rig.heading).distance_to(expected.tangent) < 0.0001, "head heading follows actual rail tangent without a second neck curve")
	_check(rig.front_sprite.rotation == 0.0 and rig.front_sprite.scale == Vector2.ONE, "turning cannot rotate a profile painting")
	var selected := _selected_entry(rig)
	if not selected.is_empty():
		var angle := float(selected.angle)
		var port := _point(selected.port)
		var rendered: Vector2 = rig.front_sprite.to_global(port)
		_check(rendered.distance_to(rig.to_global(expected.position)) < 0.001, "actual sprite transform puts its painted posterior port on the rail")
		var nearest_error := absf(wrapf(Vector2(rig.heading).angle() - angle, -PI, PI))
		var best_error := PI
		for entry: Dictionary in rig.views:
			best_error = minf(best_error, absf(wrapf(Vector2(rig.heading).angle() - float(entry.angle), -PI, PI)))
		_check(nearest_error <= best_error + 0.00001, "actual selected sprite is the nearest authored heading including angle wrap")
	for section: Dictionary in rig.body_sections:
		var along := float(section.along)
		var center := Vector2(section.position)
		var tangent := Vector2(section.tangent)
		var normal := Vector2(section.normal)
		_check(center.is_finite() and tangent.is_finite() and normal.is_finite(), "all actual body-section data remain finite")
		_check(absf(tangent.dot(normal)) < 0.0001 and absf(normal.length() - 1.0) < 0.0001, "body width uses an orthonormal frame")
		_check(Vector2(section.left).is_finite() and Vector2(section.right).is_finite(), "actual visible section edges remain finite")
		if along <= motion.body_length + 0.00001:
			var rail: Dictionary = motion.sample(along)
			var error := center.distance_to(rail.position)
			largest_section_error = maxf(largest_section_error, error)
			_check(error < 0.001, "all nominal body-section centers use the shared rail")
		var visible := float(section.ventral_visibility)
		_check(visible >= 0.0 and visible <= 1.0, "belly visibility remains a bounded camera-view quantity")
		if absf(tangent.x) < 0.00001:
			_check(visible < 0.00001, "both vertical body headings occlude the pale underside")
		if absf(tangent.y) < 0.00001:
			_check(visible > 0.99, "horizontal body profiles retain their pale underside")
	_check_actual_mesh(rig)


func _selected_entry(rig: Node2D) -> Dictionary:
	for entry: Dictionary in rig.views:
		if str(entry.id) == str(rig.view_key):
			return entry
	_check(false, "selected view ID exists in authored source list")
	return {}


func _check_actual_mesh(rig: Node2D) -> void:
	var strip: MeshInstance2D = rig.body_strip
	_check(strip.mesh != null and strip.mesh.get_surface_count() == 1, "the whole body and tail are one actual connected mesh surface")
	if strip.mesh == null or strip.mesh.get_surface_count() != 1:
		return
	var arrays: Array = strip.mesh.surface_get_arrays(0)
	var positions: Variant = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	_check(positions.size() == uv.size() and indices.size() % 3 == 0 and indices.size() > 0, "rendered mesh UV/index dimensions agree")
	for p: Variant in positions:
		_check(is_finite(p.x) and is_finite(p.y), "actual rendered vertex positions remain finite")
	for coordinate: Vector2 in uv:
		_check(coordinate.is_finite(), "actual rendered material coordinates remain finite")
	for t in range(0, indices.size(), 3):
		var a: Variant = positions[indices[t]]
		var b: Variant = positions[indices[t + 1]]
		var c: Variant = positions[indices[t + 2]]
		var area := Vector2(b.x - a.x, b.y - a.y).cross(Vector2(c.x - a.x, c.y - a.y))
		triangles += 1
		smallest_area = minf(smallest_area, area)
		reversed_triangles += int(area < -0.000001)
		degenerate_triangles += int(absf(area) <= 0.000001)
		_check(area > 0.000001, "actual rendered triangle winding is positive with no folded or degenerate faces")


func _check_heading_boundaries(rig: Node2D) -> void:
	for sample in 720:
		var angle := float(sample) * TAU / 720.0
		rig.set_pose_override(angle, 48.0)
		rig.refresh()
		var entry := _selected_entry(rig)
		if entry.is_empty():
			continue
		var chosen := absf(wrapf(angle - float(entry.angle), -PI, PI))
		var best := PI
		for candidate: Dictionary in rig.views:
			best = minf(best, absf(wrapf(angle - float(candidate.angle), -PI, PI)))
		_check(chosen <= best + 0.00001, "full static sweep selects the nearest authored yaw instead of rotating a side view")
		_check(rig.front_sprite.rotation == 0.0, "head artwork remains unrotated throughout the full angle sweep")
		var image: Image = rig.front_sprite.texture.get_image()
		var end: Vector2 = (Vector2(rig.vertices[-2]) + Vector2(rig.vertices[-1])) * 0.5 - rig.front_sprite.position
		var half_width: float = Vector2(rig.vertices[-2]).distance_to(Vector2(rig.vertices[-1])) * 0.5
		var normal := Vector2(-sin(angle), cos(angle))
		var covered := 0
		for step in 55:
			var across := lerpf(-half_width + 1.0, half_width - 1.0, float(step) / 54.0)
			var at := Vector2i((end + normal * across).floor())
			if Rect2i(Vector2i.ZERO, image.get_size()).has_point(at) and image.get_pixelv(at).a >= 0.8:
				covered += 1
		var key := str(entry.id)
		if not terminal_sweep_diagnostics.has(key):
			terminal_sweep_diagnostics[key] = {"samples": 0, "minimum_covered_of_55": 55, "failed_angles_degrees": []}
		var diagnostic: Dictionary = terminal_sweep_diagnostics[key]
		diagnostic.samples += 1
		diagnostic.minimum_covered_of_55 = mini(int(diagnostic.minimum_covered_of_55), covered)
		if covered < 55 and diagnostic.failed_angles_degrees.size() < 4:
			diagnostic.failed_angles_degrees.append(rad_to_deg(angle))
		terminal_sweep_diagnostics[key] = diagnostic
		_check(covered == 55, "actual body terminal is covered inside the authored front at quantized intermediate headings · " + key)
	for angle in [-0.000001, 0.0, 0.000001, TAU - 0.000001, TAU + 0.000001]:
		rig.set_pose_override(angle, 48.0)
		rig.refresh()
		_check(absf(wrapf(float(_selected_entry(rig).angle), -PI, PI)) < 0.001, "East view is continuous across the full-turn angle wrap")
	rig.clear_pose_override()


func _uv_at_along(rig: Node2D, along: float) -> Vector2:
	var sections: Array = rig.body_sections
	var data: Array = rig.body_strip.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	for i in range(1, sections.size()):
		var lower := float(sections[i - 1].along)
		var upper := float(sections[i].along)
		if lower <= along and along <= upper and upper > lower:
			var factor := (along - lower) / (upper - lower)
			var a := uv[(i - 1) * 2].lerp(uv[(i - 1) * 2 + 1], 0.5)
			var b := uv[i * 2].lerp(uv[i * 2 + 1], 0.5)
			return a.lerp(b, factor)
	return Vector2(INF, INF)


func _check_growth(motion: RefCounted, rig: Node2D) -> void:
	var cells: Array[Vector2i] = [Vector2i(0, 5), Vector2i(13, 5)]
	var meals: Array[Dictionary] = [{"id": "independent-held-growth", "rail_distance": 300.0, "contact_distance": 276.0}]
	motion.configure(cells, 144.0, 72.0, meals)
	var contact := (276.0 - 144.0) / 72.0
	motion.seek(contact + 0.1)
	rig.refresh()
	var tail := float(motion.tail_distance)
	var first := _uv_at_along(rig, 48.0)
	var first_position: Vector2 = motion.sample(48.0).position
	motion.seek(contact + 0.5)
	rig.refresh()
	var second := _uv_at_along(rig, 48.0)
	_check(absf(tail - float(motion.tail_distance)) < 0.0001, "accepted one-cell growth actually holds the tail while the front advances")
	_check(first_position.distance_to(motion.sample(48.0).position) < 0.0001, "growth material comparison samples the same held world section")
	_check(first.is_finite() and second.is_finite() and first.distance_to(second) < 0.0001, "actual mesh UVs stay anchored at a held growth section")
	motion.set_paused(true)
	var elapsed := float(motion.elapsed)
	var vertices: PackedVector2Array = rig.vertices.duplicate()
	motion.advance(1.0)
	rig.refresh()
	_check(motion.elapsed == elapsed and rig.vertices == vertices, "paused shared clock freezes actual body geometry")


func _check_workshop() -> void:
	var script: GDScript = load(WORKSHOP_PATH)
	_check(script != null, "new workshop script loads")
	if script == null:
		return
	var scene: Control = script.new()
	root.add_child(scene)
	scene.set_paused(true)
	scene.set_length(2)
	scene.select_route(0)
	scene.seek(0.7)
	scene.set_paused(true)
	var elapsed := float(scene.motion.elapsed)
	var before: PackedVector2Array = scene.rig.vertices.duplicate()
	scene._process(1.0)
	_check(float(scene.motion.elapsed) == elapsed and scene.rig.vertices == before, "workshop pause freezes the shared path and actual rendered body")
	scene.restart()
	_check(float(scene.motion.elapsed) == 0.0, "workshop restart resets path time")
	scene.free()
	await process_frame
