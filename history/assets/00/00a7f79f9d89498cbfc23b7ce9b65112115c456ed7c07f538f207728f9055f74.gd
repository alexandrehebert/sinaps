extends RefCounted
## Source measurements for the fitted East painting used by the motion study.

const ComparisonPose := preload("res://presentation/arena_comparison_pose.gd")
const TAIL_JOIN := 66.0
const BODY_SOURCE := int(TAIL_JOIN)
const BODY_WIDTH := ComparisonPose.SPLICE_X - BODY_SOURCE
const SECTION_HEIGHT := 56.0
# Left cloth contour in the fitted 97 x 56 master, keeping its dark rim.
# Rows without exposed neck skin stay entirely in the original painting.
const NECK_SKIN_EDGES := [
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	12, 10, 6, 6, 7, 9, 11, 12, 13, 14, 16, 16, 18, 18, 18, 18,
	18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 17, 17,
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
]
const TAIL_TEXTURE_WIDTH := 74
const TAIL_BLEND_START := 50.0
const DORSAL_START_ROW := 16.0
const NECK_BLEND_LENGTH := 18.0


class Textures:
	var head: Texture2D
	var body: Texture2D
	var tail: Texture2D
	var neck_mask: Texture2D


static func prepare(paint: Image, anchor: Vector2) -> Textures:
	var head := ImageTexture.create_from_image(paint.get_region(Rect2i(ComparisonPose.SPLICE_X, 0, paint.get_width() - ComparisonPose.SPLICE_X, paint.get_height())))
	var body := ImageTexture.create_from_image(paint.get_region(Rect2i(BODY_SOURCE, 0, BODY_WIDTH, paint.get_height())))
	var tail_paint := Image.create_empty(TAIL_TEXTURE_WIDTH, paint.get_height(), false, Image.FORMAT_RGBA8)
	for x in TAIL_TEXTURE_WIDTH:
		var column := paint.get_region(Rect2i(x, 0, 1, paint.get_height()))
		var bounds := column.get_used_rect()
		if not bounds.has_area():
			continue
		var mid := bounds.position.y + (bounds.size.y - 1) * 0.5
		var center := lerpf(mid, anchor.y, smoothstep(40.0, ComparisonPose.TAIL_LENGTH - 1.0, x))
		tail_paint.blit_rect(column, Rect2i(0, 0, 1, paint.get_height()), Vector2i(x, roundi(anchor.y - center)))
	var tail := ImageTexture.create_from_image(tail_paint)
	var result := Textures.new()
	result.head = head
	result.body = body
	result.tail = tail
	result.neck_mask = ImageTexture.create_from_image(_neck_skin_mask(head.get_image()))
	return result


static func _neck_skin_mask(paint: Image) -> Image:
	var mask := Image.create_empty(paint.get_width(), paint.get_height(), false, Image.FORMAT_RGBA8)
	mask.fill(Color.BLACK)
	for y in NECK_SKIN_EDGES.size():
		for x in NECK_SKIN_EDGES[y]:
			var pixel := paint.get_pixel(x, y)
			# Preserve the master's dark contour and transparency beside the join.
			if pixel.a >= 0.95 and maxf(pixel.r, maxf(pixel.g, pixel.b)) >= 0.32:
				mask.set_pixel(x, y, Color.WHITE)
	return mask

