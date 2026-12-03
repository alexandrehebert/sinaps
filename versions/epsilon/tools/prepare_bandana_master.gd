extends "res://tests/capture_snake_head_only.gd"
## Registered head + short neck template; no independently fitted garment.

const MASTER_SOURCE := "res://art/source/round-33-bandana-master/"


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_feeding(false)
	scene.set_bandana(false)
	DirAccess.make_dir_recursive_absolute(MASTER_SOURCE)
	var tile := Vector2i(128, 128)
	var anchor := Vector2(80, 64)
	var sheet := Image.create_empty(tile.x * 8, tile.y * 4, false, Image.FORMAT_RGBA8)
	var entries: Array[Dictionary] = []
	for index in scene.rig.views.size():
		var view: Dictionary = scene.rig.views[index]
		_set_heading(view["angle"])
		await _render()
		var crop: Image = scene.snake_view.get_texture().get_image().get_region(Rect2i(Vector2i(scene.rig.head_position - anchor), tile))
		var socket: Vector2 = scene.rig.skull_socket
		for y in tile.y:
			for x in tile.x:
				var at := (Vector2(x, y) + Vector2.ONE * 0.5 - anchor).rotated(-float(view["angle"]))
				if at.x < socket.x - 22.0 or crop.get_pixel(x, y).a < 0.01:
					crop.set_pixel(x, y, Color.TRANSPARENT)
		sheet.blit_rect(crop, Rect2i(Vector2i.ZERO, tile), Vector2i(index % 8, index / 8) * tile)
		entries.append({"id": view["id"], "angle": view["angle"], "socket": [anchor.x + (scene.rig.body_socket - scene.rig.head_position).x, anchor.y + (scene.rig.body_socket - scene.rig.head_position).y]})
	sheet.resize(sheet.get_width() * 3, sheet.get_height() * 3, Image.INTERPOLATE_NEAREST)
	_check(sheet.save_png(MASTER_SOURCE + "head-neck-template-clean-v14.png") == OK, "save registered master template")
	var file := FileAccess.open(MASTER_SOURCE + "template-v14.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"tile": [128, 128], "scale": 3, "anchor": [80, 64], "views": entries}, "\t") + "\n")
	print("PASS registered head and short neck reference · 32 poses")
	quit()
