extends SceneTree
## Native grounded-neck evidence; source paintings and ground paths are unchanged.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const OUT := "res://art/previews/round-48-charlie-grounded-neck/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var revision:="v1"
var failures:=PackedStringArray()
var hashes:={}
var effective_heights:=[]
class Floor extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0,0,768,384),Color("28232e"))
		for x in range(17): draw_line(Vector2(x*48,0),Vector2(x*48,384),Color("3a3443"),1)
		for y in range(9): draw_line(Vector2(0,y*48),Vector2(768,y*48),Color("3a3443"),1)
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok and not failures.has(message): failures.append(message)
func draw_frame() -> void:
	for i in range(2):
		await process_frame
		RenderingServer.force_draw(false)
func save_image(img: Image,name: String) -> void:
	check(not FileAccess.file_exists(OUT+name),"Never overwrite "+name)
	if not FileAccess.file_exists(OUT+name): check(img.save_png(OUT+name)==OK,"Save "+name)
func frame() -> Image:
	var image:=viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image
func source_hashes() -> Dictionary:
	var paths: Array[String]=["res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_palette.gdshader","res://presentation/charlie2d/head_led_workshop.gd","res://presentation/charlie2d/head_led_height_profile.gd"]
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(rig.SOURCE+"manifest.json"))
	for view: Dictionary in manifest.views: paths.append(rig.SOURCE+str(view.closed))
	var result:={}
	for filename: String in paths: result[filename]=FileAccess.get_sha256(filename)
	return result
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native capture requires graphical renderer")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	if FileAccess.file_exists(OUT+"review-native-"+revision+".json"):
		push_error("Choose a new capture revision")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	root.content_scale_size=Vector2i(1360,920)
	viewport.size=Vector2i(768,384)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	viewport.add_child(Floor.new())
	viewport.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	rig.match_body=false
	hashes=source_hashes()
	var heights: Array[float]=[24.0,32.0,40.0]
	var comparison:=Image.create(1536,384,false,Image.FORMAT_RGBA8)
	var detail:=Image.create(1024,768,false,Image.FORMAT_RGBA8)
	for row in range(3):
		rig.head_lift_px=heights[row]
		for col in range(2):
			rig.set_pose_override(0 if col==0 else -PI/4,144,Vector2(600,192))
			await draw_frame()
			var image:=frame()
			comparison.blit_rect(image,Rect2i(0,128,768,128),Vector2i(col*768,row*128))
			var crop:=image.get_region(Rect2i(528,136,128,64))
			crop.resize(512,256,Image.INTERPOLATE_NEAREST)
			detail.blit_rect(crop,Rect2i(0,0,512,256),Vector2i(col*512,row*256))
			save_image(image,"review-height-%d-%s-"%[int(heights[row]),"east" if col==0 else "diagonal"]+revision+".png")
	save_image(comparison,"review-height-comparison-"+revision+".png")
	save_image(detail,"review-height-detail-4x-"+revision+".png")
	rig.head_lift_px=40.0
	rig.set_pose_override(0,144,Vector2(600,192))
	await draw_frame()
	var reference:=Image.new()
	check(reference.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/previews/round-01/a-twilight-v1.png"))==OK,"original illustration loads")
	reference.convert(Image.FORMAT_RGBA8)
	var reference_pose:=reference.get_region(Rect2i(640,720,300,145))
	reference_pose.resize(180,87,Image.INTERPOLATE_NEAREST)
	var art_comparison:=Image.create(768,256,false,Image.FORMAT_RGBA8)
	art_comparison.fill(Color("28232e"))
	art_comparison.blit_rect(reference_pose,Rect2i(0,0,180,87),Vector2i(72,76))
	art_comparison.blit_rect(frame(),Rect2i(400,104,300,160),Vector2i(400,48))
	save_image(art_comparison,"review-original-reference-"+revision+".png")
	var sizes:=Image.create(512,384,false,Image.FORMAT_RGBA8)
	rig.head_lift_px=40.0
	for row in range(3):
		var cells: int=[1,2,3][row]
		rig.set_pose_override(0,float(cells)*48,Vector2(600,192))
		await draw_frame()
		# Native short-length comparison, one row per logical length.
		sizes.blit_rect(frame(),Rect2i(256,128,512,128),Vector2i(0,row*128))
		effective_heights.append({"cells":cells,"requested":40,"effective":rig.effective_head_lift_px})
	save_image(sizes,"review-short-lengths-"+revision+".png")
	var directions:=Image.create(1024,512,false,Image.FORMAT_RGBA8)
	for i in range(32):
		rig.set_pose_override(TAU*float(i)/32,144,Vector2(600,192))
		await draw_frame()
		directions.blit_rect(frame(),Rect2i(536,128,128,128),Vector2i((i%8)*128,(i/8)*128))
	save_image(directions,"review-directions-"+revision+".png")
	var path:=Path.new()
	path.configure(Routes.cells(4),144,72)
	rig.configure(path)
	rig.clear_pose_override()
	var bends:=Image.create(768,384,false,Image.FORMAT_RGBA8)
	for row in range(3):
		rig.head_lift_px=heights[row]
		for col in range(3):
			var turn: Dictionary=path.turns[col]
			var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),0.5)
			path.seek((distance-path.initial_length)/path.speed)
			rig.refresh()
			rig.position=Vector2(600,192)-rig.head_position
			await draw_frame()
			bends.blit_rect(frame(),Rect2i(448,112,256,128),Vector2i(col*256,row*128))
	save_image(bends,"review-tight-bends-"+revision+".png")
	var movie_dir:="/tmp/sinaps-grounded-neck-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var segments:=[]
	for segment in range(2):
		var route: int=2 if segment==0 else 4
		path.configure(Routes.cells(route),144,72)
		var turn: Dictionary=path.turns[0]
		var start: float=maxf(0,(float(turn.entry_distance)-path.initial_length)/path.speed-0.25)
		var rate:=0.65 if segment==0 else 0.4
		segments.append({"route":Routes.id_at(route),"start":start,"simulation_rate":rate,"seconds":4})
		for i in range(96):
			path.seek(start+float(i)/24*rate)
			var composite:=Image.create(768,384,false,Image.FORMAT_RGBA8)
			for col in range(2):
				rig.head_lift_px=24.0 if col==0 else 40.0
				rig.refresh()
				rig.position=Vector2(600,192)-rig.head_position
				await draw_frame()
				var native:=frame()
				composite.blit_rect(native,Rect2i(384,96,384,192),Vector2i(col*384,0))
				var crop:=native.get_region(Rect2i(552,160,96,48))
				crop.resize(384,192,Image.INTERPOLATE_NEAREST)
				composite.blit_rect(crop,Rect2i(0,0,384,192),Vector2i(col*384,192))
			var filename:=movie_dir+"/frame-%04d.png"%[segment*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite movie source frame")
			if not FileAccess.file_exists(filename): check(composite.save_png(filename)==OK,"Save movie source frame")
	path.set_paused(true)
	rig.head_lift_px=40.0
	rig.refresh()
	await draw_frame()
	var paused:=frame().get_data()
	path.advance(0.5)
	rig.refresh()
	await draw_frame()
	check(paused==frame().get_data(),"higher organic native pixels pause exactly")
	var workshop:=Workshop.new()
	root.add_child(workshop)
	workshop.select_route(4)
	workshop.set_length(3)
	workshop.set_paused(true)
	workshop.seek(1.0)
	await draw_frame()
	save_image(root.get_texture().get_image(),"review-workshop-"+revision+".png")
	check(source_hashes()==hashes,"capture does not change runtime or head source files")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"requested_heights_px":heights,"effective_short_heights":effective_heights,"heading_states":32,"tight_bend_states":9,"paused_native_pixels_equal":true,"source_sha256":hashes,"movie":{"frames":192,"fps":24,"width":768,"height":384,"seconds":8,"segments":segments,"layout":"24px left /40px right using same new local profile; native upper /4x lower"},"limits":"Native configured posture/turn evidence, not exact original-art likeness or artistic/gameplay/platform acceptance."}
	var file:=FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native grounded-neck: 24/32/40 heights,32headings,9tight bends,192frames"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
