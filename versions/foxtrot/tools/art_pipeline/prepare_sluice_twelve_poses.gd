extends SceneTree
## Register ten individually painted views between the approved quarter-turn endpoints.

const PREVIOUS := preload("res://archive/turn_studies/sluice_six_pose_turns.tscn")
const CEL := Vector2i(144, 152)
const KEYS := 12
const OUTPUT := "res://archive/art/runtime/"
const SOURCE := "res://art/source/"

# Centers of the painted irises in the registered cels. An occluded eye
# keeps its reference point because it has no visible pixels to align.
const EAST_EYES := [
	[Vector2(95,44), Vector2(115,48)], [Vector2(93,47), Vector2(114.55,50.27)],
	[Vector2(91,49), Vector2(114.09,52.55)], [Vector2(87,50), Vector2(112.91,55.55)],
	[Vector2(82,52), Vector2(112,55)], [Vector2(77,53), Vector2(107,56)],
	[Vector2(70,54), Vector2(100,55)], [Vector2(64,54), Vector2(95,54)],
	[Vector2(57,54), Vector2(87,55)], [Vector2(48,54), Vector2(81,56)],
	[Vector2(42,53), Vector2(74,53)], [Vector2(35,54), Vector2(69,53)],
]
const WEST_EYES := [
	[Vector2(63,54), Vector2(97,53)], [Vector2(60,55), Vector2(96,54)],
	[Vector2(57,54), Vector2(90,55)], [Vector2(54,53), Vector2(86,54)],
	[Vector2(51,52), Vector2(81,53)], [Vector2(50.27,56.45), Vector2(76,53)],
	[Vector2(45.73,55.55), Vector2(72,51)], [Vector2(41,54.45), Vector2(64,50)],
	[Vector2(36,53.09), Vector2(57,50)], [Vector2(32.09,52), Vector2(54,49)],
	[Vector2(32.55,52), Vector2(52,46)], [Vector2(33,52), Vector2(55,48)],
]

func _initialize() -> void:
	bake.call_deferred()

func bake() -> void:
	var stage = PREVIOUS.instantiate()
	root.add_child(stage)
	stage.set_process(false)
	var east := _register(stage.east_head, "east", false)
	var west := _register(stage.head, "west", true)
	stage.free()
	quit(0 if east and west else 1)

func _register(head: Sprite2D, side: String, west: bool) -> bool:
	var source := Image.load_from_file(SOURCE + "sluice-b-%s-twelve-pose-drawings-v1.png" % side)
	if source == null:
		return false
	var previous: Image = head.turn_sheet.get_image()
	var reference: Image = head.texture.get_image()
	var sheet := Image.create_empty(CEL.x * (KEYS + int(west)), CEL.y, false, Image.FORMAT_RGBA8)
	sheet.blit_rect(previous, Rect2i(Vector2i.ZERO, CEL), Vector2i.ZERO)
	sheet.blit_rect(previous, Rect2i(Vector2i(CEL.x * 5, 0), CEL), Vector2i(CEL.x * (KEYS - 1), 0))
	if west:
		sheet.blit_rect(previous, Rect2i(Vector2i(CEL.x * 6, 0), CEL), Vector2i(CEL.x * KEYS, 0))
	var poses := head._turn_sheet_pins() as Array
	var pins: Array[PackedVector2Array] = [poses[0]]
	for index in range(1, KEYS - 1):
		var ratio := float(index) / (KEYS - 1)
		var guide_index := roundi(ratio * (head._frame_count - 1))
		var guide := reference.get_region(Rect2i(head._frame_origin(guide_index), CEL))
		var painted := _extract(source, index - 1, west)
		if painted.is_empty() or painted.get_used_rect().size.y < 50:
			printerr("Missing drawing %s %d" % [side, index])
			return false
		var cel := _place(painted, guide)
		sheet.blit_rect(cel, Rect2i(Vector2i.ZERO, CEL), Vector2i(CEL.x * index, 0))
		var phase := ratio * (poses.size() - 1)
		var lower := floori(phase)
		var points: PackedVector2Array = head._interpolate_pins(poses[lower], poses[lower + 1], phase - lower)
		var change := _snout_edge(cel, west) - _snout_edge(guide, west)
		var snout := 7 if west else 3
		points[snout].x += clampf(change, -7.0, 7.0)
		pins.append(points)
	pins.append(poses[-1])
	if sheet.save_png(OUTPUT + "sluice-b-%s-twelve-poses-v1.png" % side) != OK:
		return false
	return _save_landmarks(side, pins)

func _save_landmarks(side: String, pins: Array[PackedVector2Array]) -> bool:
	var eyes := WEST_EYES if side == "west" else EAST_EYES
	var first_eye := 9 if side == "west" else 8
	var file := FileAccess.open(OUTPUT + "sluice-b-%s-twelve-poses-v2.landmarks.tres" % side, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string("[gd_resource type=\"Resource\" script_class=\"SluiceYawLandmarks\" load_steps=2 format=3]\n\n")
	file.store_string("[ext_resource type=\"Script\" path=\"res://archive/turn_studies/sluice_yaw_landmarks.gd\" id=\"1\"]\n\n[resource]\nscript = ExtResource(\"1\")\nposes = Array[PackedVector2Array]([\n")
	for index in range(pins.size()):
		var points := pins[index].duplicate()
		points[first_eye] = eyes[index][0]
		points[first_eye + 1] = eyes[index][1]
		var coordinates := PackedStringArray()
		for point in points:
			coordinates.append("%.2f, %.2f" % [point.x, point.y])
		file.store_line("PackedVector2Array(%s)," % ", ".join(coordinates))
	file.store_line("])")
	return true

func _extract(source: Image, index: int, transparent: bool) -> Image:
	var column := index % 5
	var row := index / 5
	var size := Vector2i(source.get_width() / 5, source.get_height() / 2)
	var art := source.get_region(Rect2i(Vector2i(column, row) * size, size))
	art.convert(Image.FORMAT_RGBA8)
	var backdrop := art.get_pixel(3, 3)
	for y in range(size.y):
		for x in range(size.x):
			var pixel := art.get_pixel(x, y)
			var delta := Vector3(pixel.r - backdrop.r, pixel.g - backdrop.g, pixel.b - backdrop.b)
			if (pixel.a < 0.78 if transparent else delta.length() < 0.09):
				art.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
			else:
				pixel.a = 1.0
				art.set_pixel(x, y, pixel)
	return art.get_region(art.get_used_rect())

func _place(painted: Image, guide: Image) -> Image:
	var guide_bounds := guide.get_used_rect()
	var scale := float(guide_bounds.size.y) / painted.get_height()
	var size := Vector2i(painted.get_size() * scale)
	painted.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	var x := roundi(_crown(guide) - _crown(painted))
	var cel := Image.create_empty(CEL.x, CEL.y, false, Image.FORMAT_RGBA8)
	cel.blit_rect(painted, Rect2i(Vector2i.ZERO, size), Vector2i(x, guide_bounds.position.y))
	_match_olive(cel, guide)
	return cel

func _crown(image: Image) -> float:
	var rect := image.get_used_rect()
	var total := 0.0
	var count := 0
	for y in range(rect.position.y + 3, rect.position.y + 10):
		for x in range(rect.position.x, rect.end.x):
			if image.get_pixel(x, y).a > 0.5:
				total += x
				count += 1
	return total / maxf(count, 1)

func _snout_edge(image: Image, west: bool) -> float:
	var edge := 144.0 if west else 0.0
	for y in range(46, 70):
		for x in range(144):
			var pixel := image.get_pixel(x, y)
			if pixel.a < 0.5 or pixel.r < 0.5 or pixel.g <= pixel.r * 0.79 or pixel.b <= pixel.g * 0.58:
				continue
			edge = minf(edge, x) if west else maxf(edge, x)
	return edge

func _match_olive(cel: Image, guide: Image) -> void:
	var lift := _olive_mean(guide) - _olive_mean(cel)
	var bounds := cel.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var pixel := cel.get_pixel(x, y)
			if pixel.a < 0.5:
				continue
			var mix_amount := smoothstep(0.0, 0.045, pixel.g - pixel.r) * smoothstep(0.16, 0.28, pixel.g)
			cel.set_pixel(x, y, pixel + Color(lift.x, lift.y, lift.z, 0.0) * mix_amount)

func _olive_mean(image: Image) -> Vector3:
	var sum := Vector3.ZERO
	var count := 0.0
	for y in range(24, 69):
		for x in range(CEL.x):
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.5 and pixel.g > pixel.r * 1.05 and pixel.g > pixel.b * 1.4 and pixel.g > 0.22:
				sum += Vector3(pixel.r, pixel.g, pixel.b)
				count += 1.0
	return sum / maxf(count, 1.0)
