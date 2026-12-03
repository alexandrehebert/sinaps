extends SceneTree
## Native captures of painted orientations. Requires a display driver.

const OUTPUT := "res://art/previews/round-13-directional/engine/"
var scene: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _save(filename: String) -> void:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(OUTPUT + filename)
	if result != OK:
		push_error("Capture impossible : " + filename)
		quit(1)
	print("CAPTURE " + filename)


func _run() -> void:
	root.size = Vector2i(1200, 900)
	root.content_scale_size = Vector2i(1200, 900)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	scene = load("res://presentation/directional_review.tscn").instantiate()
	root.add_child(scene)
	scene.set_clean_capture()
	scene.set_motion(false)
	scene.set_grid(false)
	if not scene.issues.is_empty():
		for issue in scene.issues:
			push_error(issue)
		quit(1)
		return
	if OS.get_cmdline_user_args().has("--record"):
		# With --write-movie and --quit-after, keep the native scene running.
		# It translates the four original orientations; it never rotates them.
		scene.set_motion(true)
		return
	await _save("directions-four-v1.png")
	scene.set_grid(true)
	await _save("directions-four-grid-v1.png")
	scene.set_comparison(false)
	for key in scene.ORDER:
		scene.set_direction(key)
		scene.set_grid(false)
		await _save("direction-" + key + "-v1.png")
		scene.set_grid(true)
		await _save("direction-" + key + "-grid-v1.png")
	scene.set_comparison(true)
	scene.set_grid(false)
	scene.set_motion(true)
	scene.paused = true
	scene.clock = 0.7
	await _save("directions-advance-v1.png")
	quit(0)
