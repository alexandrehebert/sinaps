extends SubViewport
## Drives the real scene inside a fixed-size viewport. UI scaling takes place
## after capture, so the textures and pixel diff share the native coordinates.

const Game := preload("res://game/sluice/sluice_turn_demo.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Motion := preload("res://game/sluice/sluice_movement.gd")
const Wobble := preload("res://game/sluice/presentation/body/snake_wobble.gd")
const DiagonalReference := preload("res://debug/sluice/sluice_diagonal_reference.gd")
const DIAGONAL_FRAME := 40
enum Mode { PLAY, ENTRY, DIAGONAL, EXIT }

var game: Game
var native_region := Rect2i(Game.PLAY_ORIGIN, Game.PANEL_SIZE)
var artwork: Texture2D
var reconstruction: Texture2D
var mode := Mode.PLAY
var _movement := Motion.Mode.SMOOTH
var wobble_mode := Wobble.Mode.RETRO
var _revision := 0
var _diagonal_layers: Node2D
var _read_source_art := false
var _source_textures: Dictionary[String, Texture2D]
var art_reload_failures := PackedStringArray()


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
	var scene: PackedScene = load(SceneFlow.DEMO_SCENES[route])
	game = scene.instantiate()
	game.embedded_preview = true
	if _read_source_art:
		game.texture_loader = _source_texture
	add_child(game)
	game.set_physics_process(false)


func reload_art(route: Routes.Id) -> void:
	_read_source_art = true
	art_reload_failures.clear()
	for path in _source_textures.keys():
		_source_textures[path] = _read_png(path, _source_textures[path])
	use_route(route)


func _source_texture(path: String) -> Texture2D:
	if not _source_textures.has(path):
		_source_textures[path] = _read_png(path, load(path) as Texture2D)
	return _source_textures[path]


func _read_png(path: String, previous: Texture2D) -> Texture2D:
	# Read the saved PNG directly so the editor's import timing and runtime
	# resource cache cannot hide a new source image.
	var image := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path)
	if (bytes.is_empty() or image.load_png_from_buffer(bytes) != OK
			or Vector2(image.get_size()) != previous.get_size()):
		art_reload_failures.append(path)
		return previous
	return ImageTexture.create_from_image(image)


func show_mode(next: Mode, frame: int) -> bool:
	_revision += 1
	var revision := _revision
	_clear_diagonal()
	mode = next
	game.set_movement(_movement if mode == Mode.PLAY else Motion.Mode.SMOOTH)
	game.set_wobble(wobble_mode if mode == Mode.PLAY else Wobble.Mode.OFF)
	artwork = null
	reconstruction = null
	match next:
		Mode.PLAY:
			game.set_view(Game.View.PLAY)
			seek(frame)
			native_region.position = Game.PLAY_ORIGIN
		Mode.DIAGONAL:
			game.set_view(Game.View.PLAY)
			seek(DIAGONAL_FRAME)
			native_region.position = Game.PLAY_ORIGIN
			var texture_loader := _source_texture if _read_source_art else ResourceLoader.load
			var reference := DiagonalReference.new(game.route, texture_loader)
			_diagonal_layers = reference.draw_layers()
			_diagonal_layers.position = Vector2(Game.PLAY_ORIGIN)
			game.add_child(_diagonal_layers)
			game.renderer.hide()
			await render_next()
			if revision != _revision:
				return false
			reconstruction = ImageTexture.create_from_image(read_live())
			artwork = ImageTexture.create_from_image(reference.artwork_image(game.floor_image()))
			_clear_diagonal()
			game.renderer.show()
		_:
			game.set_view(Game.View.ENTRY if next == Mode.ENTRY else Game.View.EXIT)
			await render_next()
			if revision != _revision:
				return false
			var image := get_texture().get_image()
			artwork = ImageTexture.create_from_image(image.get_region(Rect2i(Game.COMPARISON_LEFT, Game.PANEL_SIZE)))
			reconstruction = ImageTexture.create_from_image(image.get_region(Rect2i(Game.COMPARISON_RIGHT, Game.PANEL_SIZE)))
			game.show_live_reference(true)
			native_region.position = Game.COMPARISON_RIGHT
	await render_next()
	return revision == _revision


func _clear_diagonal() -> void:
	if is_instance_valid(_diagonal_layers):
		_diagonal_layers.get_parent().remove_child(_diagonal_layers)
		_diagonal_layers.queue_free()
		_diagonal_layers = null


func seek(frame: int) -> void:
	game.seek_frame(clampi(frame, 0, last_frame()))


func set_movement(movement: Motion.Mode) -> void:
	_movement = movement
	if mode == Mode.PLAY:
		game.set_movement(movement)


func set_wobble(wobble: Wobble.Mode) -> void:
	wobble_mode = wobble
	if mode == Mode.PLAY:
		game.set_wobble(wobble)


func play() -> void:
	game.play()


func pause() -> void:
	game.pause()


func advance(delta: float) -> void:
	game.advance(delta)


func finished() -> bool:
	return game.has_finished()


func current_frame() -> int:
	return game.current_frame()


func last_frame() -> int:
	return game.last_frame()


func set_bandana(active: bool, color: Color) -> void:
	game.bandana_color = color
	game.renderer.set_bandana_visible(active)


func set_layers(shadow: bool, outline: bool, cream: bool) -> void:
	game.renderer.set_shadow_visible(shadow)
	game.renderer.set_outline_visible(outline)
	game.renderer.set_cream_visible(cream)


func guides() -> Texture2D:
	return game.guide_texture()


func artwork_origin() -> String:
	if mode == Mode.DIAGONAL:
		return "Approved Up-left artwork" if game.route == Routes.Id.LEFT_UP else "Derived 45° artwork"
	if game.reference_facing(game.view) != "up":
		return "Original paint on grid"
	return "Derived Up artwork" if game.up_reference_name() == "up-east-lane" else "Approved Up artwork"


func read_live() -> Image:
	return get_texture().get_image().get_region(native_region)


func render_next() -> void:
	# Wait for the next process tick so dirty CanvasItems enter the render.
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
