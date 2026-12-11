extends Node2D
## Builds a distance map from the final pose once per loss.

const MASK_PIXEL := 4.0
# Leave room for the fallen head and the full falloff past the board edge.
const MASK_PADDING := 336.0
const FADE_SECONDS := preload("res://game/sluice/play/sluice_run_timing.gd").FADE_SECONDS

var _elapsed := 0.0
var _mask_grid_origin := Vector2.ZERO
var _mask_origin := Vector2.ZERO
var _mask_board_position := Vector2.ZERO

@onready var _overlay: ColorRect = $Desaturate
@onready var _material: ShaderMaterial = _overlay.material


func layout(view_size: Vector2, mask_area: Rect2, board_position: Vector2) -> void:
	_overlay.size = view_size
	_mask_grid_origin = mask_area.position
	_material.set_shader_parameter(&"view_size", view_size)
	if visible:
		_material.set_shader_parameter(&"mask_origin", _mask_origin + board_position - _mask_board_position)


func begin(trail: PackedVector2Array, board_position: Vector2) -> void:
	var bounds := Rect2()
	var has_trail := false
	for point in trail:
		if point.is_finite():
			bounds = bounds.expand(point) if has_trail else Rect2(point, Vector2.ZERO)
			has_trail = true
	# Beyond the falloff the shader clamps to the edge of the mask. Keep that
	# edge outside the effect, while retaining the previous four-pixel grid.
	var mask_area := bounds.grow(MASK_PADDING) if has_trail else Rect2(Vector2.ZERO, Vector2.ONE)
	_mask_origin = _mask_grid_origin + ((mask_area.position - _mask_grid_origin) / MASK_PIXEL).floor() * MASK_PIXEL
	_mask_board_position = board_position
	_material.set_shader_parameter(&"mask_origin", _mask_origin)
	var mask_size := Vector2i(((mask_area.end - _mask_origin) / MASK_PIXEL).ceil())
	var mask_rect := Rect2i(Vector2i.ZERO, mask_size)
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
			var sample := previous.lerp(point, float(step) / steps) - _mask_origin
			var cell := Vector2i((sample / MASK_PIXEL).floor())
			if mask_rect.has_point(cell):
				distances[(cell.y + 1) * stride + cell.x + 1] = 0
		previous = point

	# Two sweeps approximate Euclidean distance. The border keeps each stencil in bounds.
	for y in range(1, mask_size.y + 1):
		for x in range(1, mask_size.x + 1):
			var i := y * stride + x
			var closer := mini(distances[i - 1], distances[i - stride]) + 3
			var diagonal := mini(distances[i - stride - 1], distances[i - stride + 1]) + 4
			distances[i] = mini(distances[i], mini(closer, diagonal))
	var mask := PackedByteArray()
	mask.resize(mask_size.x * mask_size.y)
	for y in range(mask_size.y, 0, -1):
		for x in range(mask_size.x, 0, -1):
			var i := y * stride + x
			var closer := mini(distances[i + 1], distances[i + stride]) + 3
			var diagonal := mini(distances[i + stride - 1], distances[i + stride + 1]) + 4
			distances[i] = mini(distances[i], mini(closer, diagonal))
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
