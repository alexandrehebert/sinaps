extends SceneTree
## Native coverage oracle and pixel comparisons for Charlie's assembled silhouette.
const Raster := preload("res://presentation/arena/arena_raster.gd")
const Current := preload("res://presentation/charlie2d/whole_snake_outline.gdshader")
const Previous := preload("res://art/previews/round-64-charlie-clean-outline/previous-outline-v3.gdshader")
const OUT := "res://art/previews/round-64-charlie-clean-outline/"
const INNER_MAX_LUMA := 0.12
const RGB_BYTE := 1.01 / 255.0
const FOOD_IDS := ["blueberry", "rosehip", "slug_amber"]
const CARDINAL := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
var wrapper: Control
var arena: Node2D
var failures := PackedStringArray()
var counts := {
	"native_headings": 0, "tight_turns": 0, "outer_pixels": 0,
	"inner_pixels": 0, "exact_deep_pixels": 0, "cleared_fringe_pixels": 0,
	"head_inner_pixels": 0, "body_inner_pixels": 0, "tail_inner_pixels": 0,
}
var max_rgb_error := 0.0
var max_alpha_error := 0.0
var revision := "v1"


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	if not ok and not failures.has(message):
		failures.append(message)


func settle() -> void:
	for i in range(3):
		await process_frame
	RenderingServer.force_draw(false)


func select(shader: Shader, enabled: bool) -> void:
	var material: ShaderMaterial = arena.rig.outline_material
	material.shader = shader
	material.set_shader_parameter("contour_enabled", enabled)
	material.set_shader_parameter("contour_ink", Raster.CONTOUR_TINT)
	material.set_shader_parameter("alpha_cutoff", Raster.CONTOUR_ALPHA_CUTOFF)
	material.set_shader_parameter("side_opacity", Raster.CONTOUR_SIDE_OPACITY)
	material.set_shader_parameter("lower_opacity", Raster.CONTOUR_LOWER_OPACITY)


func verify_pose(label: String, check_regions: bool) -> void:
	var shadow_was_visible: bool = arena.map_shadow.visible
	arena.map_shadow.visible = false
	select(Current, false)
	await settle()
	var paint: Image = arena.snake_view.get_texture().get_image()
	select(Current, true)
	await settle()
	var result: Image = arena.snake_view.get_texture().get_image()
	arena.map_shadow.visible = shadow_was_visible
	var bounds := paint.get_used_rect().grow(2)
	check(bounds.has_area() and bounds.encloses(result.get_used_rect()), label + " outline stays inside the silhouette padding")
	var ink := Raster.silhouette_ink(paint)
	var skull: Vector2 = arena.rig.drawn_head_position
	var heading: Vector2 = arena.rig.heading
	var tip: Vector2 = arena.rig.body_sections[0].position
	var regions := {"head": 0, "body": 0, "tail": 0}
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var point := Vector2i(x, y)
			var base := paint.get_pixelv(point)
			var actual := result.get_pixelv(point)
			var expected := base
			if base.a < Raster.CONTOUR_ALPHA_CUTOFF:
				var exterior := ink.get_pixelv(point)
				expected = Color(exterior.r * exterior.a, exterior.g * exterior.a, exterior.b * exterior.a, exterior.a)
				if exterior.a > 0.0:
					counts.outer_pixels += 1
				if base.a > 0.0:
					counts.cleared_fringe_pixels += 1
			else:
				var boundary := false
				for direction in CARDINAL:
					if paint.get_pixelv(point + direction).a < Raster.CONTOUR_ALPHA_CUTOFF:
						boundary = true
						break
				if boundary:
					var source := Color(base.r / base.a, base.g / base.a, base.b / base.a)
					var darken := minf(1.0, INNER_MAX_LUMA / maxf(source.get_luminance(), INNER_MAX_LUMA))
					expected = Color(source.r * darken, source.g * darken, source.b * darken)
					counts.inner_pixels += 1
					var center := Vector2(point) + Vector2(0.5, 0.5)
					var along := (center - skull).dot(heading)
					if along > 3.0:
						regions.head += 1
					elif center.distance_to(tip) < 12.0:
						regions.tail += 1
					elif along < -40.0 and center.distance_to(tip) > 22.0:
						regions.body += 1
				else:
					counts.exact_deep_pixels += 1
					check(actual == base, label + " deep paint is byte-identical")
			var error := maxf(absf(actual.r - expected.r), maxf(absf(actual.g - expected.g), absf(actual.b - expected.b)))
			max_rgb_error = maxf(max_rgb_error, error)
			max_alpha_error = maxf(max_alpha_error, absf(actual.a - expected.a))
			check(error <= RGB_BYTE and absf(actual.a - expected.a) <= RGB_BYTE, label + " matches assembled paint and food ink oracle")
	if check_regions:
		for region in regions:
			check(regions[region] > 0, label + " has dark interior border at " + region)
			counts[region + "_inner_pixels"] += regions[region]


func pair_row(first: Image, second: Image, area: Rect2i, zoom: int) -> Image:
	var size := area.size * zoom
	var row := Image.create_empty(size.x * 2 + 8, size.y, false, Image.FORMAT_RGBA8)
	row.fill(Color("241626"))
	for i in range(2):
		var image := first if i == 0 else second
		var crop := image.get_region(area)
		crop.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
		row.blit_rect(crop, Rect2i(Vector2i.ZERO, size), Vector2i(i * (size.x + 8), 0))
	return row


func board_pair() -> Array[Image]:
	select(Previous, true)
	await settle()
	var before: Image = wrapper.board_view.get_texture().get_image()
	select(Current, true)
	await settle()
	var after: Image = wrapper.board_view.get_texture().get_image()
	return [before, after]


func save(image: Image, basename: String) -> void:
	var path := OUT + basename + "-" + revision + ".png"
	check(not FileAccess.file_exists(path), "Capture path is new: " + path)
	if not FileAccess.file_exists(path):
		check(image.save_png(path) == OK, "Saved capture: " + path)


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
	for id in FOOD_IDS:
		var paint: Image = arena.food_assets[id].texture.get_image()
		var ink: Image = arena.food_assets[id].outline.get_image()
		check(Raster.silhouette_ink(paint).get_data() == ink.get_data(), id + " uses the same outer recipe")
		for y in range(paint.get_height()):
			for x in range(paint.get_width()):
				check(paint.get_pixel(x, y).a == 0.0 or ink.get_pixel(x, y).a == 0.0, id + " has no paint on the outer stroke")
	for dressed in [false, true]:
		arena.set_bandana(dressed)
		for i in range(32):
			arena.rig.set_pose_override(TAU * float(i) / 32.0, 144, Vector2(408, 312))
			arena._refresh_motion()
			await verify_pose("%s heading %d" % ["dressed" if dressed else "bare", i], true)
			counts.native_headings += 1

	arena.set_bandana(false)
	arena.rig.set_pose_override(0.0, 144, Vector2(408, 312))
	arena._refresh_motion()
	var east := await board_pair()
	var east_area := Rect2i(284, 366, 292, 70)
	var east_row := pair_row(east[0], east[1], east_area, 2)
	check(east[0].get_region(Rect2i(513, 380, 54, 54)).get_data() == east[1].get_region(Rect2i(513, 380, 54, 54)).get_data(), "Rosehip pixels stay exact in the paired native map")

	arena.rig.clear_pose_override()
	arena.select_route(2)
	arena.set_length(2)
	arena.set_bandana(true)
	var turns: Array = arena.motion.turns
	for i in range(3):
		var turn: Dictionary = turns[i]
		var distance := lerpf(float(turn.entry_distance), float(turn.exit_distance), 0.5)
		arena.seek_motion(maxf(0.0, (distance - arena.motion.initial_length) / arena.motion.speed))
		await verify_pose("Tight turn %d" % i, false)
		counts.tight_turns += 1
	var tight := await board_pair()
	var skull: Vector2 = arena.rig.drawn_head_position + arena.ORIGIN - Vector2(arena.ART_RECT.position)
	var tight_area := Rect2i(Vector2i(skull) - Vector2i(146, 38), Vector2i(292, 114))
	var tight_row := pair_row(tight[0], tight[1], tight_area, 2)
	var sheet := Image.create_empty(east_row.get_width(), east_row.get_height() + tight_row.get_height() + 8, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("241626"))
	sheet.blit_rect(east_row, Rect2i(Vector2i.ZERO, east_row.get_size()), Vector2i.ZERO)
	sheet.blit_rect(tight_row, Rect2i(Vector2i.ZERO, tight_row.get_size()), Vector2i(0, east_row.get_height() + 8))
	if failures.is_empty():
		save(sheet, "outline-before-after-2x")
		save(east[1], "native-food-and-charlie")

	var report := {
		"passed": failures.is_empty(), "failures": Array(failures), "counts": counts,
		"maximum_rgb_error": max_rgb_error, "maximum_alpha_error": max_alpha_error,
		"gpu": RenderingServer.get_video_adapter_name(), "grid_cell_px": arena.TILE,
	}
	var path := OUT + "native-checks-" + revision + ".json"
	if FileAccess.file_exists(path):
		check(false, "Report path is new: " + path)
	else:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(JSON.stringify(report, "\t") + "\n")
	print("%s clean outline: %s" % ["PASS" if failures.is_empty() else "FAIL", JSON.stringify(report)])
	for failure in failures:
		push_error(failure)
	quit(0 if failures.is_empty() else 1)
