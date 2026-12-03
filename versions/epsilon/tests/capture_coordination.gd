extends SceneTree

var _output := "res://art/previews/round-12-coordination/engine/"


func _initialize() -> void:
	call_deferred("_run")


func _save(scene: Node, filename: String) -> void:
	scene.queue_redraw()
	scene.snake.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(_output + filename)
	if result != OK:
		push_error("Capture impossible : " + filename)
		quit(1)
	print("CAPTURE " + filename)


func _run() -> void:
	root.size = Vector2i(720, 1080)
	root.content_scale_size = Vector2i(720, 1080)
	DirAccess.make_dir_recursive_absolute(_output)
	var scene: Node = load("res://presentation/coordination_scene.tscn").instantiate()
	root.add_child(scene)
	scene.snake.set_process(false)
	scene.set_clean_capture()
	await _save(scene, "coordination-start-v2.png")
	scene.set_grid(true)
	await _save(scene, "coordination-start-guides-v2.png")
	scene.set_grid(false)
	while scene.snake.ingestion_count == 0 and scene.snake.elapsed < 3:
		scene.snake.advance(1.0 / 120)
	await _save(scene, "coordination-contact-v2.png")
	scene.snake.advance(maxf(0, 1.71 - scene.snake.elapsed))
	await _save(scene, "coordination-midturn-v2.png")
	scene.set_grid(true)
	await _save(scene, "coordination-midturn-guides-v2.png")
	scene.set_grid(false)
	scene.snake.advance(maxf(0, 2.85 - scene.snake.elapsed))
	await _save(scene, "coordination-digestion-v2.png")
	scene.set_grid(true)
	await _save(scene, "coordination-turn-guides-v2.png")
	scene.set_grid(false)
	scene.snake.advance(3.0)
	await _save(scene, "coordination-tail-v2.png")
	print("INFO elapsed=%.3f ingestions=%d contact_surface_gap=%.3f" % [scene.snake.elapsed, scene.snake.ingestion_count, scene.snake.contact_error])
	quit(0)
