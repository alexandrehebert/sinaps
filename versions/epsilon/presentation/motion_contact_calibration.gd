extends RefCounted
## Measures visual contact for the East profile review.


static func distance(paint: Image, anchor: Vector2, head: Vector2, food: Dictionary, center: Vector2) -> float:
	var food_texture: Texture2D = food["texture"]
	var food_paint := food_texture.get_image()
	var body: Rect2 = food["body_bounds"]
	var food_origin := center - body.get_center()
	var head_origin := head - anchor
	var distance := INF
	# Contact uses opaque pixels in the mouth tip and the main volume, excluding leaves.
	for y in paint.get_height():
		for x in range(paint.get_width() - 4, paint.get_width()):
			if paint.get_pixel(x, y).a < 0.6:
				continue
			var mouth := head_origin + Vector2(x, y)
			for fy in range(floori(body.position.y), ceili(body.end.y)):
				if absf(food_origin.y + fy - mouth.y) > 1.0:
					continue
				for fx in range(floori(body.position.x), ceili(body.end.x)):
					if food_paint.get_pixel(fx, fy).a >= 0.6:
						distance = minf(distance, food_origin.x + fx - mouth.x)
	return maxf(0.0, distance)
