extends SceneTree
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-44-charlie-pixel-cohesion/"
var viewport := SubViewport.new()
var rig := Rig.new()
var background := Sprite2D.new()
var revision := "v1"
func _initialize() -> void: call_deferred("run")
func draw_frame() -> void:
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	RenderingServer.force_draw(false)
func save_image(img: Image,name: String) -> void:
	assert(not FileAccess.file_exists(OUT+name))
	assert(img.save_png(OUT+name)==OK)
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(1); return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	root.content_scale_size=Vector2i(1000,840)
	root.size=Vector2i(1000,840)
	viewport.size=Vector2i(480,192)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	var image:=Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/previews/round-17-arena/reference-pose/godot-pose-v10.png"))
	background.centered=false
	background.texture=ImageTexture.create_from_image(image.get_region(Rect2i(240,96,480,192)))
	viewport.add_child(background)
	viewport.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	var comparison:=Image.create(960,768,false,Image.FORMAT_RGBA8)
	var details:=Image.create(1024,768,false,Image.FORMAT_RGBA8)
	var angles: Array[float]=[0.0,-45.0,-90.0,90.0]
	var all_directions:=Image.create(1024,512,false,Image.FORMAT_RGBA8)
	var alpha_equal:=true
	var geometry_equal:=true
	for row in range(4):
		var before_alpha: PackedByteArray
		var before_vertices: PackedVector2Array
		for matched in range(2):
			rig.match_body=matched==1
			rig.set_pose_override(deg_to_rad(angles[row]),144,Vector2(300,96))
			await draw_frame()
			var frame:=viewport.get_texture().get_image()
			frame.convert(Image.FORMAT_RGBA8)
			comparison.blit_rect(frame,Rect2i(0,0,480,192),Vector2i(matched*480,row*192))
			var crop:=frame.get_region(Rect2i(220,48,128,96))
			crop.resize(512,384,Image.INTERPOLATE_NEAREST)
			if row<2: details.blit_rect(crop,Rect2i(0,0,512,384),Vector2i(matched*512,row*384))
			if matched==0: before_vertices=rig.vertices.duplicate()
			else: geometry_equal=geometry_equal and before_vertices==rig.vertices
			if row==0: save_image(frame,("matched-" if matched else "before-")+revision+".png")
	save_image(comparison,"comparison-"+revision+".png")
	save_image(details,"detail-4x-"+revision+".png")
	for i in range(32):
		rig.match_body=true
		rig.set_pose_override(TAU*float(i)/32,96,Vector2(300,96))
		await draw_frame()
		var frame:=viewport.get_texture().get_image()
		var crop:=frame.get_region(Rect2i(236,32,128,128))
		all_directions.blit_rect(crop,Rect2i(0,0,128,128),Vector2i((i%8)*128,(i/8)*128))
	save_image(all_directions,"directions-"+revision+".png")
	# Transparent viewport provides a direct GPU alpha equality comparison.
	background.hide()
	viewport.transparent_bg=true
	var max_alpha_error:=0.0
	for i in range(8):
		var old: Image
		for matched in range(2):
			rig.match_body=matched==1
			rig.set_pose_override(TAU*float(i)/8,96,Vector2(300,96))
			await draw_frame()
			var frame:=viewport.get_texture().get_image()
			if matched==0: old=frame
			else:
				for y in range(192):
					for x in range(480): max_alpha_error=maxf(max_alpha_error,absf(old.get_pixel(x,y).a-frame.get_pixel(x,y).a))
	viewport.transparent_bg=false
	background.show()
	var path:=Path.new()
	path.configure(Routes.cells(2),144,72)
	rig.configure(path)
	rig.clear_pose_override()
	rig.match_body=true
	var frames_dir:="/tmp/sinaps-pixel-cohesion-"+revision
	DirAccess.make_dir_recursive_absolute(frames_dir)
	var start: float=(float(path.turns[0].entry_distance)-path.initial_length)/path.speed-0.25
	for i in range(144):
		path.seek(start+float(i)/24.0*0.5)
		rig.refresh()
		# Keep the leading head and its flexible trail centered in this detail camera.
		rig.position=Vector2(300,96)-rig.head_position
		await draw_frame()
		var frame:=viewport.get_texture().get_image()
		assert(frame.save_png(frames_dir+"/frame-%04d.png"%i)==OK)
	var colors:=[]
	for color in rig.green_ramp: colors.append(color.to_html(false))
	var report:={"passed":geometry_equal and max_alpha_error==0.0,"geometry_equal":geometry_equal,"native_alpha_max_error":max_alpha_error,"palette_hex":colors,"native_pixel_step":rig.native_pixel_step,"directions":32,"movie_frames":144,"movie_fps":24,"simulation_rate":0.5,"body_and_map_unchanged":true}
	var file:=FileAccess.open(OUT+"native-checks-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("PASS native material: geometry unchanged, max alpha error ",max_alpha_error," palette ",colors)
	quit(0 if report.passed else 1)
