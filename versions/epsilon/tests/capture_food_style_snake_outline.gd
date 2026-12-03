extends SceneTree
## Compare materials on identical live geometry at the approved 48px grid scale.
const OUT := "res://art/previews/round-56-food-style-snake-outline/"
const FoodStyleV3 := preload("res://art/previews/round-64-charlie-clean-outline/previous-outline-v3.gdshader")
const Raster := preload("res://presentation/arena/arena_raster.gd")
const Previous := preload("res://art/previews/round-56-food-style-snake-outline/baseline-inner-outline-v2.gdshader")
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
	arena.rig.contour_enabled=true
	arena.rig.outline_material.shader=FoodStyleV3 if current else Previous
	if current:
		arena.rig.outline_material.set_shader_parameter("contour_ink",Raster.CONTOUR_TINT)
	else:
		arena.rig.outline_material.set_shader_parameter("contour_ink",Vector3(0.065,0.105,0.080))
	arena.rig.refresh()
func pair(name: String) -> void:
	var anchor: Vector2 = arena.rig.drawn_head_position+arena.ORIGIN-Vector2(arena.ART_RECT.position)
	var image := Image.create(768,624,false,Image.FORMAT_RGBA8)
	var held: PackedVector2Array = arena.rig.vertices.duplicate()
	for which in range(2):
		select(which==1)
		await settle()
		var crop := board().get_region(Rect2i(Vector2i(anchor)-Vector2i(208,176),Vector2i(256,208)))
		crop.resize(768,624,Image.INTERPOLATE_NEAREST)
		# Keep complete comparison in a horizontal pair, native geometry unchanged.
		if which==0: image=crop
		else:
			var combined := Image.create(1536,624,false,Image.FORMAT_RGBA8)
			combined.blit_rect(image,Rect2i(0,0,768,624),Vector2i.ZERO)
			combined.blit_rect(crop,Rect2i(0,0,768,624),Vector2i(768,0))
			save(combined,name)
	check(arena.rig.vertices==held,"material comparison preserves geometry")
	states+=1
func focused_pair(name: String, center: Vector2, size: Vector2i, zoom: int) -> void:
	var combined := Image.create(size.x*zoom*2,size.y*zoom,false,Image.FORMAT_RGBA8)
	for which in range(2):
		select(which==1)
		await settle()
		var crop:=board().get_region(Rect2i(Vector2i(center)-size/2,size))
		crop.resize(size.x*zoom,size.y*zoom,Image.INTERPOLATE_NEAREST)
		combined.blit_rect(crop,Rect2i(Vector2i.ZERO,crop.get_size()),Vector2i(which*crop.get_width(),0))
	save(combined,name)
func hashes() -> Dictionary:
	var result := {}
	for path in ["head_led_rig.gd","head_led_tail_profile.gd","head_led_skin.gdshader","head_led_palette.gdshader","whole_snake_outline.gdshader"]:
		result[path]=FileAccess.get_sha256("res://presentation/charlie2d/"+path)
	result["arena_raster.gd"]=FileAccess.get_sha256("res://presentation/arena/arena_raster.gd")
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
		await pair("angle-%d-before-after-3x" % degrees)
		if degrees==0:
			var offset: Vector2=arena.ORIGIN-Vector2(arena.ART_RECT.position)
			await focused_pair("head-before-after-6x",arena.rig.drawn_head_position+offset,Vector2i(64,48),6)
			await focused_pair("tail-before-after-6x",arena.rig.body_sections[0].position+offset,Vector2i(48,40),6)
	for route in [0,1]:
		arena.rig.clear_pose_override()
		arena.select_route(route)
		arena.set_length(3)
		var turn: Dictionary=arena.motion.turns[0]
		for i in range(5):
			var distance := lerpf(float(turn.entry_distance),float(turn.exit_distance),float(i)/4)
			arena.seek_motion(maxf(0.0,(distance-arena.motion.initial_length)/arena.motion.speed))
			await pair("turn-%d-%d-before-after-3x" % [route,i])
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
		await pair("length-%d-before-after-3x" % cells)
	# CPU oracle calls the actual food outline function on the assembled paint.
	# Native viewport RGB is premultiplied; compare the same paint-over-ink order.
	var added_pixels := 0
	var head_changes := 0
	var tip_changes := 0
	var interior_changes := 0
	var unexpected_pixels := 0
	var max_alpha_error := 0.0
	var max_rgb_error := 0.0
	var heading_rows := []
	var heads := Image.create(1024,512,false,Image.FORMAT_RGBA8)
	var tails := Image.create(768,384,false,Image.FORMAT_RGBA8)
	for i in range(32):
		arena.rig.set_pose_override(TAU*float(i)/32,144,Vector2(408,312))
		select(true)
		arena.map_shadow.visible=false
		arena.rig.outline_material.set_shader_parameter("contour_enabled",false)
		await settle()
		var before: Image=arena.snake_view.get_texture().get_image()
		var food_ink: Image=Raster.silhouette_ink(before)
		arena.rig.outline_material.set_shader_parameter("contour_enabled",true)
		await settle()
		var after: Image=arena.snake_view.get_texture().get_image()
		var head_count := 0
		var tip_count := 0
		var tip: Vector2=arena.rig.body_sections[0].position
		var skull: Vector2=arena.rig.drawn_head_position
		for y in range(120,520):
			for x in range(160,620):
				var a:=before.get_pixel(x,y)
				var b:=after.get_pixel(x,y)
				var ink:=food_ink.get_pixel(x,y)
				var expected_alpha:=a.a+ink.a*(1.0-a.a)
				max_alpha_error=maxf(max_alpha_error,absf(b.a-expected_alpha))
				var expected_rgb:=Vector3(a.r,a.g,a.b)+Vector3(ink.r,ink.g,ink.b)*ink.a*(1.0-a.a)
				var delta:=Vector3(b.r,b.g,b.b)-expected_rgb
				max_rgb_error=maxf(max_rgb_error,maxf(absf(delta.x),maxf(absf(delta.y),absf(delta.z))))
				if a.a>=Raster.CONTOUR_ALPHA_CUTOFF and a!=b: interior_changes+=1
				if ink.a==0.0 and a!=b: unexpected_pixels+=1
				if b.a>a.a:
					added_pixels+=1
					var p:=Vector2(x+0.5,y+0.5)
					if (p-skull).dot(arena.rig.heading)>3.0: head_count+=1
					if p.distance_to(tip)<12.0: tip_count+=1
		head_changes+=head_count
		tip_changes+=tip_count
		check(head_count>0,"outer food-style border reaches head at heading "+str(i))
		check(tip_count>0,"outer food-style border reaches tail cap at heading "+str(i))
		heading_rows.append({"heading":i,"head_outer_pixels":head_count,"tail_tip_outer_pixels":tip_count})
		var head_crop:=after.get_region(Rect2i(Vector2i(skull)-Vector2i(32,32),Vector2i(64,64)))
		head_crop.resize(128,128,Image.INTERPOLATE_NEAREST)
		heads.blit_rect(head_crop,Rect2i(0,0,128,128),Vector2i((i%8)*128,(i/8)*128))
		var tip_crop:=after.get_region(Rect2i(Vector2i(tip)-Vector2i(16,16),Vector2i(32,32)))
		tip_crop.resize(96,96,Image.INTERPOLATE_NEAREST)
		tails.blit_rect(tip_crop,Rect2i(0,0,96,96),Vector2i((i%8)*96,(i/8)*96))
	save(heads,"head-contours-32-headings")
	save(tails,"tail-caps-32-headings")
	check(max_alpha_error<=1.01/255.0,"native outer alpha matches actual food recipe within one byte")
	check(max_rgb_error<=2.01/255.0,"native plum pigment matches actual food recipe within two bytes")
	check(interior_changes==0,"all paint at/above food alpha cutoff stays exact")
	check(unexpected_pixels==0,"no changed pixels outside food recipe")
	check(added_pixels>0,"food border adds coverage outside snake paint")
	# Restore the normal shadow refresh before the pause comparison: hiding
	# the mask manually above is only for the isolated alpha probe.
	arena._refresh_motion()
	await settle()
	var held := board().get_data()
	arena.advance_motion(0.5)
	await settle()
	check(held==board().get_data(),"pause freezes native pixels")
	check(hashes()==start_hashes,"runtime sources stable during capture")
	var report := {"passed":failures.is_empty(),"failures":Array(failures),"comparison_states":states,"headings_checked":32,"added_outer_pixels":added_pixels,"head_outer_pixels":head_changes,"tail_tip_outer_pixels":tip_changes,"interior_changes":interior_changes,"unexpected_pixels":unexpected_pixels,"maximum_alpha_error":max_alpha_error,"maximum_rgb_error":max_rgb_error,"headings":heading_rows,"source_sha256":start_hashes,"native_tile_px":48,"renderer":RenderingServer.get_video_adapter_name(),"recipe":{"tint":"#211426","alpha_cutoff":Raster.CONTOUR_ALPHA_CUTOFF,"side_opacity":Raster.CONTOUR_SIDE_OPACITY,"lower_opacity":Raster.CONTOUR_LOWER_OPACITY},"limits":"Native macOS food-recipe comparison; art approval, Web/phone acceptance remain separate. Tail geometry, source artwork and inner head paint stay unchanged; outer alpha intentionally grows by the food border."}
	var file := OUT+"native-"+revision+".json"
	check(not FileAccess.file_exists(file),"Never overwrite report")
	if not FileAccess.file_exists(file): FileAccess.open(file,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s food-style whole-snake outline: %d comparisons, 32 heading food-recipe checks, pause" % ["PASS" if failures.is_empty() else "FAIL",states])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
