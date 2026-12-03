extends SceneTree
## Run: godot --headless --path versions/epsilon --script res://tests/test_sprite_lab.gd

const Lab = preload("res://presentation/sprite_lab.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	_test_paths()
	_test_topology()
	_test_atlas()
	if failures.is_empty():
		print("PASS · atlas, anchors, connection ports and 10 calibration paths")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_paths() -> void:
	var headings := {}
	var lengths := {}
	for entry in Lab.build_cases():
		var path: Array = entry["path"]
		var seen := {}
		_check(not path.is_empty(), "Empty path: " + entry["label"])
		lengths[path.size()] = true
		for index in path.size():
			var cell: Vector2i = path[index]
			_check(not seen.has(cell), "Repeated cell: " + entry["label"])
			seen[cell] = true
			_check(cell.x >= 0 and cell.y >= 0 and cell.x < 10 and cell.y < 10, "Cell outside the grid")
			for tile in [32.0, 48.0]:
				var center: Vector2 = (Vector2(cell) + Vector2.ONE * 0.5) * float(tile)
				_check(fposmod(center.x, tile) == tile / 2.0 and fposmod(center.y, tile) == tile / 2.0, "Anchor is off center")
			if index > 0:
				var delta: Vector2i = cell - path[index - 1]
				_check(absi(delta.x) + absi(delta.y) == 1, "Skipped or diagonal step: " + entry["label"])
		if path.size() > 1:
			var heading := Lab.direction_name(path[-1] - path[-2])
			_check(heading == entry["facing"], "Head faces against the path")
			headings[heading] = true
	_check(headings.size() == 4, "Missing one or more cardinal directions")
	for size in [1, 2, 3]:
		_check(lengths.has(size), "Missing short body length: %d" % size)


func _test_topology() -> void:
	var ports := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var corner_names := {}
	for first in ports:
		for second in ports:
			if first == second:
				continue
			var name := Lab.body_frame(first, second)
			_check(name == Lab.body_frame(second, first), "Ports depend on their order")
			_check(Lab.required_frame_names().has(name), "Missing connection frame: " + name)
			if first != -second:
				corner_names[name] = true
	_check(corner_names.size() == 4, "Missing one or more corner orientations")


func _test_atlas() -> void:
	var manifest_path := "res://art/exports/pilot/charlie-atlas.json"
	_check(FileAccess.file_exists(manifest_path), "Pilot manifest is missing")
	if not FileAccess.file_exists(manifest_path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	_check(parsed is Dictionary, "Invalid manifest JSON")
	if not parsed is Dictionary:
		return
	var image := Image.new()
	var load_result := image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/exports/pilot/charlie-atlas.png"))
	_check(load_result == OK, "Unreadable pilot PNG")
	if load_result != OK:
		return
	for issue in Lab.validate_manifest(parsed, image.get_size()):
		failures.append(issue)
	if not failures.is_empty():
		return
	var entries: Dictionary = parsed["frames"]
	var tile := int(parsed["cell_size"])
	for name in Lab.required_frame_names():
		var r: Array = entries[name]["rect"]
		var occupied := 0
		for y in range(int(r[1]), int(r[1]) + tile):
			for x in range(int(r[0]), int(r[0]) + tile):
				if image.get_pixel(x, y).a >= 0.5:
					occupied += 1
		_check(occupied > 0 and occupied < tile * tile, "Frame is empty or fully opaque: " + name)
	# Cardinal ports expose a contiguous scaled body-width span at each joint.
	for name in ["body_h", "body_v", "corner_ne", "corner_nw", "corner_se", "corner_sw"]:
		var expected_ports: Array = {
			"body_h": ["w", "e"], "body_v": ["n", "s"],
			"corner_ne": ["n", "e"], "corner_nw": ["n", "w"],
			"corner_se": ["s", "e"], "corner_sw": ["s", "w"]
		}[name]
		for port in expected_ports:
			_check(_valid_port(_port_span(image, entries[name]["rect"], port, tile), tile), "Port does not match the body template: %s/%s" % [name, port])
	# Idle head fits the scaled 26 x 20 reference box in its direction.
	for direction in ["n", "e", "s", "w"]:
		var name := "head_%s_idle" % direction
		var bounds := _opaque_bounds(image, entries[name]["rect"], tile)
		var scale := float(tile) / 32.0
		var size_limit := Vector2i(ceili(20 * scale), ceili(26 * scale)) if direction in ["n", "s"] else Vector2i(ceili(26 * scale), ceili(20 * scale))
		_check(bounds.size.x <= size_limit.x and bounds.size.y <= size_limit.y, "Head exceeds its template: " + name)


func _valid_port(span: Vector2i, tile: int) -> bool:
	var expected_width := roundi(tile * 14.0 / 32.0)
	return span.x >= 0 and span.y - span.x + 1 == expected_width and absf((span.x + span.y + 1) / 2.0 - tile / 2.0) <= 0.5


func _port_span(image: Image, source: Array, port: String, tile: int) -> Vector2i:
	var first := tile
	var last := -1
	var count := 0
	for index in tile:
		var point := Vector2i(index, 0)
		match port:
			"s": point = Vector2i(index, tile - 1)
			"e": point = Vector2i(tile - 1, index)
			"w": point = Vector2i(0, index)
		if image.get_pixel(int(source[0]) + point.x, int(source[1]) + point.y).a >= 0.5:
			first = mini(first, index)
			last = maxi(last, index)
			count += 1
	if last - first + 1 != count:
		return Vector2i(-1, -1)
	return Vector2i(first, last)


func _opaque_bounds(image: Image, source: Array, tile: int) -> Rect2i:
	var minimum := Vector2i(tile, tile)
	var maximum := Vector2i(-1, -1)
	for y in tile:
		for x in tile:
			if image.get_pixel(int(source[0]) + x, int(source[1]) + y).a >= 0.5:
				minimum = minimum.min(Vector2i(x, y))
				maximum = maximum.max(Vector2i(x, y))
	return Rect2i(minimum, maximum - minimum + Vector2i.ONE)
