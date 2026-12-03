extends SceneTree
const Rig=preload("res://presentation/charlie2d/head_led_rig.gd")
const Shadow=preload("res://presentation/charlie2d/map_shadow.gd")
func _initialize():call_deferred("run")
func run():
	var viewport=SubViewport.new()
	viewport.size=Vector2i(672,576)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var shadow=Shadow.new()
	var rig=Rig.new()
	viewport.add_child(shadow)
	viewport.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	rig.show_ground_shadow=false
	rig.set_pose_override(-PI/4,144,Vector2(480,288))
	shadow.refresh(rig,true)
	for i in range(4):
		await process_frame
		RenderingServer.force_draw(false)
	var image=viewport.get_texture().get_image()
	image.save_png("/tmp/map-shadow-native.png")
	var with_shadow=image.get_data()
	shadow.refresh(rig,false)
	for i in range(4):
		await process_frame
		RenderingServer.force_draw(false)
	var bare=viewport.get_texture().get_image()
	assert(with_shadow!=bare.get_data())
	assert(shadow.ground_vertices.size()==rig.vertices.size())
	assert(shadow.source_head_position==rig.head_position)
	assert(not shadow.visible)
	print("PASS ground-aware map shadow: native delta, exactgroundhead/vertexcount, toggle")
	quit()
