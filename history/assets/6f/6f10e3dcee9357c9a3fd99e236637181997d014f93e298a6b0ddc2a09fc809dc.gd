extends SceneTree
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(1); return
	root.size=Vector2i(1360,920)
	var workshop:=Workshop.new()
	root.add_child(workshop)
	workshop.select_route(2)
	workshop.set_paused(true)
	workshop.seek(3.9)
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
	var path:="res://art/previews/round-44-charlie-pixel-cohesion/workshop-v4.png"
	assert(not FileAccess.file_exists(path))
	assert(root.get_texture().get_image().save_png(path)==OK)
	print("PASS native workshop capture")
	quit()
