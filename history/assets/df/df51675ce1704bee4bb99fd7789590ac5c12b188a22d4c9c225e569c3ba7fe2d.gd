extends SceneTree
## Native raised-skull / adaptive-tail evidence. PNGs remain authoritative.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const OUT := "res://art/previews/round-45-charlie-raised-head-tail/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var revision:="v1"
var failures:=PackedStringArray()
var hashes:={}
var report:={}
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
	var paths: Array[String]=["res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_tail_profile.gd","res://presentation/charlie2d/head_led_palette.gdshader","res://presentation/charlie2d/head_led_workshop.gd"]
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(rig.SOURCE+"manifest.json"))
	for view: Dictionary in manifest.views: paths.append(rig.SOURCE+str(view.closed))
	var result:={}
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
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
	rig.match_body=false
	rig.show_guides=false
	hashes=source_hashes()
	var head_sheet:=Image.create(1536,256,false,Image.FORMAT_RGBA8)
	for row in range(2):
		var lift: float=[0.0,6.0][row]
		rig.head_lift_px=lift
		for col in range(2):
			rig.set_pose_override(0.0 if col==0 else -PI/4,144,Vector2(600,192))
			await draw_frame()
			var image:=frame()
			head_sheet.blit_rect(image,Rect2i(0,128,768,128),Vector2i(col*768,row*128))
			save_image(image,"review-head-lift-%d-%s-"%[int(lift),"east" if col==0 else "diagonal"]+revision+".png")
	save_image(head_sheet,"review-head-lift-comparison-"+revision+".png")
	var detail:=head_sheet.get_region(Rect2i(504,0,144,256))
	detail.resize(576,1024,Image.INTERPOLATE_NEAREST)
	save_image(detail,"review-head-lift-detail-4x-"+revision+".png")
	var tail_sheet:=Image.create(1536,512,false,Image.FORMAT_RGBA8)
	for row in range(4):
		var cells: int=[2,3,6,10][row]
		for col in range(2):
			rig.long_tail=col==1
			rig.head_lift_px=6
			rig.set_pose_override(0,float(cells)*48,Vector2(600,192))
			await draw_frame()
			var image:=frame()
			tail_sheet.blit_rect(image,Rect2i(0,128,768,128),Vector2i(col*768,row*128))
			save_image(image,"review-tail-%d-cells-%s-"%[cells,"long" if col else "old"]+revision+".png")
	save_image(tail_sheet,"review-tail-length-comparison-"+revision+".png")
	# A close native comparison keeps two-/three-cell anatomy legible side by side.
	var minimum_sheet:=Image.create(768,256,false,Image.FORMAT_RGBA8)
	for row in range(2):
		var crop:=tail_sheet.get_region(Rect2i(768+360,row*128,384,128))
		crop.resize(768,256,Image.INTERPOLATE_NEAREST)
		if row==0: minimum_sheet=crop
		else:
			var combined:=Image.create(768,512,false,Image.FORMAT_RGBA8)
			combined.blit_rect(minimum_sheet,Rect2i(0,0,768,256),Vector2i.ZERO)
			combined.blit_rect(crop,Rect2i(0,0,768,256),Vector2i(0,256))
			minimum_sheet=combined
	save_image(minimum_sheet,"review-minimum-2-vs-3-cells-2x-"+revision+".png")
	rig.long_tail=true
	rig.head_lift_px=6
	var headings:=Image.create(1024,512,false,Image.FORMAT_RGBA8)
	for i in range(32):
		rig.set_pose_override(float(i)*TAU/32,144,Vector2(600,192))
		await draw_frame()
		headings.blit_rect(frame(),Rect2i(536,128,128,128),Vector2i((i%8)*128,(i/8)*128))
	save_image(headings,"review-directions-"+revision+".png")
	# Actual moving bends at two and three cells.
	var path:=Path.new()
	var bend_sheet:=Image.create(768,384,false,Image.FORMAT_RGBA8)
	rig.configure(path)
	rig.clear_pose_override()
	for row in range(2):
		path.configure(Routes.cells(4),float(row+2)*48,72)
		for col in range(3):
			var turn: Dictionary=path.turns[col]
			var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),0.5)
			path.seek((distance-path.initial_length)/path.speed)
			rig.refresh()
			rig.position=Vector2(600,192)-rig.head_position
			await draw_frame()
			bend_sheet.blit_rect(frame(),Rect2i(448,96,256,192),Vector2i(col*256,row*192))
	save_image(bend_sheet,"review-short-bends-2-vs-3-cells-"+revision+".png")
	path.set_paused(true)
	await draw_frame()
	var before:=frame().get_data()
	path.advance(0.2)
	rig.refresh()
	await draw_frame()
	check(before==frame().get_data(),"paused native pixels are exact")
	var movie_dir:="/tmp/sinaps-raised-tail-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var segments:=[]
	for segment in range(2):
		var route: int=2 if segment==0 else 4
		var cells: int=6 if segment==0 else 3
		path.configure(Routes.cells(route),float(cells)*48,72)
		var rate:=0.75 if segment==0 else 0.4
		var start:=maxf(0,(float(path.turns[0].entry_distance)-path.initial_length)/path.speed-0.3)
		segments.append({"route":Routes.id_at(route),"length_cells":cells,"start":start,"simulation_rate":rate,"seconds":4})
		for i in range(96):
			path.seek(start+float(i)/24*rate)
			rig.refresh()
			rig.position=Vector2(600,192)-rig.head_position
			await draw_frame()
			var filename:=movie_dir+"/frame-%04d.png"%[segment*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite movie source")
			if not FileAccess.file_exists(filename): check(frame().save_png(filename)==OK,"Save movie frame")
	# Whole workshop with the actual controls and grid/reference overlays.
	var workshop:=Workshop.new()
	root.add_child(workshop)
	workshop.set_length(3)
	workshop.select_route(4)
	workshop.set_paused(true)
	workshop.seek(1.0)
	await draw_frame()
	save_image(root.get_texture().get_image(),"review-workshop-"+revision+".png")
	check(source_hashes()==hashes,"capture preserves runtime and artwork hashes")
	report={"passed":failures.is_empty(),"failures":Array(failures),"source_sha256":hashes,"head_lifts":[0,6],"tail_lengths":[2,3,6,10],"direction_states":32,"minimum_bend_states":6,"paused_native_pixels_equal":true,"movie":{"frames":192,"fps":24,"width":768,"height":384,"seconds":8,"segments":segments},"limits":"Native configured movement and appearance review only. No art approval, collision/input or platform acceptance."}
	var file:=FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native raised-head/tail capture: 2 supported lifts, 4 tail lengths,32 headings,6 short bends,192 movie frames"%["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)
