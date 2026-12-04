extends RefCounted
## Fits the fallen sprite to the final mesh after a self-collision.

const SAMPLE_STEP := 2
const MAX_RETREAT := 36
const NECK_OVERLAP := 70.0


static func settle(origin: Vector2, forward: Vector2, face: Image,
		vertices: PackedVector2Array, length: float) -> Vector2:
	var start := Vector2i(origin)
	var retreat := -Vector2i(forward.round())
	var opaque := face.get_used_rect()
	var initial_bounds := Rect2i(start + opaque.position, opaque.size)
	var search_bounds := initial_bounds.merge(Rect2i(initial_bounds.position + retreat * MAX_RETREAT, opaque.size))
	var body := _body_coverage(search_bounds, vertices, length)
	var best := start
	var best_overlap := 2147483647
	for distance in range(0, MAX_RETREAT + 1, SAMPLE_STEP):
		var candidate := start + retreat * distance
		if distance > 0 and not _covers_cap(face, Vector2(candidate), vertices):
			continue
		var overlap := _overlap_count(face, opaque, body, candidate - search_bounds.position)
		if overlap < best_overlap:
			best = candidate
			best_overlap = overlap
		if overlap == 0:
			break
	return Vector2(best)


static func _body_coverage(bounds: Rect2i, vertices: PackedVector2Array, length: float) -> BitMap:
	var mask := BitMap.new()
	mask.create(bounds.size)
	var section_count := (vertices.size() >> 1) - 1
	# The head should overlap its own neck. Only the older trail is an obstacle.
	var last_section := floori(section_count * maxf(0.0, length - NECK_OVERLAP) / length)
	for section in last_section:
		var edge := section * 2
		var a := vertices[edge]
		var b := vertices[edge + 1]
		var c := vertices[edge + 3]
		var d := vertices[edge + 2]
		var top_left := Vector2i(a.min(b).min(c).min(d).floor())
		var bottom_right := Vector2i(a.max(b).max(c).max(d).ceil())
		var area := bounds.intersection(Rect2i(top_left, bottom_right - top_left))
		if not area.has_area():
			continue
		var strip := PackedVector2Array([a, b, c, d])
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), strip):
					mask.set_bitv(Vector2i(x, y) - bounds.position, true)
	return mask


static func _covers_cap(face: Image, origin: Vector2, vertices: PackedVector2Array) -> bool:
	var frame := Rect2i(Vector2i.ZERO, face.get_size())
	for point in [vertices[-2], vertices[-1]]:
		var pixel := Vector2i((point - origin).floor())
		if not frame.has_point(pixel) or face.get_pixelv(pixel).a < 0.5:
			return false
	return true


static func _overlap_count(face: Image, bounds: Rect2i, body: BitMap, offset: Vector2i) -> int:
	var overlap := 0
	for y in range(bounds.position.y, bounds.end.y, SAMPLE_STEP):
		for x in range(bounds.position.x, bounds.end.x, SAMPLE_STEP):
			var pixel := Vector2i(x, y)
			if body.get_bitv(offset + pixel) and face.get_pixelv(pixel).a >= 0.5:
				overlap += 1
	return overlap
