extends SubViewport
## Drives the real scene inside a fixed-size viewport. UI scaling takes place
## after capture, so the textures and pixel diff share the native coordinates.

const Game := preload("res://game/sluice/sluice_turn_demo.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const Motion := preload("res://game/sluice/sluice_movement.gd")
const Wobble := preload("res://game/sluice/presentation/body/snake_wobble.gd")
const DiagonalReference := preload("res://debug/sluice/sluice_diagonal_reference.gd")
const PortalPreview := preload("res://game/sluice/play/sluice_portal_pair.tscn")
const UprightPortals := preload("res://game/sluice/play/sluice_upright_portals.gd")
const KEY_EXIT_ART := "res://game/sluice/art/key-exit-v2/"
const DIAGONAL_FRAME := 40
const PROP_LANE_WIDTH := 192
const PLAYBACK_SIZE := Game.PANEL_SIZE + Vector2i(PROP_LANE_WIDTH, 0)
enum Mode { PLAY, ENTRY, DIAGONAL, EXIT }
enum KeyExit { HIDDEN, FLOOR, CARRIED, OPEN }

var game: Game
var native_region := Rect2i(Game.PLAY_ORIGIN, PLAYBACK_SIZE)
var artwork: Texture2D
var reconstruction: Texture2D
var mode := Mode.PLAY
var _movement := Motion.Mode.SMOOTH
var wobble_mode := Wobble.Mode.RETRO
var _revision := 0
var _diagonal_layers: Node2D
var _prop_lane: Node2D
var _portals: UprightPortals
var _show_portals := true
var _key_exit_state := KeyExit.FLOOR
var _key_placement: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEY_EXIT_ART + "placement.json"))
var _carry_art: Dictionary
var _exit_door: Sprite2D
var _exit_monument: Sprite2D
var _door_paving: Sprite2D
var _floor_key: Sprite2D
var _locked_door: Texture2D
var _open_door: Texture2D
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
	_build_prop_lane()
	_build_key_exit()


func _build_prop_lane() -> void:
	_prop_lane = Node2D.new()
	_prop_lane.position = Vector2(Game.PLAY_ORIGIN) + Vector2(Game.PANEL_SIZE.x, 0)
	_prop_lane.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prop_lane.visible = mode == Mode.PLAY
	game.add_child(_prop_lane)
	game.move_child(_prop_lane, 0)

	var floor_strip := _add_prop(Vector2.ZERO)
	floor_strip.texture = game.floor_texture()
	floor_strip.region_enabled = true
	floor_strip.region_rect = Rect2(Game.PANEL_SIZE.x, 0, PROP_LANE_WIDTH, Game.PANEL_SIZE.y)

	_portals = PortalPreview.instantiate()
	_portals.visible = _show_portals
	_prop_lane.add_child(_portals)
	if _read_source_art:
		_portals.blue.texture = _source_texture(_portals.blue.texture.resource_path)
		_portals.amber.texture = _source_texture(_portals.amber.texture.resource_path)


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
	image.fix_alpha_edges()
	return ImageTexture.create_from_image(image)


func show_mode(next: Mode, frame: int) -> bool:
	_revision += 1
	var revision := _revision
	_clear_diagonal()
	mode = next
	_prop_lane.visible = mode == Mode.PLAY
	native_region.size = PLAYBACK_SIZE if mode == Mode.PLAY else Game.PANEL_SIZE
	_update_key_exit()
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


func set_bandana(active: bool, color: Color, profile := "") -> void:
	game.bandana_color = color
	game.renderer.set_profile(profile)
	game.renderer.set_bandana_visible(active)


func set_layers(shadow: bool, outline: bool, cream: bool) -> void:
	game.renderer.set_shadow_visible(shadow)
	game.renderer.set_outline_visible(outline)
	game.renderer.set_cream_visible(cream)


func set_portals_visible(active: bool) -> void:
	_show_portals = active
	_portals.visible = active


func set_key_exit_state(state: KeyExit) -> void:
	_key_exit_state = state
	_update_key_exit()


func _build_key_exit() -> void:
	var texture_loader := _source_texture if _read_source_art else ResourceLoader.load
	var door_anchor: Array = _key_placement.door.anchor
	var monument_anchor: Array = _key_placement.monument_anchor
	var pickup_anchor: Array = _key_placement.pickup_anchor
	_locked_door = texture_loader.call(KEY_EXIT_ART + "door-locked.png")
	_open_door = texture_loader.call(KEY_EXIT_ART + "door-open.png")
	var door_y := 404.0 + float(_key_placement.door.floor_inset)
	_door_paving = _add_prop(Vector2(PROP_LANE_WIDTH * 0.5 - 93.0, 404.0 - 31.0))
	_door_paving.texture = texture_loader.call(KEY_EXIT_ART + "door-paving.png")
	_exit_monument = _add_prop(Vector2(PROP_LANE_WIDTH * 0.5, door_y) +		- Vector2(monument_anchor[0], monument_anchor[1]))
	_exit_monument.texture = texture_loader.call(KEY_EXIT_ART + "door-monument.png")
	_exit_door = _add_prop(Vector2(PROP_LANE_WIDTH * 0.5, door_y) - Vector2(door_anchor[0], door_anchor[1]))
	_floor_key = _add_prop(Vector2(PROP_LANE_WIDTH * 0.5, 233) - Vector2(pickup_anchor[0], pickup_anchor[1]))
	_floor_key.texture = texture_loader.call(KEY_EXIT_ART + "key-pickup.png")
	_carry_art.clear()
	for facing: String in _key_placement.carry:
		var offset: Array = _key_placement.carry[facing].top_left
		_carry_art[facing] = {
			"texture": texture_loader.call(KEY_EXIT_ART + "carry/%s.png" % facing),
			"offset": Vector2(offset[0], offset[1]),
		}
	_update_key_exit()


func _add_prop(at: Vector2) -> Sprite2D:
	var prop := Sprite2D.new()
	prop.centered = false
	prop.position = at
	_prop_lane.add_child(prop)
	return prop


func _update_key_exit() -> void:
	var on_board := mode == Mode.PLAY and _key_exit_state != KeyExit.HIDDEN
	_door_paving.visible = on_board
	_exit_monument.visible = on_board
	_exit_door.visible = on_board
	_exit_door.texture = _open_door if _key_exit_state == KeyExit.OPEN else _locked_door
	_floor_key.visible = on_board and _key_exit_state == KeyExit.FLOOR
	game.renderer.set_head_accessories(_carry_art if on_board and _key_exit_state == KeyExit.CARRIED else {})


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
