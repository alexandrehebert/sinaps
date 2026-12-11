extends Node

const Frames := preload("res://tests/verification_frames.gd")

const Preview := preload("res://debug/sluice/sluice_forest_greybox.tscn")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const Greybox := preload("res://debug/sluice/sluice_greybox_presentation.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND
var failed := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Greybox raster checks require a renderer.")
		get_tree().quit(1)
		return
	var root := get_tree().root
	var preview := Preview.instantiate()
	root.add_child(preview)
	var game = preview.game
	game.set_physics_process(false)
	for size in [Vector2i(440, 350), Vector2i(770, 610), Vector2i(1106, 876), Vector2i(1500, 1000)]:
		root.size = size
		await get_tree().process_frame
		await get_tree().process_frame
		_check(root.size == size, "The renderer must use the requested window size %s." % size)
		for child in game.get_children():
			if child is CanvasItem and child != game._board and child != preview.presentation:
				child.visible = false
		preview.get_node("ModeHint").visible = false
		preview.presentation.queue_redraw()
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var view_size: Vector2 = game.get_viewport_rect().size
		var scale := minf(float(size.x) / view_size.x, float(size.y) / view_size.y)
		var pixel_scale := Vector2(image.get_size()) / view_size
		var display_size := Vector2i(Vector2(image.get_size()) * scale / pixel_scale)
		image.resize(display_size.x, display_size.y, Image.INTERPOLATE_NEAREST)
		var origin: Vector2 = game._board.position * scale
		var grid_y := int((game._board.position.y + Session.CELL_SIZE * 0.5) * scale)
		for x in range(game.session.board_size.x + 1):
			var grid_x := int((game._board.position.x + x * Session.CELL_SIZE) * scale)
			_check(_has_color_near(image, Vector2i(grid_x, grid_y), Greybox.GRID, 2),
				"Missing vertical grid line %d at window size %s." % [x, size])
		var grid_x := int((game._board.position.x + 10.5 * Session.CELL_SIZE) * scale)
		for y in range(game.session.board_size.y + 1):
			var line_y := int((game._board.position.y + y * Session.CELL_SIZE) * scale)
			_check(_has_color_near(image, Vector2i(grid_x, line_y), Greybox.GRID, 2),
				"Missing horizontal grid line %d at window size %s." % [y, size])
		var head: Vector2 = (game._board.position + game.session.point_at(game.session.head_station())) * scale
		_check(_has_color_near(image, Vector2i(head), Greybox.SNAKE, 2),
			"The rendered head must use the diagnostic snake color at size %s." % size)
		_check(origin.x >= 0.0, "The capture must contain the start of the board.")
		if failed:
			Frames.save(image, "grid_%d" % size.x)
	root.size = Vector2i(1106, 876)
	preview._open_level(2)
	game = preview.game
	game.set_physics_process(false)
	game._steer(Vector2i.RIGHT)
	game.step(STEP * 2.0)
	game.step(STEP * Session.PORTAL_STEP_SCALE)
	await get_tree().process_frame
	await get_tree().process_frame
	for child in game.get_children():
		if child is CanvasItem and child != game._board and child != preview.presentation:
			child.visible = false
	preview.presentation.queue_redraw()
	await RenderingServer.frame_post_draw
	var crossing := root.get_texture().get_image()
	var board: Vector2 = game._board.position
	var gap := Rect2i(Vector2i(board + Vector2(6.25, 2.0) * Session.CELL_SIZE),
		Vector2i(Vector2(1.5, 3.0) * Session.CELL_SIZE))
	_check(Rect2i(Vector2i.ZERO, crossing.get_size()).encloses(gap),
		"The portal chasm must be visible in the rendered fixture.")
	_check(not _has_color_in_rect(crossing, gap, Greybox.SNAKE),
		"The tapered body must not bridge the portal chasm.")
	var paths: Array[PackedVector2Array] = preview.presentation.trail_paths(game.session)
	_check(paths.size() == 2,
		"The portal crossing fixture must have a split body.")
	for path in paths:
		_check(_has_color_near(crossing, Vector2i(path[path.size() / 2]), Greybox.SNAKE, 4),
			"Both visible parts of the split body must render.")
	if failed:
		Frames.save(crossing, "greybox_crossing")

	preview._open_level(3)
	game = preview.game
	game.set_physics_process(false)
	var start_x: float = game._board.position.x
	game._steer(Vector2i.RIGHT)
	game.step(STEP * 9.0)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var corridor := root.get_texture().get_image()
	var edge: Vector2 = game._board.position + Vector2(11.5, 0) * Session.CELL_SIZE
	_check(game._board.position.x < start_x and _has_color_near(corridor, Vector2i(edge), Greybox.GRID, 2),
		"Vortex Riff keeps its outer grid edge after the camera scrolls.")
	if failed:
		Frames.save(corridor, "greybox_scroll")
	if not failed:
		print("PASS: greybox grid and snake render at four window sizes and across portals.")
	get_tree().quit(int(failed))


func _has_color_near(image: Image, center: Vector2i, color: Color, radius: int) -> bool:
	for y in range(maxi(0, center.y - radius), mini(image.get_height(), center.y + radius + 1)):
		for x in range(maxi(0, center.x - radius), mini(image.get_width(), center.x + radius + 1)):
			var pixel := image.get_pixel(x, y)
			if absf(pixel.r - color.r) < 0.03 and absf(pixel.g - color.g) < 0.03 \
					and absf(pixel.b - color.b) < 0.03:
				return true
	return false


func _has_color_in_rect(image: Image, rect: Rect2i, color: Color) -> bool:
	var bounds := rect.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var pixel := image.get_pixel(x, y)
			if absf(pixel.r - color.r) < 0.03 and absf(pixel.g - color.g) < 0.03 \
					and absf(pixel.b - color.b) < 0.03:
				return true
	return false


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
