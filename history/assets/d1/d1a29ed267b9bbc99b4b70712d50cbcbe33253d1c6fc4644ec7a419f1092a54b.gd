extends SceneTree

const FoodLibrary = preload("res://presentation/food_library.gd")
const AtlasManifest := preload("res://presentation/assets/food_atlas_manifest.gd")
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _run() -> void:
	var library := FoodLibrary.new()
	_check(library.biomes.size() == 9, "Expected nine biomes")
	var seen := {}
	for index in library.biomes.size():
		var biome: Dictionary = library.biomes[index]
		var foods: Array = biome["foods"]
		_check(foods.size() == 8, "Expected eight foods: " + str(biome["id"]))
		for original in [false, true]:
			var assets: Dictionary = library.load_biome_by_id(biome["id"], original)
			_check(assets == library.load_biome(index, original), "Legacy lookup returns the same assets: " + str(biome["id"]))
			_check(not assets.is_empty(), "Loading atlas: " + str(biome["id"]))
			if assets.is_empty():
				continue
			_check(assets["image_size"] == Vector2i(192, 96), "Atlas dimensions")
			var image: Image = assets["texture"].get_image()
			for food in foods:
				var key: String = food["id"]
				_check(assets["frames"].has(key), "Missing frame: " + key)
				var frame: Dictionary = assets["frames"].get(key, {})
				if frame.is_empty():
					continue
				var anchor: Array = frame["anchor"]
				_check(anchor.size() == 2 and float(anchor[0]) == 24.0 and float(anchor[1]) == 24.0, "Anchor: " + key)
				var rect: Array = frame["rect"]
				var occupied := 0
				for y in 48:
					for x in 48:
						if image.get_pixel(int(rect[0]) + x, int(rect[1]) + y).a > 0:
							occupied += 1
							_check(x >= 10 and x < 38 and y >= 10 and y < 38, "Envelope: " + key)
				_check(occupied > 0, "Empty painting: " + key)
				_check(food["effect_id"] == "standard_growth", "Unexpected effect")
				if not original:
					_check(not seen.has(key), "Duplicate ID: " + key)
					seen[key] = true
	_check(seen.size() == 72, "Expected 72 current paintings")
	_check(library.load_biome_by_id("unknown-biome").is_empty(), "Unknown biome returns no assets")
	var clearing := library.load_biome_by_id("clearing")
	clearing["frames"].clear()
	_check(not library.load_biome_by_id("clearing")["frames"].is_empty(), "Caller changes do not affect the cache")
	var malformed_issues := PackedStringArray()
	var malformed := AtlasManifest.load_atlas(
		"res://art/exports/clearing-food-v1/clearing-food-atlas.json", "clearing",
		[{"id": "cricket_gold", "static_export": {"frame": "absent-frame"}}], false, malformed_issues)
	_check(malformed.is_empty() and malformed_issues.size() == 1, "Atlas rejected when a referenced frame is missing")
	# Exercise every biome through both live scenes, including the original switch.
	var lab: Node = load("res://presentation/sprite_lab.tscn").instantiate()
	root.add_child(lab)
	for index in library.biomes.size():
		for original in [false, true]:
			lab.original_food = original
			lab._select_biome(index)
			_check(not lab._food_assets.is_empty(), "Sprite lab atlas")
			_check(lab._biome_picker.selected == index, "Sprite lab biome picker")
			await process_frame
	_check(lab.issues.is_empty() and lab.food_library.issues.is_empty(), "Charlie sprite lab errors")
	lab.queue_free()
	await process_frame
	var gallery: Node = load("res://presentation/food_lab.tscn").instantiate()
	root.add_child(gallery)
	for index in library.biomes.size():
		gallery.select_biome(index)
		_check(gallery._biome_picker.selected == index, "Gallery biome picker")
		await process_frame
	_check(gallery.library.issues.is_empty(), "Gallery errors")
	_check(library.issues.is_empty(), "Library errors")
	if failures.is_empty():
		print("PASS · 9 biomes, 72 current and original foods, alpha, anchors, atlases and two scenes")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
