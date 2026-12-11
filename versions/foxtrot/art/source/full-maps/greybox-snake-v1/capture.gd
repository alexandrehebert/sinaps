extends SceneTree

const Preview := preload("res://debug/sluice/sluice_forest_greybox.tscn")
const Candidate := preload("res://art/source/full-maps/greybox-snake-v1/candidate.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const OUTPUT := "res://art/source/full-maps/greybox-snake-v1/"
const NAMES := ["first-bites", "the-key", "portal-crossing", "vortex-riff", "threefold-gate"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var view := SubViewport.new()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var preview := Preview.instantiate()
	view.add_child(preview)
	for index in NAMES.size():
		preview._open_level(index)
		var game = preview.game
		game.set_physics_process(false)
		game.session._rng.seed = 42
		game._restart()
		preview.get_node("ModeHint").visible = false
		view.size = Vector2i(Vector2(game.session.board_size) * Session.CELL_SIZE) + Vector2i(200, 300)
		game._layout_view()
		preview.presentation.visible = false
		preview.presentation.queue_free()
		var candidate := Candidate.new()
		game.add_child(candidate)
		candidate.setup(game)
		candidate.grid_visible = false
		preview.presentation = candidate
		await process_frame
		for child in game.get_children():
			if child is CanvasItem and child != game._board and child != candidate:
				child.visible = false
		await RenderingServer.frame_post_draw
		var target := ProjectSettings.globalize_path(OUTPUT + NAMES[index] + ".png")
		var result := view.get_texture().get_image().save_png(target)
		if result != OK:
			push_error("Could not save %s: %s" % [target, result])
			quit(1)
			return
		candidate.grid_visible = true
		candidate.queue_redraw()
		await RenderingServer.frame_post_draw
		target = ProjectSettings.globalize_path(OUTPUT + NAMES[index] + "-grid.png")
		result = view.get_texture().get_image().save_png(target)
		if result != OK:
			push_error("Could not save %s: %s" % [target, result])
			quit(1)
			return
	print("PASS: saved five populated diagnostic snake compositions.")
	quit()
