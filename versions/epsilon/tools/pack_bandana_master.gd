extends SceneTree
## Extract garment paint from assembled poses, then register whole pose canvases.

const SOURCE := "res://art/source/round-33-bandana-master/assembled-32-v14.png"
const HEADS := "res://art/exports/snake-rig-v7/"
const OUTPUT := "res://art/exports/snake-bandana-v14/"
const PREVIEW := "res://art/previews/round-33-bandana-master/"
const SIZE := Vector2i(160, 160)
var failures := PackedStringArray()


func _initialize() -> void:
	var generated := Image.load_from_file(SOURCE)
	var heads: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEADS + "manifest.json"))
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	DirAccess.make_dir_recursive_absolute(PREVIEW)
	var sheet := Image.create_empty(SIZE.x * 8, SIZE.y * 4, false, Image.FORMAT_RGBA8)
	var cloth_sheet := sheet.duplicate()
	var views: Array[Dictionary] = []
	var reports: Array[Dictionary] = []
	for index in heads["views"].size():
		var entry: Dictionary = heads["views"][index]
		var head := Image.load_from_file(HEADS + str(entry["closed"]))
		var cell := _cell(generated, index)
		var source_bounds := _green_bounds(cell)
		var target_bounds := _green_bounds(head)
		var fit := Vector2(target_bounds.size) / Vector2(source_bounds.size)
		var source_anchor := Vector2(source_bounds.position)
		var target_anchor := Vector2(target_bounds.position)
		var atlas_anchor := Vector2(entry["anchor"][0], entry["anchor"][1])
		var angle: float = entry["angle"]
		var socket := (Vector2(entry["socket"][0], entry["socket"][1]) - atlas_anchor).rotated(-angle)
		var selected := _cloth_mask(cell, source_anchor, target_anchor, fit, atlas_anchor, angle, socket.x + 8.0)
		var cloth := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
		var pixels := 0
		for y in SIZE.y:
			for x in SIZE.x:
				var at := Vector2(x, y) + Vector2.ONE * 0.5
				var source := Vector2i(((at - target_anchor) / fit + source_anchor).floor())
				if not Rect2i(Vector2i.ZERO, cell.get_size()).has_point(source):
					continue
				if selected[source.y * cell.get_width() + source.x] == 0:
					continue
				var paint := cell.get_pixelv(source)
				cloth.set_pixel(x, y, paint)
				pixels += int(paint.a > 0.5)
		var id: String = entry["id"]
		if pixels < 30:
			failures.append("Too little extracted cloth: " + id)
		var filename := "cloth-" + id + ".png"
		cloth.save_png(OUTPUT + filename)
		# The canonical registered master preserves the existing bare head.
		# Green neck from the generation is a fit reference, never a frozen strip.
		var master := head.duplicate()
		master.blend_rect(cloth, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
		master.save_png(OUTPUT + "master-" + id + ".png")
		var panel := Vector2i(index % 8, index / 8) * SIZE
		sheet.blit_rect(master, Rect2i(Vector2i.ZERO, SIZE), panel)
		cloth_sheet.blit_rect(cloth, Rect2i(Vector2i.ZERO, SIZE), panel)
		views.append({"id": id, "angle": angle, "image": filename, "anchor": entry["anchor"], "master": "master-" + id + ".png", "head": HEADS + str(entry["closed"])})
		reports.append({"id": id, "source_green_bounds": [source_bounds.position.x, source_bounds.position.y, source_bounds.size.x, source_bounds.size.y], "target_green_bounds": [target_bounds.position.x, target_bounds.position.y, target_bounds.size.x, target_bounds.size.y], "registration_scale": [fit.x, fit.y], "opaque_cloth_pixels": pixels})
	sheet.save_png(PREVIEW + "registered-masters-v14.png")
	cloth_sheet.save_png(PREVIEW + "split-cloth-v14.png")
	var file := FileAccess.open(OUTPUT + "manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"views": views, "canvas": [160, 160], "source": SOURCE, "registration": "Each assembled source head registers to the original head canvas; extracted cloth retains its pose relationship. Original head pixels remain unchanged."}, "\t") + "\n")
	file.close()
	file = FileAccess.open(PREVIEW + "export-checks-v14.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"frames": reports, "failures": Array(failures)}, "\t") + "\n")
	for failure in failures:
		push_error(failure)
	print("%s assembled master export · %d registered head/cloth pairs" % ["PASS" if failures.is_empty() else "FAIL", views.size()])
	quit(0 if failures.is_empty() else 1)


func _cell(sheet: Image, index: int) -> Image:
	var start := Vector2i(index % 8 * sheet.get_width() / 8, index / 8 * sheet.get_height() / 4)
	var end := Vector2i((index % 8 + 1) * sheet.get_width() / 8, (index / 8 + 1) * sheet.get_height() / 4)
	return sheet.get_region(Rect2i(start, end - start))


func _green(color: Color) -> bool:
	return color.a > 0.4 and color.g > color.r * 0.92 and color.g > color.b * 1.18 and color.g > 0.1


func _green_bounds(image: Image) -> Rect2i:
	# The red wrap separates the large green skull from the short green neck.
	# Choose its largest connected component, excluding amber eyes and cloth.
	var size := image.get_size()
	var visited := PackedByteArray()
	visited.resize(size.x * size.y)
	var largest := 0
	var best := image.get_used_rect()
	for y in size.y:
		for x in size.x:
			var at := Vector2i(x, y)
			var address := y * size.x + x
			if visited[address] or not _green(image.get_pixelv(at)):
				continue
			var queue: Array[Vector2i] = [at]
			visited[address] = 1
			var low := at
			var high := at
			var count := 0
			while not queue.is_empty():
				var point: Vector2i = queue.pop_back()
				count += 1
				low = low.min(point)
				high = high.max(point)
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var neighbor := point + Vector2i(dx, dy)
						if not Rect2i(Vector2i.ZERO, size).has_point(neighbor):
							continue
						var next := neighbor.y * size.x + neighbor.x
						if visited[next] or not _green(image.get_pixelv(neighbor)):
							continue
						visited[next] = 1
						queue.append(neighbor)
			if count > largest:
				largest = count
				best = Rect2i(low, high - low + Vector2i.ONE)
	return best


func _cloth_mask(image: Image, source_anchor: Vector2, target_anchor: Vector2, fit: Vector2, head_anchor: Vector2, angle: float, forward_limit: float) -> PackedByteArray:
	var size := image.get_size()
	var seeds := PackedByteArray()
	seeds.resize(size.x * size.y)
	var result := seeds.duplicate()
	for y in size.y:
		for x in size.x:
			var at := target_anchor + (Vector2(x, y) + Vector2.ONE * 0.5 - source_anchor) * fit
			var local := (at - head_anchor).rotated(-angle)
			var color := image.get_pixel(x, y)
			var coral := color.r - color.g > (color.g - color.b) * 1.4 + 0.03
			if local.x <= forward_limit and color.a > 0.02 and color.r > color.g * 1.25 and coral:
				seeds[y * size.x + x] = 1
	# Include the dark edge, shaded folds and gold embroidery near the red
	# seed, without carrying generated green anatomy into the cloth export.
	var margin := ceili(1.8 / minf(fit.x, fit.y))
	for y in size.y:
		for x in size.x:
			var color := image.get_pixel(x, y)
			if color.a < 0.02 or _green(color):
				continue
			for dy in range(-margin, margin + 1):
				for dx in range(-margin, margin + 1):
					var near := Vector2i(x + dx, y + dy)
					if Rect2i(Vector2i.ZERO, size).has_point(near) and seeds[near.y * size.x + near.x]:
						result[y * size.x + x] = 1
						break
				if result[y * size.x + x]:
					break
	return result
