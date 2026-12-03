extends "res://presentation/arena_review_v2.gd"
## Art review with the first illustration's two intact stone walls.

const V3_ART_ROOT := "res://art/exports/arena-review-v3/"
const FOOD_V3_EXTENT := 49
const FOOD_V3_CANVAS := 56
const WALL_ART_OFFSET := Vector2(-6, -4)
const BORDER_RUNS := [
	{"cell": Vector2i(9, 0), "length": 5, "file": "border-top.png"},
	{"cell": Vector2i(0, 11), "length": 4, "file": "border-bottom.png"},
]

var border_textures: Dictionary = {}
var border_shadows: Dictionary = {}
var border_cells: Array[Vector2i] = []


func _load_terrain() -> void:
	_load_floor_tiles(V3_ART_ROOT)
	_load_forest_rim()


func _load_wall_tiles() -> void:
	super._load_wall_tiles()
	for run: Dictionary in BORDER_RUNS:
		var start: Vector2i = run["cell"]
		var path := V3_ART_ROOT + "walls/" + str(run["file"])
		var texture := _load_texture(path)
		var shadow := _load_texture(path.get_basename() + "-shadow.png")
		if texture != null:
			border_textures[start] = texture
		if shadow != null:
			border_shadows[start] = shadow
		for index in int(run["length"]):
			border_cells.append(start + Vector2i(index, 0))


func _build_ui() -> void:
	super._build_ui()
	_mode_button.set_item_text(1, "Generic brick kit")


func _prepare_food_sprite(sprite: Image) -> Image:
	return _scale_food_sprite(sprite, FOOD_V3_EXTENT, FOOD_V3_CANVAS)


func arena_wall_cells() -> Array:
	return border_cells


func _draw_arena_walls() -> void:
	if show_shadows:
		for start: Vector2i in border_shadows:
			draw_texture(border_shadows[start], rect_of(start).position + WALL_ART_OFFSET)
	for start: Vector2i in border_textures:
		draw_texture(border_textures[start], rect_of(start).position + WALL_ART_OFFSET)
