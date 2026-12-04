extends Node2D
## Builds a distance map from the final pose once per loss.

const MASK_PIXEL := 4.0
# Leave room for the fallen head and the full falloff past the board edge.
const MASK_PADDING := 336.0
const FADE_SECONDS := 0.42

var _elapsed := 0.0
var _mask_bounds: Rect2
var _mask_origin := Vector2.ZERO
var _mask_board_position := Vector2.ZERO

@onready var _overlay: ColorRect = $Desaturate
@onready var _material: ShaderMaterial = _overlay.material


func layout(view_size: Vector2, mask_area: Rect2, board_position: Vector2) -> void:
	_overlay.size = view_size
	_mask_bounds = mask_area.grow(MASK_PADDING)
	_material.set_shader_parameter(&"view_size", view_size)
	if visible:
		_material.set_shader_parameter(&"mask_origin", _mask_origin + board_position - _mask_board_position)


func begin(trail: PackedVector2Array, board_position: Vector2) -> void:
	_mask_origin = _mask_bounds.position
	_mask_board_position = board_position
	_material.set_shader_parameter(&"mask_origin", _mask_origin)
	var mask_size := Vector2i((_mask_bounds.size / MASK_PIXEL).ceil())
	var stride := mask_size.x + 2
	var distances := PackedByteArray()
	distances.resize(stride * (mask_size.y + 2))
	distances.fill(255)

	var previous := Vector2.INF
	for point in trail:
		if not point.is_finite():
			previous = Vector2.INF
			continue
		if not previous.is_finite():
			previous = point
		var steps := maxi(1, ceili(previous.distance_to(point) / MASK_PIXEL))
		for step in range(steps + 1):
			var sample := previous.lerp(point, float(step) / steps) - _mask_bounds.position
			var cell := Vector2i((sample / MASK_PIXEL).floor())
			if Rect2i(Vector2i.ZERO, mask_size).has_point(cell):
				distances[(cell.y + 1) * stride + cell.x + 1] = 0
		previous = point

	# Two sweeps approximate Euclidean distance. The border keeps each stencil in bounds.
	for y in range(1, mask_size.y + 1):
		for x in range(1, mask_size.x + 1):
			var i := y * stride + x
			distances[i] = mini(distances[i], min(
				distances[i - 1] + 3, distances[i - stride] + 3,
				distances[i - stride - 1] + 4, distances[i - stride + 1] + 4))
	var mask := PackedByteArray()
	mask.resize(mask_size.x * mask_size.y)
	for y in range(mask_size.y, 0, -1):
		for x in range(mask_size.x, 0, -1):
			var i := y * stride + x
			distances[i] = mini(distances[i], min(
				distances[i + 1] + 3, distances[i + stride] + 3,
				distances[i + stride - 1] + 4, distances[i + stride + 1] + 4))
			mask[(y - 1) * mask_size.x + x - 1] = distances[i]
	var image := Image.create_from_data(mask_size.x, mask_size.y, false, Image.FORMAT_R8, mask)
	_material.set_shader_parameter(&"body_distance", ImageTexture.create_from_image(image))
	_material.set_shader_parameter(&"mask_size", Vector2(mask_size) * MASK_PIXEL)
	_material.set_shader_parameter(&"fade", 0.0)
	_elapsed = 0.0
	show()


func advance(delta: float) -> void:
	if _elapsed >= FADE_SECONDS:
		return
	_elapsed = minf(_elapsed + delta, FADE_SECONDS)
	_material.set_shader_parameter(&"fade", smoothstep(0.0, FADE_SECONDS, _elapsed))
