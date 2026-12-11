extends SceneTree

const Render = preload("res://archive/snake/snake_renderer.gd")

func _initialize() -> void:
	call_deferred("run")

func turn_pose(incoming: Vector2, outgoing: Vector2, step: int, length: float) -> PackedVector2Array:
	var center := Vector2(240, 150)
	var entry := center - incoming * 12.0
	var exit := center + outgoing * 12.0
	var rail := PackedVector2Array()
	for i in range(44, 0, -1):
		rail.append(entry - incoming * float(i))
	for i in range(17):
		var t := float(i) / 16.0
		rail.append(entry.lerp(center, t).lerp(center.lerp(exit, t), t))
	for i in range(1, 45):
		rail.append(exit + outgoing * float(i))
	var result := PackedVector2Array()
	var frame := 43 + step
	var traveled := 0.0
	for i in range(frame, -1, -1):
		if i < frame:
			traveled += rail[i].distance_to(rail[i + 1])
		if traveled > length:
			break
		result.insert(0, rail[i])
	return result

func inverted_triangles(mesh: ArrayMesh) -> int:
	var arrays := mesh.surface_get_arrays(0)
	var vertices: PackedVector2Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var bad := 0
	for i in range(0, indices.size(), 3):
		var a := vertices[indices[i]]
		var b := vertices[indices[i + 1]]
		var c := vertices[indices[i + 2]]
		if (b - a).cross(c - a) >= -0.001:
			bad += 1
	return bad

func run() -> void:
	var snake := Render.new()
	snake.original_pixel_art = "--original" in OS.get_cmdline_user_args()
	root.add_child(snake)
	var cases := 0
	var body_inverted := 0
	var shadow_inverted := 0
	var misplaced_wraps := 0
	for i in range(4):
		var incoming := Vector2.RIGHT.rotated(float(i) * PI / 2.0)
		for turn: int in [-1, 1]:
			var outgoing := incoming.rotated(float(turn) * PI / 2.0)
			for length in [24.0, 48.0, 96.0]:
				for step in range(1, 35):
					var rail := turn_pose(incoming, outgoing, step, length)
					var forward := (rail[-1] - rail[-2]).normalized()
					var target: Vector2 = rail[-1] + forward * 12.0
					for bite in [0.0, 0.5, 1.0]:
						snake.update_pose(rail, forward, 64.0, true, bite, target)
						body_inverted += inverted_triangles(snake._body.mesh)
						shadow_inverted += inverted_triangles(snake._shadow_contact)
						shadow_inverted += inverted_triangles(snake._shadow_outer)
						if snake.original_pixel_art and not wrap_fits_throat(snake):
							misplaced_wraps += 1
						cases += 1
	if body_inverted + shadow_inverted > 0:
		printerr("FAIL: ", body_inverted, " inverted skin triangles and ", shadow_inverted,
			" inverted shadow triangles across ", cases, " turn fixtures.")
		quit(1)
		return
	if not growth_preserves_material(snake):
		printerr("FAIL: Growing along the same path shifted the existing skin's material coordinates.")
		quit(1)
		return
	if misplaced_wraps > 0:
		printerr("FAIL: ", misplaced_wraps, " wraps left their fitted throat section or lost opposing roots.")
		quit(1)
		return
	print("PASS: ", cases, " raised and biting turn fixtures have consistent skin and shadow winding. Growth preserves UVs.")
	if snake.original_pixel_art:
		print("PASS: ", cases, " original-art wraps follow the skin rails with opposite sides through turn and bite poses.")
	quit()

func wrap_fits_throat(snake: Node2D) -> bool:
	var wrap = snake._wrap
	var vertices: PackedVector2Array = snake._body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var distance: float = wrap.distance_behind_jaw
	var rear := 0
	while snake._from_head[rear + 1] > distance:
		rear += 1
	var amount := inverse_lerp(snake._from_head[rear], snake._from_head[rear + 1], distance)
	var left := vertices[2 * rear].lerp(vertices[2 * rear + 2], amount)
	var right := vertices[2 * rear + 1].lerp(vertices[2 * rear + 3], amount)
	var center_error: float = wrap.center.distance_to((left + right) * 0.5)
	var width := left.distance_to(right)
	var triangle: Vector2 = wrap.triangle_root
	var knot: Vector2 = wrap.knot_root
	var along := (right - left).normalized()
	var separated := (triangle - knot).dot(along)
	return center_error < 0.001 and distance > 0.0 and distance <= 12.0 \
		and separated >= -0.02 and separated <= width + 2.0 \
		and wrap._triangle_near != wrap._knot_near

func growth_preserves_material(snake: Node2D) -> bool:
	var before := PackedVector2Array([Vector2(100, 150), Vector2(102, 150), Vector2(104, 150)])
	var after := PackedVector2Array([Vector2(98, 150), Vector2(100, 150), Vector2(102, 150), Vector2(104, 150)])
	snake.update_pose(before, Vector2.RIGHT, 100.0, false)
	var before_uvs: PackedVector2Array = snake._body.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	snake.update_pose(after, Vector2.RIGHT, 200.0, false)
	var after_uvs: PackedVector2Array = snake._body.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	return before_uvs == after_uvs.slice(2)
