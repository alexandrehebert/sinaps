extends SceneTree
## Compare registered source pixels with the live renderer on the same grid.

const SCENE := preload("res://archive/turn_studies/sluice_twelve_pose_turns.tscn")
const ART := [
	preload("res://archive/art/runtime/sluice-b-east-twelve-poses-v1.png"),
	preload("res://archive/art/runtime/sluice-b-west-twelve-poses-v1.png"),
]
const SOCKETS := [Vector2(54, 83), Vector2(82, 83)]
const CEL := Vector2i(144, 152)
const POSES := 12
const CROP := Vector2i(224, 184)
const CROP_OFFSET := Vector2i(108, 92)
const GAP := 6
const LATE_EAST := [8, 9, 10]
const NOSE_GUIDES := [Vector2(19, -23), Vector2(12, -20), Vector2(6, -18)]
const EAST_BRIDGE := [6, 7, 8, 9]
const BRIDGE_NOSES := [Vector2(37, -25), Vector2(30, -23), Vector2(19, -23), Vector2(12, -20)]

var _stage
var _artwork: Sprite2D
var _title: Label


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args.size() > 3 or not DirAccess.dir_exists_absolute(args[0]):
		printerr("Pass an output directory, then optionally 'guides', 'bridge-guides', 'late-east', or 'east-bridge' and a scene path.")
		quit(1)
		return
	var mode := args[1] if args.size() >= 2 else ""
	var scene := load(args[2]) as PackedScene if args.size() == 3 else SCENE
	_stage = scene.instantiate()
	root.add_child(_stage)
	_stage.set_process(false)
	_stage.guides.show()

	_artwork = Sprite2D.new()
	_artwork.centered = false
	_artwork.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.get_node("Panel").add_child(_artwork)

	var caption := ColorRect.new()
	caption.color = Color("302621")
	caption.size = Vector2(CROP.x, 22)
	caption.z_index = 8
	root.add_child(caption)
	_title = Label.new()
	_title.position = Vector2(6, 2)
	_title.add_theme_font_size_override("font_size", 12)
	caption.add_child(_title)

	if mode == "guides":
		await _capture_east_guides(args[0], caption, LATE_EAST, NOSE_GUIDES, "sluice-b-east-09-11-guide-v1.png")
		return
	if mode == "bridge-guides":
		await _capture_east_guides(args[0], caption, EAST_BRIDGE, BRIDGE_NOSES, "sluice-b-east-07-10-guide-v1.png")
		return

	var targeted := mode == "late-east" or mode == "east-bridge"
	var marker := _nose_marker() if targeted else null
	var report: Array[Dictionary] = []
	var turns := 1 if targeted else 2
	var indices: Array = EAST_BRIDGE if mode == "east-bridge" else LATE_EAST if targeted else range(POSES)
	var noses := BRIDGE_NOSES if mode == "east-bridge" else NOSE_GUIDES
	for turn in range(turns):
		var head = _stage.east_head if turn == 0 else _stage.head
		var source: Image = head.turn_sheet.get_image() if targeted else ART[turn].get_image()
		var sheet := Image.create_empty(2 * CROP.x + GAP, indices.size() * (CROP.y + GAP) - GAP,
			false, Image.FORMAT_RGBA8)
		sheet.fill(Color("302621"))
		if head._turn_sheet_pins().size() != POSES:
			printerr("Expected all twelve source drawings.")
			quit(1)
			return
		for index in range(indices.size()):
			var pose: int = indices[index]
			var expected := (float(turn) + float(pose) / (POSES - 1)) * PI * 0.5
			_set_elapsed(_time_at_gaze(expected))
			var live_head = _stage.east_head if _stage.east_head.visible else _stage.head
			var live_gaze: float = absf(_stage._yaw)
			var live_travel: float = absf(_stage.guides._travel.angle())
			var live_socket: Vector2 = live_head.position
			var error := absf(rad_to_deg(live_gaze - expected))
			if error > 0.5 or not live_socket.is_equal_approx(_stage._ground):
				printerr("Pose misses its gaze or socket. Turn %d pose %d." % [turn, pose])
				quit(1)
				return
			
			# Use one common crop and leave the body, shadow and rail at their
			# live positions for both panels.
			var socket: Vector2 = _stage._ground
			var origin := Vector2i(socket + _stage.PANEL_ORIGIN) - CROP_OFFSET
			if marker != null:
				marker.position = socket + _stage.PANEL_ORIGIN + noses[index]
			caption.position = Vector2(origin)
			var suffix := " %02d   G %5.1f°  T %5.1f°" % [
				pose + 1, rad_to_deg(live_gaze), rad_to_deg(live_travel)]
			_title.text = "Godot" + suffix
			var live := await _read_crop(origin)

			_stage.east_head.hide()
			_stage.head.hide()
			_artwork.offset = -SOCKETS[turn]
			_artwork.position = socket
			_artwork.texture = ImageTexture.create_from_image(_source_pose(source, turn, pose))
			_artwork.show()
			_stage.guides.show_pose(socket, Vector2.from_angle(live_travel), Vector2.from_angle(expected))
			_title.text = "Artwork %02d   G %5.1f°  T %5.1f°" % [
				pose + 1, rad_to_deg(expected), rad_to_deg(live_travel)]
			var artwork := await _read_crop(origin)
			_artwork.hide()

			var row := Vector2i(0, index * (CROP.y + GAP))
			sheet.blit_rect(artwork, Rect2i(Vector2i.ZERO, CROP), row)
			sheet.blit_rect(live, Rect2i(Vector2i.ZERO, CROP), row + Vector2i(CROP.x + GAP, 0))
			report.append({
				"turn": "east_to_south" if turn == 0 else "south_to_west",
				"pose": pose + 1,
				"expected_gaze_degrees": rad_to_deg(expected),
				"godot_gaze_degrees": rad_to_deg(live_gaze),
				"travel_degrees": rad_to_deg(live_travel),
				"socket": [socket.x, socket.y],
				"sprite_index": live_head._shown_frame,
			})
		var name := "east-poses-09-11.png" if mode == "late-east" else (
			"east-to-south.png" if turn == 0 else "south-to-west.png")
		if mode == "east-bridge":
			name = "east-poses-07-10.png"
		if sheet.save_png(args[0].path_join(name)) != OK:
			quit(1)
			return
	var file := FileAccess.open(args[0].path_join("pose-index.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print("Captured %d artwork/Godot pairs with gaze, travel, and socket coordinates." % report.size())
	quit()

func _capture_east_guides(output: String, caption: ColorRect, poses: Array, noses: Array, name: String) -> void:
	var sheet := Image.create_empty(CROP.x * poses.size() + GAP * (poses.size() - 1), CROP.y,
		false, Image.FORMAT_RGBA8)
	sheet.fill(Color("302621"))
	var marker := _nose_marker()
	for index in range(poses.size()):
		var pose: int = poses[index]
		var gaze := float(pose) * PI * 0.5 / (POSES - 1)
		_set_elapsed(_time_at_gaze(gaze))
		_stage.east_head.hide()
		_stage.head.hide()
		var socket: Vector2 = _stage._ground + _stage.PANEL_ORIGIN
		var origin := Vector2i(socket) - CROP_OFFSET
		caption.position = origin
		marker.position = socket + noses[index]
		_title.text = "Pose %02d  G %4.1f°  T %4.1f°" % [
			pose + 1, rad_to_deg(gaze), rad_to_deg(_stage.guides._travel.angle())]
		var crop := await _read_crop(origin)
		sheet.blit_rect(crop, Rect2i(Vector2i.ZERO, CROP), Vector2i(index * (CROP.x + GAP), 0))
	sheet.resize(sheet.get_width() * 3, sheet.get_height() * 3, Image.INTERPOLATE_NEAREST)
	quit(0 if sheet.save_png(output.path_join(name)) == OK else 1)

func _nose_marker() -> Polygon2D:
	var marker := Polygon2D.new()
	marker.color = Color("ff626c")
	marker.polygon = PackedVector2Array([Vector2(-3, 0), Vector2(0, -3), Vector2(3, 0), Vector2(0, 3)])
	marker.z_index = 5
	root.add_child(marker)
	return marker


func _source_pose(source: Image, turn: int, index: int) -> Image:
	var key := source.get_region(Rect2i(Vector2i(index * CEL.x, 0), CEL))
	if turn == 1 and index == 0:
		# The original source keeps the visible south-facing bow independently.
		var knot := source.get_region(Rect2i(Vector2i(POSES * CEL.x, 0), CEL))
		knot.blend_rect(key, Rect2i(Vector2i.ZERO, CEL), Vector2i.ZERO)
		return knot
	return key


func _time_at_gaze(expected: float) -> float:
	if expected < deg_to_rad(0.5):
		return 0.0
	if is_equal_approx(expected, PI):
		return _stage.playback_seconds
	var start := 0.0
	var end: float = _stage.playback_seconds
	for sample in range(24):
		var middle := (start + end) * 0.5
		_set_elapsed(middle)
		if absf(_stage._yaw) < expected - 0.000001:
			start = middle
		else:
			end = middle
	return end


func _set_elapsed(seconds: float) -> void:
	_stage._elapsed = seconds
	_stage._show_pose()


func _read_crop(origin: Vector2i) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var screen := root.get_texture().get_image()
	assert(screen.get_size() == Vector2i(528, 568))
	var crop := screen.get_region(Rect2i(origin, CROP))
	crop.convert(Image.FORMAT_RGBA8)
	return crop
