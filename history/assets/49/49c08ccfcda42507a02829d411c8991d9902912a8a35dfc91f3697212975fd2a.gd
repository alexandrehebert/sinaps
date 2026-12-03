extends RefCounted
## Fill the yaw steps between the eight authored views by reprojecting their pixel rows.

const CELL := Vector2i(40, 32)
const VIEW_COUNT := 8
const STEPS_PER_VIEW := 8

static func frames(atlas: Image) -> Array[ImageTexture]:
	var drawings: Array[Image] = []
	var silhouettes: Array[Dictionary] = []
	var result: Array[ImageTexture] = []
	for view in range(VIEW_COUNT):
		var image := atlas.get_region(Rect2i(Vector2i(view * CELL.x, 0), CELL))
		drawings.append(image)
		silhouettes.append(_silhouette(image))
	for view in range(VIEW_COUNT):
		var next := (view + 1) % VIEW_COUNT
		result.append(ImageTexture.create_from_image(drawings[view]))
		for step in range(1, STEPS_PER_VIEW):
			var mix_amount := float(step) / STEPS_PER_VIEW
			var image := _reproject(drawings[view], silhouettes[view], drawings[next],
				silhouettes[next], mix_amount)
			result.append(ImageTexture.create_from_image(image))
	return result

static func _silhouette(image: Image) -> Dictionary:
	var rows := PackedVector2Array()
	var first := CELL.y
	var last := -1
	for y in range(CELL.y):
		var left := CELL.x
		var right := -1
		for x in range(CELL.x):
			if image.get_pixel(x, y).a >= 0.5:
				left = mini(left, x)
				right = x
		rows.append(Vector2(left, right))
		if left <= right:
			first = mini(first, y)
			last = y
	return {"rows": rows, "first": first, "last": last}

static func _reproject(before: Image, from: Dictionary, after: Image, to: Dictionary,
		weight: float) -> Image:
	var result := Image.create_empty(CELL.x, CELL.y, false, Image.FORMAT_RGBA8)
	var low := roundi(lerpf(from.first, to.first, weight))
	var high := roundi(lerpf(from.last, to.last, weight))
	for y in range(low, high + 1):
		var v := inverse_lerp(low, high, y)
		var source_y := roundi(lerpf(from.first, from.last, v))
		var target_y := roundi(lerpf(to.first, to.last, v))
		var source_span: Vector2 = from.rows[source_y]
		var target_span: Vector2 = to.rows[target_y]
		if source_span.x > source_span.y or target_span.x > target_span.y:
			continue
		var span := source_span.lerp(target_span, weight)
		var left := roundi(span.x)
		var right := roundi(span.y)
		for x in range(left, right + 1):
			var u := inverse_lerp(left, right, x) if left != right else 0.5
			var source_x := roundi(lerpf(source_span.x, source_span.y, u))
			var target_x := roundi(lerpf(target_span.x, target_span.y, u))
			var old := before.get_pixel(source_x, source_y)
			var new := after.get_pixel(target_x, target_y)
			var threshold := 0.375 + float(posmod(x + y * 3, 4)) * 0.0833
			var pixel := new if weight >= threshold else old
			if pixel.a < 0.5:
				pixel = old if old.a >= 0.5 else new
			result.set_pixel(x, y, pixel)
	return result
