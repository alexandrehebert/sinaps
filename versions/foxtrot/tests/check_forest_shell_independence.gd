extends SceneTree
## Run separately so the resource cache starts without the artwork controller.

const Preview := preload("res://debug/sluice/sluice_forest_greybox.tscn")
const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const ART_RESOURCES := [
	"res://game/sluice/play/sluice_game.gd",
	"res://game/sluice/play/sluice_board.tscn",
	"res://game/sluice/play/session_snake.gd",
	"res://game/sluice/art/biomes/forest.tres",
	"res://game/sluice/art/biomes/forest-kit-v1/floor.png",
	"res://game/sluice/art/biomes/forest-kit-v1/first-bites.tscn",
	"res://game/sluice/art/biomes/forest-kit-v1/the-key.tscn",
	"res://game/sluice/art/biomes/forest-kit-v1/portal-crossing.tscn",
	"res://game/sluice/art/biomes/forest-kit-v1/vortex-riff.tscn",
	"res://game/sluice/art/biomes/forest-kit-v1/threefold-gate.tscn",
]

var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var preview := Preview.instantiate()
	root.add_child(preview)
	for index in Flow.FOREST_LEVELS.size():
		preview._open_level(index)
		_check(preview.game.diagnostic_shell and preview.game._board.get_child_count() == 0,
			"Diagnostic map %d must not construct artwork nodes." % index)
		for path: String in ART_RESOURCES:
			_check(not ResourceLoader.has_cached(path),
				"Diagnostic map %d must not load artwork dependency %s." % [index, path])
		for path: String in Flow.FOREST_LEVELS:
			_check(not ResourceLoader.has_cached(path),
				"Diagnostic map %d must not load artwork scene %s." % [index, path])
	var session: RefCounted = preview.game.session
	preview.presentation.set_enabled(false)
	_check(preview.game.session == session and ResourceLoader.has_cached(ART_RESOURCES[0]),
		"The artwork controller is loaded only when selected, around the same session.")
	preview.free()
	if not failed:
		print("PASS: all five diagnostic shells start without loading current-world artwork.")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
