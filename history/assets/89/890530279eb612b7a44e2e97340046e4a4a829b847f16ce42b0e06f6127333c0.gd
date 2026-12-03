extends SceneTree
## Compare the live map at identical poses before and after the tail cast change.
const Out := "res://art/previews/round-63-charlie-tail-shadow/"
const TailProfile := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
var failures := PackedStringArray()

func _initialize() -> void:
	call_deferred("run")

func check(valid: bool, message: String) -> void:
	if not valid:
		failures.append(message)

func frame(wrapper) -> Image:
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
	var image: Image=wrapper.board_view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image

func save(image: Image, path: String) -> void:
	if FileAccess.file_exists(path):
		check(false,"Capture already exists: "+path)
	else:
		check(image.save_png(path)==OK,"Save "+path)

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	var before := OS.get_cmdline_user_args().has("--before")
	var scratch := OS.get_environment("SINAPS_TAIL_SHADOW_BASELINE")
	if before and not scratch.is_empty():
		DirAccess.make_dir_recursive_absolute(scratch)
	if scratch.is_empty():
		push_error("Set SINAPS_TAIL_SHADOW_BASELINE")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	var arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_grid(false)
	arena.set_debug(false)
	arena.set_shadows(true)
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"Live map resources load")
	var cases := [
		{"name":"straight","route":0,"length":3,"bent":false},
		{"name":"forest-bend","route":0,"length":3,"bent":true},
		{"name":"reverse-bend","route":1,"length":2,"bent":true},
	]
	var measurements := {}
	for pose: Dictionary in cases:
		arena.select_route(pose.route)
		arena.set_length(pose.length)
		var taper := TailProfile.taper_length(arena.motion.body_length)
		var time := 0.30
		if pose.bent:
			var turn: Dictionary=arena.motion.turns[0]
			var midpoint := lerpf(turn.entry_distance,turn.exit_distance,0.5)
			time=(midpoint-taper*0.5)/arena.motion.speed
		arena.seek_motion(time)
		arena.map_shadow.show()
		var shaded := await frame(wrapper)
		arena.map_shadow.hide()
		var clear := await frame(wrapper)
		var prefix := scratch.path_join(pose.name)
		if before:
			save(shaded,prefix+"-shadow.png")
			save(clear,prefix+"-clear.png")
			continue
		var old := Image.load_from_file(prefix+"-shadow.png")
		var old_clear := Image.load_from_file(prefix+"-clear.png")
		check(not old.is_empty() and not old_clear.is_empty(),pose.name+" baseline exists")
		if old.is_empty() or old_clear.is_empty():
			continue
		old.convert(Image.FORMAT_RGBA8)
		old_clear.convert(Image.FORMAT_RGBA8)
		check(clear.get_data()==old_clear.get_data(),pose.name+" actor and map match with Charlie shadow hidden")
		var offset: Vector2=arena.ORIGIN-Vector2(arena.ART_RECT.position)
		var tip: Vector2=arena.rig.body_sections[0].position+offset
		var bounds := Rect2(tip,Vector2.ZERO)
		for section: Dictionary in arena.rig.body_sections:
			if section.along>taper:
				break
			bounds=bounds.expand(Vector2(section.position)+offset)
		var padded := bounds.grow(21)
		var region := Rect2i(Vector2i(padded.position.floor()),Vector2i(padded.size.ceil()))
		var old_pixels := 0
		var new_pixels := 0
		for y in range(region.position.y,region.end.y):
			for x in range(region.position.x,region.end.x):
				var floor_color := clear.get_pixel(x,y)
				old_pixels+=int(old.get_pixel(x,y)!=floor_color)
				new_pixels+=int(shaded.get_pixel(x,y)!=floor_color)
		check(new_pixels<old_pixels,pose.name+" has less exposed shadow around the tail")
		measurements[pose.name]={"before":old_pixels,"after":new_pixels}
		if pose.name=="straight":
			var body_x := region.end.x
			var body_region := Rect2i(body_x,0,shaded.get_width()-body_x,shaded.get_height())
			check(shaded.get_region(body_region).get_data()==old.get_region(body_region).get_data(),"Straight full-width body and head pixels match")
			save(shaded,Out+"map-straight-v1.png")
		var comparison := Image.create(region.size.x*2,region.size.y,false,Image.FORMAT_RGBA8)
		comparison.blit_rect(old,region,Vector2i.ZERO)
		comparison.blit_rect(shaded,region,Vector2i(region.size.x,0))
		comparison.resize(comparison.get_width()*3,comparison.get_height()*3,Image.INTERPOLATE_NEAREST)
		save(comparison,Out+pose.name+"-before-after-v1.png")
	print(JSON.stringify(measurements))
	for failure in failures:
		push_error(failure)
	print("%s native Charlie tail shadow %s"%["PASS" if failures.is_empty() else "FAIL","baseline" if before else "comparison"])
	quit(0 if failures.is_empty() else 1)
