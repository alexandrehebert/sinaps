extends SceneTree

const Scene := preload("res://presentation/web_review.tscn")
const CORNER_CELLS := [Vector2i(3, 8), Vector2i(3, 4), Vector2i(6, 4), Vector2i(6, 6)]
const CELL_SIZE := 48.0
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(valid: bool, message: String) -> void:
	if not valid and message not in failures:
		failures.append(message)


func _section_centers(review: Node2D) -> PackedVector2Array:
	var result := PackedVector2Array()
	for section: Dictionary in review.animated_body.sections:
		result.append(section["center"])
	return result


func _check_food_cells(review: Node2D) -> void:
	for id: String in review.FOOD_CELLS:
		var cell: Vector2i = review.FOOD_CELLS[id]
		var body: Rect2 = review.food_assets[id]["body_bounds"]
		var placed_center: Vector2 = review.food_position(id) + body.get_center()
		_check(body.has_area() and placed_center.distance_to(review.center_of(cell)) < 0.001,
			"food main volume is centered on its logical cell · " + id)
		_check(not review.arena_wall_cells().has(cell), "food occupies a walkable cell · " + id)


func _check_body_grid(review: Node2D) -> void:
	for section: Dictionary in review.animated_body.sections:
		var point: Vector2 = section["center"]
		_check(point.is_finite(), "rendered body centers are finite")
		var inside_corner := false
		for cell: Vector2i in CORNER_CELLS:
			if Rect2(Vector2(cell) * CELL_SIZE, Vector2.ONE * CELL_SIZE).has_point(point):
				inside_corner = true
				break
		if not inside_corner:
			var grid_error := minf(absf(fposmod(point.x, CELL_SIZE) - CELL_SIZE / 2.0),
				absf(fposmod(point.y, CELL_SIZE) - CELL_SIZE / 2.0))
			_check(grid_error < 0.1, "rendered body follows cell-center axes outside rounded corner cells")


func _check_frozen_arena(scene: Control, initial_centers: PackedVector2Array, initial_head: Vector2) -> void:
	_check(not scene.motion_mode and scene.review.ready_for_motion and not scene.review.show_comparison_pose,
		"Arena uses the grid renderer without illustration placement")
	_check(not scene.review.autoplay and not scene.review.motion.playing,
		"Arena disables both autoplay and motion advancement")
	_check(is_zero_approx(scene.review.motion.elapsed) and is_zero_approx(scene.review.motion.travel)
		and is_zero_approx(scene.review.motion.growth) and scene.review.motion.ingestion_count == 0
		and scene.review.motion.food_visible, "Arena restores the uneaten initial grid state")
	_check(_section_centers(scene.review) == initial_centers and scene.review.charlie_center() == initial_head,
		"Arena restores the original grid body and head geometry")
	_check(scene.pause_button.disabled and scene.restart_button.disabled, "motion controls are disabled in Arena")


func _finish() -> void:
	if failures.is_empty():
		print("PASS Web grid arena · centered food/head/tail, rendered grid path, frozen/moving shared pose, responsive locales and focus pause")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	_check(scene.issues.is_empty(), "dynamic art and JSON resources load")
	_check(scene.board_view.size == Vector2i(744, 764), "native art panel resolution is preserved")
	_check(scene.review.position == Vector2(-228, -68), "only the arena art panel is cropped")
	_check(not scene.review._ui.visible and not scene.review.show_comparison_pose,
		"native UI and illustration placements are absent from the browser arena")
	# Stop here with an explicit failure if the old static illustration scene is selected.
	_check(scene.review.get_script().resource_path == "res://presentation/arena_motion_review.gd",
		"default Arena provides the shared grid path and renderer")
	if scene.review.get_script().resource_path != "res://presentation/arena_motion_review.gd":
		_finish()
		return
	var initial_centers := _section_centers(scene.review)
	var initial_head: Vector2 = scene.review.charlie_center()
	var initial_curve: PackedVector2Array = scene.review.motion.curve.get_baked_points()
	_check(initial_head.distance_to(scene.review.center_of(scene.review.HEAD_CELLS["e"])) < 0.1,
		"head ground anchor starts on its cell center")
	_check(Vector2(scene.review.motion.sample(0.0)["position"]).distance_to(scene.review.center_of(Vector2i(2, 8))) < 0.1,
		"tail starts on its cell center")
	_check_frozen_arena(scene, initial_centers, initial_head)
	_check_food_cells(scene.review)
	_check_body_grid(scene.review)
	var frozen: Dictionary = scene.review.motion.report().duplicate(true)
	scene.review.advance_motion(2.0)
	await process_frame
	await process_frame
	_check(scene.review.motion.report() == frozen and _section_centers(scene.review) == initial_centers,
		"Arena remains unchanged across elapsed frames and direct motion advancement")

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
			_check(scene.review.motion.report() == frozen, "translation and viewport changes preserve the frozen grid state")
	scene.set_language("fr")
	_check(scene.title.text.contains("Forêt crépusculaire") and scene.grid_button.text == "Grille"
		and scene.mode_picker.get_item_text(0) == "Arène" and scene.status.text == "Arène alignée sur la grille",
		"French arena labels describe the grid-aligned state")
	scene.set_motion_mode(true)
	_check(scene.issues.is_empty() and scene.review.ready_for_motion and not scene.review.show_comparison_pose,
		"motion mode uses the grid renderer without illustration placement")
	scene.review.autoplay = false
	_check(scene.review.motion.playing and is_zero_approx(scene.review.motion.elapsed), "motion starts at the initial grid state")
	_check(_section_centers(scene.review) == initial_centers and scene.review.charlie_center() == initial_head
		and scene.review.motion.curve.get_baked_points() == initial_curve,
		"Arena and motion share identical initial body geometry, head anchor and route")
	_check_food_cells(scene.review)
	for time in [0.0, 0.5, 1.0, 2.0, 3.6, 6.0]:
		scene.review.seek_motion(time)
		_check_body_grid(scene.review)
	scene.restart()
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
	scene.review.advance_motion(2.0)
	scene.set_motion_mode(false)
	_check(scene.board_view.get_child_count() == 1 and scene.review.show_grid and not scene.review.show_shadows,
		"returning to Arena retains one renderer and preserves display choices")
	_check_frozen_arena(scene, initial_centers, initial_head)
	_check_food_cells(scene.review)
	_check_body_grid(scene.review)
	scene.toggle_pause()
	scene.restart()
	_check_frozen_arena(scene, initial_centers, initial_head)
	_finish()
