extends ColorRect
## Keep the splash responsive while the Debug workspace loads in the background.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	var error := ResourceLoader.load_threaded_request(SceneFlow.DEBUG, "PackedScene")
	if error != OK:
		_fail_startup(error)


func _process(_delta: float) -> void:
	match ResourceLoader.load_threaded_get_status(SceneFlow.DEBUG):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		ResourceLoader.THREAD_LOAD_LOADED:
			var scene := ResourceLoader.load_threaded_get(SceneFlow.DEBUG) as PackedScene
			var error := get_tree().change_scene_to_packed(scene)
			if error != OK:
				_fail_startup(error)
		_:
			_fail_startup(ERR_CANT_OPEN)


func _fail_startup(error: Error) -> void:
	set_process(false)
	push_error("Could not open the Foxtrot Debug workspace: %s" % error_string(error))
	get_tree().quit(1)
