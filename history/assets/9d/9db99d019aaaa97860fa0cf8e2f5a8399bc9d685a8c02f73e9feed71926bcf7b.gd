extends SceneTree
## Native rendered captures; requires a display driver, not --headless.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(1200, 900)
	var output := "res://art/previews/round-10-interface/engine"
	DirAccess.make_dir_recursive_absolute(output)
	var gallery: Node = load("res://presentation/food_lab.tscn").instantiate()
	root.add_child(gallery)
	gallery.select_biome(4)
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(output + "/marsh-food-review-v1.png")
	if result != OK:
		quit(1)
		return
	print("CAPTURE marsh-food-review-v1.png")
	gallery.queue_free()
	await process_frame
	var lab: Node = load("res://presentation/sprite_lab.tscn").instantiate()
	root.add_child(lab)
	lab._select_biome(3)
	lab.food_index = 3
	lab._food_picker.select(3)
	lab.selected_case = 6
	lab._case_picker.select(6)
	lab._toggle_pause()
	lab.clock = 0.7
	lab.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	result = root.get_texture().get_image().save_png(output + "/charlie-ice-review-v1.png")
	if result != OK:
		quit(1)
		return
	print("CAPTURE charlie-ice-review-v1.png")
	quit(0)
