extends SceneTree

const Scene := preload("res://presentation/web_review.tscn")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid:
		failures.append(message)


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	_check(scene.issues.is_empty(), "dynamic art and JSON resources load")
	_check(scene.board_view.size == Vector2i(744, 764), "fixed art resolution preserved")
	_check(scene.review.position == Vector2(-228, -68), "only the original art panel is cropped")
	_check(not scene.review._ui.visible and scene.review.show_comparison_pose, "native UI hidden and fixed comparison selected")
	for dimensions in [Vector2i(320, 700), Vector2i(390, 844), Vector2i(844, 390), Vector2i(1200, 900)]:
		root.size = dimensions
		await process_frame
		await process_frame
		_check(scene.toolbar.columns == (6 if dimensions.x >= 800 else (3 if dimensions.x >= 620 else (2 if dimensions.x >= 360 else 1))), "toolbar adapts to viewport")
		for locale in ["en", "fr"]:
			scene.set_language(locale)
			await process_frame
			await process_frame
			await process_frame
			for control: Control in [scene.title, scene.toolbar, scene.status, scene.board_image, scene.mode_picker, scene.language_picker, scene.pause_button, scene.restart_button, scene.grid_button, scene.shadows_button]:
				var rect := control.get_global_rect()
				_check(Rect2(Vector2.ZERO, dimensions).encloses(rect), "controls fit %s %s · %s" % [dimensions, locale, control.get_class()])
			_check(scene.board_image.size.y > 0, "board remains visible")
	scene.set_language("fr")
	_check(scene.title.text.contains("Forêt crépusculaire") and scene.grid_button.text == "Grille", "French catalogue is active")
	scene.set_motion_mode(true)
	_check(scene.issues.is_empty() and scene.review.ready_for_motion, "motion scene is available")
	scene.review.autoplay = false
	scene.review.advance_motion(0.5)
	root.focus_exited.emit()
	var before: Dictionary = scene.review.motion.report()
	scene.review.advance_motion(10.0)
	_check(scene.review.motion.report() == before and scene.pause_button.text == "Reprendre", "focus loss freezes motion and offers explicit resume")
	scene.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	_check(not scene.review.motion.playing, "focus return never resumes automatically")
	scene.toggle_pause()
	_check(scene.review.motion.playing, "resume explicitly continues")
	scene.grid_button.button_pressed = true
	scene.shadows_button.button_pressed = false
	_check(scene.review.show_grid and not scene.review.show_shadows, "wrapper controls reach motion renderer")
	scene.restart()
	_check(scene.review.motion.ingestion_count == 0 and scene.review.motion.food_visible, "restart restores initial state")
	scene.set_motion_mode(false)
	_check(scene.board_view.get_child_count() == 1 and scene.review.show_grid and not scene.review.show_shadows, "switching replaces scene and preserves display choices")
	_check(scene.pause_button.disabled and scene.restart_button.disabled, "motion controls disabled for fixed art")
	if failures.is_empty():
		print("PASS Web review · art crop, portrait/landscape controls, packaged locales, focus pause and scene switching")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
