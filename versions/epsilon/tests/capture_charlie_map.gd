extends SceneTree
## Actual native integrated-map rendering evidence; no source painting edits.
const OUT := "res://art/previews/round-52-charlie-map/"
var revision := "v1"
var failures := PackedStringArray()
var wrapper
var arena
var source_sha256 := {}
var pause_equal := false
var shadow_changed := false
var guide_changed := false
func _initialize() -> void: call_deferred("run")
func check(valid: bool,message: String) -> void:
	if not valid and not failures.has(message): failures.append(message)
func settle() -> void:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
func board() -> Image:
	var result: Image=wrapper.board_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result
func save(image: Image,name: String) -> void:
	var path:=OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(path),"Never overwrite "+path)
	if not FileAccess.file_exists(path): check(image.save_png(path)==OK,"Save "+path)
func hashes() -> Dictionary:
	var result:={}
	for base in ["res://presentation/","res://presentation/charlie2d/"]:
		for filename in DirAccess.get_files_at(base):
			if (filename.begins_with("charlie_map") or filename.begins_with("map_") or filename.begins_with("head_led")) and (filename.ends_with(".gd") or filename.ends_with(".gdshader") or filename.ends_with(".tscn")):
				result[base+filename]=FileAccess.get_sha256(base+filename)
	result["res://art/previews/round-01/a-twilight-v1.png"]=FileAccess.get_sha256("res://art/previews/round-01/a-twilight-v1.png")
	return result
func focus_turn(route: int,length_cells: int=3) -> void:
	arena.select_route(route)
	arena.set_length(length_cells)
	arena.set_motion_paused(true)
	var turn: Dictionary=arena.motion.turns[0]
	var distance: float=lerpf(float(turn.entry_distance),float(turn.exit_distance),0.50)
	arena.seek_motion(maxf(0.0,(distance-arena.motion.initial_length)/arena.motion.speed))
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	if FileAccess.file_exists(OUT+"review-native-"+revision+".json"):
		push_error("Choose a new native revision")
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
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"native map resources load")
	source_sha256=hashes()
	arena.set_grid(false)
	arena.set_debug(false)
	arena.set_shadows(true)
	focus_turn(0)
	await settle()
	var clean:=board()
	save(clean,"review-map-clean")
	save(root.get_texture().get_image(),"review-desktop")
	var anchor: Vector2=arena.ORIGIN-Vector2(arena.ART_RECT.position)+arena.rig.drawn_head_position
	var crop:=clean.get_region(Rect2i(Vector2i(anchor)-Vector2i(96,64),Vector2i(160,112)))
	crop.resize(640,448,Image.INTERPOLATE_NEAREST)
	save(crop,"review-map-head-4x")
	arena.set_grid(true)
	arena.set_debug(true)
	await settle()
	var guides:=board()
	guide_changed=guides.get_data()!=clean.get_data()
	check(guide_changed,"map grid and Charlie debug guides change native pixels")
	save(guides,"review-map-guides")
	save(root.get_texture().get_image(),"review-desktop-guides")
	arena.set_grid(false)
	arena.set_debug(false)
	arena.set_shadows(false)
	await settle()
	var no_shadows:=board()
	shadow_changed=no_shadows.get_data()!=clean.get_data()
	check(shadow_changed,"map shadow switch changes actual native pixels")
	save(no_shadows,"review-map-no-shadows")
	arena.set_shadows(true)
	await settle()
	check(board().get_data()==clean.get_data(),"shadow and guide switches restore exact clean native pixels")
	var held:=board().get_data()
	arena.advance_motion(0.5)
	await settle()
	pause_equal=board().get_data()==held
	check(pause_equal,"paused integrated pixels remain exact")
	for route in arena.route_count():
		focus_turn(route)
		await settle()
		save(board(),"review-route-%d"%route)
	for length in [1,2,3,10]:
		focus_turn(0,length)
		await settle()
		save(board(),"review-length-%d"%length)
	focus_turn(0,3)
	await settle()
	if wrapper.detail_button!=null:
		wrapper.detail_button.button_pressed=true
		await settle()
		save(root.get_texture().get_image(),"review-desktop-detail")
		wrapper.detail_button.button_pressed=false
	# Both turn senses on the real map, native pixel scale. No face rotation.
	var movie_dir:="/tmp/sinaps-charlie-map-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var segments:=[]
	for route in [0,1]:
		arena.select_route(route)
		arena.set_length(3)
		arena.set_motion_paused(true)
		var turn: Dictionary=arena.motion.turns[0]
		var start: float=maxf(0.0,(float(turn.entry_distance)-arena.motion.initial_length)/arena.motion.speed-0.45)
		segments.append({"route":route,"start":start,"simulation_rate":0.65,"seconds":4})
		for i in range(96):
			arena.seek_motion(start+float(i)/24.0*0.65)
			await settle()
			var image:=board()
			check(image.get_size()==Vector2i(744,764),"movie preserves native map resolution")
			var filename:=movie_dir+"/frame-%04d.png"%[route*96+i]
			check(not FileAccess.file_exists(filename),"Never overwrite native movie frame")
			if not FileAccess.file_exists(filename):check(image.save_png(filename)==OK,"Save native movie frame")
	check(hashes()==source_sha256,"native capture does not change runtime/source bytes")
	var report={"passed":failures.is_empty(),"failures":Array(failures),"paused_pixels_equal":pause_equal,"shadow_pixels_changed":shadow_changed,"guide_pixels_changed":guide_changed,"source_sha256":source_sha256,"movie":{"frames":192,"fps":24,"seconds":8,"width":744,"height":764,"segments":segments,"layout":"Full approved Twilight Forest map, native744×764; newheadledCharlie, actualfood/shadows, bothturnsenses."},"limits":"Native macOS integrated-map rendering; artistic approval, continuous cream alignment, playable steering/feeding and Web/phone acceptance remain open."}
	FileAccess.open(OUT+"review-native-"+revision+".json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s Charlie map native: exactpause/toggles, maproutes/lengths,192frames"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
