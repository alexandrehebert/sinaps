extends SceneTree
const OUT := "res://art/previews/round-52-charlie-map/"
var wrapper
var failures := []
func _initialize() -> void: call_deferred("run")
func settle() -> void:
	for i in range(5):
		await process_frame
		RenderingServer.force_draw(false)
func run() -> void:
	root.size=Vector2i(390,844)
	wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	wrapper.review.autoplay=false
	wrapper.review.set_motion_paused(true)
	var states:=[]
	for dimensions in [Vector2i(390,844),Vector2i(844,390),Vector2i(1200,900)]:
		root.size=dimensions
		await settle()
		var outside:=[]
		for control: Control in [wrapper.title,wrapper.toolbar,wrapper.extras,wrapper.board_image,wrapper.status]:
			if not Rect2(Vector2.ZERO,dimensions).encloses(control.get_global_rect()):outside.append({"class":control.get_class(),"rect":str(control.get_global_rect())})
		states.append({"dimensions":str(dimensions),"outside":outside,"board_size":str(wrapper.board_image.size)})
		if not outside.is_empty():failures.append(str(dimensions))
		var path:=OUT+"review-layout-%dx%d-v1.png"%[dimensions.x,dimensions.y]
		if not FileAccess.file_exists(path):root.get_texture().get_image().save_png(path)
	FileAccess.open(OUT+"review-responsive-v1.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":failures.is_empty(),"states":states,"limits":"Native resizeddesktopwindow layoutprobe only, not a browser or real-phone acceptance check."},"\t")+"\n")
	print("%s resizeddesktop layout: %s"%["PASS" if failures.is_empty() else "FAIL",str(failures)])
	quit(0 if failures.is_empty() else 1)
