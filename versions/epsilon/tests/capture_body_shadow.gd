extends SceneTree
## Before/after floor-shadow evidence on the actual approved forest map.
const OUT := "res://art/previews/round-55-charlie-body-shadow/"
const Baseline := preload("res://art/previews/round-55-charlie-body-shadow/baseline-map_shadow.gd")
var wrapper
var arena
var baseline:=Baseline.new()
var revision:="v1"
var quick:=false
var failures:=PackedStringArray()
var hashes:={}
var max_alpha:=0.0
var alpha_samples:=0
var held_equal:=false
var view_independent:=false
var actor_unchanged:=false
var exposed_body_band:={}
func _initialize() -> void:call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok and not failures.has(message):failures.append(message)
func settle() -> void:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
func board() -> Image:
	var result: Image=wrapper.board_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result
func save(image: Image,name: String) -> void:
	var filename:=OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(filename),"Never overwrite "+filename)
	if not FileAccess.file_exists(filename):check(image.save_png(filename)==OK,"Save "+filename)
func current_hashes() -> Dictionary:
	var result:={}
	for base in ["res://presentation/","res://presentation/charlie2d/"]:
		for f in DirAccess.get_files_at(base):
			if (f.begins_with("charlie_map") or f.begins_with("map_shadow") or f.begins_with("head_led")) and (f.ends_with(".gd") or f.ends_with(".gdshader") or f.ends_with(".tscn")):
				result[base+f]=FileAccess.get_sha256(base+f)
	return result
func select(which: int) -> void:
	arena.map_shadow.visible=which==1
	baseline.visible=which==0
func refresh() -> void:
	arena._refresh_motion()
	baseline.refresh(arena.rig,true)
func static_pose(degrees: float,cells: int=3,lift: float=6) -> void:
	arena.rig.head_lift_px=lift
	arena.rig.set_pose_override(deg_to_rad(degrees),float(cells)*48,Vector2(408,312))
	refresh()
func focus_turn(route: int,cells: int=3,lift: float=6,fraction: float=0.5) -> void:
	arena.rig.clear_pose_override()
	arena.rig.head_lift_px=lift
	arena.select_route(route)
	arena.set_length(cells)
	arena.set_motion_paused(true)
	var turn: Dictionary=arena.motion.turns[0]
	var distance: float=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
	arena.seek_motion(maxf(0.0,(distance-arena.motion.initial_length)/arena.motion.speed))
	refresh()
func close_pair() -> Image:
	var result:=Image.create(1024,384,false,Image.FORMAT_RGBA8)
	var anchor: Vector2=arena.rig.drawn_head_position+arena.ORIGIN-Vector2(arena.ART_RECT.position)
	for which in range(2):
		select(which)
		await settle()
		var crop:=board().get_region(Rect2i(Vector2i(anchor)-Vector2i(96,48),Vector2i(128,96)))
		crop.resize(512,384,Image.INTERPOLATE_NEAREST)
		result.blit_rect(crop,Rect2i(0,0,512,384),Vector2i(which*512,0))
	return result
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native shadow capture requires graphical renderer")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
		if arg=="--quick":quick=true
	DirAccess.make_dir_recursive_absolute(OUT)
	if FileAccess.file_exists(OUT+"review-native-"+revision+".json"):
		push_error("Choose new native capture revision")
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
	arena.set_debug(false)
	arena.set_grid(false)
	arena.snake_view.add_child(baseline)
	arena.snake_view.move_child(baseline,0)
	check(wrapper.issues.is_empty(),"map assets load")
	hashes=current_hashes()
	static_pose(0)
	save(await close_pair(),"review-east-before-after-4x")
	for degrees in [180,-90,90,-45,45]:
		static_pose(degrees)
		save(await close_pair(),"review-angle-%d-4x" % degrees)
	focus_turn(0)
	save(await close_pair(),"review-turn-left-4x")
	select(0)
	await settle()
	save(board(),"review-map-before")
	select(1)
	await settle()
	save(board(),"review-map-after")
	focus_turn(1)
	save(await close_pair(),"review-turn-right-4x")
	for lift in [0.0,12.0]:
		focus_turn(0,3,lift)
		save(await close_pair(),"review-lift-%d-4x" % int(lift))
	for cells in [1,2,10]:
		focus_turn(0,cells)
		save(await close_pair(),"review-length-%d-4x" % cells)
	if quick:
		arena.rig.visible=false
		select(1)
		await settle()
		var only: Image=arena.snake_view.get_texture().get_image()
		var bound:=0.0
		for y in range(120,480):
			for x in range(60,600):bound=maxf(bound,only.get_pixel(x,y).a)
		check(bound>0.01 and bound<=0.824,"quick shadow alpha is nonzero and bounded")
		check(current_hashes()==hashes,"quick capture keeps runtime bytes stable")
		var report:={"passed":failures.is_empty(),"failures":Array(failures),"kind":"static visual trial only","source_sha256":hashes}
		FileAccess.open(OUT+"review-quick-"+revision+".json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
		wrapper.queue_free()
		await process_frame
		await process_frame
		print("%s quick map shadow static trial" % ["PASS" if failures.is_empty() else "FAIL"])
		quit(0 if failures.is_empty() else 1)
		return
	# Render shadow alone: alpha must be bounded even where body and head meet.
	var alpha_rows:=[]
	arena.rig.visible=false
	static_pose(0)
	for which in range(2):
		select(which)
		await settle()
		var image: Image=arena.snake_view.get_texture().get_image()
		var total:=0.0
		var pixels:=0
		# Straight full-width grounded body ends at y325. Probe the exposed
		# floor beyond it, away from both head and tapered tail.
		for y in range(326,338):
			for x in range(300,336):
				var a:=image.get_pixel(x,y).a
				total+=a
				if a>0.0:pixels+=1
		exposed_body_band["before" if which==0 else "after"]={"alpha_sum":total,"nonzero_pixels":pixels}
	check(exposed_body_band.after.alpha_sum>exposed_body_band.before.alpha_sum*1.8,"substantial exposed body band improves over previous narrow shadow")
	for i in range(32):
		static_pose(float(i)*360.0/32)
		select(1)
		await settle()
		var image: Image=arena.snake_view.get_texture().get_image()
		var local_max:=0.0
		for y in range(240,360):
			for x in range(240,480):
				var alpha:=image.get_pixel(x,y).a
				local_max=maxf(local_max,alpha)
				if alpha>0:alpha_samples+=1
				var palette_ok:=false
				for level in [0.0,0.16,0.30,0.46,0.65,0.82]:
					if absf(alpha-level)<0.004:palette_ok=true
				check(palette_ok,"shadow alpha belongs to environment palette")
				var block:=Vector2i(x-x%3,y-y%3)
				check(absf(alpha-image.get_pixelv(block).a)<0.001,"shadow pixels share world 3x3 clusters")
		max_alpha=maxf(max_alpha,local_max)
		alpha_rows.append({"degrees":float(i)*360.0/32,"maximum_alpha":local_max})
	check(max_alpha<=0.824,"single floor-shadow opacity stays within0.82 plusRGBA8 tolerance at overlaps")
	check(max_alpha>0.01,"shadow-only renderer produces visible alpha")
	# Fixed geometry/yaw with a different authored face must keep the same shadow.
	static_pose(0)
	select(1)
	await settle()
	var stable_shadow: PackedByteArray=arena.snake_view.get_texture().get_image().get_data()
	var saved_view: Dictionary=arena.rig.selected_view
	arena.rig.selected_view=arena.rig.views[4]
	arena.map_shadow.refresh(arena.rig,true)
	select(1)
	await settle()
	view_independent=arena.snake_view.get_texture().get_image().get_data()==stable_shadow
	check(view_independent,"fixed yaw shadow ignores authored head view texture")
	arena.rig.selected_view=saved_view
	arena.rig.visible=true
	focus_turn(0)
	select(1)
	await settle()
	var held:=board().get_data()
	# Neither old nor new shadow refresh may alter the snake's own paint.
	baseline.refresh(arena.rig,false)
	arena.map_shadow.refresh(arena.rig,false)
	await settle()
	var paint_without_shadow:=board().get_data()
	baseline.refresh(arena.rig,true)
	baseline.visible=false
	arena.map_shadow.refresh(arena.rig,true)
	arena.map_shadow.visible=false
	await settle()
	actor_unchanged=board().get_data()==paint_without_shadow
	check(actor_unchanged,"shadow-off actor and map pixels unchanged by either shadow refresh")
	refresh()
	select(1)
	await settle()
	arena.advance_motion(0.5)
	select(1)
	await settle()
	held_equal=board().get_data()==held
	check(held_equal,"paused shadow/map pixels remain exact")
	arena.map_shadow.refresh(arena.rig,false)
	await settle()
	check(board().get_data()!=held,"shadow toggle changes native map pixels")
	refresh()
	select(1)
	await settle()
	check(board().get_data()==held,"shadow toggle restores exact frame")
	var directory:="/tmp/sinaps-body-shadow-"+revision
	DirAccess.make_dir_recursive_absolute(directory)
	var segments:=[]
	for route in [0,1]:
		focus_turn(route)
		var turn: Dictionary=arena.motion.turns[0]
		var start: float=maxf(0.0,(float(turn.entry_distance)-arena.motion.initial_length)/arena.motion.speed-0.45)
		segments.append({"route":route,"start":start,"rate":0.65,"seconds":4})
		for i in range(96):
			arena.seek_motion(start+float(i)/24.0*0.65)
			refresh()
			var composite:=Image.create(768,384,false,Image.FORMAT_RGBA8)
			var anchor: Vector2=arena.rig.drawn_head_position+arena.ORIGIN-Vector2(arena.ART_RECT.position)
			for which in range(2):
				select(which)
				await settle()
				var image:=board()
				var native_origin := (Vector2i(anchor)-Vector2i(288,96)).clamp(Vector2i.ZERO,Vector2i(360,572))
				composite.blit_rect(image,Rect2i(native_origin,Vector2i(384,192)),Vector2i(which*384,0))
				var detail:=image.get_region(Rect2i(Vector2i(anchor)-Vector2i(80,32),Vector2i(128,64)))
				detail.resize(384,192,Image.INTERPOLATE_NEAREST)
				composite.blit_rect(detail,Rect2i(0,0,384,192),Vector2i(which*384,192))
			var filename:=directory+"/frame-%04d.png" % [route*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite frame")
			if not FileAccess.file_exists(filename):check(composite.save_png(filename)==OK,"Save frame")
	check(current_hashes()==hashes,"capture keeps runtime source bytes stable")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"exposed_body_band":exposed_body_band,"maximum_shadow_alpha":max_alpha,"alpha_samples":alpha_samples,"headings":alpha_rows,"authored_view_independence":view_independent,"shadow_off_actor_unchanged":actor_unchanged,"alpha_probe_region":[240,240,240,120],"native_pause_equal":held_equal,"source_sha256":hashes,"movie":{"frames":192,"fps":24,"seconds":8,"width":768,"height":384,"segments":segments,"layout":"Previous left /reworked right, nativeupper /3x lower; actualforest map."},"limits":"Native configured pose/opacity evidence only; final shadow appearance and cream continuity remain artistic review."}
	FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	wrapper.queue_free()
	await process_frame
	await process_frame
	print("%s map shadow native:32headings/boundedalpha/pause/toggle/192frames" % ["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
