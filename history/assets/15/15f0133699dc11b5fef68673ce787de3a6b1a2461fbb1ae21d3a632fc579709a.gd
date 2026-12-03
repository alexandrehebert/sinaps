extends SceneTree
## Compare the live skin materials with their grade disabled on the same native pose.
const Raster := preload("res://presentation/arena/arena_raster.gd")
const ViewFinish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const OUT := "res://art/previews/round-65-charlie-paint-contrast/"
const ORIGINAL := "res://art/previews/round-01/a-twilight-v1.png"
const CARDINAL := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
var wrapper: Control
var arena: Node2D
var failures := PackedStringArray()
var revision := "v1"
var counts := {
	"heading_poses": 0, "tight_turns": 0, "actor_alpha_pixels": 0,
	"outer_ink_pixels": 0, "amber_detail_pixels": 0, "exposed_bandana_pixels": 0,
	"outside_actor_map_pixels": 0, "changed_skin_pixels": 0,
}
var bare_actor_alphas: Array[Image] = []


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	if not ok and not failures.has(message):
		failures.append(message)


func settle() -> void:
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw


func set_grade(enabled: bool) -> void:
	arena.rig.body_material.set_shader_parameter("paint_grade_enabled", enabled)
	arena.rig.front_material.set_shader_parameter("paint_grade_enabled", enabled)


func check_pose(label: String, heading_index: int, dressed: bool) -> void:
	var was_visible: bool = arena.map_shadow.visible
	arena.map_shadow.visible = false
	arena.rig.outline_material.set_shader_parameter("contour_enabled", false)
	set_grade(false)
	await settle()
	var before_base: Image = arena.snake_view.get_texture().get_image()
	set_grade(true)
	await settle()
	var after_base: Image = arena.snake_view.get_texture().get_image()
	arena.rig.outline_material.set_shader_parameter("contour_enabled", true)
	await settle()
	var after: Image = arena.snake_view.get_texture().get_image()
	set_grade(false)
	await settle()
	var before: Image = arena.snake_view.get_texture().get_image()
	set_grade(true)
	arena.map_shadow.visible = was_visible

	var skull: Vector2 = arena.rig.drawn_head_position
	var forward: Vector2 = arena.rig.heading
	var bounds := before.get_used_rect().grow(2).merge(after.get_used_rect().grow(2))
	check(before.get_used_rect() == after.get_used_rect(), label + " outline preserves bounds")
	var bare: Image
	if heading_index >= 0:
		if dressed:
			bare = bare_actor_alphas[heading_index]
		else:
			bare_actor_alphas.append(before_base)
	var alpha_change_logged := false
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var point := Vector2i(x, y)
			var base_prior := before_base.get_pixelv(point)
			var base_current := after_base.get_pixelv(point)
			var prior := before.get_pixelv(point)
			var current := after.get_pixelv(point)
			if base_prior.a != base_current.a or prior.a != current.a:
				check(false, label + " alpha unchanged")
				if not alpha_change_logged:
					print("%s: %s has paint alpha %f/%f and outlined alpha %f/%f" %
						[label, point, base_prior.a, base_current.a, prior.a, current.a])
					alpha_change_logged = true
			if prior.a > 0.0:
				counts.actor_alpha_pixels += 1
			if base_prior.a < Raster.CONTOUR_ALPHA_CUTOFF and prior.a > 0.0:
				counts.outer_ink_pixels += 1
				check(prior == current, label + " food-style outer ink unchanged")
			if base_prior.a >= 0.94 and (Vector2(point) + Vector2(0.5, 0.5) - skull).dot(forward) > 2.0:
				# Select the strongly saturated amber details within the leading head.
				if base_prior.r > base_prior.g * 1.25 and base_prior.b < base_prior.g * 0.65 and base_prior.r > 0.32:
					counts.amber_detail_pixels += 1
					check(base_prior == base_current, label + " saturated amber detail unchanged")
			if bare != null and base_prior.a >= 0.97 and bare.get_pixelv(point).a < 0.015:
				counts.exposed_bandana_pixels += 1
				check(base_prior == base_current and prior == current, label + " exposed cloth unchanged")
			if prior != current:
				counts.changed_skin_pixels += 1


func board_pair() -> Array[Image]:
	set_grade(false)
	await settle()
	var before: Image = wrapper.board_view.get_texture().get_image()
	set_grade(true)
	await settle()
	var after: Image = wrapper.board_view.get_texture().get_image()
	return [before, after]


func check_board(pair: Array[Image], actor_pixels: Rect2i) -> void:
	var changed_inside := 0
	for y in range(pair[0].get_height()):
		for x in range(pair[0].get_width()):
			var point := Vector2i(x, y)
			var changed := pair[0].get_pixelv(point) != pair[1].get_pixelv(point)
			if actor_pixels.has_point(point):
				changed_inside += int(changed)
			else:
				counts.outside_actor_map_pixels += 1
				check(not changed, "floor and food remain byte-identical outside Charlie")
	check(changed_inside > 0, "grade changes visible map paint")


func paste_zoom(target: Image, source: Image, crop: Rect2i, position: Vector2i) -> void:
	var tile := source.get_region(crop)
	tile.convert(target.get_format())
	tile.resize(crop.size.x * 3, crop.size.y * 3, Image.INTERPOLATE_NEAREST)
	target.blit_rect(tile, Rect2i(Vector2i.ZERO, tile.get_size()), position)


func save(image: Image, name: String) -> void:
	var path := OUT + name + "-" + revision + ".png"
	if FileAccess.file_exists(path):
		check(false, "Keep existing capture " + path)
	else:
		check(image.save_png(path) == OK, "Save " + path)


func families(paint: Color) -> String:
	if paint.g > paint.r * 1.03 and paint.g > paint.b * 1.1:
		return "green"
	if paint.r > paint.g * 1.02 and paint.r < paint.g * 1.24 and paint.g > paint.b * 1.12 and paint.r > 0.45:
		return "cream"
	return ""


func measure(original: Image, before: Image, after: Image, original_area: Rect2i, runtime_area: Rect2i) -> Dictionary:
	var channels := {
		"green": {"original": [], "before": [], "after": []},
		"cream": {"original": [], "before": [], "after": []},
	}
	# Classify once on baseline pigment so before and after sample the same pixels.
	for measure_original in [true, false]:
		var area := original_area if measure_original else runtime_area
		var source := original if measure_original else before
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				var point := Vector2i(x, y)
				var paint := source.get_pixelv(point)
				if paint.a < 0.98 or paint.get_luminance() < 0.15:
					continue
				if not measure_original:
					var solid := true
					for direction in CARDINAL:
						solid = solid and source.get_pixelv(point + direction).a >= Raster.CONTOUR_ALPHA_CUTOFF
					if not solid:
						continue
				var family := families(paint)
				if family.is_empty():
					continue
				if measure_original:
					channels[family].original.append(paint.get_luminance())
				else:
					channels[family].before.append(paint.get_luminance())
					channels[family].after.append(after.get_pixelv(point).get_luminance())
	var report := {}
	for family in channels:
		report[family] = {}
		for state in channels[family]:
			var values: Array = channels[family][state]
			values.sort()
			if values.is_empty():
				continue
			var last := values.size() - 1
			var p10: float = values[roundi(float(last) * 0.1)]
			var p50: float = values[roundi(float(last) * 0.5)]
			var p90: float = values[roundi(float(last) * 0.9)]
			report[family][state] = {
				"pixels": values.size(), "p10": roundi(p10 * 255.0), "median": roundi(p50 * 255.0),
				"p90": roundi(p90 * 255.0), "p90_p10": roundi((p90 - p10) * 255.0),
			}
	return report


func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):
			revision = arg.trim_prefix("--revision=")
	root.size = Vector2i(1360, 920)
	wrapper = load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	arena = wrapper.review
	arena.autoplay = false
	arena.set_motion_paused(true)
	arena.set_grid(false)
	arena.set_debug(false)
	check(wrapper.issues.is_empty(), "Current map resources load")
	for dressed in [false, true]:
		arena.set_bandana(dressed)
		for heading_index in range(32):
			arena.rig.set_pose_override(TAU * float(heading_index) / 32.0, 144, Vector2(408, 312))
			arena._refresh_motion()
			await check_pose("Heading %d, bandana %s" % [heading_index, dressed], heading_index, dressed)
			counts.heading_poses += 1
	check(counts.amber_detail_pixels > 0 and counts.exposed_bandana_pixels > 0, "Sampled both amber and cloth")

	arena.set_bandana(false)
	arena.rig.set_pose_override(0.0, 144, Vector2(408, 312))
	arena._refresh_motion()
	var east := await board_pair()
	var offset := Vector2i(arena.ORIGIN - Vector2(arena.ART_RECT.position))
	var native_actor_size: Rect2i = arena.snake_view.get_texture().get_image().get_used_rect()
	check_board(east, Rect2i(native_actor_size.position + offset, native_actor_size.size))
	var original := ViewFinish.read_image(ORIGINAL)
	arena.map_shadow.visible = false
	arena.rig.outline_material.set_shader_parameter("contour_enabled", false)
	set_grade(false)
	await settle()
	var ungraded: Image = arena.snake_view.get_texture().get_image()
	set_grade(true)
	await settle()
	var graded: Image = arena.snake_view.get_texture().get_image()
	var measurements := {
		"head": measure(original, ungraded, graded, Rect2i(1363, 412, 49, 34), Rect2i(405, 291, 32, 32)),
		"body": measure(original, ungraded, graded, Rect2i(1290, 423, 48, 29), Rect2i(325, 299, 40, 28)),
	}

	arena.rig.clear_pose_override()
	arena.select_route(2)
	arena.set_length(2)
	arena.set_bandana(true)
	var turns: Array = arena.motion.turns
	for i in range(3):
		var turn: Dictionary = turns[i]
		var distance := lerpf(float(turn.entry_distance), float(turn.exit_distance), 0.5)
		arena.seek_motion(maxf(0.0, (distance - arena.motion.initial_length) / arena.motion.speed))
		await check_pose("Tight turn %d" % i, -1, true)
		counts.tight_turns += 1
	var tight := await board_pair()
	var center := Vector2i(arena.rig.drawn_head_position) + offset
	var straight_crop := Rect2i(284, 363, 205, 68)
	var original_crop := Rect2i(1210, 396, 205, 68)
	var bend_crop := Rect2i(center - Vector2i(100, 36), Vector2i(163, 112))
	var sheet := Image.create_empty(3 * 615 + 16, 204 + 8 + 336, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("211426"))
	paste_zoom(sheet, original, original_crop, Vector2i.ZERO)
	paste_zoom(sheet, east[0], straight_crop, Vector2i(623, 0))
	paste_zoom(sheet, east[1], straight_crop, Vector2i(1246, 0))
	paste_zoom(sheet, tight[0], bend_crop, Vector2i(623, 212))
	paste_zoom(sheet, tight[1], bend_crop, Vector2i(1246, 212))
	if failures.is_empty():
		save(sheet, "original-before-after-3x")
		save(east[1], "native-charlie-grade")
	var report := {
		"passed": failures.is_empty(), "failures": Array(failures), "counts": counts,
		"east_rec709_luma_0_255": measurements, "grid_cell_px": arena.TILE,
		"renderer": RenderingServer.get_video_adapter_name(),
	}
	var path := OUT + "native-paint-checks-" + revision + ".json"
	if FileAccess.file_exists(path):
		check(false, "Keep existing report " + path)
	else:
		FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(report, "\t") + "\n")
	print("%s Charlie paint: %s" % ["PASS" if failures.is_empty() else "FAIL", JSON.stringify(report)])
	for failure in failures:
		push_error(failure)
	quit(0 if failures.is_empty() else 1)
