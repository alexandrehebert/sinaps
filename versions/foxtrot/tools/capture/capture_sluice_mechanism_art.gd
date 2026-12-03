extends SceneTree
## Capture every page of the native mechanism artwork gallery.

const GALLERY := preload("res://debug/sluice/mechanisms/sluice_mechanism_art.tscn")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const FILENAMES := [
	"board-native", "traps-native", "buttons-native", "crossings-native", "scenery-native",
	"arches-dormant-native", "arches-charging-native", "arches-open-native", "arches-alternate-native",
]


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DirAccess.make_dir_recursive_absolute(args[0]) != OK:
		push_error("Pass one writable absolute output folder after --.")
		quit(1)
		return
	change_scene_to_packed(GALLERY)
	await scene_changed
	var gallery = current_scene
	if gallery.PAGES.size() != FILENAMES.size() or gallery._frames.size() != 48:
		push_error("Expected nine gallery pages and 48 registered frames.")
		quit(1)
		return
	for index in range(FILENAMES.size()):
		await process_frame
		await RenderingServer.frame_post_draw
		if gallery.page != index or gallery.snake.visible != (index == 0):
			push_error("Incorrect gallery page or snake visibility.")
			quit(1)
			return
		var image := root.get_texture().get_image()
		if image.get_size() != Vector2i(528, 568):
			push_error("The gallery must capture at the native game viewport.")
			quit(1)
			return
		if image.save_png(args[0].path_join(FILENAMES[index] + ".png")) != OK:
			push_error("Could not write gallery capture.")
			quit(1)
			return
		_press(KEY_RIGHT)
	_press(KEY_HOME)
	if gallery.page != 0:
		push_error("Home did not restore the showcase page.")
		quit(1)
		return
	_press(KEY_F1)
	await process_frame
	await process_frame
	if current_scene.scene_file_path != SceneFlow.DEBUG:
		push_error("F1 did not return to the Foxtrot Debug workspace.")
		quit(1)
		return
	print("PASS: nine native gallery captures, 48 frames, page navigation and F1.")
	quit()


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)
