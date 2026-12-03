extends SceneTree
## Native independent full-composite and anterior-face seam review.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Baseline := preload("res://art/previews/round-51-charlie-neck-seam/baseline-head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-51-charlie-neck-seam/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var baseline:=Baseline.new()
var floor_node:=Floor.new()
var revision:="v1"
var failures:=PackedStringArray()
var composite_alpha_errors:=0
var anterior_errors:=0
var anterior_samples:=0
var anterior_alpha_errors:=0
var hashes:={}
var focus_rows:=[]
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
func frame() -> Image:
	var result:=viewport.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result
func save_image(image: Image,name: String) -> void:
	check(not FileAccess.file_exists(OUT+name),"Never overwrite "+name)
	if not FileAccess.file_exists(OUT+name): check(image.save_png(OUT+name)==OK,"Save "+name)
func source_hashes() -> Dictionary:
	var paths: Array[String]=["res://art/source/round-26-snake-heads/turnaround-24-v1.png","res://art/previews/round-01/a-twilight-v1.png"]
	for filename in DirAccess.get_files_at("res://presentation/charlie2d/"):
		if filename.begins_with("head_led") and (filename.ends_with(".gd") or filename.ends_with(".gdshader")):paths.append("res://presentation/charlie2d/"+filename)
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(rig.SOURCE+"manifest.json"))
	for view: Dictionary in manifest.views: paths.append(rig.SOURCE+str(view.closed))
	var result:={}
	for filename: String in paths:result[filename]=FileAccess.get_sha256(filename)
	return result
func set_static(degrees: float,length: float=144,lift: float=6) -> void:
	for item in [rig,baseline]:
		item.position=Vector2.ZERO
		item.head_lift_px=lift
		item.set_pose_override(deg_to_rad(degrees),length,Vector2(600,192))
func select(which: int) -> void:
	rig.visible=which==1
	baseline.visible=which==0
func pair_sheet(angles: Array,name: String,length: float=144,lift: float=6,scale_factor: int=4) -> void:
	var w:=128*scale_factor
	var h:=80*scale_factor
	var sheet:=Image.create(w*angles.size(),h*2,false,Image.FORMAT_RGBA8)
	for col in angles.size():
		set_static(float(angles[col]),length,lift)
		for which in range(2):
			select(which)
			await draw_frame()
			var crop:=frame().get_region(Rect2i(528,144,128,80))
			crop.resize(w,h,Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(crop,Rect2i(0,0,w,h),Vector2i(col*w,which*h))
	save_image(sheet,name+"-"+revision+".png")
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native capture requires graphical renderer")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	if FileAccess.file_exists(OUT+"review-native-"+revision+".json"):
		push_error("Choose a new capture revision")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	viewport.size=Vector2i(768,384)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	viewport.add_child(floor_node)
	viewport.add_child(rig)
	rig.configure(null)
	viewport.add_child(baseline)
	baseline.configure(null)
	for item in [rig,baseline]:
		item.show_guides=false
		item.show_ground_shadow=false
	hashes=source_hashes()
	await pair_sheet([0,-15,-30,-45],"review-east-diagonal-4x")
	await pair_sheet([15,30,45],"review-east-down-4x")
	await pair_sheet([90,180,270],"review-cardinals-4x")
	await pair_sheet([0,-45,45,180],"review-height12-4x",144,12)
	for cells in [1,2,3]:await pair_sheet([0,-45,45,180],"review-length%d-4x"%cells,cells*48,6)
	var path:=Path.new()
	var angles: Array[float]=[-45,-30,-22.5,-15,-7.51,-7.49,0,7.49,7.51,15,22.5,30,45]
	var transition:=Image.create(angles.size()*128,256,false,Image.FORMAT_RGBA8)
	for col in angles.size():
		var degrees:=angles[col]
		var cells: Array[Vector2i]=[]
		cells.assign([Vector2i(1,8),Vector2i(5,8),Vector2i(5,7),Vector2i(10,7)] if degrees<=0 else [Vector2i(1,2),Vector2i(5,2),Vector2i(5,5),Vector2i(10,5)])
		path.configure(cells,144,72)
		var turn: Dictionary=path.turns[1]
		var fraction: float=(degrees+90)/90 if degrees<=0 else (90-degrees)/90
		var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
		path.seek((distance-path.initial_length)/path.speed)
		for item in [rig,baseline]:
			item.head_lift_px=6
			item.configure(path)
			item.clear_pose_override()
			item.position=Vector2(600,192)-item.head_position
		focus_rows.append({"degrees":degrees,"view":rig.view_key})
		for which in range(2):
			select(which)
			await draw_frame()
			transition.blit_rect(frame(),Rect2i(528,128,128,128),Vector2i(col*128,which*128))
	save_image(transition,"review-bent-transitions-"+revision+".png")
	var close:=transition.get_region(Rect2i(0,0,512,256))
	close.resize(1536,768,Image.INTERPOLATE_NEAREST)
	save_image(close,"review-bent-diagonal-3x-"+revision+".png")
	# All32native composites: alpha must be identical when the posterior fade
	# only reveals the actual opaque ribbon. Foreground face must be untouched.
	floor_node.visible=false
	viewport.transparent_bg=true
	var direction_sheet:=Image.create(1024,1024,false,Image.FORMAT_RGBA8)
	for i in range(32):
		set_static(float(i)*360/32)
		var pictures: Array[Image]=[]
		for which in range(2):
			select(which)
			await draw_frame()
			pictures.append(frame())
			direction_sheet.blit_rect(frame(),Rect2i(536,128,128,128),Vector2i((i%8)*128,(i/8+which*4)*128))
		for y in range(128,256):
			for x in range(512,672):
				if pictures[0].get_pixel(x,y).a!=pictures[1].get_pixel(x,y).a:composite_alpha_errors+=1
		# Compare head-only native foreground to the frozen previous head.
		for item in [rig,baseline]:item.body_strip.visible=false
		var heads: Array[Image]=[]
		for which in range(2):
			select(which)
			await draw_frame()
			heads.append(frame())
		for y in range(144,240):
			for x in range(544,656):
				var point:=Vector2(x+0.5,y+0.5)-rig.drawn_head_position
				if point.dot(rig.heading)<0:continue
				var a:=heads[0].get_pixel(x,y)
				var b:=heads[1].get_pixel(x,y)
				if a.a!=b.a:anterior_alpha_errors+=1
				if a.a>0.85:
					anterior_samples+=1
					if a!=b:anterior_errors+=1
		for item in [rig,baseline]:item.body_strip.visible=true
	save_image(direction_sheet,"review-directions-"+revision+".png")
	check(composite_alpha_errors==0,"head/body composite alpha unchanged at32headings")
	check(anterior_errors==0 and anterior_alpha_errors==0,"anterior face RGBA equals prior rendering at32headings")
	floor_node.visible=true
	viewport.transparent_bg=false
	# Six true tight-bend states, both heights.
	var bends:=Image.create(768,512,false,Image.FORMAT_RGBA8)
	path.configure(Routes.cells(4),144,72)
	for item in [rig,baseline]:
		item.configure(path)
		item.clear_pose_override()
	for row in range(2):
		for col in range(3):
			var turn: Dictionary=path.turns[col]
			var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),0.5)
			path.seek((distance-path.initial_length)/path.speed)
			for which in range(2):
				for item in [rig,baseline]:
					item.head_lift_px=6 if row==0 else 12
					item.refresh()
					item.position=Vector2(600,192)-item.head_position
				select(which)
				await draw_frame()
				bends.blit_rect(frame(),Rect2i(448,112,256,128),Vector2i(col*256,(row*2+which)*128))
	save_image(bends,"review-tight-bends-"+revision+".png")
	var movie_dir:="/tmp/sinaps-neck-seam-"+revision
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
				for item in [rig,baseline]:
					item.head_lift_px=6
					item.refresh()
					item.position=Vector2(600,192)-item.head_position
				select(col)
				await draw_frame()
				var native:=frame()
				composite.blit_rect(native,Rect2i(384,96,384,192),Vector2i(col*384,0))
				var crop:=native.get_region(Rect2i(552,160,96,48))
				crop.resize(384,192,Image.INTERPOLATE_NEAREST)
				composite.blit_rect(crop,Rect2i(0,0,384,192),Vector2i(col*384,192))
			var filename:=movie_dir+"/frame-%04d.png"%[segment*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite movie source frame")
			if not FileAccess.file_exists(filename):check(composite.save_png(filename)==OK,"Save movie source frame")
	select(1)
	path.set_paused(true)
	rig.refresh()
	await draw_frame()
	var held:=frame().get_data()
	path.advance(0.5)
	rig.refresh()
	await draw_frame()
	check(held==frame().get_data(),"pause freezes exact native pixels")
	check(source_hashes()==hashes,"capture does not change runtime or source artwork")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"heading_states":32,"composite_alpha_errors":composite_alpha_errors,"anterior_face_samples":anterior_samples,"anterior_face_errors":anterior_errors,"anterior_alpha_errors":anterior_alpha_errors,"focus_states":focus_rows,"heights":[6,12],"short_lengths_cells":[1,2,3],"tight_bend_states":6,"pause_native_pixels_equal":held==frame().get_data(),"source_sha256":hashes,"movie":{"frames":192,"fps":24,"width":768,"height":384,"seconds":8,"segments":segments,"layout":"Frozen round50 left /neck seam correction right,6pxlift,native upper /4x lower"},"limits":"Posterior head alpha intentionally changes only within ribbon overlap. Native all-heading composite silhouette and anterior face RGBA checked against frozen prior runtime. Configured review, not artistic approval or exact reference likeness/gameplay/platform acceptance."}
	FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native neck-seam:32headings,%danteriorpixels,%dfaceerrors,%dcompositealphaerrors,192movieframes"%["PASS" if failures.is_empty() else "FAIL",anterior_samples,anterior_errors,composite_alpha_errors])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
