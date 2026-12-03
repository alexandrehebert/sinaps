extends SceneTree
## Rebuild or verify separate review shadows from approved forest raster recipe.
const Raster := preload("res://presentation/arena/arena_raster.gd")


func _image(path: String) -> Image:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	return image


func _initialize() -> void:
	var export := OS.get_cmdline_user_args().has("--export-shadows")
	var catalogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/design/food-catalogue.json"))
	var count := 0
	for biome: Dictionary in catalogue["biomes"]:
		var directory := "res://art/exports/food-production-v1/" + str(biome["id"]) + "/"
		var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory + "food-atlas.json"))
		for id: String in manifest["frames"]:
			var frame: Dictionary = manifest["frames"][id]
			var source := _image(directory + str(frame["image"]))
			var b: Array = frame["body_rect"]
			var image := Raster.shadow_texture(Raster.food_ground_shadow(source, Rect2(b[0], b[1], b[2], b[3]))).get_image()
			var path := directory + id + "-shadow.png"
			if export:
				if image.save_png(path) != OK:
					push_error("Cannot export: " + path)
					quit(1)
					return
				frame["shadow_image"] = id + "-shadow.png"
				frame["shadow_offset"] = [-6, -6]
			else:
				var stored := _image(path)
				if stored == null or stored.get_data() != image.get_data():
					push_error("Shadow differs from approved recipe: " + id)
					quit(1)
					return
			count += 1
		if export:
			manifest["shadow_recipe"] = "presentation/arena/arena_raster.gd: food_ground_shadow + shadow_texture"
			manifest["shadow_palette_status"] = "forest_reference_plum_pending_each_biome_light_review"
			var file := FileAccess.open(directory + "food-atlas.json", FileAccess.WRITE)
			file.store_string(JSON.stringify(manifest, "  ", true) + "\n")
	print("PASS · %d separate food shadows %s with approved five-step plum / 3 px lattice recipe" % [count, "exported" if export else "verified byte for byte"])
	quit(0)
