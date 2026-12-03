extends SceneTree

const Snake = preload("res://presentation/reference_snake.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _inside_occupied(point: Vector2, cells: Array[Vector2i]) -> bool:
	return cells.has(Vector2i(floori(point.x / Snake.TILE), floori(point.y / Snake.TILE)))


func _run() -> void:
	var pose_count := 0
	for raw_path in Snake.reference_paths():
		var path: Array[Vector2i] = []
		path.assign(raw_path)
		var seen := {}
		for index in path.size():
			_check(not seen.has(path[index]), "Repeated cell")
			seen[path[index]] = true
			if index > 0:
				var delta := path[index] - path[index - 1]
				_check(absi(delta.x) + absi(delta.y) == 1, "Path leaves the cardinal axes")
			_check(not preload("res://presentation/reference_scene.gd").WALL_CELLS.has(path[index]), "Wall on the path")
		_check(path[-1] - path[-2] == Vector2i.RIGHT, "This kit only includes the East head")
		var food_cell := path[-1] + Vector2i.RIGHT
		_check(not path.has(food_cell), "Food under Charlie")
		for sample in 24:
			var geometry: Dictionary = Snake.build_geometry(path, sample * 0.31, true, true)
			var points: PackedVector2Array = geometry["points"]
			_check(points[0].is_equal_approx(Snake.center(path[0])), "Tail anchor moved")
			_check(points[-1].is_equal_approx(Snake.center(path[-1])), "Head anchor moved")
			var distances: PackedFloat32Array = geometry["distances"]
			for index in points.size():
				_check(_inside_occupied(points[index], path), "Visual path passes through an empty cell")
				var normal: Vector2 = geometry["normals"][index]
				var half_width: float = geometry["widths"][index] * 0.5
				for side in [-1.0, 1.0]:
					_check(_inside_occupied(points[index] + normal * half_width * side, path), "Body extends beyond occupied cells")
				if index > 0:
					_check(distances[index] > distances[index - 1], "Ribbon distance does not increase")
		pose_count += 1
	var scene: Node = load("res://presentation/reference_scene.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	_check(scene.issues.is_empty(), "Terrain assets are missing")
	_check(scene.snake.issues.is_empty(), "Charlie assets are missing")
	_check(scene.food_library.issues.is_empty(), "Food is missing")
	for index in pose_count:
		scene.set_pose(index)
		scene.set_grid(true)
		await process_frame
		scene.set_grid(false)
		await process_frame
	_check(scene.snake.textures.size() == 4, "Expected four Charlie textures")
	if failures.is_empty():
		print("PASS · reference, 3 poses and 24 phases, path, silhouette, anchors, walls, food and assets")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
