extends SceneTree
## Refine the garment extraction mask only; retained fabric RGBA stays exact.

const INPUT := "res://art/exports/snake-bandana-v14/"
const OUTPUT := "res://art/exports/snake-bandana-v15/"
const PREVIEW := "res://art/previews/round-34-neck-shoulder/"
const SIZE := Vector2i(160, 160)
var failures := PackedStringArray()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	DirAccess.make_dir_recursive_absolute(PREVIEW)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(INPUT + "manifest.json"))
	var cloth_sheet := Image.create_empty(160 * 8, 160 * 4, false, Image.FORMAT_RGBA8)
	var master_sheet := cloth_sheet.duplicate()
	var comparisons := Image.create_empty(160 * 6, 160 * 2, false, Image.FORMAT_RGBA8)
	comparisons.fill(Color("#242224"))
	var selected := [24, 27, 28, 29, 30, 31]
	var records: Array[Dictionary] = []
	for index in manifest["views"].size():
		var entry: Dictionary = manifest["views"][index]
		var original := Image.load_from_file(INPUT + str(entry["image"]))
		var cloth: Image = original.duplicate()
		var head := Image.load_from_file(str(entry["head"]))
		var removed_green := 0
		var gold_before := 0
		for y in SIZE.y:
			for x in SIZE.x:
				var color := cloth.get_pixel(x, y)
				gold_before += int(_gold(color))
				if _skin_hue(color):
					cloth.set_pixel(x, y, Color.TRANSPARENT)
					removed_green += 1
		var component := _largest_component(cloth)
		var removed_isolated := 0
		var retained := 0
		var gold_after := 0
		var changed_retained := 0
		var green_remaining := 0
		for y in SIZE.y:
			for x in SIZE.x:
				var address := y * SIZE.x + x
				var color := cloth.get_pixel(x, y)
				if color.a > 0.0 and component[address] == 0 and not _gold(color):
					cloth.set_pixel(x, y, Color.TRANSPARENT)
					removed_isolated += 1
					continue
				if color.a > 0.0:
					retained += 1
					changed_retained += int(color != original.get_pixel(x, y))
					green_remaining += int(_skin_hue(color))
					gold_after += int(_gold(color))
		if retained < 80 or changed_retained != 0 or green_remaining != 0 or gold_after < gold_before:
			failures.append("Invalid cloth cleanup at %s: retained=%d changed=%d green=%d gold=%d/%d" % [entry["id"], retained, changed_retained, green_remaining, gold_after, gold_before])
		cloth.save_png(OUTPUT + str(entry["image"]))
		var master: Image = head.duplicate()
		master.blend_rect(cloth, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
		master.save_png(OUTPUT + str(entry["master"]))
		var at := Vector2i(index % 8, index / 8) * SIZE
		cloth_sheet.blit_rect(cloth, Rect2i(Vector2i.ZERO, SIZE), at)
		master_sheet.blit_rect(master, Rect2i(Vector2i.ZERO, SIZE), at)
		var column := selected.find(index)
		if column >= 0:
			comparisons.blend_rect(Image.load_from_file(INPUT + str(entry["master"])), Rect2i(Vector2i.ZERO, SIZE), Vector2i(column * 160, 0))
			comparisons.blend_rect(master, Rect2i(Vector2i.ZERO, SIZE), Vector2i(column * 160, 160))
		records.append({"id": entry["id"], "removed_green_hue_pixels": removed_green, "removed_disconnected_pixels": removed_isolated, "retained_pixels": retained, "retained_rgba_changes": changed_retained, "gold_pixels_before": gold_before, "gold_pixels_after": gold_after, "green_remaining": green_remaining})
	manifest["previous"] = INPUT + "manifest.json"
	manifest["extraction_revision"] = "v15 skin-hue exclusion and largest connected garment mask with original gold pixels protected; retained fabric RGBA and shared registration unchanged"
	var file := FileAccess.open(OUTPUT + "manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t") + "\n")
	file.close()
	cloth_sheet.save_png(PREVIEW + "cloth-split-v15.png")
	master_sheet.save_png(PREVIEW + "cloth-masters-v15.png")
	comparisons.resize(comparisons.get_width() * 2, comparisons.get_height() * 2, Image.INTERPOLATE_NEAREST)
	comparisons.save_png(PREVIEW + "cloth-before-after-v15.png")
	file = FileAccess.open(PREVIEW + "cloth-cleanup-v15.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"method": "Only alpha mask extraction: remove green/yellow-green skin hues from 55 to 175 degrees and retain the largest 8-connected garment component plus original gold pixels. Gold motif hues 25 to 55 degrees are protected, including two disconnected single pixels. No retained fabric color or alpha changes.", "frames": records, "failures": Array(failures)}, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s garment extraction cleanup · 32 registered pairs" % ["PASS" if failures.is_empty() else "FAIL"])
	quit(0 if failures.is_empty() else 1)


func _skin_hue(color: Color) -> bool:
	return color.a > 0.0 and color.h > 55.0 / 360.0 and color.h < 175.0 / 360.0


func _gold(color: Color) -> bool:
	return color.a > 0.5 and color.v > 0.5 and color.s > 0.3 and color.h > 25.0 / 360.0 and color.h <= 55.0 / 360.0


func _largest_component(image: Image) -> PackedByteArray:
	var visited := PackedByteArray()
	visited.resize(SIZE.x * SIZE.y)
	var largest := PackedInt32Array()
	for y in SIZE.y:
		for x in SIZE.x:
			var address := y * SIZE.x + x
			if visited[address] or image.get_pixel(x, y).a <= 0.0:
				continue
			var queue: Array[Vector2i] = [Vector2i(x, y)]
			var members := PackedInt32Array()
			visited[address] = 1
			while not queue.is_empty():
				var point: Vector2i = queue.pop_back()
				members.append(point.y * SIZE.x + point.x)
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var near := point + Vector2i(dx, dy)
						if not Rect2i(Vector2i.ZERO, SIZE).has_point(near):
							continue
						var next := near.y * SIZE.x + near.x
						if not visited[next] and image.get_pixelv(near).a > 0.0:
							visited[next] = 1
							queue.append(near)
			if members.size() > largest.size():
				largest = members
	var mask := PackedByteArray()
	mask.resize(SIZE.x * SIZE.y)
	for address in largest:
		mask[address] = 1
	return mask
