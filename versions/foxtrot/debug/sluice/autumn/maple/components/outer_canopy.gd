extends Node2D
## Crowns stay fixed in board space as the camera scrolls or resizes.
@export var crowns: Array[Texture2D]
@export var clearing: Rect2
@export var foreground: Node2D
var opening: Rect2
const SPACING := Vector2(168, 62)
var _cells := Rect2i()
var _sprites: Dictionary[Vector2i, Sprite2D] = {}

func _process(_delta: float) -> void:
	var visible_area := get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	var first := Vector2i((visible_area.position / SPACING).floor()) - Vector2i(2, 2)
	var last := Vector2i((visible_area.end / SPACING).ceil()) + Vector2i(2, 2)
	var cells := Rect2i(first, last - first)
	if cells == _cells or crowns.is_empty():
		return
	_cells = cells
	for cell: Vector2i in _sprites.keys():
		if not cells.has_point(cell):
			_sprites[cell].queue_free()
			_sprites.erase(cell)
	for y in range(first.y, last.y):
		for x in range(first.x, last.x):
			var cell := Vector2i(x, y)
			if not _sprites.has(cell):
				_place(cell)

func _place(cell: Vector2i) -> void:
	var seed_value := hash(cell)
	var center := Vector2(cell) * SPACING
	center.x += posmod(cell.y, 2) * SPACING.x * 0.5 + (seed_value % 31) - 15
	center.y += ((seed_value >> 5) % 17) - 8
	if clearing.has_point(center):
		return
	var crown := crowns[(seed_value >> 10) % crowns.size()]
	var factor := 1.04 + 0.02 * ((seed_value >> 14) % 9)
	var size := crown.get_size() * factor
	var bounds := Rect2(center - size * 0.5, size)
	var sprite := Sprite2D.new()
	sprite.texture = crown
	sprite.scale = Vector2.ONE * factor
	var light := 0.72 + 0.025 * ((seed_value >> 18) % 6)
	sprite.modulate = Color(light, light * 0.91, light * 0.93)
	if foreground and center.y >= clearing.end.y and not bounds.intersects(opening):
		# Use a ground contact below the crown so it sorts with rooted trees.
		var foot_offset := Vector2.DOWN * roundf(size.y * 0.22)
		foreground.add_child(sprite)
		sprite.position = foreground.to_local(to_global(center + foot_offset)).round()
		sprite.offset = -foot_offset / factor
	else:
		add_child(sprite)
		sprite.position = center.round()
	_sprites[cell] = sprite
