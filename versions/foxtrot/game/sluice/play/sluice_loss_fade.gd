extends Node2D
## Builds a distance map from the final pose once per loss.

const MASK_PIXEL := 4.0
const FADE_SECONDS := 0.42

var _elapsed := 0.0

@onready var _overlay: ColorRect = $Desaturate
@onready var _material: ShaderMaterial = _overlay.material


func begin(trail: PackedVector2Array, view_size: Vector2i) -> void:
	var mask_size := Vector2i((Vector2(view_size) / MASK_PIXEL).ceil())
	var stride := mask_size.x + 2
	var distances := PackedByteArray()
	distances.resize(stride * (mask_size.y + 2))
	distances.fill(255)

	var previous := trail[0]
	for point in trail:
		var steps := maxi(1, ceili(previous.distance_to(point) / MASK_PIXEL))
		for step in range(steps + 1):
			var cell := Vector2i((previous.lerp(point, float(step) / steps) / MASK_PIXEL).floor())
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
	_overlay.size = Vector2(view_size)
	_material.set_shader_parameter(&"body_distance", ImageTexture.create_from_image(image))
	_material.set_shader_parameter(&"view_size", Vector2(view_size))
	_material.set_shader_parameter(&"mask_size", Vector2(mask_size) * MASK_PIXEL)
	_material.set_shader_parameter(&"fade", 0.0)
	_elapsed = 0.0
	show()


func advance(delta: float) -> void:
	if _elapsed >= FADE_SECONDS:
		return
	_elapsed = minf(_elapsed + delta, FADE_SECONDS)
	_material.set_shader_parameter(&"fade", smoothstep(0.0, FADE_SECONDS, _elapsed))
