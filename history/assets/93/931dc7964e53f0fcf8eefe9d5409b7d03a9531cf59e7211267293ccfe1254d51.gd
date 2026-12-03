extends SceneTree

const Gallery = preload("res://turn_gallery.gd")
const Path = preload("res://turn_gallery_path.gd")
const SCENE = preload("res://turn_gallery.tscn")
const FPS := 30
const NATIVE := Vector2i(480, 300)
const PANEL := Rect2i(82, 30, 328, 242)

var gallery: Gallery
var _min_length := INF
var _max_length := 0.0
var _checked := 0
var _max_anchor_step := 0.0
var _floor := Rect2(Vector2(96, 42), Vector2(288, 216))

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not DirAccess.dir_exists_absolute(args[0]) \
			or not DirAccess.dir_exists_absolute(args[1]):
		fail("Pass existing frame and review directories.")
		return
	gallery = SCENE.instantiate()
	root.add_child(gallery)
	gallery.set_process(false)
	var panel_lists: Array[Image] = []
	for turn in range(Gallery.TURNS.size()):
		var previous := {}
		var frame_count := roundi(FPS * Gallery.CLIP_SECONDS)
		for frame in range(frame_count):
			gallery.seek(turn, float(frame) / FPS)
			var report: Dictionary = gallery.snake.pose_report()
			if not verify_pose(gallery.frame_pose, report, previous):
				return
			previous = report["bandana"]
			var picture := await native_frame()
			if picture == null:
				return
			# Integer expansion before encoding keeps the native pixel grid readable.
			var enlarged: Image = picture.duplicate()
			enlarged.resize(NATIVE.x * 2, NATIVE.y * 2, Image.INTERPOLATE_NEAREST)
			if enlarged.save_png(args[0].path_join("%04d.png" % (turn * frame_count + frame))) != OK:
				fail("Could not write video frame.")
				return
			if frame == frame_count - 5:
				panel_lists.append(picture)
	if not save_sheet(panel_lists, args[1].path_join("exit-poses.png")):
		return
	gallery.show_grid = true
	gallery.seek(0, Gallery.CLIP_SECONDS - 0.2)
	var grid := await native_frame()
	if grid == null or grid.save_png(args[1].path_join("five-grid-cells.png")) != OK:
		fail("Could not write the grid still.")
		return
	print("PASS: %d native frames; all eight turns, five adjacent occupied cells, %.4f–%.4f px lengths, "
		% [_checked, _min_length, _max_length] + "largest anchor step %.3f px." % _max_anchor_step)
	quit()

func verify_pose(pose: Dictionary, report: Dictionary, previous: Dictionary) -> bool:
	var cells: Array[Vector2i] = pose.cells
	if cells.size() != 5:
		return fail("The body does not occupy five cells.")
	for index in range(cells.size()):
		for other in range(index):
			if cells[other] == cells[index]:
				return fail("The body occupies a cell twice.")
		if index > 0:
			var gap := cells[index] - cells[index - 1]
			if absi(gap.x) + absi(gap.y) != 1:
				return fail("Two occupied cells are not edge-adjacent.")
	var length: float = report.path_length
	_min_length = minf(length, _min_length)
	_max_length = maxf(length, _max_length)
	if _max_length - _min_length > 0.015:
		return fail("A turn changed the rendered rail length.")
	for point: Vector2 in pose.points:
		var cell_position := (point - _floor.position) / Path.CELL
		var cell := Vector2i(cell_position.floor())
		if not _floor.has_point(point) or not cells.has(cell):
			return fail("The ground spine left its occupied cells at %s." % point)
		var offset := (point - Path.cell_center(cell)).abs()
		if offset.x > 0.01 and offset.y > 0.01:
			var corner := false
			for index in range(1, cells.size() - 1):
				if cell == cells[index]:
					corner = cells[index + 1] - cells[index] != cells[index] - cells[index - 1]
			# Endpoints can occupy an open corner tile before or after its adjoining cell enters.
			if not corner and cell != cells[0] and cell != cells[-1]:
				return fail("The spine left the lane outside a rounded corner.")
	var wrap: Dictionary = report.bandana
	if not report.dressed or wrap.is_empty():
		return fail("The B garment failed to render a pose.")
	var center: Vector2 = wrap.center
	var right: Vector2 = wrap.right
	var triangle: Vector2 = wrap.triangle_root
	var knot: Vector2 = wrap.knot_root
	if (triangle - center).dot(right) <= 0.0 or (knot - center).dot(right) >= 0.0 \
			or not is_zero_approx(wrap.triangle_depth + wrap.knot_depth):
		return fail("The bandana anchors swapped anatomy sides or depth.")
	if not previous.is_empty():
		var previous_triangle: Vector2 = previous.triangle_root
		var previous_knot: Vector2 = previous.knot_root
		var move := maxf(triangle.distance_to(previous_triangle), knot.distance_to(previous_knot))
		_max_anchor_step = maxf(move, _max_anchor_step)
		if move > 3.0:
			return fail("A sewn bandana point jumped %.3f px between frames." % move)
	_checked += 1
	return true

func save_sheet(pictures: Array[Image], output: String) -> bool:
	var canvas := Image.create_empty(PANEL.size.x * 4, (PANEL.size.y + 26) * 2, false, Image.FORMAT_RGBA8)
	for index in range(pictures.size()):
		var source := pictures[index]
		source.convert(Image.FORMAT_RGBA8)
		var destination := Vector2i(index % 4 * PANEL.size.x, floori(index / 4.0) * (PANEL.size.y + 26))
		# Copy the native turn label, then crop the empty left and right margins.
		canvas.blit_rect(source, Rect2i(0, 0, PANEL.size.x, 26), destination)
		canvas.blit_rect(source, PANEL, destination + Vector2i(0, 26))
	return canvas.save_png(output) == OK or fail("Could not write the turn pose sheet.")

func native_frame() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	if picture == null or picture.get_size() != NATIVE:
		fail("Pass --resolution 480x300 and use the native renderer.")
		return null
	return picture

func fail(message: String) -> bool:
	printerr(message)
	quit(1)
	return false
