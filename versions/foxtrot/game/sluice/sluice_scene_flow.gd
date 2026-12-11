extends RefCounted
## Scene changes and the route handed from Game back to its Debug inspector.

const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const LANDING := "res://game/startup/bandana/bandana_landing.tscn"
const LEVEL_SELECT := "res://game/startup/bandana/level_select.tscn"
const PLAYER_SCENE := "res://game/sluice/play/sluice_first_bites.tscn"
const KEY_LEVEL := "res://game/sluice/play/sluice_key_level.tscn"
const PORTAL_LEVEL := "res://game/sluice/play/sluice_portal_crossing.tscn"
const VORTEX_RIFF := "res://game/sluice/play/sluice_vortex_pass.tscn"
const SWITCHYARD := "res://game/sluice/play/sluice_switchyard.tscn"
const TIDEBREAK := "res://game/sluice/play/sluice_tidebreak.tscn"
const CANOPY_BENDS := "res://game/sluice/play/sluice_canopy_bends.tscn"
const JADE_GALLERIES := "res://game/sluice/play/sluice_jade_galleries.tscn"
const THREEFOLD_GATE := "res://game/sluice/play/sluice_threefold_gate_forest.tscn"
const FOREST_LEVELS := [PLAYER_SCENE, KEY_LEVEL, PORTAL_LEVEL, VORTEX_RIFF, THREEFOLD_GATE]
const LEVELS := [PLAYER_SCENE, KEY_LEVEL, PORTAL_LEVEL, VORTEX_RIFF]
const LEVEL_SELECTION := &"foxtrot_selected_level"
const LARGE_MAP := "res://debug/sluice/sluice_large_map.tscn"
const BIOME_COURT := "res://game/sluice/play/sluice_game.tscn"
const DEBUG := "res://debug/sluice/sluice_debug.tscn"
const REFERENCE_BOARD := "res://debug/sluice/sluice_reference_board.gd"
const ROUTE_META := &"foxtrot_debug_route"
const SHORTCUTS := {
	Routes.Id.DOWN_LEFT: KEY_7,
	Routes.Id.DOWN_RIGHT: KEY_8,
	Routes.Id.RIGHT_DOWN: KEY_9,
	Routes.Id.LEFT_DOWN: KEY_0,
	Routes.Id.LEFT_UP: KEY_6,
	Routes.Id.RIGHT_UP: KEY_5,
	Routes.Id.UP_LEFT: KEY_4,
	Routes.Id.UP_RIGHT: KEY_M,
}
const DEMO_SCENES := {
	Routes.Id.DOWN_LEFT: "res://game/sluice/routes/down_to_left.tscn",
	Routes.Id.DOWN_RIGHT: "res://game/sluice/routes/down_to_right.tscn",
	Routes.Id.RIGHT_DOWN: "res://game/sluice/routes/right_to_down.tscn",
	Routes.Id.LEFT_DOWN: "res://game/sluice/routes/left_to_down.tscn",
	Routes.Id.LEFT_UP: "res://game/sluice/routes/left_to_up.tscn",
	Routes.Id.RIGHT_UP: "res://game/sluice/routes/right_to_up.tscn",
	Routes.Id.UP_LEFT: "res://game/sluice/routes/up_to_left.tscn",
	Routes.Id.UP_RIGHT: "res://game/sluice/routes/up_to_right.tscn",
}


static func next_level_index(scene_path: String) -> int:
	var index := LEVELS.find(scene_path)
	return index + 1 if index >= 0 and index + 1 < LEVELS.size() else -1


static func open_level(tree: SceneTree, index: int) -> void:
	if index < 0 or index >= LEVELS.size():
		return
	tree.set_meta(LEVEL_SELECTION, index)
	tree.change_scene_to_file.call_deferred(LEVELS[index])


static func supports_debug() -> bool:
	return ResourceLoader.exists(DEBUG)


static func open_debug(tree: SceneTree, route: Routes.Id) -> void:
	if not supports_debug():
		return
	tree.set_meta(ROUTE_META, route)
	return_to_debug(tree)


static func return_to_debug(tree: SceneTree) -> void:
	if supports_debug():
		tree.change_scene_to_file(DEBUG)


static func take_debug_route(tree: SceneTree) -> Routes.Id:
	var route: Routes.Id = tree.get_meta(ROUTE_META, Routes.Id.DOWN_LEFT)
	tree.remove_meta(ROUTE_META)
	return route


static func open_game(tree: SceneTree, debug_route: Routes.Id) -> void:
	tree.set_meta(ROUTE_META, debug_route)
	_open_game_window(tree, LANDING)


static func open_large_map(tree: SceneTree, debug_route: Routes.Id) -> void:
	tree.set_meta(ROUTE_META, debug_route)
	_open_game_window(tree, LARGE_MAP)


static func open_biome_court(tree: SceneTree, debug_route: Routes.Id) -> void:
	tree.set_meta(ROUTE_META, debug_route)
	_open_game_window(tree, BIOME_COURT)


static func open_demo(tree: SceneTree, route: Routes.Id) -> void:
	_open_game_window(tree, DEMO_SCENES[route])


static func _open_game_window(tree: SceneTree, target: String) -> void:
	var window := tree.root
	window.title = ProjectSettings.get_setting("application/config/name")
	window.min_size = Vector2i.ZERO
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	tree.change_scene_to_file(target)
