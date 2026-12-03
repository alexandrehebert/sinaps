extends SceneTree
## Independent regression: preserve the approved East cranium at its original presentation scale.

const Scene := preload("res://presentation/snake_review.tscn")
const Rig := preload("res://presentation/snake_rig.gd")
const SOURCE := "res://art/exports/arena-review-v4/charlie-east-finish-v1.png"
const SOURCE_ANCHOR := Vector2(393, 30)
var failures := PackedStringArray()
var checked_face_pixels := 0
var rigid_samples := 0
var largest_geometry_error := 0.0
var posed_samples := 0
var changed_rgba_pixels := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and not failures.has(message):
		failures.append(message)


func _png(path: String) -> Image:
	var image := Image.new()
	_check(FileAccess.file_exists(path), "reference PNG exists: " + path)
	if FileAccess.file_exists(path):
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK, "raw PNG decodes: " + path)
	return image


static func _left_edge(row: int) -> int:
	if row == 6:
		return 356
	if row == 7:
		return 354
	if row == 8:
		return 352
	if row in [9, 10]:
		return 350
	if row >= 11 and row <= 13:
		return 349
	if row >= 14 and row <= 30:
		return 348
	if row >= 31 and row <= 33:
		return 349
	if row >= 34 and row <= 36:
		return 350
	if row >= 37 and row <= 39:
		return 352
	if row == 40:
		return 353
	if row == 41:
		return 354
	return 355


func _check_source(rig: Node2D) -> void:
	var entry: Dictionary = rig.art["e"]
	var source := _png(SOURCE)
	var exported := _png(Rig.HEAD_ART + entry["closed"])
	var anchor := Rig.point(entry["anchor"])
	var low := Vector2i(10000, 10000)
	var high := Vector2i(-10000, -10000)
	for y in source.get_height():
		for x in range(_left_edge(y), source.get_width()):
			var expected := source.get_pixel(x, y)
			if roundi(expected.a * 255.0) <= 240:
				continue
			var local := Vector2i((anchor + Vector2(x, y) - SOURCE_ANCHOR).round())
			_check(Rect2i(Vector2i.ZERO, exported.get_size()).has_point(local), "the complete approved face fits the runtime canvas")
			if not Rect2i(Vector2i.ZERO, exported.get_size()).has_point(local):
				continue
			checked_face_pixels += 1
			low = low.min(Vector2i(x, y))
			high = high.max(Vector2i(x, y))
			changed_rgba_pixels += int(exported.get_pixelv(local) != expected)
	_check(checked_face_pixels == 2018, "all 2,018 original opaque face pixels are checked")
	_check(changed_rgba_pixels == 0, "neutral East uses byte-exact approved face RGBA without resampling; changed: " + str(changed_rgba_pixels))
	for original: Vector2i in [Vector2i(411, 23), Vector2i(379, 40)]:
		var local := Vector2i((anchor + Vector2(original) - SOURCE_ANCHOR).round())
		_check(exported.get_pixelv(local) == source.get_pixelv(original), "the two lower-alpha approved outline pixels are retained")
	_check(high - low + Vector2i.ONE == Vector2i(64, 43), "the protected approved head retains its native 64 x 43 pixel envelope")
	var opaque_rect := exported.get_used_rect()
	_check(opaque_rect.size == Vector2i(64, 43), "the exported East skull has the approved 64 x 43 envelope and no neck extension")


func _mesh_point(node: MeshInstance2D, uv: Vector2) -> Vector2:
	var arrays: Array = node.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for index in range(0, indices.size(), 3):
		var a := indices[index]
		var b := indices[index + 1]
		var c := indices[index + 2]
		var first := uvs[b] - uvs[a]
		var second := uvs[c] - uvs[a]
		var delta := uv - uvs[a]
		var determinant := first.cross(second)
		if absf(determinant) < 0.0000001:
			continue
		var wb := delta.cross(second) / determinant
		var wc := first.cross(delta) / determinant
		var wa := 1.0 - wb - wc
		if minf(wa, minf(wb, wc)) < -0.0001:
			continue
		var p: Vector3 = vertices[a] * wa + vertices[b] * wb + vertices[c] * wc
		return Vector2(p.x, p.y)
	return Vector2(INF, INF)


func _check_rigid_face(scene: Node2D) -> void:
	scene.set_feeding(false)
	scene.set_bandana(false)
	for count in [1, 2, 3, 6]:
		scene.set_length(count)
		scene.select_route(0)
		# The first corner starts at rail316px. A point4px into that arc
		# retains the East painting and exercises a real residual turn angle.
		var lead: float = scene.rig.head_lead
		var bend_time: float = maxf(0.0, (320.0 - scene.motion.initial_length - lead) / scene.motion.speed)
		for time in [0.0, 0.5, 1.0, bend_time]:
			scene.seek_motion(time)
			var rig: Node2D = scene.rig
			if rig.view_key != "e":
				continue
			var entry: Dictionary = rig.art["e"]
			var anchor := Rig.point(entry["anchor"])
			var size: Vector2 = entry["closed_texture"].get_size()
			var source := _png(SOURCE)
			for y in [8, 16, 24, 32, 40]:
				for x in [348, 350, 354, 360, 370, 380, 390, 400, 410]:
					if x < _left_edge(y) or roundi(source.get_pixel(x, y).a * 255.0) <= 240:
						continue
					var original := Vector2(x + 0.5, y + 0.5) - SOURCE_ANCHOR
					var uv := (anchor + original) / size
					var actual := _mesh_point(rig.head_mesh, uv)
					var at_authored_angle: bool = absf(rig.heading.angle()) < 0.00001
					var expected: Vector2 = rig.head_position + original.rotated(rig.heading.angle()) if at_authored_angle else rig.map_head_point(anchor + original, entry)
					var error := actual.distance_to(expected)
					largest_geometry_error = maxf(largest_geometry_error, error)
					rigid_samples += int(at_authored_angle)
					posed_samples += int(not at_authored_angle)
					_check(actual.is_finite() and error < 0.01, "approved cranium uses the registered transform, including on a one-cell body")
		_check(scene.rig.head_mesh.scale == Vector2.ONE, "short snakes do not resize the head node")
	scene.set_length(3)
	scene.select_route(0)
	scene.seek_motion(0.0)
	_check(rigid_samples >= 60 and posed_samples > 0, "native and in-between poses are exercised")
	var cloth: Dictionary = scene.rig.bandana_pose_report()
	_check(cloth["primary"] == "e" and cloth["shared_canvas"] == Rig.point(scene.rig.art["e"]["size"]), "the East cloth retains the approved head canvas and pose")


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	_check(scene.ready_for_motion and scene.issues.is_empty(), "approved-head scene and assets load")
	if scene.ready_for_motion:
		_check_source(scene.rig)
		_check_rigid_face(scene)
	scene.queue_free()
	if failures.is_empty():
		print("PASS approved snake head · %d byte-exact reference pixels, native 64 x 43 face, %d rigid GPU samples (max error %.6f px), short-body head preservation and registered cloth canvas" % [checked_face_pixels, rigid_samples, largest_geometry_error])
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
