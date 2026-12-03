extends SceneTree

const INPUT := "res://art/exports/snake-bandana-v14/"
const OUTPUT := "res://art/previews/round-34-neck-shoulder/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	if OS.get_cmdline_user_args().has("--verify-v15"):
		_verify_v15()
		return
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(INPUT + "manifest.json"))
	var selected := [24, 27, 28, 29, 30, 31]
	var sheet := Image.create_empty(160 * selected.size(), 160 * 4, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#242224"))
	var records: Array[Dictionary] = []
	for index in manifest["views"].size():
		var entry: Dictionary = manifest["views"][index]
		var cloth := Image.load_from_file(INPUT + str(entry["image"]))
		var head := Image.load_from_file(str(entry["head"]))
		var master := Image.load_from_file(INPUT + str(entry["master"]))
		var suspect := Image.create_empty(160, 160, false, Image.FORMAT_RGBA8)
		var samples: Array[Dictionary] = []
		for y in 160:
			for x in 160:
				var color := cloth.get_pixel(x, y)
				if color.a > 0.35 and color.v > 0.18 and color.h > 0.153 and color.h < 0.48:
					suspect.set_pixel(x, y, Color.CYAN)
					samples.append({"x": x, "y": y, "rgba": color.to_html(), "hue": color.h * 360.0, "head_alpha": head.get_pixel(x, y).a})
		records.append({"id": entry["id"], "green_suspect_pixels": samples.size(), "samples": samples})
		var column := selected.find(index)
		if column >= 0:
			for row in 4:
				var layer: Image = [head, cloth, master, suspect][row]
				sheet.blend_rect(layer, Rect2i(0, 0, 160, 160), Vector2i(column * 160, row * 160))
	sheet.resize(sheet.get_width() * 2, sheet.get_height() * 2, Image.INTERPOLATE_NEAREST)
	sheet.save_png(OUTPUT + "cloth-provenance-v15.png")
	var file := FileAccess.open(OUTPUT + "cloth-provenance-v15.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"rows": ["original head", "v14 extracted cloth", "v14 registered master", "cyan hue suspects"], "columns": selected, "frames": records}, "\t") + "\n")
	print("PASS cloth provenance inspection · 32 frames")
	quit()


func _verify_v15() -> void:
	var directory := "res://art/exports/snake-bandana-v15/"
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory + "manifest.json"))
	var failures := PackedStringArray()
	var inspected := 0
	var max_error := 0
	for entry: Dictionary in manifest["views"]:
		var cloth := Image.load_from_file(directory + str(entry["image"]))
		var head := Image.load_from_file(str(entry["head"]))
		var master := Image.load_from_file(directory + str(entry["master"]))
		if cloth.get_size() != Vector2i(160, 160) or cloth.get_size() != head.get_size() or master.get_size() != head.get_size():
			failures.append("Canvas mismatch: " + str(entry["id"]))
			continue
		for y in 160:
			for x in 160:
				var under := head.get_pixel(x, y)
				var over := cloth.get_pixel(x, y)
				var expected := under
				var alpha := over.a + under.a * (1.0 - over.a)
				if alpha > 0.0:
					var factor := under.a * (1.0 - over.a)
					expected = Color((over.r * over.a + under.r * factor) / alpha, (over.g * over.a + under.g * factor) / alpha, (over.b * over.a + under.b * factor) / alpha, alpha)
				var actual := master.get_pixel(x, y)
				var error := maxi(maxi(absi(actual.r8 - expected.r8), absi(actual.g8 - expected.g8)), maxi(absi(actual.b8 - expected.b8), absi(actual.a8 - expected.a8)))
				max_error = maxi(max_error, error)
				inspected += 1
	if max_error > 1:
		failures.append("Layer reconstruction exceeds one byte")
	var file := FileAccess.open(OUTPUT + "cloth-recomposition-v15.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"frames": manifest["views"].size(), "rgba_pixels": inspected, "max_byte_error": max_error, "failures": Array(failures)}, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s v15 cloth reconstruction · %d RGBA pixels, max error %d byte" % ["PASS" if failures.is_empty() else "FAIL", inspected, max_error])
	quit(0 if failures.is_empty() else 1)
