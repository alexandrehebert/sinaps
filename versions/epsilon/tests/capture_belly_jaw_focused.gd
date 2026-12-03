extends "res://tests/capture_belly_jaw_motion.gd"
## Targeted native turn evidence at each five-degree bin for all body lengths.

func _run() -> void:
	var hashes := _capture_source_hashes()
	var dense := OS.get_cmdline_user_args().has("--dense")
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_feeding(true)
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	var captures: Array[Dictionary] = []
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		for route in ([0, 1, 2] if dense else [0, 1]):
			scene.select_route(route)
			var duration: float = scene.motion.maximum_travel / scene.motion.speed
			var seen := {}
			var times: Array[float] = []
			var best_times := {}
			var best_errors := {}
			var previous := 0.0
			for tick in range(ceili(duration / 0.025) + 1):
				var time := minf(duration, float(tick) * 0.025)
				scene.seek_motion(time)
				var degrees := rad_to_deg(fposmod(scene.rig.heading.angle(), TAU))
				var direction := signf(wrapf(degrees - previous, -180.0, 180.0))
				previous = degrees
				if degrees >= 296.25 and degrees <= 345.0:
					if dense:
						var key := "%d:%d" % [floori((degrees - 296.25) / 5.0), int(direction)]
						if not seen.has(key):
							seen[key] = true
							times.append(time)
					else:
						for target in [300.0, 307.5, 315.0, 330.0, 345.0]:
							var error := absf(degrees - float(target))
							if error < float(best_errors.get(target, INF)):
								best_errors[target] = error
								best_times[target] = time
			if not dense:
				for target in [300.0, 307.5, 315.0, 330.0, 345.0]:
					times.append(float(best_times[target]))
				times.sort()
			for time in times:
				scene.seek_motion(time)
				scene.set_bandana(false)
				await _render()
				var bare := _screen_crop(TILE)
				scene.set_bandana(true)
				await _render()
				var dressed := _screen_crop(TILE)
				var state := await _pixels()
				state["length"] = count
				state["route"] = route
				state["seconds"] = time
				state["jaw_open"] = scene.rig.jaw_open
				var connection: Dictionary = state["surface"]["cream_connection"]
				_check(int(connection["connected_body_cream_near_socket"]) >= 4, "colored belly near actual socket connects to anterior jaw at length %d route %d t%.3f" % [count, route, time])
				state["bare_image"] = bare
				state["dressed_image"] = dressed
				captures.append(state)
		print("Focused native belly/jaw · completed length %d" % count)
	var rows := ceili(float(captures.size()) / 8.0)
	var sheet := Image.create_empty(TILE.x * 8, TILE.y * rows * 2, false, Image.FORMAT_RGBA8)
	for index in captures.size():
		var panel := Vector2i(index % 8, index / 8)
		sheet.blit_rect(captures[index]["bare_image"], Rect2i(Vector2i.ZERO, TILE), panel * TILE)
		sheet.blit_rect(captures[index]["dressed_image"], Rect2i(Vector2i.ZERO, TILE), (panel + Vector2i(0, rows)) * TILE)
		captures[index].erase("bare_image")
		captures[index].erase("dressed_image")
	_check(sheet.save_png(DEST + "focused-turns-v18.png") == OK, "save focused native turns")
	_check(hashes == _capture_source_hashes(), "runtime sources stayed unchanged during focused capture")
	var file := FileAccess.open(DEST + "focused-checks-v18.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"method": "Native same-camera bare/dressed turn samples in 296.25..345 degrees. Default: five headings near 300/307.5/315/330/345 on both turn-order routes at lengths 1/2/3/6 (40 states). Optional --dense captures every five-degree bin and turn sign on all three routes. Assert at least four exposed body cream pixels within 24px Euclidean of the actual socket connect to anterior jaw cream with one-pixel shadow tolerance. Projected rear reach is diagnostic only on curves; generic checks assert opaque overlap, cloth and protected face pixels.", "dense": dense, "source_sha256": hashes, "states": captures, "failures": Array(failures)}, "\t") + "\n")
	print("%s focused belly/jaw native turns · %d states" % ["PASS" if failures.is_empty() else "FAIL", captures.size()])
	quit(0 if failures.is_empty() else 1)
