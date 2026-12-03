extends SceneTree
## Native turn-order and very subtle organic presentation evidence.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const OUT := "res://art/previews/round-46-charlie-organic-turn/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var revision:="v1"
var failures:=PackedStringArray()
var hashes:={}
var heading_records:=[]
var alpha_errors:=0
var protected_samples:=0
var protected_errors:=0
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
	var paths: Array[String]=["res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_palette.gdshader","res://presentation/charlie2d/head_led_workshop.gd"]
	for extra in ["head_led_heading_views.gd","head_led_organic_motion.gd"]:
		var filename: String="res://presentation/charlie2d/"+extra
		if FileAccess.file_exists(filename): paths.append(filename)
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(rig.SOURCE+"manifest.json"))
	for view: Dictionary in manifest.views: paths.append(rig.SOURCE+str(view.closed))
	var result:={}
	for filename: String in paths: result[filename]=FileAccess.get_sha256(filename)
	return result
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native image capture requires graphical renderer")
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
	var floor:=Floor.new()
	viewport.add_child(floor)
	viewport.add_child(rig)
	rig.configure(null)
	rig.match_body=false
	rig.show_guides=false
	hashes=source_hashes()
	# Isolate frame choice: the top row is the old sequence, bottom the correction.
	var angles: Array[float]=[90.0,105.0,112.5,120.0,127.5,135.0,150.0,165.0,180.0]
	var strip:=Image.create(1152,256,false,Image.FORMAT_RGBA8)
	for row in range(2):
		rig.legacy_heading_views=row==0
		rig.organic_enabled=false
		for col in range(angles.size()):
			rig.set_pose_override(deg_to_rad(angles[col]),144,Vector2(600,192))
			await draw_frame()
			strip.blit_rect(frame(),Rect2i(536,128,128,128),Vector2i(col*128,row*128))
			heading_records.append({"legacy":row==0,"degrees":angles[col],"view":rig.view_key})
	save_image(strip,"review-southwest-sequence-"+revision+".png")
	var wrap_angles: Array[float]=[170.0,175.0,180.0,185.0,190.0,350.0,355.0,0.0,5.0,10.0]
	var wraps:=Image.create(1280,256,false,Image.FORMAT_RGBA8)
	for row in range(2):
		rig.legacy_heading_views=false
		for col in range(wrap_angles.size()):
			var degrees: float=wrap_angles[col if row==0 else wrap_angles.size()-1-col]
			rig.set_pose_override(deg_to_rad(degrees),144,Vector2(600,192))
			await draw_frame()
			wraps.blit_rect(frame(),Rect2i(536,128,128,128),Vector2i(col*128,row*128))
	save_image(wraps,"review-wrap-both-senses-"+revision+".png")
	# Front-only native readback checks organic UV motion cannot alter versions/alpha/features.
	var path:=Path.new()
	path.configure(Routes.cells(0),144,72)
	rig.configure(path)
	rig.clear_pose_override()
	rig.body_strip.hide()
	rig.show_ground_shadow=false
	floor.hide()
	viewport.transparent_bg=true
	for turn: Dictionary in path.turns:
		for fraction in [0.25,0.5,0.75]:
			var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
			path.seek((distance-path.initial_length)/path.speed)
			var before: Image
			for enabled in range(2):
				rig.organic_enabled=enabled==1
				rig.refresh()
				rig.position=Vector2(600,192)-rig.head_position
				await draw_frame()
				var image:=frame()
				if enabled==0: before=image
				else:
					for y in range(144,240):
						for x in range(552,648):
							var original:=before.get_pixel(x,y)
							var updated:=image.get_pixel(x,y)
							if original.a!=updated.a: alpha_errors+=1
							var green: bool=original.g>original.r*1.015 and original.g>original.b*1.10
							var ink: bool=original.get_luminance()<=0.13
							if original.a>0.99 and (not green or ink):
								protected_samples+=1
								if original!=updated: protected_errors+=1
	check(alpha_errors==0,"organic crown sampling preserves original head alpha")
	check(protected_errors==0,"organic crown sampling preserves opaque eye, jaw and ink samples")
	viewport.transparent_bg=false
	floor.show()
	rig.body_strip.show()
	rig.show_ground_shadow=true
	# Actual clockwise and counterclockwise SW turns: previous left, corrected right.
	var movie_dir:="/tmp/sinaps-organic-turn-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var segments:=[]
	for segment in range(2):
		var route: int=0 if segment==0 else 1
		var turn_index: int=1 if segment==0 else 2
		path.configure(Routes.cells(route),144,72)
		var turn: Dictionary=path.turns[turn_index]
		var start: float=(float(turn.entry_distance)-path.initial_length)/path.speed-0.06
		var rate: float=(float(turn.exit_distance-turn.entry_distance)/path.speed+0.12)/4.0
		segments.append({"route":Routes.id_at(route),"turn_index":turn_index,"start":start,"simulation_rate":rate,"seconds":4})
		for i in range(96):
			path.seek(start+float(i)/24*rate)
			var composite:=Image.create(768,384,false,Image.FORMAT_RGBA8)
			for col in range(2):
				rig.legacy_heading_views=col==0
				rig.organic_enabled=col==1
				rig.refresh()
				rig.position=Vector2(600,192)-rig.head_position
				await draw_frame()
				var native:=frame()
				composite.blit_rect(native,Rect2i(384,96,384,192),Vector2i(col*384,0))
				var detail:=native.get_region(Rect2i(552,168,96,48))
				detail.resize(384,192,Image.INTERPOLATE_NEAREST)
				composite.blit_rect(detail,Rect2i(0,0,384,192),Vector2i(col*384,192))
			var filename:=movie_dir+"/frame-%04d.png"%[segment*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite native movie frame")
			if not FileAccess.file_exists(filename): check(composite.save_png(filename)==OK,"Save native movie composite")
	# Pixel-identical pause and deterministic repeat capture with active subtle motion.
	rig.legacy_heading_views=false
	rig.organic_enabled=true
	rig.refresh()
	path.set_paused(true)
	await draw_frame()
	var paused:=frame().get_data()
	path.advance(0.5)
	rig.refresh()
	await draw_frame()
	check(paused==frame().get_data(),"paused organic native pixels are exact")
	var workshop:=Workshop.new()
	root.add_child(workshop)
	workshop.select_route(0)
	workshop.set_length(3)
	workshop.set_paused(true)
	workshop.seek((float(workshop.motion.turns[1].entry_distance)-workshop.motion.initial_length)/workshop.motion.speed+0.25)
	await draw_frame()
	save_image(root.get_texture().get_image(),"review-workshop-"+revision+".png")
	check(source_hashes()==hashes,"capture leaves runtime and original art unchanged")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"source_sha256":hashes,"heading_states":heading_records,"wrap_angles":wrap_angles,"alpha_errors":alpha_errors,"protected_opaque_samples":protected_samples,"protected_feature_errors":protected_errors,"paused_native_pixels_equal":true,"movie":{"frames":192,"fps":24,"width":768,"height":384,"seconds":8,"segments":segments,"layout":"Previous left / corrected+subtle right; native upper half / nearest4x lower detail"},"limits":"Native configured turn and visual-material evidence, not artistic approval or gameplay/platform acceptance. Logical labels alone do not establish correct painted facing; inspect the strips/replay."}
	var file:=FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native organic-turn: SW order/wrap, head alpha %d errors, %d protected samples/%d errors,192 frames"%["PASS" if failures.is_empty() else "FAIL",alpha_errors,protected_samples,protected_errors])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
