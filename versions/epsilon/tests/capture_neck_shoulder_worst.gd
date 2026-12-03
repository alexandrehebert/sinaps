extends "res://tests/capture_snake_head_only.gd"
## Native appearance at the measured worst short and long-body bend states.

const FIT_OUTPUT := "res://art/previews/round-34-neck-shoulder/"


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_feeding(false)
	var size := Vector2i(192, 192)
	var sheet := Image.create_empty(size.x * 4, size.y * 2, false, Image.FORMAT_RGBA8)
	var cases := [[1, 0, 7.61411417643229], [2, 1, 3.58277357313368], [3, 0, 6.5484130859375], [6, 2, 7.25969]]
	for index in cases.size():
		var state: Array = cases[index]
		scene.set_length(state[0])
		scene.select_route(state[1])
		scene.seek_motion(state[2])
		for dressed in [false, true]:
			scene.set_bandana(dressed)
			await _render()
			sheet.blit_rect(_screen_crop(size), Rect2i(Vector2i.ZERO, size), Vector2i(index, 1 if dressed else 0) * size)
	_check(sheet.save_png(FIT_OUTPUT + "worst-bends-v15.png") == OK, "save actual worst-bend poses")
	print("%s native worst-bend closeups · 1/2/3/6 cells, bare above and dressed below" % ["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)
