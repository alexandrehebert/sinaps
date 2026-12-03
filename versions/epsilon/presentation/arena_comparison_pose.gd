extends RefCounted
## Registers the existing East painting to the centerline measured on the first game panel.

const PANEL_GRID_ORIGIN := Vector2(27, 70)
const PANEL_SCALE := 48.0 / 36.0
const SPLICE_X := 315
const TAIL_LENGTH := 66.0
const BODY_REPEAT := 218
const FOOD_CENTERS := {
	"blueberry": Vector2(143.5, 161.5),
	"rosehip": Vector2(425.5, 304.5),
	"slug_amber": Vector2(419, 415.5),
}


static func single_belly_outline(source: Image) -> Image:
	var result := source.duplicate() as Image
	for x in SPLICE_X:
		var painted := source.get_region(Rect2i(x, 0, 1, source.get_height())).get_used_rect()
		if painted.size.y < 7:
			continue
		var edge := painted.end.y - 1
		var gap := source.get_pixel(x, edge - 2)
		var rim := source.get_pixel(x, edge - 1)
		if rim.r <= rim.b or gap.get_luminance() + 0.04 >= rim.get_luminance():
			continue
		for row in range(edge - 3, edge - 6, -1):
			var inside := source.get_pixel(x, row)
			if inside.r <= inside.b or inside.get_luminance() < rim.get_luminance():
				continue
			# Join the two warm areas across the dark seam, before the painted silhouette edge.
			for gap_row in range(row + 1, edge - 1):
				var amount := float(gap_row - row) / (edge - 1 - row)
				var alpha := source.get_pixel(x, gap_row).a
				result.set_pixel(x, gap_row, Color(inside.lerp(rim, amount), alpha))
			break
	return result


static func from_panel(point: Vector2) -> Vector2:
	return (point - PANEL_GRID_ORIGIN) * PANEL_SCALE


static func head_position(source_width: int, anchor: Vector2) -> Vector2:
	var reference := from_panel(Vector2(394, 305.5))
	return (reference - Vector2(source_width - 1 - anchor.x, 0)).round()


static func route(splice: Vector2) -> Curve2D:
	var curve := Curve2D.new()
	curve.bake_interval = 1.0
	curve.add_point(from_panel(Vector2(108, 385)), Vector2.ZERO, Vector2(22, 1) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(152.5, 354)), Vector2(0, 32) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(152.5, 252)), Vector2.ZERO, Vector2(0, -13) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(170, 235)), Vector2(-13, 0) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(237, 235)), Vector2.ZERO, Vector2(13, 0) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(255, 252)), Vector2(0, -13) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(255, 286)), Vector2.ZERO, Vector2(0, 12) * PANEL_SCALE)
	curve.add_point(from_panel(Vector2(271, 305.5)), Vector2(-12, 0) * PANEL_SCALE)
	curve.add_point(splice)
	return curve


static func bend(source: Image, anchor: Vector2, canvas_size: Vector2i) -> Image:
	var painting := Image.create_empty(canvas_size.x, canvas_size.y, false, Image.FORMAT_RGBA8)
	var head := head_position(source.get_width(), anchor)
	var original_top_left := Vector2i((head - anchor).round())
	var splice := Vector2(original_top_left.x + SPLICE_X, head.y)
	var curve := route(splice)
	var length := curve.get_baked_length()
	var cross_sections: Array[Rect2i] = []
	for x in SPLICE_X:
		var painted := source.get_region(Rect2i(x, 0, 1, source.get_height())).get_used_rect()
		cross_sections.append(painted)
	var distances := PackedFloat32Array()
	distances.resize(canvas_size.x * canvas_size.y)
	distances.fill(INF)
	var half_width := 19
	for step in range(ceili(length) + 1):
		var distance := minf(step, length)
		var sample := curve.sample_baked_with_rotation(distance, true)
		var tangent := sample.x.normalized()
		var normal := tangent.orthogonal() * -1
		var back_visibility := smoothstep(0.20, 0.83, absf(tangent.y))
		# Keep the long sections straight, with only subtle variation around the centerline.
		var sway := sin(distance * 0.048) * 0.28
		var section_scale := 1.0 + back_visibility * sin(distance * 0.065 + 0.9) * 0.035
		var origin := sample.origin + normal * sway * back_visibility
		var center := Vector2i(origin.round())
		for y in range(maxi(0, center.y - half_width), mini(center.y + half_width + 1, canvas_size.y)):
			for x in range(maxi(0, center.x - half_width), mini(center.x + half_width + 1, int(splice.x))):
				var delta := Vector2(x, y) - origin
				var along := delta.dot(tangent)
				if absf(along) > 1.2:
					continue
				var path_distance := clampf(distance + along, 0.0, length - 1.0)
				var col := roundi(path_distance)
				var centerline := anchor.y
				if path_distance >= TAIL_LENGTH:
					col = SPLICE_X - 1 - posmod(roundi(length - path_distance) - 1, BODY_REPEAT)
				var section := cross_sections[col]
				if path_distance < TAIL_LENGTH and section.has_area():
					var mid := section.position.y + (section.size.y - 1) * 0.5
					centerline = lerpf(mid, anchor.y, smoothstep(40.0, TAIL_LENGTH - 1.0, col))
				var row := roundi(centerline + delta.dot(normal) / section_scale)
				if row < 0 or row >= source.get_height():
					continue
				var index := y * canvas_size.x + x
				var squared := delta.length_squared()
				if squared < distances[index]:
					distances[index] = squared
					var color := source.get_pixel(col, row)
					if color.a > 0.0:
						# Show the dorsal scale rows in profile as the path turns toward north or south.
						var dorsal_row := roundi(lerpf(row, section.position.y + (row - section.position.y) * 0.66, back_visibility))
						color = Color(source.get_pixel(col, dorsal_row), color.a)
					painting.set_pixel(x, y, color)
	var head_region := Rect2i(SPLICE_X, 0, source.get_width() - SPLICE_X, source.get_height())
	painting.blit_rect(source, head_region, original_top_left + Vector2i(SPLICE_X, 0))
	return painting
