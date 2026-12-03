extends SceneTree
## Native map replay plus a fixed native-resolution board crop, never a painted target.
const OUT := "res://art/previews/round-58-charlie-slither/"
const FRAME_RATE := 24
const FRAMES_PER_ROUTE := 72
const CROP_SIZE := Vector2i(400, 256)
var revision := "before"
var failures := PackedStringArray()
var wrapper
var arena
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
	if "--compose" in OS.get_cmdline_user_args():
		compose()
		return
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required")
		quit(1)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	if FileAccess.file_exists(OUT + "native-" + revision + ".json"):
		push_error("Choose a new capture revision")
		quit(1)
		return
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
	var movie_dir:="/tmp/sinaps-slither-"+revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	for route in [0, 1]:
		arena.select_route(route)
		arena.set_length(3)
		var first_turn: Dictionary = arena.motion.turns[0]
		var entry_time: float = (float(first_turn.entry_distance) - arena.motion.initial_length) / arena.motion.speed
		var start := maxf(0.0, entry_time - 1.25)
		for frame in range(FRAMES_PER_ROUTE):
			arena.seek_motion(start + float(frame) / FRAME_RATE)
			await settle()
			var map := board()
			var origin: Vector2 = arena.ORIGIN - Vector2(arena.ART_RECT.position) + arena.rig.head_position - Vector2(208, 112)
			origin = origin.floor().clamp(Vector2.ZERO, Vector2(map.get_size() - CROP_SIZE))
			var image := map.get_region(Rect2i(Vector2i(origin), CROP_SIZE))
			var filename := movie_dir + "/frame-%04d.png" % (route * FRAMES_PER_ROUTE + frame)
			check(image.save_png(filename) == OK, "Native frame saves")
			if frame == int(FRAMES_PER_ROUTE / 2.0):
				save(map, "map-route-%d" % route)
	var held := board().get_data()
	var held_time: float = arena.motion.elapsed
	arena.advance_motion(0.5)
	await settle()
	var pause_exact := held == board().get_data()
	arena.seek_motion(held_time + 0.25)
	arena.seek_motion(held_time)
	await settle()
	var seek_exact := held == board().get_data()
	check(pause_exact, "Paused pixels remain exact")
	check(seek_exact, "Seeking restores exact pixels")
	check(sources == hashes(), "Sources remain stable during capture")
	var report := {"passed": failures.is_empty(), "failures": Array(failures), "source_sha256": sources,
		"renderer": DisplayServer.get_name(), "paused_pixels_exact": pause_exact, "seek_pixels_exact": seek_exact,
		"frames": 144, "frames_per_second": FRAME_RATE, "crop_px": [400, 256], "cell_size_px": 48}
	var report_path := OUT + "native-" + revision + ".json"
	check(not FileAccess.file_exists(report_path), "Native report is versioned")
	if not FileAccess.file_exists(report_path):
		FileAccess.open(report_path, FileAccess.WRITE).store_string(JSON.stringify(report, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s native slither: 144 frames, exact pause and seek" % ("PASS" if failures.is_empty() else "FAIL"))
	quit(0 if failures.is_empty() else 1)

func compose() -> void:
	var before_revision := "before"
	var after_revision := "after-v1"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--after="):
			after_revision = arg.trim_prefix("--after=")
	revision = after_revision
	var movie_dir := "/tmp/sinaps-slither-comparison-" + after_revision
	DirAccess.make_dir_recursive_absolute(movie_dir)
	var image := Image.create(CROP_SIZE.x * 2, CROP_SIZE.y, false, Image.FORMAT_RGBA8)
	for index in range(FRAMES_PER_ROUTE * 2):
		var frame_name := "/frame-%04d.png" % index
		for side in [0, 1]:
			var suffix := before_revision if side == 0 else after_revision
			var input := Image.load_from_file("/tmp/sinaps-slither-" + suffix + frame_name)
			if input == null or input.get_size() != CROP_SIZE:
				push_error("Missing or invalid native frame %s%s" % [suffix, frame_name])
				quit(1)
				return
			image.blit_rect(input, Rect2i(Vector2i.ZERO, CROP_SIZE), Vector2i(side * CROP_SIZE.x, 0))
		check(image.save_png(movie_dir + frame_name) == OK, "Comparison frame saves")
		if index in [36, 108]:
			save(image, "comparison-route-%d" % (index / FRAMES_PER_ROUTE))
	for failure in failures:
		push_error(failure)
	print("%s native slither comparison: %d frames" % ["PASS" if failures.is_empty() else "FAIL", FRAMES_PER_ROUTE * 2])
	quit(0 if failures.is_empty() else 1)
