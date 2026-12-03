extends SceneTree
## Native map replay plus a fixed ground-reference tail detail, never a painted target.
const OUT := "res://art/previews/round-57-charlie-driven-tail/"
var revision := "before-v1"
var failures := PackedStringArray()
var wrapper
var arena
var frames := []
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok and not failures.has(message): failures.append(message)
func settle() -> void:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
func board() -> Image:
	var image: Image=wrapper.board_view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image
func save(image: Image,name: String) -> void:
	var filename:=OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(filename),"Never overwrite "+filename)
	if not FileAccess.file_exists(filename):check(image.save_png(filename)==OK,"Save "+filename)
func hashes() -> Dictionary:
	var result:={}
	for name in ["head_led_rig.gd","head_led_organic_motion.gd","head_led_tail_dynamics.gd","head_led_tail_profile.gd","head_led_path.gd","head_led_skin.gdshader","map_shadow.gd","map_shadow.gdshader","map_outline.gd","map_outline.gdshader"]:
		var path: String="res://presentation/charlie2d/"+name
		if FileAccess.file_exists(path): result[path]=FileAccess.get_sha256(path)
	return result
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	root.size=Vector2i(1360,920)
	wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	# Ignore desktop keystrokes while capturing deterministic evidence.
	root.gui_disable_input=true
	wrapper.set_process_input(false)
	wrapper.set_process_unhandled_input(false)
	wrapper.set_process_unhandled_key_input(false)
	await settle()
	arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_debug(false)
	arena.set_grid(false)
	arena.set_shadows(true)
	check(arena.issues.is_empty(),"Map/rig resources load")
	var sources:=hashes()
	var movie_dir:="/tmp/sinaps-driven-tail-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var strip:=Image.create(1152,384,false,Image.FORMAT_RGBA8)
	for segment in range(2):
		arena.select_route(segment)
		arena.set_length(3)
		arena.set_motion_paused(true)
		var start:=0.0
		if segment==1:start=maxf(0,(float(arena.motion.turns[0].entry_distance)/arena.motion.speed)-0.9)
		for i in range(120):
			var time:=start+float(i)/24
			arena.seek_motion(time)
			await settle()
			check(not arena.show_grid and not arena.show_debug,"Movie frames keep guides/grid disabled")
			var map:=board()
			var offset: Vector2=arena.ORIGIN-Vector2(arena.ART_RECT.position)
			var head: Vector2=offset+arena.rig.head_position
			var tail: Dictionary=arena.rig.body_sections[0]
			var ground_tip: Vector2=offset+tail.ground_position+Vector2(0,tail.floor_offset_px)
			var origin: Vector2=(head-Vector2(240,96)).clamp(Vector2.ZERO,Vector2(map.get_size())-Vector2(384,256)).floor()
			var detail_origin: Vector2=(ground_tip-Vector2(64,32)).clamp(Vector2.ZERO,Vector2(map.get_size())-Vector2(192,64)).floor()
			var image:=Image.create(384,384,false,Image.FORMAT_RGBA8)
			image.blit_rect(map,Rect2i(Vector2i(origin),Vector2i(384,256)),Vector2i.ZERO)
			var detail:=map.get_region(Rect2i(Vector2i(detail_origin),Vector2i(192,64)))
			detail.resize(384,128,Image.INTERPOLATE_NEAREST)
			image.blit_rect(detail,Rect2i(0,0,384,128),Vector2i(0,256))
			var index:=segment*120+i
			var filename:=movie_dir+"/frame-%04d.png"%index
			check(not FileAccess.file_exists(filename),"Never overwrite movie frame")
			if not FileAccess.file_exists(filename): check(image.save_png(filename)==OK,"Save movie frame")
			frames.append({"index":index,"route":segment,"time":time,"travel":arena.motion.travel,"tail_offset_px":tail.organic_offset_px,"tail_height_px":tail.height_px,"ground_tip":[ground_tip.x,ground_tip.y]})
			if i in [12,36,60]:
				var col: int=[12,36,60].find(i)
				strip.blit_rect(image,Rect2i(0,256,384,128),Vector2i(col*384,segment*128))
			if segment==0 and i==36:
				save(map,"map-clean")
				save(image,"native-detail")
			if segment==1 and i==36:
				arena.set_debug(true)
				arena.set_grid(true)
				await settle()
				save(board(),"map-guides")
				arena.set_debug(false)
				arena.set_grid(false)
	save(strip,"tail-motion-strip")
	var before:=board().get_data()
	arena.advance_motion(0.5)
	await settle()
	check(before==board().get_data(),"Paused native pixels stay exact")
	var held: float=arena.motion.elapsed
	arena.seek_motion(held+0.25)
	arena.seek_motion(held)
	await settle()
	check(before==board().get_data(),"Seek reproduces exact native pixels")
	check(sources==hashes(),"Capture preserves source states")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"source_sha256":sources,"frames":frames,"movie":{"frames":240,"fps":24,"seconds":10,"width":384,"height":384,"layout":"Native map crop above; fixed ground-tail reference at nearest2x below. First5s straight start into a bend; second5s opposite turn at actual simulation speed."},"paused_pixels_exact":true,"seek_pixels_exact":true,"limits":"Native macOS presentation only. Perceptual art approval and gameplay/Web/phone acceptance remain separate."}
	var output:=OUT+"native-"+revision+".json"
	check(not FileAccess.file_exists(output),"Never overwrite report")
	if not FileAccess.file_exists(output): FileAccess.open(output,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s tail wobble native:240frames,exactpause/seek,sourcehashes"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
