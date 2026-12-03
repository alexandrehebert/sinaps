extends SceneTree
## Native-scale map and isolated tail comparisons, with unmodified source paint.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-53-charlie-grounded-tail/"
var revision := "v1"
var failures := PackedStringArray()
var view := SubViewport.new()
var rig := Rig.new()
var states := 0
class Floor extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0,0,768,576),Color("49354c"))
		for x in range(17): draw_line(Vector2(x*48,0),Vector2(x*48,576),Color("68475e"),1)
		for y in range(13): draw_line(Vector2(0,y*48),Vector2(768,y*48),Color("68475e"),1)
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message)
func settle() -> void:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
func save(img: Image,name: String) -> void:
	var filename := OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(filename),"Do not overwrite "+filename)
	if not FileAccess.file_exists(filename): check(img.save_png(filename)==OK,"Save "+filename)
func frame() -> Image:
	var img := view.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	view.size=Vector2i(768,576)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(view)
	view.add_child(Floor.new())
	view.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	rig.show_ground_shadow=false
	var lengths := Image.create(768,480,false,Image.FORMAT_RGBA8)
	for row in range(5):
		var cells: int=[1,2,3,6,10][row]
		rig.set_pose_override(0,cells*48,Vector2(648,288))
		await settle()
		lengths.blit_rect(frame(),Rect2i(0,256,768,96),Vector2i(0,row*96))
		states+=1
	save(lengths,"lengths")
	rig.set_pose_override(0,144,Vector2(480,288))
	await settle()
	var detail := frame().get_region(Rect2i(320,264,192,64))
	detail.resize(768,256,Image.INTERPOLATE_NEAREST)
	save(detail,"east-detail-4x")
	var headings := Image.create(1024,512,false,Image.FORMAT_RGBA8)
	for i in range(32):
		var angle := TAU*float(i)/32
		rig.set_pose_override(angle,144,Vector2(384,288)+Vector2.from_angle(angle)*144)
		await settle()
		headings.blit_rect(frame(),Rect2i(352,256,128,128),Vector2i((i%8)*128,(i/8)*128))
		states+=1
	save(headings,"tail-headings")
	var path := Path.new()
	rig.configure(path)
	rig.clear_pose_override()
	var bends := Image.create(1024,768,false,Image.FORMAT_RGBA8)
	for row in range(6):
		var cells: int=[1,2,3][row%3]
		path.configure(Routes.cells(4 if row<3 else 5),cells*48,72)
		var turn: Dictionary=path.turns[1]
		for col in range(4):
			var distance: float=lerpf(turn.entry_distance,turn.exit_distance,float(col)/3)+path.body_length
			path.seek((distance-path.initial_length)/path.speed)
			rig.refresh()
			var tail: Vector2=rig.body_sections[0].position
			rig.position=Vector2(384,288)-tail
			await settle()
			bends.blit_rect(frame(),Rect2i(288,240,256,128),Vector2i(col*256,row*128))
			states+=1
	save(bends,"tail-bends")
	var held := frame().get_data()
	path.set_paused(true)
	path.advance(0.5)
	rig.refresh()
	await settle()
	check(frame().get_data()==held,"Paused native pixels stay exact")
	view.queue_free()
	await process_frame
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	var arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_grid(false)
	arena.set_debug(false)
	arena.select_route(0)
	arena.set_length(3)
	var turn: Dictionary=arena.motion.turns[0]
	arena.seek_motion(maxf(0.0,(lerpf(turn.entry_distance,turn.exit_distance,0.5)-arena.motion.initial_length)/arena.motion.speed))
	await settle()
	var map: Image=wrapper.board_view.get_texture().get_image()
	save(map,"map-clean")
	var tip: Vector2=arena.ORIGIN-Vector2(arena.ART_RECT.position)+Vector2(arena.rig.body_sections[0].position)
	var crop:=map.get_region(Rect2i(Vector2i(tip)-Vector2i(16,32),Vector2i(192,80)))
	crop.resize(768,320,Image.INTERPOLATE_NEAREST)
	save(crop,"map-tail-4x")
	arena.set_grid(true)
	arena.set_debug(true)
	await settle()
	save(wrapper.board_view.get_texture().get_image(),"map-guides")
	var report := {"passed":failures.is_empty(),"failures":Array(failures),"isolated_states":states,"native_tile_px":48,"paused_pixels_exact":true,"renderer":RenderingServer.get_video_adapter_name(),"rig_sha256":FileAccess.get_sha256("res://presentation/charlie2d/head_led_rig.gd"),"tail_sha256":FileAccess.get_sha256("res://presentation/charlie2d/head_led_tail_profile.gd"),"limits":"Native macOS rendering only; visual approval and Web/phone validation remain separate."}
	var filename:=OUT+"native-"+revision+".json"
	check(not FileAccess.file_exists(filename),"Do not overwrite report")
	if not FileAccess.file_exists(filename): FileAccess.open(filename,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s grounded-tail native: %d isolated states, exact pause, clean/guided map"%["PASS" if failures.is_empty() else "FAIL",states])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
