extends "res://presentation/arena_review.gd"
## Art review using the continuous forest border and the painted floor variants.

const REVISED_ART_ROOT := "res://art/exports/arena-review-v2/"
const FLOOR_COUNT := 8
const MOSS_START := 6
const FOOD_DRAW_EXTENT := 34
const FOOD_ALPHA_CUTOFF := 0.62
const FOOD_INK := Color("180f1c")
const BODY_CAST := Vector2(1, 2)
const HEAD_CAST := Vector2(7, 14)
const SHADOW_PADDING := Vector2i(6, 6)
const SHADOW_TINT := Color("1a1428")

const HEADINGS := {"e": Vector2.RIGHT, "w": Vector2.LEFT, "n": Vector2.UP, "s": Vector2.DOWN}
## The collars sit at different distances from the visual anchors in each painting.
const NECK_TRANSITION := {"e": Vector2(-56, -20), "w": Vector2(-41, -14), "n": Vector2(-36, -13), "s": Vector2(-34, -12)}

var forest_rim: Texture2D


func _load_terrain() -> void:
	_load_floor_tiles(REVISED_ART_ROOT)
	_load_forest_rim()


func _load_forest_rim() -> void:
	forest_rim = _load_texture(REVISED_ART_ROOT + "forest-rim.png")
	if forest_rim != null and forest_rim.get_size() != Vector2(ART_RECT.size):
		issues.append("Expected border dimensions · 744 × 764 px")


func _load_floor_tiles(directory: String) -> void:
	for index in FLOOR_COUNT:
		var texture := _load_texture(directory + "tiles/floor_%d.png" % index)
		if texture != null:
			floor_textures.append(texture)


func _load_wall_tiles() -> void:
	_load_wall_materials(REVISED_ART_ROOT, true)


static func floor_variant(cell: Vector2i) -> int:
	var hash := posmod(cell.x * 241 + cell.y * 197 + cell.x * cell.y * 53, 251)
	if hash % 15 == 0:
		return MOSS_START + hash % (FLOOR_COUNT - MOSS_START)
	return hash % MOSS_START


func floor_index(cell: Vector2i) -> int:
	return floor_variant(cell)


func _draw_floor(cell: Vector2i, bounds: Rect2, tone: Color) -> void:
	if floor_textures.size() != FLOOR_COUNT:
		return
	var rect := rect_of(cell)
	var visible_rect := rect.intersection(bounds)
	if visible_rect.has_area():
		var region := Rect2(visible_rect.position - rect.position, visible_rect.size)
		draw_texture_rect_region(floor_textures[floor_index(cell)], visible_rect, region, tone)


func _draw_decoration() -> void:
	if forest_rim != null:
		draw_texture(forest_rim, Vector2(ART_RECT.position) - ORIGIN)


func _prepare_food_sprite(sprite: Image) -> Image:
	return _scale_food_sprite(sprite, FOOD_DRAW_EXTENT, TILE)


static func _opaque_food_sprite(sprite: Image) -> Image:
	var cleaned := Image.create_empty(sprite.get_width(), sprite.get_height(), false, Image.FORMAT_RGBA8)
	for y in sprite.get_height():
		for x in sprite.get_width():
			var pixel := sprite.get_pixel(x, y)
			if pixel.a >= FOOD_ALPHA_CUTOFF:
				cleaned.set_pixel(x, y, Color(pixel, 1.0))
	return cleaned


static func _scale_food_sprite(sprite: Image, extent: int, canvas_size: int) -> Image:
	var cleaned := _opaque_food_sprite(sprite)
	var bounds := cleaned.get_used_rect()
	var canvas := Image.create_empty(canvas_size, canvas_size, false, Image.FORMAT_RGBA8)
	if not bounds.has_area():
		return canvas
	var food := cleaned.get_region(bounds)
	var factor := float(extent) / maxi(bounds.size.x, bounds.size.y)
	var size := Vector2i((Vector2(bounds.size) * factor).round())
	food.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	canvas.blit_rect(food, Rect2i(Vector2i.ZERO, size), (Vector2i(canvas_size, canvas_size) - size) / 2)
	return canvas


func _make_food_outline(sprite: Image) -> Image:
	var outline := Image.create_empty(sprite.get_width(), sprite.get_height(), false, Image.FORMAT_RGBA8)
	var bounds := Rect2i(Vector2i.ZERO, sprite.get_size())
	for y in sprite.get_height():
		for x in sprite.get_width():
			var point := Vector2i(x, y)
			if sprite.get_pixelv(point).a > 0.0:
				continue
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var neighbor := point + Vector2i(dx, dy)
					if bounds.has_point(neighbor) and sprite.get_pixelv(neighbor).a > 0.0:
						outline.set_pixelv(point, FOOD_INK)
			# Only the ground-facing edge gets a short, low-contrast continuation.
			var lower_edge := point - Vector2i(0, 2)
			if outline.get_pixelv(point).a == 0.0 and bounds.has_point(lower_edge) and sprite.get_pixelv(lower_edge).a > 0.0:
				outline.set_pixelv(point, Color(FOOD_INK, 0.26))
	return outline


static func cast_height(point: Vector2, anchor: Vector2, key: String) -> float:
	var heading: Vector2 = HEADINGS[key]
	var transition: Vector2 = NECK_TRANSITION[key]
	return smoothstep(transition.x, transition.y, (point - anchor).dot(heading))


static func cast_offset(height: float) -> Vector2:
	return BODY_CAST.lerp(HEAD_CAST, height)


func _load_charlie_direction(key: String, path: String, metadata: Dictionary) -> void:
	super._load_charlie_direction(key, path, metadata)
	if charlie_assets.has(key):
		var asset: Dictionary = charlie_assets[key]
		var texture: Texture2D = asset["texture"]
		asset["shadow"] = _bake_shadow(texture.get_image(), asset["anchor"], key)


static func _bake_shadow(source: Image, anchor: Vector2, key: String) -> Texture2D:
	var dimensions := source.get_size() + Vector2i(HEAD_CAST) + SHADOW_PADDING * 2
	var alpha := PackedByteArray()
	alpha.resize(dimensions.x * dimensions.y)
	for y in source.get_height():
		for x in source.get_width():
			var source_alpha := source.get_pixel(x, y).a
			if source_alpha < 0.5:
				continue
			var source_point := Vector2(x, y)
			var height := cast_height(source_point, anchor, key)
			var point := Vector2i((source_point + cast_offset(height)).round()) + SHADOW_PADDING
			var radius := lerpf(1.3, 4.7, height)
			var extent := ceili(radius)
			var opacity := lerpf(0.48, 0.43, height) * source_alpha
			for dy in range(-extent, extent + 1):
				for dx in range(-extent, extent + 1):
					var distance := Vector2(dx, dy).length()
					var strength := 1.0 - smoothstep(0.0, radius, distance)
					var index := (point.y + dy) * dimensions.x + point.x + dx
					alpha[index] = maxi(alpha[index], roundi(opacity * strength * 255))
	var shadow := Image.create_empty(dimensions.x, dimensions.y, false, Image.FORMAT_RGBA8)
	for y in dimensions.y:
		for x in dimensions.x:
			shadow.set_pixel(x, y, Color(SHADOW_TINT, alpha[y * dimensions.x + x] / 255.0))
	return ImageTexture.create_from_image(shadow)


func charlie_shadow_center() -> Vector2:
	return charlie_center() + HEAD_CAST


func _body_cast_guide() -> Vector2:
	return BODY_CAST


func _draw_charlie() -> void:
	if not charlie_assets.has(direction):
		return
	var asset: Dictionary = charlie_assets[direction]
	var position := charlie_top_left()
	if show_shadows:
		draw_texture(asset["shadow"], position - Vector2(SHADOW_PADDING))
	var outline: Texture2D = asset.get("outline")
	if outline != null:
		draw_texture(outline, position)
	draw_texture(asset["texture"], position)


func _draw_guides() -> void:
	super._draw_guides()
	if charlie_assets.has(direction):
		var heading: Vector2 = HEADINGS[direction]
		var body_center := charlie_center() - heading * 75
		draw_circle(body_center, 2.0, Color("f2d48a"))
		draw_line(body_center, body_center + _body_cast_guide(), Color("f2d48a"), 1.0)
