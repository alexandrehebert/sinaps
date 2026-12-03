extends SceneTree
## Native GPU regression for assembling split layers before the shared view blend.

const HeadShader := preload("res://presentation/snake_neck.gdshader")
const OUTPUT := "res://art/previews/round-33-bandana-master/composite-blend-check-v14.json"
var viewport := SubViewport.new()
var sprite := Sprite2D.new()
var material := ShaderMaterial.new()
var samples: Array[Dictionary] = []
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _solid(color: Color) -> ImageTexture:
	var image := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)


func _render_pixel() -> Color:
	for tick in 3:
		await process_frame
		RenderingServer.force_draw(false)
	return viewport.get_texture().get_image().get_pixel(4, 4)


func _sample(label: String, expected: Color) -> void:
	var actual := await _render_pixel()
	var error := (Vector4(actual.r, actual.g, actual.b, actual.a) - Vector4(expected.r, expected.g, expected.b, expected.a)).length()
	if error >= 0.02:
		failures.append(label)
	samples.append({"case": label, "actual_rgba": [actual.r, actual.g, actual.b, actual.a],
		"expected_rgba": [expected.r, expected.g, expected.b, expected.a], "error": error})


func _run() -> void:
	viewport.size = Vector2i(8, 8)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	sprite.centered = false
	sprite.texture = _solid(Color.GREEN)
	material.shader = HeadShader
	material.set_shader_parameter("neighbor_image", _solid(Color.BLUE))
	material.set_shader_parameter("cloth_image", _solid(Color.RED))
	material.set_shader_parameter("neighbor_cloth_image", _solid(Color.TRANSPARENT))
	material.set_shader_parameter("neighbor_basis_x", Vector2.RIGHT)
	material.set_shader_parameter("neighbor_basis_y", Vector2.DOWN)
	material.set_shader_parameter("view_blend", 0.5)
	material.set_shader_parameter("rear_join", 0.0)
	material.set_shader_parameter("show_bandana", true)
	sprite.material = material
	viewport.add_child(sprite)
	# If cloth and skin were blended independently, green would leak into this
	# sample. Correct per-pose composition is an equal red/blue blend.
	await _sample("assemble_before_neighbor_blend", Color(0.5, 0.0, 0.5, 1.0))
	material.set_shader_parameter("show_bandana", false)
	await _sample("bare_head_toggle", Color(0.0, 0.5, 0.5, 1.0))
	material.set_shader_parameter("show_bandana", true)
	sprite.texture = _solid(Color.BLUE)
	material.set_shader_parameter("neighbor_image", _solid(Color.GREEN))
	material.set_shader_parameter("cloth_image", _solid(Color.TRANSPARENT))
	material.set_shader_parameter("neighbor_cloth_image", _solid(Color.RED))
	await _sample("swapped_primary_neighbor", Color(0.5, 0.0, 0.5, 1.0))
	material.set_shader_parameter("view_blend", 0.0)
	sprite.texture = _solid(Color.GREEN)
	material.set_shader_parameter("cloth_image", _solid(Color(1.0, 0.0, 0.0, 0.5)))
	await _sample("partial_cloth_alpha", Color(0.5, 0.5, 0.0, 1.0))
	material.set_shader_parameter("rear_join", 1.0)
	material.set_shader_parameter("body_width", 30.0)
	material.set_shader_parameter("body_image", _solid(Color.BLUE))
	material.set_shader_parameter("cloth_image", _solid(Color.RED))
	await _sample("rear_skin_shading_cannot_recolor_cloth", Color.RED)
	DirAccess.make_dir_recursive_absolute(OUTPUT.get_base_dir())
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	file.store_string(JSON.stringify({"renderer": RenderingServer.get_video_adapter_name(), "samples": samples,
		"failures": Array(failures), "tolerance_rgba_vector": 0.02}, "\t") + "\n")
	file.close()
	for failure in failures:
		push_error(failure)
	print("%s native split-master compositor · %d cases: per-pose alpha, shared blend, bare toggle, symmetric source switch and protected cloth color" % ["PASS" if failures.is_empty() else "FAIL", samples.size()])
	quit(0 if failures.is_empty() else 1)
