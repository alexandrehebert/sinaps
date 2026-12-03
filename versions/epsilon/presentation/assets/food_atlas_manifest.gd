extends RefCounted

const TextureLoader := preload("res://presentation/assets/texture_loader.gd")


static func read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func has_text(value: Variant) -> bool:
	return value is String and not value.is_empty()


static func load_atlas(path: String, biome_id: String, foods: Array, original: bool, issues: PackedStringArray) -> Dictionary:
	var parsed: Variant = read_json(path)
	if not parsed is Dictionary or not has_text(parsed.get("image")) or not parsed.get("frames") is Dictionary:
		issues.append("Unreadable food manifest: " + path)
		return {}
	if parsed.get("biome_id", biome_id) != biome_id:
		issues.append("Atlas biome mismatch: " + path)
		return {}
	var texture := TextureLoader.read_texture(path.get_base_dir().path_join(parsed["image"]))
	if texture == null:
		issues.append("Unreadable food atlas: " + path)
		return {}
	var size := Vector2i(texture.get_size())
	var atlas_frames: Dictionary = parsed["frames"]
	var frames := {}
	for food: Dictionary in foods:
		var id: String = food["id"]
		var frame_name: String = id if original else food["static_export"]["frame"]
		var frame: Variant = atlas_frames.get(frame_name)
		if not _valid_frame(frame, size):
			issues.append("Invalid food frame: %s · %s" % [path, frame_name])
			continue
		frames[id] = frame
	if frames.size() != foods.size():
		return {}
	return {"texture": texture, "frames": frames, "path": path, "image_size": size}


static func _valid_frame(frame: Variant, atlas_size: Vector2i) -> bool:
	if not frame is Dictionary:
		return false
	var rect: Variant = frame.get("rect")
	var anchor: Variant = frame.get("anchor")
	if not _numeric_array(rect, 4) or not _numeric_array(anchor, 2):
		return false
	for value: Variant in rect:
		if float(value) != floorf(float(value)):
			return false
	var bounds := Rect2i(int(rect[0]), int(rect[1]), int(rect[2]), int(rect[3]))
	return bounds.has_area() and Rect2i(Vector2i.ZERO, atlas_size).encloses(bounds) \
		and Rect2(Vector2.ZERO, Vector2(bounds.size)).has_point(Vector2(anchor[0], anchor[1]))


static func _numeric_array(values: Variant, count: int) -> bool:
	if not values is Array or values.size() != count:
		return false
	for value: Variant in values:
		if (not value is int and not value is float) or not is_finite(float(value)):
			return false
	return true
