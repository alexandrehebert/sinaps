extends Node
## Render the real campaign crossing with a frozen gameplay clock between captures.

const LEVEL := preload("res://game/sluice/play/sluice_portal_crossing.tscn")
const Game := preload("res://game/sluice/play/sluice_game.gd")
const Session := Game.Session
const Frames := preload("res://tests/verification_frames.gd")
const STEP := 1.0 / Session.STEPS_PER_SECOND

var _view: SubViewport
var _game: Game
var _failed := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Portal Crossing overlap requires a renderer.")
		get_tree().quit(1)
		return
	_view = SubViewport.new()
	_view.size = Vector2i(1106, 876)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_game = LEVEL.instantiate() as Game
	_view.add_child(_game)
	_game.set_physics_process(false)
	_game._steer(Vector2i.RIGHT)
	_game.step(STEP * 2.0)
	var crossing_seconds := STEP * _game.session.portal_step_scale()
	_game.step(crossing_seconds * 0.49)
	Frames.save(await _capture(), "Portal intake")
	_game.step(crossing_seconds * 0.51)
	_check(_game.session.cells[0] == _game.session.amber_vortex + Vector2i.RIGHT
		and _game.session.crossing_pending(false), "The head emerges while the tail is still in transit.")
	for size: Vector2i in [Vector2i(1106, 876), Vector2i(1340, 760), Vector2i(980, 1100)]:
		_view.size = size
		_game._layout_view()
		await _check_split(size)

	_view.size = Vector2i(1106, 876)
	_game._layout_view()
	_game.step(STEP)
	_check(_game.session.has_key, "Charlie still picks up the key after emerging.")
	_game._steer(Vector2i.UP)
	_game.step(STEP * 2.0)
	_check(_game.session.crossing_pending(false) and is_equal_approx(_game._floor_apertures.y, 1.0),
		"Amber remains open while the tail is inside the tether reach.")
	_game.step(STEP)
	_check(not _game.session.crossing_pending(false) and is_zero_approx(_game._floor_apertures.y),
		"Amber seals after the tail clears the tether.")
	var sealed := await _capture()
	var amber := _screen_cell(_game.session.amber_vortex)
	_check(_dark_core(sealed, amber) < 10, "The cleared amber mouth renders as solid ground.")
	Frames.save(sealed, "Amber sealed after tail clearance")
	if not _failed:
		print("PASS: Portal Crossing renders a split body, a clear river and a sealed amber exit.")
	get_tree().quit(int(_failed))


func _check_split(size: Vector2i) -> void:
	var scene := await _capture()
	_game.snake.hide()
	_game.snake._shadow.hide()
	var terrain := await _capture()
	_game.snake.show()
	_game.snake._shadow.show()
	var blue := _screen_cell(_game.session.blue_vortex)
	var amber := _screen_cell(_game.session.amber_vortex)
	var river := Rect2i(Vector2i(blue.x + 2 * Session.CELL_SIZE + 15, blue.y - 48), Vector2i(32, 96))
	var west := Rect2i(blue - Vector2i(145, 48), Vector2i(151, 96))
	var east := Rect2i(amber - Vector2i(6, 48), Vector2i(146, 96))
	var west_pixels := _changed_pixels(scene, terrain, west)
	var east_pixels := _changed_pixels(scene, terrain, east)
	var river_pixels := _changed_pixels(scene, terrain, river)
	print("Portal Crossing %s: %d west actor pixels, %d east, %d midriver." % [
		size, west_pixels, east_pixels, river_pixels])
	_check(west_pixels > 80 and east_pixels > 80 and river_pixels == 0,
		"Body and shadow occupy both banks without bridging the river at %s." % size)
	_check(_dark_core(terrain, blue) >= 20 and _dark_core(terrain, amber) >= 20,
		"Both painted mouths keep a dark, visible opening at %s." % size)
	Frames.save(scene, "Portal split %sx%s" % [size.x, size.y])


func _screen_cell(cell: Vector2i) -> Vector2i:
	return Vector2i(_game._board.position + Session.cell_center(cell))


func _capture() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image()


func _changed_pixels(first: Image, second: Image, area: Rect2i) -> int:
	var changed := 0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var diff := first.get_pixel(x, y) - second.get_pixel(x, y)
			changed += int(maxf(absf(diff.r), maxf(absf(diff.g), absf(diff.b))) > 0.06)
	return changed


func _dark_core(image: Image, center: Vector2i) -> int:
	var dark := 0
	for y in range(center.y - 7, center.y + 8):
		for x in range(center.x - 7, center.x + 8):
			var color := image.get_pixel(x, y)
			dark += int(color.r + color.g + color.b < 0.3)
	return dark


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)
