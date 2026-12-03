extends SceneTree

const Review := preload("res://presentation/preproduction_review.gd")
const OUTPUT := "res://art/previews/round-19-preproduction/native/"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Review.SIZE
	root.content_scale_size = Review.SIZE
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var scene := Review.new()
	root.add_child(scene)
	await process_frame
	if not scene.issues.is_empty():
		push_error(str(scene.issues))
		quit(1)
		return
	for page in 2:
		for guides in [false, true]:
			scene.page = page
			scene.guides = guides
			scene.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var name := ("food" if page == 0 else "mechanisms") + ("-guides" if guides else "-clean") + "-v1.png"
			var error := root.get_texture().get_image().save_png(OUTPUT + name)
			if error != OK:
				push_error("Capture failed: " + name)
				quit(1)
				return
	print("PASS · four native 1200×930 art review captures at 48 px cell scale")
	quit(0)
