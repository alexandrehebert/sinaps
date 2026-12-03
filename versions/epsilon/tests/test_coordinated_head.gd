extends SceneTree
## Registered-art and attachment tests, not an artistic approval or jaw animation.

const Rig = preload("res://presentation/coordinated_head.gd")
const AssetLoader = preload("res://presentation/food_library.gd")
const DIRECTORY := "res://art/exports/coordinated-charlie-v1"
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _close(actual: Vector2, expected: Vector2, message: String) -> void:
	_check(actual.distance_to(expected) <= 0.001, message)


func _run() -> void:
	if OS.get_cmdline_user_args().has("--geometry-only"):
		_test_geometry_fixture()
		_finish("PASS · fixture geometry, movement, two distinct sockets, anticipation, pause and reset")
		return
	var missing := Rig.new()
	missing.configure("res://art/exports/nonexistent-coordination-fixture")
	_check(not missing.issues.is_empty() and missing.textures.is_empty(), "A missing manifest must be reported")
	missing.free()
	var parent := Node2D.new()
	parent.position = Vector2(73, 39)
	parent.rotation = 0.43
	root.add_child(parent)
	var rig := Rig.new()
	parent.add_child(rig)
	rig.configure(DIRECTORY)
	_check(rig.issues.is_empty(), "Master pose or layers missing or unregistered: " + "; ".join(rig.issues))
	if rig.issues.is_empty():
		_test_registration(rig)
		_test_motion(rig)
		_test_pause(rig)
		_test_reset(rig)
		_test_body_constraint(rig)
		_test_master_reconstruction(rig)
	_finish("PASS · head, neck and bandana share a canvas, 181 rigid states, 61 curved constraints, pause, reset and master recomposition")


func _finish(message: String) -> void:
	if failures.is_empty():
		print(message)
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)


func _test_geometry_fixture() -> void:
	# Independent socket coordinates stress the contract before generated art lands.
	# This mode explicitly excludes extraction, textures and artistic validation.
	var parent := Node2D.new()
	parent.position = Vector2(73, 39)
	parent.rotation = 0.43
	root.add_child(parent)
	var rig := Rig.new()
	parent.add_child(rig)
	rig.canvas_size = Vector2i(96, 64)
	rig.head_anchor = Vector2(68, 28)
	rig.body_socket = Vector2(4, 39)
	rig.neck_socket = Vector2(46, 30)
	rig.collar_socket = rig.neck_socket
	rig.cloth_pivot = Vector2(38, 34)
	rig.cloth_root = rig.cloth_pivot
	rig.mouth_socket = Vector2(89, 27)
	rig.has_mouth_socket = true
	_test_motion(rig)
	_test_pause(rig)
	_test_reset(rig)
	_test_body_constraint(rig)
	_check(not rig.attachment_report()["registration_valid"], "A fixture without artwork must not report registration")


func _test_registration(rig: Node2D) -> void:
	_check(rig.textures.has("cloth_ends"), "Separate loose ends are required to verify secondary motion")
	for name in rig.textures:
		_check(Vector2i(rig.textures[name].get_size()) == rig.canvas_size, "Canvas mismatch: " + str(name))
	_check(rig.collar_socket == rig.neck_socket, "Collar does not use the neck socket")
	_check(rig.cloth_root == rig.cloth_pivot, "Loose ends do not meet the knot")
	_check(rig.has_mouth_socket, "Mouth point is required for food contact")


func _test_motion(rig: Node2D) -> void:
	rig.reset_secondary_motion()
	for index in range(181):
		var time := float(index) / 60.0
		var heading := sin(time * 2.4) * PI
		var bite := 0.5 + 0.5 * sin(time * 5.0)
		var position := Vector2(230 + time * 47, 190 + sin(time) * 29)
		rig.set_state(position, heading, bite, time, 90.0)
		var report: Dictionary = rig.attachment_report()
		var expected_body: Vector2 = position + rig.get_body_offset().rotated(heading)
		var local_neck: Vector2 = (rig.neck_socket - rig.body_socket).rotated(-bite * Rig.MAX_BITE_TILT)
		var expected_neck: Vector2 = expected_body + local_neck.rotated(heading)
		_close(report["body_world"], expected_body, "Body-to-neck cut moves away from its expected world position")
		_close(report["body_tangent_world"], Vector2.RIGHT.rotated(heading - bite * Rig.MAX_BITE_TILT), "Inconsistent body-to-neck tangent")
		_close(report["body_normal_world"], Vector2.DOWN.rotated(heading - bite * Rig.MAX_BITE_TILT), "Inconsistent body-to-neck normal")
		_close(report["neck_world"], expected_neck, "Anatomical neck socket does not follow anticipation")
		_close(report["collar_world"], expected_neck, "Collar detaches during motion")
		_close(report["pans_root_world"], report["knot_world"], "The loose ends separate from the knot")
		_check(float(report["error"]) <= 0.001, "Attachment error exceeds 0.001 px")
		_check(absf(float(report["cloth_sway"])) <= Rig.MAX_CLOTH_SWAY + 0.0001, "Loose ends exceed their range of motion")
		var local_head: Vector2 = (rig.head_anchor - rig.body_socket).rotated(-bite * Rig.MAX_BITE_TILT)
		_close(report["drawn_head_anchor_world"], expected_body + local_head.rotated(heading), "Inconsistent anticipation pivot")
		if rig.has_mouth_socket:
			var mouth_offset: Vector2 = (rig.mouth_socket - rig.body_socket).rotated(-bite * Rig.MAX_BITE_TILT)
			_close(report["mouth_world"], expected_body + mouth_offset.rotated(heading), "Mouth does not follow the head")
		_check(report["jaw_animation"] == "not_delivered_anticipation_only", "An unpainted jaw opening must not be reported")
	# Hold the same body/neck location while changing only the anticipation amount.
	var stable_position := Vector2(410, 230)
	rig.set_state(stable_position, 0.72, 0.0, 3.1, 0.0)
	var resting: Dictionary = rig.attachment_report()
	rig.set_state(stable_position, 0.72, 1.0, 3.2, 0.0)
	var anticipating: Dictionary = rig.attachment_report()
	_close(anticipating["body_world"], resting["body_world"], "Anticipation shifts the body-to-neck seam")
	_check(anticipating["drawn_head_anchor_world"].distance_to(resting["drawn_head_anchor_world"]) > 0.01, "Anticipation does not raise the head")


func _test_pause(rig: Node2D) -> void:
	var before: Dictionary = rig.attachment_report()
	for sample in range(1, 11):
		rig.set_state(Vector2(900 + sample, 50), -1.5, 0.0, 10.0 + sample, 300, true)
		var paused: Dictionary = rig.attachment_report()
		for key in ["body_world", "neck_world", "collar_world", "pans_root_world", "drawn_head_anchor_world", "mouth_world"]:
			_close(paused[key], before[key], "Attachment moves during pause: " + key)
		_check(paused["cloth_sway"] == before["cloth_sway"] and paused["cloth_velocity"] == before["cloth_velocity"], "Spring advances during pause")
		_check(paused["time"] == before["time"], "Presentation time advances during pause")
	rig.set_state(Vector2(410, 230), 0.72, 1.0, 21.0, 0, false)
	var resumed: Dictionary = rig.attachment_report()
	_check(resumed["cloth_sway"] == before["cloth_sway"], "Resuming applies accumulated impulse")


func _test_reset(rig: Node2D) -> void:
	rig.reset_secondary_motion()
	rig.set_state(Vector2(210, 190), 0.0, 0.0, 0.0, 0.0)
	var first: Dictionary = rig.attachment_report()
	for index in range(30):
		rig.set_state(Vector2(210, 190), float(index) * 0.04, 0.8, float(index) / 60, 150)
	rig.reset_secondary_motion()
	rig.set_state(Vector2(210, 190), 0.0, 0.0, 0.0, 0.0)
	var reset: Dictionary = rig.attachment_report()
	_close(reset["neck_world"], first["neck_world"], "Socket reset is nondeterministic")
	_check(reset["cloth_sway"] == 0.0 and reset["cloth_velocity"] == 0.0, "Incomplete secondary motion reset")


func _test_body_constraint(rig: Node2D) -> void:
	rig.clear_body_constraint()
	rig.reset_secondary_motion()
	for index in range(61):
		var time := float(index) / 60.0
		var heading := 0.4 + sin(time * 3.0) * 0.8
		var bite := 0.5 + sin(time * 4.0) * 0.5
		var position := Vector2(330 + time * 24, 210 + sin(time) * 12)
		rig.set_state(position, heading, bite, time, 100)
		var constraint := position + Vector2(-56, 22).rotated(heading)
		var tangent := Vector2.RIGHT.rotated(heading - 0.85)
		rig.set_body_constraint(constraint, tangent)
		var report: Dictionary = rig.attachment_report()
		_close(report["body_world"], constraint, "Rear cut does not follow the rail constraint")
		_close(report["body_tangent_world"], tangent, "Rear tangent does not follow the rail")
		_close(report["collar_world"], report["neck_world"], "Collar detaches while the neck bends")
		_close(report["pans_root_world"], report["knot_world"], "Loose ends detach while the neck bends")
		var normal := Vector2(-tangent.y, tangent.x)
		_close(rig.map_source_to_world(rig.body_socket + Vector2(0, 13)), constraint + normal * 13, "Deformed cut loses its shared normal")
		_close(rig.map_source_to_world(rig.body_socket + Vector2(-3, 0)), constraint - tangent * 3, "Rear extrapolation loses the rail tangent")
		var unconstrained_body: Vector2 = position + rig.get_body_offset().rotated(heading)
		for source in [rig.head_anchor, rig.mouth_socket, Vector2(rig.neck_socket.x, rig.body_socket.y), Vector2(rig.neck_socket.x + 0.5, 5)]:
			var expected: Vector2 = unconstrained_body + (source - rig.body_socket).rotated(heading - bite * Rig.MAX_BITE_TILT)
			_close(rig.map_source_to_world(source), expected, "Rear constraint deforms the face")
		var centerline: PackedVector2Array = report["neck_centerline_world"]
		_check(centerline.size() > 2, "Constrained neck does not expose its control curve")
		_close(centerline[0], constraint, "Centerline does not start at the constraint")
		for point in centerline:
			_check(point.is_finite(), "Non-finite vertex on the neck curve")
		if index % 15 == 0:
			for loose_ends in [false, true]:
				var mesh: ArrayMesh = rig._build_mesh(loose_ends)
				_check(mesh.get_surface_count() == 1, "Empty neck mesh")
				var arrays: Array = mesh.surface_get_arrays(0)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
				_check(vertices.size() == uvs.size() and vertices.size() > 100, "Mesh has no subdivisions")
				for vertex_index in vertices.size():
					var vertex := vertices[vertex_index]
					var actual_world: Vector2 = rig.to_global(Vector2(vertex.x, vertex.y))
					var source: Vector2 = uvs[vertex_index] * Vector2(rig.canvas_size)
					_close(actual_world, rig.map_source_to_world(source, loose_ends), "Rendered mesh does not follow the measured attachments")
	var before: Dictionary = rig.attachment_report()
	rig.set_state(Vector2(999, 0), 2.0, 0.0, 10.0, 100, true)
	rig.set_body_constraint(Vector2(888, 0), Vector2.UP)
	var paused: Dictionary = rig.attachment_report()
	_close(paused["body_world"], before["body_world"], "Constraint moves during pause")
	_close(paused["neck_world"], before["neck_world"], "Deformed neck advances during pause")
	_check(paused["neck_centerline_world"] == before["neck_centerline_world"], "Neck curve changes during pause")
	rig.reset_secondary_motion()
	var reset: Dictionary = rig.attachment_report()
	_close(reset["body_world"], before["body_world"], "Secondary motion reset loses the rail constraint")
	_close(reset["pans_root_world"], reset["knot_world"], "Reset detaches loose ends from the knot")
	rig.clear_body_constraint()
	_check(not rig.attachment_report()["body_constrained"], "Constraint cannot be cleared explicitly")


func _test_master_reconstruction(rig: Node2D) -> void:
	var reference_name: String = str(rig.metadata.get("head_master", "head-master.png"))
	var reference := AssetLoader.read_texture(DIRECTORY.path_join(reference_name))
	_check(reference != null, "Crop of the fitted master is required to verify recomposition")
	if reference == null:
		return
	var expected: Image = reference.get_image()
	expected.convert(Image.FORMAT_RGBA8)
	_check(expected.get_size() == rig.canvas_size, "Master crop is outside the registered canvas")
	if expected.get_size() != rig.canvas_size:
		return
	var composed := Image.create(rig.canvas_size.x, rig.canvas_size.y, false, Image.FORMAT_RGBA8)
	composed.fill(Color.TRANSPARENT)
	for key in ["collar_back", "head_neck", "cloth_ends", "collar_front"]:
		if rig.textures.has(key):
			var image: Image = rig.textures[key].get_image()
			image.convert(Image.FORMAT_RGBA8)
			composed.blend_rect(image, Rect2i(Vector2i.ZERO, rig.canvas_size), Vector2i.ZERO)
	var differences := 0
	var worst := 0.0
	for y in rig.canvas_size.y:
		for x in rig.canvas_size.x:
			var actual := composed.get_pixel(x, y)
			var target := expected.get_pixel(x, y)
			if actual.a <= 0.0 and target.a <= 0.0:
				continue
			var difference := maxf(maxf(absf(actual.r - target.r), absf(actual.g - target.g)), maxf(absf(actual.b - target.b), absf(actual.a - target.a)))
			worst = maxf(worst, difference)
			if difference > 2.0 / 255.0:
				differences += 1
	_check(differences == 0, "Recomposed master differs by %d pixels, maximum error %.4f" % [differences, worst])
