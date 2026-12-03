extends SubViewport
## Drives the real scene inside a fixed-size viewport. UI scaling takes place
## after capture, so the textures and pixel diff share the native coordinates.

const Game := preload("res://sluice_source_milestone.gd")
const Routes := preload("res://sluice_turn_routes.gd")
const DiagonalReference := preload("res://sluice_diagonal_reference.gd")
const DIAGONAL_FRAME := 40
enum Mode { PLAY, ENTRY, DIAGONAL, EXIT }

var game: Game
var native_region := Rect2i(Game.PLAY_ORIGIN, Game.PANEL_SIZE)
var artwork: Texture2D
var reconstruction: Texture2D
var mode := Mode.PLAY
var _revision := 0
var _diagonal_layers: Node2D


func _ready() -> void:
	size = Game.VIEWPORT_SIZE
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	gui_disable_input = true


func use_route(route: Routes.Id) -> void:
	_revision += 1
	_clear_diagonal()
	if game != null:
		remove_child(game)
		game.queue_free()
	var scene: PackedScene = load(Routes.ROUTES[route].scene)
	game = scene.instantiate()
	game.embedded_preview = true
	add_child(game)
	game.set_physics_process(false)


func show_mode(next: Mode, frame: int) -> bool:
	_revision += 1
	var revision := _revision
	_clear_diagonal()
	mode = next
	artwork = null
	reconstruction = null
	match next:
		Mode.PLAY:
			game._set_view(Game.View.PLAY)
			seek(frame)
			native_region.position = Game.PLAY_ORIGIN
		Mode.DIAGONAL:
			game._set_view(Game.View.PLAY)
			seek(DIAGONAL_FRAME)
			native_region.position = Game.PLAY_ORIGIN
			var reference := DiagonalReference.new(game.route)
			_diagonal_layers = reference.draw_layers()
			_diagonal_layers.position = Vector2(Game.PLAY_ORIGIN)
			game.add_child(_diagonal_layers)
			game._stage.hide()
			await render_next()
			if revision != _revision:
				return false
			reconstruction = ImageTexture.create_from_image(read_live())
			artwork = ImageTexture.create_from_image(reference.artwork_image(game._floor.get_image()))
			_clear_diagonal()
			game._stage.show()
		_:
			game._set_view(Game.View.ENTRY if next == Mode.ENTRY else Game.View.EXIT)
			await render_next()
			if revision != _revision:
				return false
			var image := get_texture().get_image()
			artwork = ImageTexture.create_from_image(image.get_region(Rect2i(Game.COMPARISON_LEFT, Game.PANEL_SIZE)))
			reconstruction = ImageTexture.create_from_image(image.get_region(Rect2i(Game.COMPARISON_RIGHT, Game.PANEL_SIZE)))
			game._show_live_reference(true)
			native_region.position = Game.COMPARISON_RIGHT
	await render_next()
	return revision == _revision


func _clear_diagonal() -> void:
	if is_instance_valid(_diagonal_layers):
		_diagonal_layers.get_parent().remove_child(_diagonal_layers)
		_diagonal_layers.queue_free()
		_diagonal_layers = null


func seek(frame: int) -> void:
	game._seek_frame(clampi(frame, 0, last_frame()))


func play() -> void:
	game._steer(Routes.DIRECTION_KEYS[Routes.ROUTES[game.route].facings[2]])


func pause() -> void:
	game._pause_for_scrub()


func advance(delta: float) -> void:
	game._physics_process(delta)


func finished() -> bool:
	return game.body.station >= game.body.finish_station()


func current_frame() -> int:
	return roundi(game._timeline.value)


func last_frame() -> int:
	return roundi(game._timeline.max_value)


func set_bandana(active: bool, color: Color) -> void:
	game._bandana.visible = active
	game.bandana_color = color
	game._update_shadow()


func set_layers(shadow: bool, outline: bool, cream: bool) -> void:
	game._shadow.visible = shadow
	# A disabled CanvasGroup shader removes the generated silhouette ink.
	game._head.get_parent().material = game._body_outline if outline else null
	game._body_material.set_shader_parameter("show_source_cream", cream)


func guides() -> Texture2D:
	return game._guide_view.get_texture()


func artwork_origin() -> String:
	if mode == Mode.DIAGONAL:
		return "Approved Up-left artwork" if game.route == Routes.Id.LEFT_UP else "Derived 45° artwork"
	if game._reference_facing(game.view) != "up":
		return "Original paint on grid"
	return "Derived Up artwork" if game._up_reference_name() == "up-east-lane" else "Approved Up artwork"


func read_live() -> Image:
	return get_texture().get_image().get_region(native_region)


func render_next() -> void:
	# Wait for the next process tick so dirty CanvasItems enter the render.
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
