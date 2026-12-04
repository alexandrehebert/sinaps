extends RefCounted
## Loads and draws the original artwork and its board-registered static reconstruction.

const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Layout := preload("res://game/sluice/sluice_turn_layout.gd")
const View := Layout.View
const PANEL_SIZE := Layout.PANEL_SIZE
const COMPARISON_LEFT := Layout.COMPARISON_LEFT
const COMPARISON_RIGHT := Layout.COMPARISON_RIGHT
const ART := "res://debug/sluice/art/"
const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const LABEL := Color("ffe0aa")

var _route: Routes.Id
var _facings: Array
var _paint: Dictionary
var _board: Texture2D


func _init(route: Routes.Id, texture_loader: Callable) -> void:
	_route = route
	_board = texture_loader.call(Art.BOARD_PATH) as Texture2D
	_facings = Routes.ROUTES[route].facings
	for facing in [_facings[0], _facings[2]]:
		if facing == "up":
			for layer in ["floor-shadow", "sprite"]:
				_paint["up-" + layer] = texture_loader.call(ART + up_reference_name() + "-" + layer + ".png")
			continue
		for layer in ["reference", "grid-body", "grid-shadow", "head"]:
			var key := "%s-%s" % [facing, layer]
			_paint[key] = texture_loader.call(ART + key + ".png")
	if _facings[0] != "up":
		_paint["entry-grid-reference"] = _grid_reference(_facings[0], Layout.reference_offset(_facings[0]))
	if _facings[2] != "up":
		_paint["exit-grid-reference"] = _grid_reference(_facings[2], Layout.reference_offset(_facings[2]))


func _grid_reference(facing: String, offset: Vector2i) -> Texture2D:
	var image := Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGBA8)
	var reference: Image = _paint[facing + "-reference"].get_image()
	reference.convert(Image.FORMAT_RGBA8)
	for layer in ["grid-body", "head"]:
		var mask: Image = _paint[facing + "-" + layer].get_image()
		image.blit_rect_mask(reference, mask, Rect2i(Vector2i.ZERO, PANEL_SIZE), offset)
	return ImageTexture.create_from_image(image)


func up_reference_name() -> String:
	return "up-east-lane" if _route in [Routes.Id.RIGHT_UP, Routes.Id.UP_LEFT] else "up"


func draw_comparison(canvas: CanvasItem, view: Layout.View, live: bool) -> void:
	if reference_facing(view) == "up":
		_draw_floor(canvas, COMPARISON_LEFT)
		_draw_up_pose(canvas, COMPARISON_LEFT)
		_draw_floor(canvas, COMPARISON_RIGHT)
		if not live:
			_draw_up_pose(canvas, COMPARISON_RIGHT)
		var reference_label := "Up · derived artwork at 1×" if up_reference_name() == "up-east-lane" else "Up · approved artwork at 1×"
		_label(canvas, Vector2(COMPARISON_LEFT.x, 30), reference_label, 19)
	else:
		var facing := reference_facing(view)
		var offset := Vector2(Layout.reference_offset(facing))
		_draw_floor(canvas, COMPARISON_LEFT)
		canvas.draw_texture(_paint[facing + "-grid-shadow"], Vector2(COMPARISON_LEFT) + offset)
		canvas.draw_texture(_paint[("entry" if view == View.ENTRY else "exit") + "-grid-reference"], Vector2(COMPARISON_LEFT))
		_draw_floor(canvas, COMPARISON_RIGHT)
		if not live:
			for layer in ["grid-shadow", "grid-body", "head"]:
				canvas.draw_texture(_paint[facing + "-" + layer], Vector2(COMPARISON_RIGHT) + offset)
		_label(canvas, Vector2(COMPARISON_LEFT.x, 30), "%s · original paint on grid at 1×" % facing.capitalize(), 19)
		var detail := "Source paint and live rail on the same grid" if live else "Whole-pixel source alignment · shadow recomposited"
		_label(canvas, Vector2(COMPARISON_LEFT.x, 566), detail, 15)
	var render_label := "Godot · aligned live renderer at 1×" if live else "Godot · static source layers at 1×"
	_label(canvas, Vector2(COMPARISON_RIGHT.x, 30), render_label, 19)
	_label(canvas, Vector2(754, 566), "1 %s   2 %s   3 Live / Static   P Play" % [_facings[0].capitalize(), _facings[2].capitalize()], 15)


func _draw_up_pose(canvas: CanvasItem, at: Vector2i) -> void:
	canvas.draw_texture(_paint["up-floor-shadow"], Vector2(at))
	canvas.draw_texture(_paint["up-sprite"], Vector2(at))


func _draw_floor(canvas: CanvasItem, at: Vector2i) -> void:
	canvas.draw_texture_rect_region(_board, Rect2(Vector2(at), Vector2(PANEL_SIZE)),
		Rect2(Vector2.ZERO, Vector2(PANEL_SIZE)))


func _label(canvas: CanvasItem, at: Vector2, value: String, size: int) -> void:
	canvas.draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, LABEL)


func reference_facing(view: Layout.View) -> String:
	return _facings[0] if view == View.ENTRY else _facings[2]
