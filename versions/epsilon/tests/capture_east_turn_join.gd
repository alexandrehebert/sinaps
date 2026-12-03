extends SceneTree
## Native artwork-cohesion evidence; source paintings and ground paths are unchanged.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const Baseline := preload("res://art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_rig.gd")
const OUT := "res://art/previews/round-50-charlie-east-turn-join/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var baseline:=Baseline.new()
var floor_node:=Floor.new()
var protected_count:=0
var protected_errors:=0
var alpha_errors:=0
var feature_differences:=[]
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
	var paths: Array[String]=["res://art/source/round-26-snake-heads/turnaround-24-v1.png","res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_palette.gdshader","res://presentation/charlie2d/head_led_workshop.gd","res://presentation/charlie2d/head_led_height_profile.gd","res://presentation/charlie2d/head_led_skin.gdshader","res://presentation/charlie2d/head_led_organic_motion.gd"]
	for filename in DirAccess.get_files_at("res://presentation/charlie2d/"):
		if filename.begins_with("head_led") and (filename.ends_with(".gd") or filename.ends_with(".gdshader")):
			var path: String="res://presentation/charlie2d/"+filename
			if not paths.has(path): paths.append(path)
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
	viewport.add_child(floor_node)
	viewport.add_child(rig)
	rig.configure(null)
	viewport.add_child(baseline)
	baseline.configure(null)
	baseline.show_guides=false
	baseline.visible=false
	rig.show_guides=false
	rig.match_body=false
	hashes=source_hashes()
	var heights: Array[float]=[6.0,10.0,12.0]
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
	rig.head_lift_px=6.0
	rig.set_pose_override(0,144,Vector2(600,192))
	await draw_frame()
	var reference:=Image.new()
	check(reference.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/previews/round-01/a-twilight-v1.png"))==OK,"original illustration loads")
	reference.convert(Image.FORMAT_RGBA8)
	var reference_pose:=reference.get_region(Rect2i(1095,335,350,210))
	var art_comparison:=Image.create(768,256,false,Image.FORMAT_RGBA8)
	art_comparison.fill(Color("28232e"))
	art_comparison.blit_rect(reference_pose,Rect2i(0,0,350,210),Vector2i(16,16))
	art_comparison.blit_rect(frame(),Rect2i(384,80,350,210),Vector2i(400,16))
	save_image(art_comparison,"review-original-reference-"+revision+".png")
	var before_after:=Image.create(1024,512,false,Image.FORMAT_RGBA8)
	for col in range(2):
		var angle: float=0.0 if col==0 else -PI/4
		baseline.set_pose_override(angle,144,Vector2(600,192))
		rig.set_pose_override(angle,144,Vector2(600,192))
		for row in range(2):
			rig.visible=row==1
			baseline.visible=row==0
			await draw_frame()
			var crop:=frame().get_region(Rect2i(528,136,128,64))
			crop.resize(512,256,Image.INTERPOLATE_NEAREST)
			before_after.blit_rect(crop,Rect2i(0,0,512,256),Vector2i(col*512,row*256))
	save_image(before_after,"review-before-after-detail-4x-"+revision+".png")
	baseline.visible=false
	rig.visible=true
	# Reproduce both sides of East on a turning rail, not a straight pose.
	var focus_angles: Array[float]=[-22.5,-15.0,-8.0,-7.51,-7.49,-1.0,0.0,1.0,7.49,7.51,15.0,22.5]
	var transition_sheet:=Image.create(1536,256,false,Image.FORMAT_RGBA8)
	var transition_rows:=[]
	var focus_path:=Path.new()
	for col in focus_angles.size():
		var degrees:=focus_angles[col]
		var cells: Array[Vector2i]=[]
		cells.assign([Vector2i(1,8),Vector2i(5,8),Vector2i(5,7),Vector2i(10,7)] if degrees<=0 else [Vector2i(1,2),Vector2i(5,2),Vector2i(5,5),Vector2i(10,5)])
		focus_path.configure(cells,144,72)
		var turn: Dictionary=focus_path.turns[1]
		var fraction: float=(degrees+90.0)/90.0 if degrees<=0 else (90.0-degrees)/90.0
		var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
		focus_path.seek((distance-focus_path.initial_length)/focus_path.speed)
		rig.configure(focus_path)
		rig.clear_pose_override()
		baseline.configure(focus_path)
		baseline.clear_pose_override()
		var row:={"degrees":degrees,"current_view":rig.view_key,"baseline_view":baseline.view_key}
		transition_rows.append(row)
		for which in range(2):
			rig.visible=which==1
			baseline.visible=which==0
			rig.position=Vector2(600,192)-rig.head_position
			baseline.position=Vector2(600,192)-baseline.head_position
			await draw_frame()
			transition_sheet.blit_rect(frame(),Rect2i(528,128,128,128),Vector2i(col*128,which*128))
	save_image(transition_sheet,"review-east-transition-"+revision+".png")
	var close:=transition_sheet.get_region(Rect2i(256,0,512,256))
	close.resize(1536,768,Image.INTERPOLATE_NEAREST)
	save_image(close,"review-east-negative-threshold-3x-"+revision+".png")
	baseline.visible=false
	rig.visible=true
	rig.position=Vector2.ZERO
	rig.configure(null)
	var sizes:=Image.create(512,384,false,Image.FORMAT_RGBA8)
	rig.head_lift_px=12.0
	for row in range(3):
		var cells: int=[1,2,3][row]
		rig.set_pose_override(0,float(cells)*48,Vector2(600,192))
		await draw_frame()
		# Native short-length comparison, one row per logical length.
		sizes.blit_rect(frame(),Rect2i(256,128,512,128),Vector2i(0,row*128))
		effective_heights.append({"cells":cells,"requested":12,"effective":rig.effective_head_lift_px})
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
	baseline.configure(path)
	baseline.clear_pose_override()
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
	var movie_dir:="/tmp/sinaps-east-turn-join-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var segments:=[]
	for segment in range(2):
		var movie_cells: Array[Vector2i]=[]
		movie_cells.assign([Vector2i(1,8),Vector2i(5,8),Vector2i(5,7),Vector2i(10,7)] if segment==0 else [Vector2i(1,2),Vector2i(5,2),Vector2i(5,5),Vector2i(10,5)])
		path.configure(movie_cells,144,72)
		var turn: Dictionary=path.turns[1]
		var start: float=maxf(0,(float(turn.entry_distance)-path.initial_length)/path.speed-0.25)
		var rate:=0.65 if segment==0 else 0.4
		segments.append({"route":"east_north_east" if segment==0 else "east_south_east","start":start,"simulation_rate":rate,"seconds":4})
		for i in range(96):
			path.seek(start+float(i)/24*rate)
			var composite:=Image.create(768,384,false,Image.FORMAT_RGBA8)
			for col in range(2):
				rig.head_lift_px=6.0
				rig.refresh()
				baseline.refresh()
				rig.visible=col==1
				baseline.visible=col==0
				rig.position=Vector2(600,192)-rig.head_position
				baseline.position=Vector2(600,192)-baseline.head_position
				await draw_frame()
				var native:=frame()
				composite.blit_rect(native,Rect2i(384,96,384,192),Vector2i(col*384,0))
				var crop:=native.get_region(Rect2i(552,160,96,48))
				crop.resize(384,192,Image.INTERPOLATE_NEAREST)
				composite.blit_rect(crop,Rect2i(0,0,384,192),Vector2i(col*384,192))
			var filename:=movie_dir+"/frame-%04d.png"%[segment*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite movie source frame")
			if not FileAccess.file_exists(filename): check(composite.save_png(filename)==OK,"Save movie source frame")
	baseline.visible=false
	rig.visible=true
	path.set_paused(true)
	rig.head_lift_px=6.0
	rig.refresh()
	await draw_frame()
	var paused:=frame().get_data()
	path.advance(0.5)
	rig.refresh()
	await draw_frame()
	check(paused==frame().get_data(),"higher organic native pixels pause exactly")
	# Native head-only readback checks original alpha and protected face samples.
	floor_node.visible=false
	viewport.transparent_bg=true
	rig.position=Vector2.ZERO
	rig.body_strip.visible=false
	rig.show_ground_shadow=false
	var mask_material:=ShaderMaterial.new()
	mask_material.shader=load("res://art/previews/round-50-charlie-east-turn-join/review-feature-mask-v1.gdshader")
	for i in range(32):
		rig.set_pose_override(TAU*float(i)/32,144,Vector2(384,192))
		rig.front_material.set_shader_parameter("turn_flex",1.0)
		rig.front_material.set_shader_parameter("organic_phase",1.2)
		rig.front_sprite.material=null
		await draw_frame()
		var original:=frame()
		rig.front_sprite.material=mask_material
		await draw_frame()
		var mask:=frame()
		rig.front_sprite.material=rig.front_material
		await draw_frame()
		var actual:=frame()
		for y in range(144,240):
			for x in range(320,448):
				var first:=original.get_pixel(x,y)
				var second:=actual.get_pixel(x,y)
				if first.a!=second.a: alpha_errors+=1
				var skin: bool=first.g>first.r*1.015 and first.g>first.b*1.10
				var luma: float=first.r*0.2126+first.g*0.7152+first.b*0.0722
				if mask.get_pixel(x,y).a>0.5:
					protected_count+=1
					if first!=second:
						protected_errors+=1
						if feature_differences.size()<32:feature_differences.append({"heading":i,"xy":[x,y],"original":first.to_html(),"actual":second.to_html(),"skin":skin,"luma":luma})
	check(alpha_errors==0,"head alpha unchanged across32headings")
	check(protected_errors==0,"opaque eye jaw ink samples unchanged across32headings")
	rig.visible=false
	baseline.visible=false
	var workshop:=Workshop.new()
	root.add_child(workshop)
	workshop.select_route(4)
	workshop.set_length(3)
	workshop.set_paused(true)
	workshop.seek(1.0)
	await draw_frame()
	save_image(root.get_texture().get_image(),"review-workshop-"+revision+".png")
	check(source_hashes()==hashes,"capture does not change runtime or head source files")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"requested_heights_px":heights,"protected_face_samples":protected_count,"protected_face_errors":protected_errors,"feature_differences":feature_differences,"alpha_errors":alpha_errors,"effective_short_heights":effective_heights,"heading_states":32,"east_transition_states":transition_rows,"tight_bend_states":9,"paused_native_pixels_equal":true,"source_sha256":hashes,"movie":{"frames":192,"fps":24,"width":768,"height":384,"seconds":8,"segments":segments,"layout":"Previous round49 left /new East turn calibration right, both6px lift; genuine frozen baseline; native upper /4x lower"},"limits":"Native configured posture/turn evidence, not exact original-art likeness or artistic/gameplay/platform acceptance."}
	var file:=FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native east-turn-join: 6/10/12 heights,32headings,9tight bends,192frames"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
