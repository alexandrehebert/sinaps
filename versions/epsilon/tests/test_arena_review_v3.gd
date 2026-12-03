extends "res://tests/test_arena_review_v2.gd"

const SceneV3 := preload("res://presentation/arena_review_v3.tscn")
const ReviewV3 := preload("res://presentation/arena_review_v3.gd")


func _scene_to_test() -> PackedScene:
	return SceneV3


func _food_canvas_size() -> int:
	return ReviewV3.FOOD_V3_CANVAS


func _food_extent() -> int:
	return ReviewV3.FOOD_V3_EXTENT


func _check_food() -> void:
	super._check_food()
	for id: String in scene.food_assets:
		var asset: Dictionary = scene.food_assets[id]
		var outline: Image = asset["outline"].get_image()
		var position: Vector2 = scene.food_position(id)
		var painted := outline.get_used_rect()
		var drawn := Rect2(position + Vector2(painted.position), Vector2(painted.size))
		var tile := Review.rect_of(Review.FOOD_CELLS[id])
		_check(not tile.encloses(drawn), "Visible overflow around a single anchor · " + id)
		_check(Rect2i(Vector2i.ONE, Vector2i.ONE * (_food_canvas_size() - 2)).encloses(painted), "Complete outline within its canvas · " + id)


func _check_walls() -> void:
	super._check_walls()
	var expected := [
		Vector2i(9, 0), Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(13, 0),
		Vector2i(0, 11), Vector2i(1, 11), Vector2i(2, 11), Vector2i(3, 11),
	]
	_check(scene.arena_wall_cells() == expected, "Five cells at the top and four at the bottom, matching the first board")
	_check(scene.border_textures.size() == 2, "Two unique wall runs loaded")
	_check(scene.border_shadows.size() == 2, "Two separate wall shadows")
	for run: Dictionary in ReviewV3.BORDER_RUNS:
		var start: Vector2i = run["cell"]
		var texture: Texture2D = scene.border_textures[start]
		var footprint := Vector2i(int(run["length"]) * Review.TILE, Review.TILE)
		var image := texture.get_image()
		var shadow: Texture2D = scene.border_shadows[start]
		var disk := Image.load_from_file(ReviewV3.V3_ART_ROOT + "walls/" + str(run["file"]))
		_check(disk != null and image.get_data() == disk.get_data(), "Original wall displayed unchanged · " + str(start))
		_check(image.get_width() > footprint.x and image.get_height() > footprint.y, "Visual margin around the wall · " + str(start))
		_check(shadow.get_size() == texture.get_size() and shadow.get_image().get_used_rect().has_area(), "Original shadow shares the anchor · " + str(start))
		var drawn := Rect2(Review.rect_of(start).position + ReviewV3.WALL_ART_OFFSET, texture.get_size())
		var occupied := Rect2(Review.rect_of(start).position, Vector2(footprint))
		_check(drawn.encloses(occupied), "Wall aligns across its full footprint · " + str(start))


func _pass_message() -> String:
	return "PASS arena review v3 · 8 tiles, 2 painted wall runs across 9 cells, 3 centered 49 px foods with overflow and complete outlines, generic gallery and shadows"
