extends RefCounted
## Save the rendered fixture frame when the verification runner requests evidence.


static func save(image: Image, label: String) -> void:
	var directory := OS.get_environment("FOXTROT_VERIFY_FRAMES")
	if directory.is_empty() or image == null or image.is_empty():
		return
	var path := directory.path_join(label.to_snake_case() + ".png")
	var result := image.save_png(path)
	if result != OK:
		push_warning("Could not save verification frame %s: %s" % [path, error_string(result)])
