extends "res://debug/sluice/autumn/maple/foliage.gd"
## The bottom of the leader shares its stationary edge with the lower boughs.
var _leader: Polygon2D
var _shape := PackedVector2Array()

func _ready() -> void:
	super()
	_leader = Polygon2D.new()
	var size := texture.get_size()
	var split := roundf(size.y * 0.48)
	var corner := -size * 0.5
	var uv := PackedVector2Array([Vector2.ZERO, Vector2(size.x,0),
		Vector2(size.x,split), Vector2(0,split)])
	for point in uv:
		_shape.append(corner + point)
	_leader.name = "Leader"
	_leader.texture = texture
	_leader.uv = uv
	_leader.polygon = _shape
	add_child(_leader)
	region_enabled = true
	region_rect = Rect2(0, split, size.x, size.y-split)
	offset.y = split * 0.5

func sample_wind(seconds: float) -> void:
	var points := _shape.duplicate()
	if seconds >= 0.0:
		var phase := seconds * 1.9 - _phase
		var gust := 0.4 + 0.6 * pow(maxf(0.0,cos(seconds*0.95-_phase*0.68-0.5)), 4.0)
		var sway := reach * gust * (sin(phase) + 0.22 * sin(phase*2.3-0.6))
		points[0].x += sway
		points[1].x += sway
	_leader.polygon = points
