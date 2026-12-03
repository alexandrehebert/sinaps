extends SceneTree
## Check Godot's composed poses against the exact approved pixels at 1×.

const Review = preload("res://archive/exact_pose/exact_pose_review.gd")
const SCENE = preload("res://archive/exact_pose/exact_pose_review.tscn")
const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const FPS := 25
const PANEL_STRIDE := 512
const PANEL_INSET := Vector2i(8, 8)

var review: Review

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not DirAccess.dir_exists_absolute(args[0]) \
			or not DirAccess.dir_exists_absolute(args[1]):
		fail("Pass existing video-frame and review directories.")
		return
	if not DirAccess.get_files_at(args[0]).is_empty() or not DirAccess.get_files_at(args[1]).is_empty():
		fail("Use fresh output directories to keep previous captures intact.")
		return
	var source := Image.load_from_file(SOURCE)
	var atlas := Review.CELLS.get_image()
	if source == null or atlas == null:
		fail("The reference and pose atlas are required.")
		return
	source.convert(Image.FORMAT_RGBA8)
	atlas.convert(Image.FORMAT_RGBA8)

	review = SCENE.instantiate()
	root.add_child(review)
	review.playing = false
	var edge := Review.PANEL_EDGE
	var canvas := Review.CANVAS
	var sheet := Image.create_empty(canvas.x * 3, canvas.y * 2, false, Image.FORMAT_RGBA8)
	var report: Array[Dictionary] = []
	var held_frames := roundi(Review.SECONDS_PER_POSE * FPS)
	for frame in range(Review.POSE_COUNT):
		review.seek(frame)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.get_size() != canvas:
			fail("Capture requires the native %d × %d viewport." % [canvas.x, canvas.y])
			return
		image.convert(Image.FORMAT_RGBA8)
		var slot := Vector2i(frame % 3, floori(frame / 3.0))
		var panel := image.get_region(Rect2i(Review.PANEL_ORIGIN, Vector2i(edge, edge)))
		var reference := source.get_region(Rect2i(slot * PANEL_STRIDE + PANEL_INSET, Vector2i(edge, edge)))
		var cell := atlas.get_region(Rect2i(slot * edge, Vector2i(edge, edge)))
		var kept := count_exact_pixels(frame, reference, cell, panel)
		if kept <= 0:
			return
		sheet.blit_rect(image, Rect2i(Vector2i.ZERO, canvas), slot * canvas)
		if image.save_png(args[1].path_join("pose-%02d.png" % (frame + 1))) != OK:
			fail("Could not save the verified frame.")
			return
		for hold in range(held_frames):
			if image.save_png(args[0].path_join("%04d.png" % (frame * held_frames + hold))) != OK:
				fail("Could not write the stepped video frame.")
				return
		report.append({"pose": frame + 1, "heading": Review.HEADINGS[frame],
			"identical_panel_pixels": edge * edge, "sprite_pixels": kept, "source_panel_origin": [slot.x * PANEL_STRIDE + PANEL_INSET.x,
				slot.y * PANEL_STRIDE + PANEL_INSET.y]})
		print("PASS: pose %d matched all %d panel pixels, including %d sprite pixels."
			% [frame + 1, edge * edge, kept])
	if sheet.save_png(args[1].path_join("six-poses.png")) != OK:
		fail("Could not save the contact sheet.")
		return
	var file := FileAccess.open(args[1].path_join("pixel-verification.json"), FileAccess.WRITE)
	if file == null:
		fail("Could not save the pixel verification report.")
		return
	file.store_string(JSON.stringify({"zoom": 1, "mismatches": 0, "pose_frames": report}, "  ") + "\n")
	quit()

func count_exact_pixels(frame: int, reference: Image, cell: Image, actual: Image) -> int:
	var original := reference.get_data()
	var pose := cell.get_data()
	var rendered := actual.get_data()
	var kept := 0
	for byte_index in range(0, pose.size(), 4):
		var alpha := pose[byte_index + 3]
		if alpha != 0 and alpha != 255:
			fail("Pose %d contains a blended pixel in the baked silhouette." % (frame + 1))
			return -1
		for channel in range(4):
			if rendered[byte_index + channel] != original[byte_index + channel]:
				var pixel := byte_index / 4
				fail("Pose %d pixel %s differs from its source." 					% [frame + 1, Vector2i(pixel % actual.get_width(), pixel / actual.get_width())])
				return -1
		if alpha == 255:
			kept += 1
	if kept == 0:
		fail("Pose %d has no source artwork." % (frame + 1))
	return kept

func fail(message: String) -> void:
	printerr(message)
	quit(1)
