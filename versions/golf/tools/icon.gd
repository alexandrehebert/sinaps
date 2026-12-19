extends SceneTree
## Regenerate Godot's PNG boot image after editing the vector mark.
func _initialize() -> void:
	var image := Image.new()
	var err := image.load_svg_from_string(FileAccess.get_file_as_string("res://ui/brand/snake.svg"), 0.5)
	if err == OK:
		err = image.save_png("res://ui/brand/splash.png")
	quit(err)
