extends "res://tests/capture_snake_head_only.gd"
## Reproduce the southbound seam during feeding and inspect the body layer.

const SEAM_OUTPUT := "res://art/previews/round-31-front-seam/"
const REPRO_TIME := 5.59722222222222
const CROP := Vector2i(100, 100)


func _seam_crop() -> Image:
	var center := Vector2i((Review.ORIGIN + scene.rig.head_position - Vector2(scene.rig.heading) * 18.0).round())
	return root.get_texture().get_image().get_region(Rect2i(center - CROP / 2, CROP))


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.autoplay = false
	scene.set_clean_capture()
	scene.set_bandana(false)
	var tested := 0
	var highest := 0
	for route in 3:
		scene.select_route(route)
		for food: Dictionary in scene.motion.foods:
			var contact: float = (food["contact_distance"] - scene.motion.initial_length) / scene.motion.speed
			for frame in range(-9, 9):
				scene.seek_motion(contact + frame / 60.0)
				if scene.rig.heading.y < 0.7:
					continue
				scene.rig.head_mesh.hide()
				await _render()
				var pixels: Image = scene.snake_view.get_texture().get_image()
				var socket := Vector2i(Vector2(scene.rig.body_socket).round())
				for y in range(-15, -3):
					var black := 0
					for x in range(-8, 9):
						var paint := pixels.get_pixelv(socket + Vector2i(x, y))
						if paint.a > 0.9 and maxf(paint.r, maxf(paint.g, paint.b)) < 0.025:
							black += 1
					highest = maxi(highest, black)
				tested += 1
	scene.rig.head_mesh.show()
	_check(tested >= 32 and highest == 0, "no black texels appear across the opaque neck during southbound feeding")
	scene.select_route(2)
	scene.seek_motion(REPRO_TIME)
	await _render()
	var after := _seam_crop()
	_check(after.save_png(SEAM_OUTPUT + "front-seam-fixed-v12.png") == OK, "save fixed neck crop")
	var before := Image.load_from_file(SEAM_OUTPUT + "front-seam-before-v12.png")
	var comparison := Image.create_empty(CROP.x * 2, CROP.y, false, Image.FORMAT_RGBA8)
	comparison.blit_rect(before, Rect2i(Vector2i.ZERO, CROP), Vector2i.ZERO)
	comparison.blit_rect(after, Rect2i(Vector2i.ZERO, CROP), Vector2i(CROP.x, 0))
	comparison.resize(CROP.x * 6, CROP.y * 3, Image.INTERPOLATE_NEAREST)
	_check(comparison.save_png(SEAM_OUTPUT + "front-seam-comparison-v12.png") == OK, "save enlarged comparison")
	scene.set_bandana(true)
	await _render()
	_check(_seam_crop().save_png(SEAM_OUTPUT + "front-seam-dressed-v12.png") == OK, "save dressed neck crop")
	var report := FileAccess.open(SEAM_OUTPUT + "native-seam-check-v12.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"sampled_frames": tested, "max_black_pixels": highest, "failures": Array(failures)}, "\t") + "\n")
	report.close()
	for failure in failures:
		push_error(failure)
	print("%s native front seam · %d feeding frames, %d black pixels in the worst neck row" % ["PASS" if failures.is_empty() else "FAIL", tested, highest])
	quit(0 if failures.is_empty() else 1)
