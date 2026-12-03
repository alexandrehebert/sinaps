extends SceneTree
## Matched native crops; top row is v14, bottom row is the corrected v15 join.

const OUTPUT := "res://art/previews/round-34-neck-shoulder/"


func _initialize() -> void:
	var before := Image.load_from_file(OUTPUT + "diagnosis-bare-v14.png")
	var after := Image.load_from_file(OUTPUT + "diagnosis-bare-final-v15.png")
	for side in ["right", "left"]:
		var indices := [27, 28, 29, 30, 31] if side == "right" else [16, 17, 18, 19, 20]
		var result := Image.create_empty(128 * indices.size(), 256, false, Image.FORMAT_RGBA8)
		result.fill(Color("#28262a"))
		for column in indices.size():
			var index: int = indices[column]
			var crop := Rect2i(Vector2i(index % 8, index / 8) * 128, Vector2i(128, 128))
			result.blend_rect(before, crop, Vector2i(column * 128, 0))
			result.blend_rect(after, crop, Vector2i(column * 128, 128))
		result.resize(result.get_width() * 2, result.get_height() * 2, Image.INTERPOLATE_NEAREST)
		if result.save_png(OUTPUT + side + "-shoulder-before-after-v15.png") != OK:
			quit(1)
			return
	print("PASS matched native shoulder comparisons · before above / corrected below, both sides")
	quit()
