extends SceneTree
## Verify the F5 splash layout and its handoff without a renderer.

const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	create_timer(10.0).timeout.connect(func() -> void:
		_check(false, "Timed out waiting for Debug startup.")
		quit(1)
	)
	var main: String = ProjectSettings.get_setting_with_override("application/run/main_scene")
	if change_scene_to_file(main) != OK:
		_check(false, "The configured F5 scene must load.")
		quit(1)
		return
	await scene_changed
	var splash := current_scene.get_node_or_null("Splash") as TextureRect
	if splash == null:
		_check(false, "F5 must open a splash before the Debug workspace.")
		quit(1)
		return
	current_scene.set_process(false)
	_check(not ProjectSettings.get_setting_with_override("application/boot_splash/show_image"),
		"The static boot image must be disabled for F5.")
	_check(splash.texture != null and splash.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED,
		"The splash image must fit without distortion and center on both axes.")
	for window_size in [Vector2i(1000, 520), Vector2i(480, 900)]:
		root.size = window_size
		await process_frame
		_check(splash.get_global_rect().is_equal_approx(Rect2(Vector2.ZERO, Vector2(window_size))),
			"The splash must span the full window at %s." % window_size)
	current_scene.set_process(true)
	await scene_changed
	_check(current_scene.scene_file_path == SceneFlow.DEBUG, "The splash must hand off to Debug.")
	# Let the Debug preview finish its initial wait in headless mode.
	await process_frame
	RenderingServer.frame_post_draw.emit()
	if not _failed:
		print("PASS: F5 splash follows wide and tall windows and opens Debug.")
	quit(1 if _failed else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
