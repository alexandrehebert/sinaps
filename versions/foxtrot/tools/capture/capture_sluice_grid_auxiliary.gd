extends SceneTree
## Render full painted poses on the registered board rail without floor or shadow.

const ART_ROOT := "res://archive/art/runtime/sluice-b-full-snake-v23"
const PANEL_SIZE := 528
const PANEL_PADDING := Vector2(17, 17)
const PAINT_SOCKET := Vector2(54, 83)
const POSES_PER_TURN := 5

class GuidedBody extends "res://game/sluice/presentation/body/snake_body_mesh.gd":
	var rail := PackedVector2Array()

	func _travel_distance(_progress: float) -> float:
		return BODY_LENGTH

	func _rail_point(station: float) -> Vector2:
		var index := clampf(station / BODY_LENGTH * (rail.size() - 1), 0, rail.size() - 1)
		var first := floori(index)
		var last := mini(first + 1, rail.size() - 1)
		return rail[first].lerp(rail[last], index - first)

	func _rail_tangent(station: float) -> Vector2:
		return (_rail_point(station + 1.0) - _rail_point(station - 1.0)).normalized()


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 2 or not DirAccess.dir_exists_absolute(arguments[1]):
		_fail("Supply the grid-layout JSON and an existing output directory after --.")
		return
	var layout = JSON.parse_string(FileAccess.get_file_as_string(arguments[0]))
	if not layout is Dictionary:
		_fail("The grid-layout file must contain a dictionary of turns.")
		return
	var target := arguments[1]

	var viewport := SubViewport.new()
	viewport.size = Vector2i(PANEL_SIZE, PANEL_SIZE)
	viewport.disable_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var body := GuidedBody.new()
	body.use_full_body_paint = true
	viewport.add_child(body)
	body.configure(null)

	var east := _art("body", "straight-east")
	var west := _art("body", "straight-west")
	if east == null or west == null:
		_fail("Expected registered east and west flank textures.")
		return
	body.set_full_body_flanks(east, west)

	var head := Sprite2D.new()
	head.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	head.centered = false
	head.offset = -PAINT_SOCKET
	viewport.add_child(head)

	var index := {}
	for turn_name: String in layout:
		var headings := turn_name.split("-to-")
		if headings.size() != 2 or layout[turn_name].size() != POSES_PER_TURN:
			_fail("Expected five poses and a directed quarter turn: %s." % turn_name)
			return
		for pose_no in range(POSES_PER_TURN):
			var key := "%s-%02d" % [turn_name, pose_no + 1]
			var art_key := key
			if pose_no == 0:
				art_key = "straight-" + headings[0]
			elif pose_no == POSES_PER_TURN - 1:
				art_key = "straight-" + headings[1]
			var head_texture := _art("head", art_key)
			var body_texture := _art("body", art_key)
			if head_texture == null or body_texture == null:
				_fail("Expected registered head and body art for %s." % art_key)
				return
			var row: Dictionary = layout[turn_name][pose_no]
			body.rail = PackedVector2Array()
			for point: Array in row.spine:
				body.rail.append(Vector2(point[0], point[1]) + PANEL_PADDING)
			var pose := body.set_travel(0)
			head.texture = head_texture
			head.position = pose.ground.round()
			body.set_full_body_paint(body_texture)
			await RenderingServer.frame_post_draw
			var art := viewport.get_texture().get_image()
			if art.get_used_rect().size == Vector2i.ZERO or art.save_png(target.path_join(key + ".png")) != OK:
				_fail("Could not capture an opaque sprite for %s." % key)
				return
			index[key] = {
				"art_key": art_key,
				"socket": Array(row.neck),
				"tail": Array(row.tail),
				"spine": row.spine,
				"body_length": body.BODY_LENGTH,
				"station": row.station,
			}

	var output := FileAccess.open(target.path_join("index.json"), FileAccess.WRITE)
	if output == null:
		_fail("Could not write grid-placement metadata.")
		return
	output.store_string(JSON.stringify(index, "\t") + "\n")
	print("Captured %d full-snake poses on their fixed board rails." % index.size())
	quit()


func _art(kind: String, name: String) -> Texture2D:
	var file := "%s/%s/%s.png" % [ART_ROOT, kind, name]
	var image := Image.load_from_file(ProjectSettings.globalize_path(file))
	return ImageTexture.create_from_image(image) if image != null and not image.is_empty() else null


func _fail(reason: String) -> void:
	printerr(reason)
	quit(1)
