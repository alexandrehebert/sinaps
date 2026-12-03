extends SceneTree
## Measure the painted cream root before runtime calibration.

func _initialize() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/snake-rig-v7/manifest.json"))
	var records: Array[Dictionary] = []
	for index in range(26, 32):
		var entry: Dictionary = manifest["views"][index]
		var image := Image.load_from_file("res://art/exports/snake-rig-v7/" + str(entry["closed"]))
		var axis := Vector2.from_angle(float(entry["angle"]))
		var normal := Vector2(-axis.y, axis.x)
		var socket := Vector2(float(entry["socket"][0]), float(entry["socket"][1]))
		var samples: Array[Vector2] = []
		var posterior := INF
		for y in image.get_height():
			for x in image.get_width():
				var color := image.get_pixel(x, y)
				if color.a > 0.9 and color.r > 0.35 and color.r - color.g > 0.025 and color.r - color.g < 0.25 and color.g - color.b > 0.005 and color.g - color.b < 0.25:
					var delta := Vector2(x + 0.5, y + 0.5) - socket
					var point := Vector2(delta.dot(axis), delta.dot(normal))
					samples.append(point)
					posterior = minf(posterior, point.x)
		var low := INF
		var high := -INF
		for point: Vector2 in samples:
			if point.x >= posterior + 2.0 and point.x <= posterior + 8.0:
				low = minf(low, point.y)
				high = maxf(high, point.y)
		var sections: Array[Dictionary] = []
		for advance in [6.0, 8.0, 10.0, 12.0, 14.0, 16.0, 18.0]:
			var opaque_low := INF
			var opaque_high := -INF
			var cream_low := INF
			var cream_high := -INF
			for step in range(-80, 81):
				var across := float(step) * 0.5
				var pixel := Vector2i((socket + axis * float(advance) + normal * across).floor())
				if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel):
					continue
				var color := image.get_pixelv(pixel)
				if color.a > 0.9:
					opaque_low = minf(opaque_low, across)
					opaque_high = maxf(opaque_high, across)
					if color.r > 0.35 and color.r - color.g > 0.025 and color.r - color.g < 0.25 and color.g - color.b > 0.005 and color.g - color.b < 0.25:
						cream_low = minf(cream_low, across)
						cream_high = maxf(cream_high, across)
			sections.append({"advance": advance, "opaque": [opaque_low, opaque_high], "cream": [cream_low, cream_high] if is_finite(cream_low) else null})
		var record := {"index": index, "id": entry["id"], "degrees": rad_to_deg(float(entry["angle"])), "authored_socket": entry["socket"], "posterior_cream_along": posterior, "root_across_low": low, "root_across_high": high, "sections": sections}
		records.append(record)
		print(record)
	var file := FileAccess.open("res://art/previews/round-37-belly-jaw/source-cream-root-v18.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"method": "Closed head opaque warm cream pixels. Root range spans 2..8 pixels forward of posterior-most cream, projected relative original authored socket.", "poses": records}, "\t") + "\n")
	quit()
