## Record the same native gameplay pose with Charlie's bandana on and off.
extends SceneTree

const NATIVE := Vector2i(480, 300)
const FPS := 30.0
const SLOWDOWN := 4.0
const DT := 1.0 / (FPS * SLOWDOWN)
const TURN_FRAMES := 196
const BITE_FRAMES := 86
const PANE_WIDTH := 168
const GUTTER := 6
const HEADER_HEIGHT := 18
const TURN := Rect2i(190, 53, PANE_WIDTH, 170)
const BITE := Rect2i(170, 139, PANE_WIDTH, 84)
const INK := Color("101a26")
const PANEL := Color("1b2b36")
const CORAL := Color("f4ac8d")
const MIST := Color("a5d1c9")

var game: Node
var header: Image
var frames_path: String
var stills_path: String
var minimum_changed := 10000
var maximum_changed := 0


func _initialize() -> void:
	record.call_deferred()


func record() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not DirAccess.dir_exists_absolute(args[0]) \
			or not DirAccess.dir_exists_absolute(args[1]):
		stop("Pass existing, empty output directories for the frame sequences and review stills.")
		return
	frames_path = args[0]
	stills_path = args[1]
	if not DirAccess.get_files_at(frames_path).is_empty() \
			or not DirAccess.get_directories_at(frames_path).is_empty() \
			or not DirAccess.get_files_at(stills_path).is_empty():
		stop("Use fresh output directories to preserve previous captures.")
		return

	var scene := load("res://archive/moonwell/moonwell_original.tscn") as PackedScene
	if scene == null:
		stop("The original Moonwell scene could not be loaded.")
		return
	game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	header = await make_header()

	# The ordinary replay route turns East -> North -> West. Park its first
	# fruit out of reach for this clip so the turn isolates throat movement.
	game.restart(true)
	game.fruit = Vector2i(11, 8)
	game.step(0.99)
	if not await capture_clip("slow-turn", TURN, TURN_FRAMES, 163, false):
		return

	# Restart the unmodified replay. Its first fruit is accepted at 0.84 s.
	game.restart(true)
	game.step(0.50)
	if not await capture_clip("fruit-bite", BITE, BITE_FRAMES, 40, true):
		return
	print("PASS: %d matched poses and fruit states; toggling the wrap changed %d–%d native pixels."
		% [TURN_FRAMES + BITE_FRAMES, minimum_changed, maximum_changed])
	quit()


func make_header() -> Image:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(PANE_WIDTH * 2 + GUTTER, HEADER_HEIGHT)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	add_rect(viewport, Rect2(Vector2.ZERO, Vector2(viewport.size)), INK)
	add_header(viewport, 0, "WITH BANDANA", CORAL)
	add_header(viewport, PANE_WIDTH + GUTTER, "WITHOUT BANDANA", MIST)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	viewport.queue_free()
	return image


func add_header(target: Node, x: int, caption: String, accent: Color) -> void:
	add_rect(target, Rect2(x, 0, PANE_WIDTH, HEADER_HEIGHT - 1), PANEL)
	add_rect(target, Rect2(x, HEADER_HEIGHT - 1, PANE_WIDTH, 1), accent.darkened(0.44))
	var label := Label.new()
	label.position = Vector2(x + 6, 1)
	label.text = caption
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", accent)
	target.add_child(label)


func add_rect(target: Node, box: Rect2, color: Color) -> void:
	var fill := ColorRect.new()
	fill.position = box.position
	fill.size = box.size
	fill.color = color
	target.add_child(fill)


func capture_clip(clip: String, crop: Rect2i, count: int, still_frame: int, is_bite: bool) -> bool:
	var sequence_path := frames_path.path_join(clip)
	if DirAccess.make_dir_absolute(sequence_path) != OK:
		return stop("Could not create frame sequence directory.")
	var headings := PackedInt32Array()
	var pose: Dictionary
	for frame in range(count):
		if frame > 0:
			game.step(DT)
		pose = game.snake_renderer.pose_report()
		var direction := int(pose["heading_frame"])
		if headings.is_empty() or headings[-1] != direction:
			headings.append(direction)
		if game.lost or (not is_bite and (game.bite_amount > 0.0 or game.score != 0)):
			return stop("The turn moved outside its intended replay window.")
		if is_bite and frame == still_frame:
			var mouth: Vector2 = pose["mouth_position"]
			var target: Vector2 = game.bite_target
			if game.bite_amount < 0.95 or game.score != 0 or mouth.distance_to(target - Vector2(0, 2)) > 2.0:
				return stop("The fruit contact still missed the real first fruit.")
		var pair := await matched_frame(crop, pose)
		if pair == null:
			return false
		if pair.save_png(sequence_path.path_join("%04d.png" % frame)) != OK:
			return stop("Could not write a comparison frame.")
		if frame == still_frame and pair.save_png(stills_path.path_join(clip + ".png")) != OK:
			return stop("Could not write the review still.")
	if not is_bite and headings != PackedInt32Array([0, 7, 6, 5, 4]):
		return stop("Turn should pass through East, North and West. Recorded: %s" % [headings])
	if is_bite and (game.score != 1 or not is_zero_approx(game.bite_amount)):
		return stop("Bite should accept one fruit and recover before the end of the clip.")
	print("PASS: %s, %d frames at 30 fps and one-quarter gameplay speed." % [clip, count])
	return true


func matched_frame(crop: Rect2i, pose: Dictionary) -> Image:
	var fruit: Vector2i = game.fruit
	var bite: float = game.bite_amount
	var position: Vector2 = game.visual_head
	var dressed := await capture_region(crop)
	if dressed == null:
		return null
	game.toggle_bandana()
	var bare := await capture_region(crop)
	var bare_pose: Dictionary = game.snake_renderer.pose_report()
	game.toggle_bandana()
	if bare == null:
		return null
	if game.visual_head != position or game.fruit != fruit or game.bite_amount != bite \
			or bare_pose["head_position"] != pose["head_position"] \
			or bare_pose["mouth_position"] != pose["mouth_position"] \
			or not pose["dressed"] or bare_pose["dressed"]:
		stop("Taking off the bandana changed the underlying pose or fruit state.")
		return null
	var changed := 0
	for y in range(crop.size.y):
		for x in range(crop.size.x):
			if dressed.get_pixel(x, y) == bare.get_pixel(x, y):
				continue
			if (Vector2(crop.position) + Vector2(x, y)).distance_to(position) > 60.0:
				stop("The clothing toggle changed a pixel outside the head and throat region.")
				return null
			changed += 1
	if changed < 4:
		stop("The comparison does not show the bandana.")
		return null
	minimum_changed = mini(minimum_changed, changed)
	maximum_changed = maxi(maximum_changed, changed)
	var output := Image.create(header.get_width(), crop.size.y + HEADER_HEIGHT, false, Image.FORMAT_RGBA8)
	output.fill(INK)
	output.blit_rect(header, Rect2i(Vector2i.ZERO, header.get_size()), Vector2i.ZERO)
	var region := Rect2i(Vector2i.ZERO, crop.size)
	output.blit_rect(dressed, region, Vector2i(0, HEADER_HEIGHT))
	output.blit_rect(bare, region, Vector2i(PANE_WIDTH + GUTTER, HEADER_HEIGHT))
	output.resize(output.get_width() * 2, output.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return output


func capture_region(crop: Rect2i) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.get_size() != NATIVE:
		stop("Launch Foxtrot with --resolution 480x300 to capture the native raster.")
		return null
	image = image.get_region(crop)
	image.convert(Image.FORMAT_RGBA8)
	return image


func stop(reason: String) -> bool:
	printerr(reason)
	quit(1)
	return false
