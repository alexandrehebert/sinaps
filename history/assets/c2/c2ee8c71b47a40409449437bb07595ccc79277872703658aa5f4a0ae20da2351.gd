extends "res://tests/capture_belly_jaw.gd"
## Re-read archived native layers for connectivity and unaffected-pose equality.

func _run() -> void:
	var after := OS.get_environment("SINAPS_BELLY_CAPTURE_REVISION")
	if after.is_empty():
		after = "v18"
	var reports := {}
	var layers := {}
	for suffix in ["before-v18", after]:
		reports[suffix] = JSON.parse_string(FileAccess.get_file_as_string(DEST + "surface-" + suffix + ".json"))
		for layer in ["head", "body", "bare", "dressed"]:
			layers[layer + suffix] = Image.load_from_file(DEST + layer + "-" + suffix + ".png")
	var records: Array[Dictionary] = []
	var unaffected_changed := 0
	var continuity_failures: Array[float] = []
	for index in 64:
		var degree: float = reports[after]["poses"][index]["degrees"]
		var axis := Vector2.from_angle(deg_to_rad(degree))
		var rect := Rect2i(Vector2i(index % 8, index / 8) * TILE, TILE)
		var record := {"index": index, "degrees": degree}
		for suffix in ["before-v18", after]:
			var head: Image = layers["head" + suffix].get_region(rect)
			var body: Image = layers["body" + suffix].get_region(rect)
			var bare: Image = layers["bare" + suffix].get_region(rect)
			var posterior: Variant = reports[suffix]["poses"][index]["painted_throat_posterior"]
			record[suffix] = _cream_connection(head, body, bare, Vector2(64, 64), axis, float(posterior)) if posterior != null else {}
			# Old baseline layers do not store their socket coordinates. This
			# offline comparison therefore measures projection only; omit the
			# uncomputed contact fields instead of presenting zero as a result.
			for key in ["contact_radius_px", "exposed_body_cream_near_socket", "connected_body_cream_near_socket"]:
				record[suffix].erase(key)
		if degree <= 285.0 or degree >= 360.0:
			for layer in ["bare", "dressed", "body", "head"]:
				var before: Image = layers[layer + "before-v18"].get_region(rect)
				var current: Image = layers[layer + after].get_region(rect)
				for y in TILE.y:
					for x in TILE.x:
						unaffected_changed += int(before.get_pixel(x, y) != current.get_pixel(x, y))
		if degree >= 296.24 and degree <= 345.01:
			if float(record[after].get("connected_rear_reach_px", 0.0)) < 20.0:
				continuity_failures.append(degree)
		records.append(record)
		if index in [54, 56, 58, 60, 62]:
			print(record)
	var file := FileAccess.open(DEST + "connections-" + after + ".json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"method": "Opaque warm-cream pixels connected to painted-jaw cream with a one-pixel shadow/outline gap tolerance. Only exposed body cream in 24px behind painted throat is counted. Classification can miss dark scute shadows or include warm painted details; native visual review is separate.", "contact_metric_measured": false, "unaffected_rgba_changed_pixels": unaffected_changed, "continuity_failures_degrees": continuity_failures, "minimum_connected_reach_px": 20.0, "poses": records}, "\t") + "\n")
	print("%s native unaffected poses · %d changed RGBA pixels" % ["PASS" if unaffected_changed == 0 else "FAIL", unaffected_changed])
	print("%s native cream continuity · 296.25..345 degrees have at least 20px connected belly behind painted throat; failures %s" % ["PASS" if continuity_failures.is_empty() else "FAIL", continuity_failures])
	quit(0 if unaffected_changed == 0 and continuity_failures.is_empty() else 1)
