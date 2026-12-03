extends SceneTree
## Export every frame in sequence and verify the grid and bandana across transitions.

const Reference = preload("res://archive/turn_gallery/turn_reference.gd")
const SCENE = preload("res://archive/turn_gallery/turn_reference.tscn")
const Path = preload("res://archive/turn_gallery/turn_gallery_path.gd")
const Sequence = preload("res://archive/turn_gallery/turn_reference_sequence.gd")
const NATIVE := Vector2i(480, 300)
const CROP := Rect2i(110, 27, 280, 249)
const CAPTION_HEIGHT := 26
const COLUMNS := 7
const TURN_FILES := ["east-south", "south-west", "west-north", "north-east",
	"east-north", "north-west", "west-south", "south-east"]

var stage: Reference
var _max_anchor_step := 0.0
var _max_ground_step := 0.0
var _rendered := 0

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not DirAccess.dir_exists_absolute(args[0]) or not DirAccess.dir_exists_absolute(args[1]):
		fail("Pass existing video-frame and review directories.")
		return
	if not DirAccess.get_files_at(args[0]).is_empty() or not DirAccess.get_files_at(args[1]).is_empty():
		fail("Pass fresh output directories.")
		return
	stage = SCENE.instantiate()
	root.add_child(stage)
	stage.set_process(false)
	var all_turns: Array[Dictionary] = []
	var video_index := 0
	for turn in range(Reference.TURNS.size()):
		var contact_height := CROP.size.y + CAPTION_HEIGHT
		var frame_count: int = stage.sequences[turn].size()
		var sheet := Image.create_empty(CROP.size.x * COLUMNS,
			ceili(float(frame_count) / COLUMNS) * contact_height, false, Image.FORMAT_RGBA8)
		var records: Array[Dictionary] = []
		var previous := {}
		var last_picture: Image
		for frame in range(frame_count):
			stage.show_frame(turn, frame)
			var state := report_frame(frame)
			if not verify_frame(state, previous):
				return
			previous = state
			records.append(state)
			last_picture = await native_frame()
			if last_picture == null:
				return
			var slot := Vector2i(frame % COLUMNS, floori(float(frame) / COLUMNS))
			var origin := Vector2i(slot.x * CROP.size.x, slot.y * contact_height)
			sheet.blit_rect(last_picture, Rect2i(0, 0, CROP.size.x, CAPTION_HEIGHT), origin)
			sheet.blit_rect(last_picture, CROP, origin + Vector2i(0, CAPTION_HEIGHT))
			var movie_frame := last_picture.duplicate()
			movie_frame.resize(NATIVE.x * 2, NATIVE.y * 2, Image.INTERPOLATE_NEAREST)
			if not write_video_frame(movie_frame, args[0], video_index):
				return
			video_index += 1
		var hold := last_picture.duplicate()
		hold.resize(NATIVE.x * 2, NATIVE.y * 2, Image.INTERPOLATE_NEAREST)
		for hold_frame in range(Reference.END_HOLD):
			if not write_video_frame(hold, args[0], video_index):
				return
			video_index += 1
		var sheet_name: String = TURN_FILES[turn] + ".png"
		if sheet.save_png(args[1].path_join(sheet_name)) != OK:
			fail("Could not save %s." % sheet_name)
			return
		all_turns.append({"sheet": sheet_name, "frames": records})
	stage.show_grid = true
	stage.show_anchors = true
	stage.show_frame(0, 24)
	var annotated := await native_frame()
	if annotated == null or annotated.save_png(args[1].path_join("grid-and-anchors.png")) != OK:
		fail("Could not save the annotated reference.")
		return
	var file := FileAccess.open(args[1].path_join("frame-index.json"), FileAccess.WRITE)
	if file == null:
		fail("Could not write the pose index.")
		return
	file.store_string(JSON.stringify({"sample_spacing_px": Sequence.STEP_DISTANCE,
		"cells_per_pose": Path.BODY_CELLS, "total_poses": _rendered, "turns": all_turns}, "\t") + "\n")
	print("PASS: %d sequential poses; max ground step %.3f px; max sewn anchor step %.3f px."
		% [_rendered, _max_ground_step, _max_anchor_step])
	quit()

func report_frame(frame: int) -> Dictionary:
	var pose: Dictionary = stage.frame_pose
	var rig: Dictionary = stage.snake.pose_report()
	var wrap: Dictionary = rig.bandana
	var cells: Array = []
	for cell: Vector2i in pose.cells:
		cells.append([cell.x, cell.y])
	var head: Vector2 = pose.points[-1]
	var tail: Vector2 = pose.points[0]
	return {"frame": frame + 1, "previous_frame": frame if frame > 0 else null, "travel_px": pose.travel,
		"occupied_cells": cells, "head_ground": [head.x, head.y], "tail_ground": [tail.x, tail.y],
		"heading_degrees": rad_to_deg(pose.heading.angle()), "skull_frame_index": rig.heading_frame,
		"path_length_px": rig.path_length, "cloth_center": _pair(wrap.center),
		"cloth_right_axis": _pair(wrap.right), "triangle_right": _pair(wrap.triangle_root),
		"knot_left": _pair(wrap.knot_root), "triangle_depth": wrap.triangle_depth, "knot_depth": wrap.knot_depth}

func verify_frame(state: Dictionary, previous: Dictionary) -> bool:
	var cells: Array[Vector2i] = stage.frame_pose.cells
	if cells.size() != Path.BODY_CELLS:
		return fail("A frame lost a grid cell.")
	for index in range(cells.size()):
		if cells.find(cells[index]) != index:
			return fail("A frame reused a grid cell.")
		if index > 0:
			var gap := cells[index] - cells[index - 1]
			if absi(gap.x) + absi(gap.y) != 1:
				return fail("Occupied cells must share an edge.")
	for point: Vector2 in stage.frame_pose.points:
		var cell := Vector2i(((point - Path.BOARD_ORIGIN) / Path.CELL).floor())
		if not cells.has(cell):
			# At hand-off a point exactly on a seam belongs to the closed edge
			# of the occupied tile, even when floor() assigns the other tile.
			for occupied: Vector2i in cells:
				var tile := Rect2(Path.cell_center(occupied) - Vector2.ONE * Path.CELL / 2.0,
					Vector2.ONE * Path.CELL)
				if tile.grow(0.0001).has_point(point):
					cell = occupied
					break
			if not cells.has(cell):
				return fail("Pose %d: ground point %s left %s." % [state.frame, point, cells])
		var offset := (point - Path.cell_center(cell)).abs()
		if offset.x > 0.01 and offset.y > 0.01 and cell != cells[0] and cell != cells[-1]:
			var index := cells.find(cell)
			if cells[index + 1] - cell == cell - cells[index - 1]:
				return fail("A straight section left its tile centerline.")
	var right := _vector(state.cloth_right_axis)
	var center := _vector(state.cloth_center)
	var triangle := _vector(state.triangle_right)
	var knot := _vector(state.knot_left)
	if (triangle - center).dot(right) <= 0.0 or (knot - center).dot(right) >= 0.0 \
			or not is_zero_approx(state.triangle_depth + state.knot_depth):
		return fail("The triangle or knot crossed to the opposite flank.")
	if not previous.is_empty():
		var travel: float = state.travel_px - previous.travel_px
		var ground_step := maxf(_vector(state.head_ground).distance_to(_vector(previous.head_ground)),
			_vector(state.tail_ground).distance_to(_vector(previous.tail_ground)))
		var anchor_step := maxf(triangle.distance_to(_vector(previous.triangle_right)),
			knot.distance_to(_vector(previous.knot_left)))
		if not is_equal_approx(travel, Sequence.STEP_DISTANCE) or ground_step > Sequence.STEP_DISTANCE + 0.01 \
				or absf(state.path_length_px - previous.path_length_px) > 0.015 or anchor_step > 3.0:
			return fail("Pose %d jumped on its path or at a sewn point (%.3f / %.3f)."
				% [state.frame, ground_step, anchor_step])
		_max_ground_step = maxf(_max_ground_step, ground_step)
		_max_anchor_step = maxf(_max_anchor_step, anchor_step)
	_rendered += 1
	return true

func native_frame() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.get_size() != NATIVE:
		fail("Use the native 480 × 300 Godot viewport.")
		return null
	image.convert(Image.FORMAT_RGBA8)
	return image

func write_video_frame(image: Image, destination: String, index: int) -> bool:
	return image.save_png(destination.path_join("%04d.png" % index)) == OK or fail("Could not write video frame.")

func _pair(point: Vector2) -> Array[float]:
	return [point.x, point.y]

func _vector(pair: Array) -> Vector2:
	return Vector2(pair[0], pair[1])

func fail(reason: String) -> bool:
	printerr(reason)
	quit(1)
	return false
