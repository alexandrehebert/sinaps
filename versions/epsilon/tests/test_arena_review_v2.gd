extends "res://tests/test_arena_review.gd"

const SceneV2 := preload("res://presentation/arena_review_v2.tscn")
const ReviewV2 := preload("res://presentation/arena_review_v2.gd")


func _scene_to_test() -> PackedScene:
	return SceneV2


func _wall_export_path() -> String:
	return ReviewV2.REVISED_ART_ROOT + "walls/"


func _head_cast() -> Vector2:
	return ReviewV2.HEAD_CAST


func _check_floor() -> void:
	_check(scene.floor_textures.size() == ReviewV2.FLOOR_COUNT, "Eight painted tiles available")
	for texture: Texture2D in scene.floor_textures:
		_check(texture.get_size() == Vector2(48, 48), "Square tile at native size")
	var rim: Image = scene.forest_rim.get_image()
	var core := Rect2i(Vector2i(Review.ORIGIN) - Review.ART_RECT.position, Review.GRID * Review.TILE)
	_check(core.size == Vector2i(672, 576), "14 × 12 grid footprint")
	_check(rim.get_used_rect() == Rect2i(Vector2i.ZERO, Review.ART_RECT.size), "Border matches frame dimensions")
	_check(not rim.get_region(core).get_used_rect().has_area(), "Transparent grid center in the border")
	var outer_opaque := true
	for y in rim.get_height():
		for x in rim.get_width():
			if not core.has_point(Vector2i(x, y)):
				outer_opaque = outer_opaque and rim.get_pixel(x, y).a == 1.0
	_check(outer_opaque, "Perimeter is fully painted")
	var moss_cells := 0
	for y in Review.GRID.y:
		for x in Review.GRID.x:
			if ReviewV2.floor_variant(Vector2i(x, y)) >= ReviewV2.MOSS_START:
				moss_cells += 1
	_check(moss_cells >= 4 and moss_cells <= 16, "Moss appears in selected tile corners")


func _food_extent() -> int:
	return ReviewV2.FOOD_DRAW_EXTENT


func _check_food() -> void:
	super._check_food()
	for id: String in scene.food_assets:
		var sprite: Image = scene.food_assets[id]["texture"].get_image()
		var outline: Image = scene.food_assets[id]["outline"].get_image()
		var size := sprite.get_used_rect().size
		_check(maxi(size.x, size.y) == _food_extent(), "Food painting at review scale · " + id)
		var clean_alpha := true
		var solid_stroke := true
		for y in sprite.get_height():
			for x in sprite.get_width():
				var color := sprite.get_pixel(x, y)
				clean_alpha = clean_alpha and (color.a == 0.0 or color.a == 1.0)
				if color.a == 1.0:
					for delta: Vector2i in Review.WALL_DIRECTIONS:
						var point := Vector2i(x, y) + delta
						if sprite.get_pixelv(point).a == 0.0:
							var ink := outline.get_pixelv(point)
							solid_stroke = solid_stroke and ink.a == 1.0 and ink.get_luminance() < 0.12
		_check(clean_alpha, "Silhouette is free of translucent fringes · " + id)
		_check(solid_stroke, "filet sombre opaque continu · " + id)


func _check_charlie() -> void:
	super._check_charlie()
	_check(ReviewV2.HEAD_CAST.length() > ReviewV2.BODY_CAST.length() * 3.0, "Head casts a longer shadow")
	_check(is_zero_approx(ReviewV2.HEAD_CAST.cross(ReviewV2.BODY_CAST)), "Shared light direction")
	for key: String in scene.charlie_assets:
		var asset: Dictionary = scene.charlie_assets[key]
		var anchor: Vector2 = asset["anchor"]
		var heading: Vector2 = ReviewV2.HEADINGS[key]
		var transition: Vector2 = ReviewV2.NECK_TRANSITION[key]
		var torso := anchor + heading * (transition.x - 5.0)
		var neck := anchor + heading * ((transition.x + transition.y) * 0.5)
		_check(ReviewV2.cast_height(torso, anchor, key) == 0.0, "Body height · " + key)
		_check(is_equal_approx(ReviewV2.cast_height(neck, anchor, key), 0.5), "Gradual rise at the neck · " + key)
		_check(ReviewV2.cast_height(anchor, anchor, key) == 1.0, "Head height · " + key)
		var shadow: Image = asset["shadow"].get_image()
		_check(shadow.get_used_rect().has_area(), "Composited shadow silhouette · " + key)


func _pass_message() -> String:
	return "PASS arena review v2 · 14 × 12 grid, 8 tiles, continuous border, 24 brick PNGs, 3 opaque outlines and 4 head shadows distinct from the body"
