extends SceneTree
## Verifies the static review contracts. Art fidelity is checked on native captures.

const Scene := preload("res://presentation/arena_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const WALL_EXPORT := Review.ART_ROOT + "walls/"
const FULL_TILE := Rect2i(0, 0, Review.TILE, Review.TILE)

var failures := PackedStringArray()
var scene: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _scene_to_test() -> PackedScene:
	return Scene


func _wall_export_path() -> String:
	return WALL_EXPORT


func _check_floor() -> void:
	var bounds := Rect2(Vector2.ZERO, Vector2(Review.GRID * Review.TILE))
	_check(bounds.size == Vector2(672, 576), "14 × 12 grid footprint")
	_check(Rect2(Review.ART_RECT).encloses(Rect2(Review.ORIGIN, bounds.size)), "Terrain fits the native frame")
	_check(scene.floor_textures.size() == 4, "Four painted tiles available")
	for texture: Texture2D in scene.floor_textures:
		_check(texture.get_size() == Vector2(48, 48), "Square tile at native size")
	for cell: Vector2i in Review.ARENA_WALLS:
		_check(bounds.encloses(Review.rect_of(cell)), "wall cell outside the grid · " + str(cell))
		_check(Review.rect_of(cell).get_center() == Review.center_of(cell), "Incorrect cell center")


func _check_walls() -> void:
	_check(scene.wall_tiles.size() == 16, "16 connection textures")
	var signatures := {}
	for mask: int in scene.wall_tiles:
		var texture: Texture2D = scene.wall_tiles[mask]
		var image := texture.get_image()
		_check(image.get_used_rect() == FULL_TILE, "Full tile footprint · %d" % mask)
		var data := image.get_data()
		signatures[data.hex_encode().sha256_text()] = true
		var disk := Image.load_from_file(_wall_export_path() + "neighbors-%02d.png" % mask)
		_check(disk != null and disk.get_data() == data, "sprite PNG identique au rendu · %d" % mask)
	_check(signatures.size() == 16, "Distinct connection textures")
	_check(Review.wall_mask([Vector2i.ZERO, Vector2i.RIGHT], Vector2i.ZERO) == Review.WALL_EAST, "East end")
	_check(Review.wall_mask([Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN], Vector2i.ZERO) == Review.WALL_NORTH | Review.WALL_SOUTH, "Vertical join")
	_check(Review.wall_mask([Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN], Vector2i.ZERO) == Review.WALL_EAST | Review.WALL_SOUTH, "Corner join")
	for index in Review.WALL_SAMPLE_FILES.size():
		var cells: Array = Review.WALL_SAMPLES.values()[index]
		var base: String = Review.WALL_SAMPLE_FILES[index]
		var composition := scene.assembled_wall_image(cells) as Image
		var disk := Image.load_from_file(_wall_export_path() + base + ".png")
		_check(disk != null and disk.get_size() == composition.get_size() and disk.get_data() == composition.get_data(), "Assembled piece on disk · " + base)
		var size := composition.get_size() / Review.TILE
		for y in size.y:
			for x in size.x:
				var cell := Vector2i(x, y)
				var tile := composition.get_region(Rect2i(cell * Review.TILE, FULL_TILE.size))
				var expected := FULL_TILE if cells.has(cell) else Rect2i()
				_check(tile.get_used_rect() == expected, "Explicit block footprint " + base + " · " + str(cell))


func _food_canvas_size() -> int:
	return Review.TILE


func _check_food() -> void:
	_check(scene.food_assets.size() == Review.FOOD_CELLS.size(), "Three biome foods")
	for id: String in scene.food_assets:
		var cell: Vector2i = Review.FOOD_CELLS[id]
		var asset: Dictionary = scene.food_assets[id]
		var texture: Texture2D = asset["texture"]
		var outline: Texture2D = asset["outline"]
		var image := texture.get_image()
		var ink := outline.get_image()
		var frame_size := _food_canvas_size()
		var position: Vector2 = scene.food_position(id)
		var body: Rect2 = asset["body_bounds"]
		var measured := body.get_center() if body.has_area() else Vector2(image.get_used_rect().get_center())
		_check(texture.get_size() == Vector2(frame_size, frame_size), "canvas alimentaire valide · " + id)
		_check((position + measured).distance_to(Review.center_of(cell)) <= (0.001 if body.has_area() else 1.5), "Food is centered · " + id)
		_check(not scene.arena_wall_cells().has(cell), "food outside the walls · " + id)
		_check(ink.get_used_rect().has_area(), "Outline is drawn · " + id)
		var unobstructed := true
		for y in frame_size:
			for x in frame_size:
				if ink.get_pixel(x, y).a > 0 and image.get_pixel(x, y).a >= 0.55:
					unobstructed = false
		_check(unobstructed, "Outline is outside the painting · " + id)


func _head_cast() -> Vector2:
	return Vector2(Review.WORLD_SHADOW_OFFSET)


func _check_charlie() -> void:
	_check(scene.charlie_assets.size() == 4, "Four directional paintings loaded")
	for key: String in scene.charlie_assets:
		scene.set_direction(key)
		var asset: Dictionary = scene.charlie_assets[key]
		var texture: Texture2D = asset["texture"]
		var image := texture.get_image()
		var position: Vector2 = scene.charlie_top_left()
		var center: Vector2 = scene.charlie_center()
		var anchor: Vector2 = asset["anchor"]
		_check((position + anchor).distance_to(center) <= 0.71, "Anchor at the cell center within pixel rounding · " + key)
		_check(scene.charlie_shadow_center() - center == _head_cast(), "Shadow aligned with the ground axes · " + key)
		_check(_sprite_is_clear(image, position), "Silhouette stays inside the grid and clear of bricks and food · " + key)


func _sprite_is_clear(image: Image, position: Vector2) -> bool:
	var bounds := Rect2i(Vector2i.ZERO, Review.GRID)
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a < 0.55:
				continue
			var at := (position + Vector2(x, y)) / float(Review.TILE)
			var cell := Vector2i(at.floor())
			if not bounds.has_point(cell) or scene.arena_wall_cells().has(cell) or Review.FOOD_CELLS.values().has(cell):
				return false
	return true


func _check_controls() -> void:
	scene.set_grid(true)
	scene.set_shadows(false)
	scene.set_wall_gallery(true)
	_check(scene.show_grid and not scene.show_shadows and scene.show_walls, "Guides, shadows and gallery are independent")
	scene.set_wall_gallery(false)
	scene.set_direction("e")
	_check(scene.direction == "e" and not scene.show_walls, "Returns to the pilot pose")


func _pass_message() -> String:
	return "PASS arena review · 14 × 12 grid at 48 px, 16 connections, 8 PNG pieces, 3 outlines, 4 directions, ground-aligned shadows, guides and gallery"


func _run() -> void:
	scene = _scene_to_test().instantiate()
	root.add_child(scene)
	for issue: String in scene.issues:
		failures.append(issue)
	if failures.is_empty():
		_check_floor()
		_check_walls()
		_check_food()
		_check_charlie()
		_check_controls()
	if failures.is_empty():
		print(_pass_message())
	else:
		for failure: String in failures:
			push_error(failure)
	quit(0 if failures.is_empty() else 1)
