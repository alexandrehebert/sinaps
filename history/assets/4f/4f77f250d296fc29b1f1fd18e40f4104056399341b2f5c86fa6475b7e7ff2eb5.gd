extends SceneTree
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
func _initialize() -> void:
	call_deferred("capture")
func capture() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.content_scale_size = Vector2i(1040,320)
	root.size = Vector2i(1040,320)
	var background := ColorRect.new()
	background.size = Vector2(1040,320)
	background.color = Color("28232e")
	root.add_child(background)
	for i in range(4):
		var rig := Rig.new()
		root.add_child(rig)
		rig.configure(null)
		rig.show_guides = true
		rig.set_pose_override(deg_to_rad([0,-45,-90,90][i]),96,Vector2(130+i*250,160))
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute("res://art/previews/round-43-charlie-head-led")
	image.save_png("res://art/previews/round-43-charlie-head-led/head-only-first-v2.png")
	quit()
