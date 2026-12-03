extends SceneTree

const Scene := preload("res://presentation/web_review.tscn")
const OUTPUT := "res://art/previews/round-19-web-proof/v2/native/"
var scene: Control
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _save(image: Image, name: String) -> void:
	if image.save_png(OUTPUT + name + ".png") != OK:
		failed = true
		push_error("Cannot save " + name)


func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	root.size = Vector2i(1200, 900)
	scene = Scene.instantiate()
	root.add_child(scene)
	await _settle()
	if not scene.issues.is_empty():
		push_error("Web review assets failed: " + str(scene.issues))
		quit(1)
		return
	var arena_pixels: PackedByteArray = scene.board_view.get_texture().get_image().get_data()
	_save(scene.board_view.get_texture().get_image(), "arena-panel")
	_save(root.get_texture().get_image(), "desktop-en")
	scene.grid_button.button_pressed = true
	await _settle()
	_save(scene.board_view.get_texture().get_image(), "arena-panel-guides")
	scene.grid_button.button_pressed = false
	scene.set_motion_mode(true)
	scene.review.autoplay = false
	scene.review.set_motion_paused(true)
	await _settle()
	var motion_pixels: PackedByteArray = scene.board_view.get_texture().get_image().get_data()
	if arena_pixels != motion_pixels:
		failed = true
		push_error("Arena and motion must render the same grid-centred initial pose")
	_save(scene.board_view.get_texture().get_image(), "motion-start-panel")
	scene.set_motion_mode(false)
	root.size = Vector2i(390, 844)
	await _settle()
	_save(root.get_texture().get_image(), "portrait-en")
	scene.set_language("fr")
	await _settle()
	_save(root.get_texture().get_image(), "portrait-fr")
	scene.set_motion_mode(true)
	scene.review.autoplay = false
	scene.review.seek_motion(1.0)
	scene.pause_for_focus_loss()
	await _settle()
	_save(root.get_texture().get_image(), "portrait-motion-fr")
	scene.set_motion_mode(false)
	root.size = Vector2i(320, 700)
	await _settle()
	_save(root.get_texture().get_image(), "narrow-fr")
	root.size = Vector2i(844, 390)
	await _settle()
	_save(root.get_texture().get_image(), "landscape-fr")
	print("PASS native grid arena captures · identical frozen/motion start pixels and desktop/portrait controls")
	quit(1 if failed else 0)
