extends "res://tests/test_arena_review_v3.gd"

const SceneV4 := preload("res://presentation/arena_review_v4.tscn")
const ReviewV4 := preload("res://presentation/arena_review_v4.gd")


func _scene_to_test() -> PackedScene:
	return SceneV4


func _head_cast() -> Vector2:
	return ReviewV4.SOUTH_HEAD_CAST


func _check_floor() -> void:
	super._check_floor()
	for index in scene.floor_textures.size():
		var rendered: Image = scene.floor_textures[index].get_image()
		var authored := Image.load_from_file(ReviewV4.V4_ART_ROOT + "tiles/floor_%d.png" % index)
		_check(rendered.get_data() == authored.get_data(), "Native tile from the new sheet · %d" % index)
	var canopy: Image = scene.foreground_canopy.get_image()
	var origin := Vector2i(Review.ORIGIN) - Review.ART_RECT.position
	var field := Rect2i(origin, Review.GRID * Review.TILE)
	var overhang := canopy.get_used_rect().intersection(field)
	_check(canopy.get_size() == Review.ART_RECT.size, "Layer matches arena framing")
	_check(canopy.get_region(field).get_used_rect().has_area(), "Foliage is visible above the tiles")
	_check(overhang.position.y == origin.y and overhang.end.y <= origin.y + Review.TILE, "Overhang into the first row")
	_check(canopy.get_pixelv(field.get_center()).a == 0.0, "Clear central play area")
	var moss: Image = scene.moss_atlas.get_image()
	var extent := ReviewV4.MOSS_FRAME
	var half := extent / 2
	var signatures := {}
	var joint_crossings := 0
	for index in ReviewV4.MOSS_JOINTS.size():
		var frame := moss.get_region(Rect2i(index * extent, 0, extent, extent))
		_check(frame.get_used_rect().has_area() and frame.get_pixel(0, 0).a == 0.0, "Moss has a transparent background · %d" % index)
		signatures[frame.get_data().hex_encode().sha256_text()] = true
		var quadrants := 0
		for y in [0, half]:
			for x in [0, half]:
				var corner := frame.get_region(Rect2i(x, y, half, half))
				quadrants += int(corner.get_used_rect().has_area())
		joint_crossings += int(quadrants >= 2)
	_check(signatures.size() == ReviewV4.MOSS_JOINTS.size(), "Each moss pattern is distinct")
	_check(joint_crossings >= 3, "Several moss patterns cross the tile joints")


func _check_walls() -> void:
	super._check_walls()
	_check(scene.wall_pieces.size() == 6, "Six distinct wall paintings")
	var signatures := {}
	for index in scene.wall_pieces:
		var image: Image = scene.wall_pieces[index].get_image()
		var spec: Dictionary = ReviewV4.WALL_PIECES[index]
		var authored := Image.load_from_file(ReviewV4.V4_ART_ROOT + "walls/" + str(spec["file"]))
		_check(authored.get_data() == image.get_data(), "Godot displays the unchanged PNG")
		signatures[image.get_data().hex_encode().sha256_text()] = true
		if spec["cells"].size() == 3:
			var open_cell := Vector2i(1, 1) if index == 2 else Vector2i(0, 1)
			var open_center := Vector2i(Review.center_of(open_cell) - ReviewV4.WALL_ART_OFFSET)
			_check(image.get_pixelv(open_center).a == 0.0, "Open cell at the corner")
	_check(signatures.size() == 6, "All paintings are distinct")
	var sample := Image.create_empty(108, 68, false, Image.FORMAT_RGBA8)
	sample.fill_rect(Rect2i(52, 10, 2, 4), Color.WHITE)
	sample.fill_rect(Rect2i(100, 20, 2, 4), Color.WHITE)
	var contacts := ReviewV4.east_contact_rows(sample, [Vector2i.ZERO, Vector2i.RIGHT])
	_check(contacts.size() == 1 and contacts.get(Vector2i(2, 0)) == PackedInt32Array([16, 17, 18, 19]), "Joint follows the silhouette without extending under the wall or covering an internal seam")
	scene._select_review_mode(2)
	var cells: Array = scene.arena_wall_cells()
	var unique := {}
	for cell in cells:
		unique[cell] = true
		_check(Rect2i(Vector2i.ZERO, Review.GRID).has_point(cell), "Footprint is within the arena")
		_check(not Review.FOOD_CELLS.values().has(cell), "Food cell is unobstructed")
	_check(unique.size() == cells.size() and cells.size() == 12, "Six pieces occupy twelve distinct cells")
	_check(scene.wall_piece_shadows.size() == 6 and scene.finished_border_shadows.size() == 2,
		"Ground shadow for every piece and continuous wall run")
	scene._select_review_mode(0)


func _pass_message() -> String:
	return "PASS arena review v4 · tiles, walls, foreground, centered main food volume and stepped shadows"


func _check_food() -> void:
	scene.set_actor_pixel_style(false)
	super._check_food()
	scene.set_actor_pixel_style(true)
	_check(scene.food_assets.size() == Review.FOOD_CELLS.size(), "Three retouched paintings loaded")
	for id: String in scene.food_assets:
		var asset: Dictionary = scene.food_assets[id]
		var texture: Texture2D = asset["texture"]
		var body: Rect2 = asset["body_bounds"]
		var painted := Rect2(asset["bounds"])
		var tile := Review.rect_of(Review.FOOD_CELLS[id])
		var position: Vector2 = scene.food_position(id)
		_check(texture.get_size() == Vector2(56, 56) and maxi(int(painted.size.x), int(painted.size.y)) == 49, "Retouched food scale · " + id)
		_check(body.has_area() and painted.grow(0.001).encloses(body), "Main volume fits the painting · " + id)
		_check(body.get_center().distance_to(painted.get_center()) > 1.0, "Appendages do not control placement · " + id)
		_check((position + body.get_center()).distance_to(tile.get_center()) < 0.001, "New painting is centered on the cell · " + id)
		_check(not tile.encloses(Rect2(position + painted.position, painted.size)), "Retouched painting visibly overflows · " + id)
		_check(asset["outline"].get_image().get_used_rect() == Rect2i(painted).grow(1)
			and asset["ground_shadow"].get_image().get_used_rect().has_area(), "Outer outline and separate shadow · " + id)


func _check_charlie() -> void:
	super._check_charlie()
	var east: Dictionary = scene.charlie_assets["e"]
	var original: Image = east["original_texture"].get_image()
	var finished: Image = east["texture"].get_image()
	_check(original.get_size() == finished.get_size() and original.get_data() != finished.get_data(), "Distinct East painting at the same dimensions")
	var alpha_matches := true
	for y in original.get_height():
		for x in original.get_width():
			alpha_matches = alpha_matches and original.get_pixel(x, y).a == finished.get_pixel(x, y).a
	_check(alpha_matches, "East master preserves the silhouette pixel for pixel")


func _check_controls() -> void:
	super._check_controls()
	var paint := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	paint.fill(Color("647b42"))
	paint.set_pixel(1, 1, Color("849f57"))
	var clustered := ReviewV4.cluster_actor_pixels(paint)
	_check(clustered.get_pixel(1, 1) == paint.get_pixel(0, 0), "Flat color uses the exact sample")
	paint.set_pixel(1, 0, Color.TRANSPARENT)
	_check(ReviewV4.cluster_actor_pixels(paint).get_data() == paint.get_data(), "Outline stays on the original pixel")
	var paint_strip := Image.create_empty(96, 24, false, Image.FORMAT_RGBA8)
	paint_strip.fill_rect(Rect2i(8, 6, 80, 12), Color.WHITE)
	var ink := ReviewV4.silhouette_ink(paint_strip)
	_check(ink.get_used_rect() == Rect2i(7, 5, 82, 14) and ink.get_pixel(45, 17).a == 0.0,
		"Outer outline is one pixel wide and leaves painted pixels uncovered")
	_check(ink.get_pixel(45, 18).a > ink.get_pixel(45, 5).a, "Outline is stronger on the shadow side")
	_check(ReviewV4.silhouette_ink(paint_strip, false).get_pixel(45, 18).a == 0.0,
		"Charlie retains the painted lower edge")
	paint.set_pixel(0, 0, Color("223f29"))
	paint.set_pixel(0, 1, Color("bcde8b"))
	var contrasted := ReviewV4.contrast_paint(paint)
	_check(contrasted.get_pixel(0, 0).get_luminance() < paint.get_pixel(0, 0).get_luminance()
		and contrasted.get_pixel(0, 1).get_luminance() > paint.get_pixel(0, 1).get_luminance()
		and contrasted.get_pixel(1, 0).a == 0.0, "Local contrast increases without changing alpha")
	var cast := ReviewV4.charlie_ground_shadow(paint_strip, Vector2(77, 12), "e")
	var padding := ReviewV4.SHADOW_PADDING
	var near_body := cast.get_region(Rect2i(Vector2i(9, 17) + padding, Vector2i(11, 12)))
	var body_depths := {}
	for x in near_body.get_width():
		var column := near_body.get_region(Rect2i(x, 0, 1, near_body.get_height()))
		body_depths[column.get_used_rect().end.y] = true
	_check(body_depths.size() > 1, "Shadow edge varies beneath a straight body")
	var head_core := cast.get_pixelv(Vector2i(77, 26) + padding).a
	var head_edge := cast.get_pixelv(Vector2i(77, 32) + padding).a
	var muzzle_core := cast.get_pixelv(Vector2i(83, 26) + padding).a
	_check(head_core >= 0.46 and head_core <= 0.55 and head_edge > 0.0 and head_edge < head_core * 0.7,
		"Moderate shadow core under the jaw fades toward the fringe")
	_check(muzzle_core < head_core, "Cast softens near the tip of the muzzle")
	_check(cast.get_pixelv(Vector2i(87, 26) + padding).a < head_core * 0.5, "Head shadow narrows near the edge")
	var charlie_side := cast.get_pixelv(Vector2i(7, 22) + padding).a
	var charlie_fringe := cast.get_pixelv(Vector2i(4, 22) + padding).a
	_check(charlie_fringe > 0.12 and charlie_side > charlie_fringe, "Shadow extends past Charlie and fades")
	var ground := ReviewV4.food_ground_shadow(paint_strip, Rect2(12, 6, 20, 12))
	_check(ground.get_pixelv(Vector2i(20, 19) + padding).a >= 0.82, "Dense shadow at the food edge")
	_check(ground.get_used_rect().get_center().x == 22 + padding.x, "Food shadow is centered on the south axis")
	var food_side := ground.get_pixelv(Vector2i(11, 20) + padding).a
	var food_fringe := ground.get_pixelv(Vector2i(7, 20) + padding).a
	_check(food_fringe > 0.12 and food_side > food_fringe and ground.get_pixelv(Vector2i(36, 20) + padding).a > 0.12,
		"Shadow extends to both sides with denser contact")
	_check(ground.get_pixelv(Vector2i(50, 19) + padding).a == 0.0, "Appendages stay outside the contact shadow")
	var wall := ReviewV4.wall_ground_shadow(paint_strip)
	_check(wall.get_used_rect().get_center().x == 48 + padding.x and wall.get_used_rect().end.y <= 32 + padding.y,
		"Wall shadow extends fourteen pixels south")
	_check(wall.get_pixelv(Vector2i(48, 18) + padding).a >= 0.81 and wall.get_pixelv(Vector2i(48, 28) + padding).a < 0.5,
		"Dense contact below the wall with a lighter edge")
	paint_strip.fill_rect(Rect2i(8, 17, 80, 1), Color.TRANSPARENT)
	var wall_blocks := ReviewV4.shadow_texture(ReviewV4.wall_ground_shadow(paint_strip)).get_image()
	var contact := Vector2i(48, 17) + padding
	_check(wall_blocks.get_pixelv(contact).a >= 0.80 and wall_blocks.get_pixelv(contact).a >= wall_blocks.get_pixelv(contact + Vector2i.DOWN).a,
		"No light fringe before the shadow band")
	var shadows: Array = [scene.canopy_shadow]
	shadows.append_array(scene.wall_piece_shadows.values())
	shadows.append_array(scene.finished_border_shadows.values())
	for asset: Dictionary in scene.food_assets.values() + scene.charlie_assets.values():
		shadows.append(asset.get("ground_shadow", asset.get("shadow")))
	for texture: Texture2D in shadows:
		_check(_matches_shadow_palette(texture.get_image()), "Consistent tint, levels and three-pixel spacing")
	var actor_shadow: Texture2D = scene.charlie_assets["e"]["shadow"]
	scene.set_actor_pixel_style(false)
	_check(scene.charlie_assets["e"]["shadow"] == actor_shadow, "Switching sprites preserves the lighting")
	scene.set_actor_pixel_style(true)
	_check_reference_pose()


func _check_reference_pose() -> void:
	var walls: Array = scene.arena_wall_cells().duplicate()
	scene._select_review_mode(3)
	_check(scene.show_comparison_pose and scene.arena_wall_cells() == walls,
		"Comparison retains both walls from the panel")
	var texture: Texture2D = scene.comparison_assets[true]["texture"]
	var pose := texture.get_image()
	for point in [Vector2i(111, 420), Vector2i(167, 297), Vector2i(230, 220),
		Vector2i(304, 270), Vector2i(360, 314), Vector2i(482, 309)]:
		_check(pose.get_pixelv(point).a > 0.5, "Painted landmark on the reference pose · " + str(point))
	for strip in [Rect2i(172, 270, 10, 120), Rect2i(289, 265, 10, 27)]:
		_check(not _has_belly_color(pose.get_region(strip)), "Vertical sections show dorsal scales")
	var outer_edges := {}
	for y in range(285, 390):
		var cross_section := pose.get_region(Rect2i(145, y, 44, 1)).get_used_rect()
		outer_edges[cross_section.position.x] = true
	var edges: Array = outer_edges.keys()
	_check(edges.max() - edges.min() in range(1, 5), "Vertical section remains straight with slight relief")
	_check(_has_belly_color(pose.get_region(Rect2i(205, 224, 45, 10))), "Belly remains visible in profile")
	var source := Image.load_from_file(ReviewV4.V4_ART_ROOT + "charlie-east-finish-v1.png")
	var corrected := ReviewV4.ComparisonPose.single_belly_outline(source)
	_check(corrected.get_pixel(300, 42).get_luminance() > source.get_pixel(300, 42).get_luminance() + 0.10
		and corrected.get_pixel(300, 44) == source.get_pixel(300, 44), "Inner line joins the belly while the outer outline remains readable")
	for id: String in scene.food_assets:
		var body: Rect2 = scene.food_assets[id]["body_bounds"]
		var target := ReviewV4.ComparisonPose.from_panel(ReviewV4.ComparisonPose.FOOD_CENTERS[id])
		_check((scene.food_position(id) + body.get_center()).distance_to(target) < 0.001,
			"Food aligns with the reference volume · " + id)
	scene._select_review_mode(0)
	_check(not scene.show_comparison_pose and scene.food_center("rosehip") == Review.center_of(Review.FOOD_CELLS["rosehip"]),
		"Returning to the arena restores the cell centers")


func _has_belly_color(image: Image) -> bool:
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			if color.a > 0.5 and color.r > color.g + 0.066 and color.g > color.b + 0.026 and color.get_luminance() > 0.34:
				return true
	return false


func _matches_shadow_palette(image: Image) -> bool:
	var used := image.get_used_rect()
	var step := ReviewV4.SHADOW_PIXEL
	var grid := Vector2i.ONE * step
	if not used.has_area() or used.position % grid != Vector2i.ZERO or used.size % grid != Vector2i.ZERO:
		return false
	for y in range(used.position.y, used.end.y, step):
		for x in range(used.position.x, used.end.x, step):
			var color := image.get_pixel(x, y)
			for dy in step:
				for dx in step:
					if color != image.get_pixel(x + dx, y + dy):
						return false
			if color.a == 0.0:
				continue
			var tint := Color(color, 1.0)
			if not tint.is_equal_approx(ReviewV4.FLOOR_SHADOW_TINT):
				return false
			var valid_level := false
			for level: float in ReviewV4.SHADOW_LEVELS:
				valid_level = valid_level or absf(color.a - level) < 1.0 / 255
			if not valid_level:
				return false
	return true
