extends SceneTree
## Compare materials on identical live geometry at the approved 48px grid scale.
const OUT := "res://art/previews/round-54-charlie-outline/"
const Current := preload("res://presentation/charlie2d/head_led_skin.gdshader")
const Previous := preload("res://art/previews/round-54-charlie-outline/baseline-head_led_skin.gdshader")
var wrapper
var arena
var failures := PackedStringArray()
var states := 0
var revision := "v1"
var start_hashes := {}
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	if not ok and not failures.has(message): failures.append(message)
func settle() -> void:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
func save(img: Image, name: String) -> void:
	var file := OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(file), "Never overwrite "+file)
	if not FileAccess.file_exists(file): check(img.save_png(file)==OK,"Save "+file)
func board() -> Image:
	return wrapper.board_view.get_texture().get_image()
func select(current: bool) -> void:
	arena.rig.body_material.shader = Current if current else Previous
func pair(name: String) -> void:
	var anchor: Vector2 = arena.rig.drawn_head_position+arena.ORIGIN-Vector2(arena.ART_RECT.position)
	var image := Image.create(1024,320,false,Image.FORMAT_RGBA8)
	var held: PackedVector2Array = arena.rig.vertices.duplicate()
	for which in range(2):
		select(which==1)
		await settle()
		var crop := board().get_region(Rect2i(Vector2i(anchor)-Vector2i(224,40),Vector2i(256,80)))
		crop.resize(1024,320,Image.INTERPOLATE_NEAREST)
		# Keep complete comparison in a vertical pair, native geometry unchanged.
		if which==0: image=crop
		else:
			var combined := Image.create(1024,640,false,Image.FORMAT_RGBA8)
			combined.blit_rect(image,Rect2i(0,0,1024,320),Vector2i.ZERO)
			combined.blit_rect(crop,Rect2i(0,0,1024,320),Vector2i(0,320))
			save(combined,name)
	check(arena.rig.vertices==held,"material comparison preserves geometry")
	states+=1
func hashes() -> Dictionary:
	var result := {}
	for path in ["head_led_rig.gd","head_led_tail_profile.gd","head_led_skin.gdshader","head_led_palette.gdshader"]:
		result[path]=FileAccess.get_sha256("res://presentation/charlie2d/"+path)
	return result
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	root.size=Vector2i(1360,920)
	start_hashes=hashes()
	wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_grid(false)
	arena.set_debug(false)
	check(wrapper.issues.is_empty(),"map assets load")
	var original := preload("res://presentation/charlie2d/head_led_view_finish.gd").read_image("res://art/previews/round-01/a-twilight-v1.png")
	var detail := original.get_region(Rect2i(1210,400,215,60))
	detail.resize(1075,300,Image.INTERPOLATE_NEAREST)
	save(detail,"artwork-detail-5x")
	for degrees in [0,180,-90,90,-45,45]:
		arena.rig.set_pose_override(deg_to_rad(degrees),144,Vector2(408,312))
		arena._refresh_motion()
		await pair("angle-%d-before-after-4x" % degrees)
	for route in [0,1]:
		arena.rig.clear_pose_override()
		arena.select_route(route)
		arena.set_length(3)
		var turn: Dictionary=arena.motion.turns[0]
		for i in range(5):
			var distance := lerpf(float(turn.entry_distance),float(turn.exit_distance),float(i)/4)
			arena.seek_motion(maxf(0.0,(distance-arena.motion.initial_length)/arena.motion.speed))
			await pair("turn-%d-%d-before-after-4x" % [route,i])
			if route==0 and i==2:
				select(false)
				await settle()
				save(board(),"map-before")
				select(true)
				await settle()
				save(board(),"map-after")
	for cells in [1,2,10]:
		arena.rig.set_pose_override(0,cells*48,Vector2(408,312))
		arena._refresh_motion()
		await pair("length-%d-before-after-4x" % cells)
	# Isolate actor: stroke must change RGB, never versions/alpha/coverage or head-only ink.
	var rgb_changes := 0
	var alpha_changes := 0
	for i in range(32):
		arena.rig.set_pose_override(TAU*float(i)/32,144,Vector2(408,312))
		arena._refresh_motion()
		arena.map_shadow.visible=false
		select(false)
		await settle()
		var before: Image=arena.snake_view.get_texture().get_image()
		select(true)
		await settle()
		var after: Image=arena.snake_view.get_texture().get_image()
		for y in range(120,520):
			for x in range(160,620):
				var a := before.get_pixel(x,y)
				var b := after.get_pixel(x,y)
				if a.a!=b.a: alpha_changes+=1
				if a!=b: rgb_changes+=1
	check(alpha_changes==0,"32 headings preserve exact silhouette alpha")
	check(rgb_changes>0,"contour changes rendered pigment")
	# Restore the normal shadow refresh before the pause comparison: hiding
	# the mask manually above is only for the isolated alpha probe.
	arena._refresh_motion()
	await settle()
	var held := board().get_data()
	arena.advance_motion(0.5)
	await settle()
	check(held==board().get_data(),"pause freezes native pixels")
	check(hashes()==start_hashes,"runtime sources stable during capture")
	var report := {"passed":failures.is_empty(),"failures":Array(failures),"comparison_states":states,"headings_alpha_checked":32,"alpha_changes":alpha_changes,"rgb_changes":rgb_changes,"source_sha256":start_hashes,"native_tile_px":48,"renderer":RenderingServer.get_video_adapter_name(),"limits":"Native macOS material comparison; artistic approval, Web and phone acceptance remain separate. Tail shape comes from the concurrent task and is not edited here."}
	var file := OUT+"native-"+revision+".json"
	check(not FileAccess.file_exists(file),"Never overwrite report")
	if not FileAccess.file_exists(file): FileAccess.open(file,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s artwork outline: %d comparisons, 32 heading alpha checks, pause" % ["PASS" if failures.is_empty() else "FAIL",states])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
