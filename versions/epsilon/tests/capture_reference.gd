extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _save(scene: Node, filename: String) -> void:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png("res://art/previews/round-11-reference/engine/" + filename)
	if result != OK:
		push_error("Capture impossible : " + filename)
		quit(1)
	print("CAPTURE " + filename)


func _run() -> void:
	root.size = Vector2i(720, 1080)
	root.content_scale_size = Vector2i(720, 1080)
	DirAccess.make_dir_recursive_absolute("res://art/previews/round-11-reference/engine")
	var scene: Node = load("res://presentation/reference_scene.tscn").instantiate()
	root.add_child(scene)
	scene.set_clean_capture()
	await _save(scene, "reference-scene-v2.png")
	scene.set_grid(true)
	await _save(scene, "reference-grid-v2.png")
	scene.set_grid(false)
	scene.set_pose(1)
	await _save(scene, "reference-pose-s-v2.png")
	quit(0)
