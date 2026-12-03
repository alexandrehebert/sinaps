extends SceneTree
## Compare identical native poses before/after, each enlarged with nearest sampling.

const DEST := "res://art/previews/round-37-belly-jaw/"
const TILE := Vector2i(128, 128)

func _initialize() -> void:
	var after := OS.get_environment("SINAPS_BELLY_CAPTURE_REVISION")
	if after.is_empty():
		after = "v18"
	for layer in ["bare", "dressed"]:
		var before := Image.load_from_file(DEST + layer + "-before-v18.png")
		var current := Image.load_from_file(DEST + layer + "-" + after + ".png")
		if before == null or current == null:
			push_error("Missing before/after native sheets")
			quit(1)
			return
		var image := Image.create_empty(TILE.x * 5, TILE.y * 2, false, Image.FORMAT_RGBA8)
		var selected := [54, 56, 58, 60, 62]
		for column in selected.size():
			var index: int = selected[column]
			var rect := Rect2i(Vector2i(index % 8, index / 8) * TILE, TILE)
			image.blit_rect(before, rect, Vector2i(column, 0) * TILE)
			image.blit_rect(current, rect, Vector2i(column, 1) * TILE)
		image.resize(image.get_width() * 3, image.get_height() * 3, Image.INTERPOLATE_NEAREST)
		var result := image.save_png(DEST + "before-after-" + layer + "-" + after + ".png")
		if result != OK:
			push_error("Could not save comparison")
			quit(1)
			return
	print("PASS belly/jaw before/after · five identical right/up poses, bare and dressed")
	quit()
