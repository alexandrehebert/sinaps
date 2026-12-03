extends SceneTree
## Native48px map/turn evidence for the continuously attached garment.
const OUT := "res://art/previews/round-58-charlie-bandana/"
var revision := "v1"
var failures := PackedStringArray()
var wrapper
var arena
var record := false
var atlas_states := []
var turn_states := []
var minimum_changed_pixels := 1000000
var pause_equal := false

func _initialize() -> void: call_deferred("run")

func check(valid: bool,message: String) -> void:
	if not valid and not failures.has(message): failures.append(message)

func settle() -> void:
	for index in range(3):
		await process_frame
		RenderingServer.force_draw(false)

func board() -> Image:
	var result: Image=wrapper.board_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result

func save(image: Image,name: String) -> void:
	var destination:=OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(destination),"Never overwrite "+destination)
	if not FileAccess.file_exists(destination): check(image.save_png(destination)==OK,"Save "+destination)

func dress(enabled: bool) -> void:
	arena.rig.show_bandana=enabled
	arena._refresh_motion()

func crop() -> Image:
	var result: Image=arena.snake_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result.get_region(Rect2i(Vector2i(arena.rig.drawn_head_position)-Vector2i(96,56),Vector2i(160,112)))

func difference_count(first: Image,second: Image) -> int:
	var changed:=0
	for y in first.get_height():
		for x in first.get_width():
			if first.get_pixel(x,y)!=second.get_pixel(x,y): changed+=1
	return changed

func pose_summary() -> Dictionary:
	var result: Dictionary=arena.rig.bandana_pose_report()
	return {"center":[result.center.x,result.center.y],"knot":[result.knot.x,result.knot.y],"tangent":[result.tangent.x,result.tangent.y],"along":result.along,"side":result.side,"head_view":arena.rig.view_key}

func heading_atlas() -> void:
	var atlas:=Image.create(640,896,false,Image.FORMAT_RGBA8)
	atlas.fill(Color(0.10,0.09,0.12,1))
	for index in range(16):
		var angle:=TAU*float(index)/16.0
		arena.rig.set_pose_override(angle,144.0,Vector2(336,288))
		dress(true)
		await settle()
		var dressed:=crop()
		var attachment:=pose_summary()
		dress(false)
		await settle()
		var bare:=crop()
		var changed:=difference_count(dressed,bare)
		minimum_changed_pixels=mini(minimum_changed_pixels,changed)
		check(changed>8,"bandana visibly changes native pixels at heading%d"%index)
		var destination:=Vector2i((index%4)*160,(index/4)*224)
		atlas.blit_rect(dressed,Rect2i(Vector2i.ZERO,dressed.get_size()),destination)
		atlas.blit_rect(bare,Rect2i(Vector2i.ZERO,bare.get_size()),destination+Vector2i(0,112))
		attachment["angle_degrees"]=rad_to_deg(angle)
		attachment["changed_pixels"]=changed
		atlas_states.append(attachment)
	save(atlas,"headings-dressed-above-bare")
	arena.rig.clear_pose_override()
	dress(true)

func focus_turn(route: int,length: int=3) -> void:
	arena.select_route(route)
	arena.set_length(length)
	arena.set_motion_paused(true)
	for turn: Dictionary in arena.motion.turns:
		var distance: float=lerpf(float(turn.entry_distance),float(turn.exit_distance),0.5)
		if distance>=arena.motion.initial_length:
			arena.seek_motion((distance-arena.motion.initial_length)/arena.motion.speed)
			return

func map_evidence() -> void:
	for route in arena.route_count():
		focus_turn(route)
		dress(true)
		await settle()
		var dressed:=board()
		save(dressed,"map-route-%d-dressed"%route)
		var attachment:=pose_summary()
		dress(false)
		await settle()
		var bare:=board()
		check(difference_count(dressed,bare)>8,"map toggle changes actual garment pixels")
		save(bare,"map-route-%d-bare"%route)
		dress(true)
		await settle()
		check(board().get_data()==dressed.get_data(),"toggle restores exact dressed map pixels")
		attachment["route"]=route
		attachment["time"]=arena.motion.elapsed
		turn_states.append(attachment)
	focus_turn(0)
	await settle()
	save(root.get_texture().get_image(),"desktop-bandana-control")
	var held:=board().get_data()
	arena.advance_motion(0.5)
	await settle()
	pause_equal=board().get_data()==held
	check(pause_equal,"paused garment/map pixels are exact")
	for length in [1,2,6,10]:
		focus_turn(2,length)
		await settle()
		save(board(),"map-tight-length-%d"%length)

func film_frames() -> Dictionary:
	var folder:="/tmp/sinaps-charlie-bandana-v2-"+revision
	DirAccess.make_dir_recursive_absolute(folder)
	var segments:=[]
	for route in [0,1]:
		focus_turn(route)
		var start:=maxf(0.0,arena.motion.elapsed-0.7)
		segments.append({"route":route,"start":start,"simulation_rate":0.7})
		for index in range(72):
			arena.seek_motion(start+float(index)/24.0*0.7)
			dress(true)
			await settle()
			var image:=board()
			check(image.get_size()==Vector2i(744,764),"film keeps native approved map resolution")
			var filename:=folder+"/frame-%04d.png"%[route*72+index]
			check(not FileAccess.file_exists(filename),"Never overwrite native film frame")
			if not FileAccess.file_exists(filename): check(image.save_png(filename)==OK,"Save native film frame")
	return {"frames":144,"fps":24,"seconds":6,"width":744,"height":764,"directory":folder,"segments":segments}

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
		if arg=="--record": record=true
	DirAccess.make_dir_recursive_absolute(OUT)
	var report_path:=OUT+"native-checks-"+revision+".json"
	if FileAccess.file_exists(report_path):
		push_error("Choose a new native report revision")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	root.content_scale_size=Vector2i.ZERO
	wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_grid(false)
	arena.set_debug(false)
	arena.set_shadows(true)
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"native map resources load")
	await heading_atlas()
	await map_evidence()
	var movie:={}
	if record: movie=await film_frames()
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"renderer":RenderingServer.get_video_adapter_name(),"native_cell_px":48,"atlas_layout":"16headings in22.5degree increments;4columns×4pairedrows; dressed160×112 crop above same bare crop. No enlarged resampling.","headings":atlas_states,"map_turns":turn_states,"minimum_changed_pixels":minimum_changed_pixels,"paused_pixels_exact":pause_equal,"movie":movie,"limits":"Native macOS map evidence. Artwork approval, arbitrary playable steering, Web and phone acceptance remain separate."}
	FileAccess.open(report_path,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native Charlie bandana:16paired headings,3mapturns,short/longstates,pause%s"%["PASS" if failures.is_empty() else "FAIL",",144filmframes" if record else ""])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
