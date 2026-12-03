extends SceneTree

const FPS := 30
const FRAME_COUNT := 360
const NATIVE := Vector2i(480, 300)
const CARD := Vector2i(96, 83)
const FIRST_BITE := [17, 23, 25, 30]
const BITE_CROP := Rect2i(204, 147, 122, 79)
const REVIEW := "res://art/review/"
var game: Node
var revision: String


func _initialize() -> void:
	call_deferred("record")


func record() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not DirAccess.dir_exists_absolute(args[0]) \
			or not args[1].begins_with("v") or not args[1].substr(1).is_valid_int():
		printerr("Pass an existing frames directory and a revision such as v2 after --.")
		quit(1)
		return
	revision = args[1]
	var scene := load("res://archive/moonwell/moonwell_painted.tscn") as PackedScene
	game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.restart(true)
	var sheet := Image.create(CARD.x * 4, CARD.y * 2, false, Image.FORMAT_RGBA8)
	var bite_sheet := Image.create(BITE_CROP.size.x * FIRST_BITE.size(), BITE_CROP.size.y,
		false, Image.FORMAT_RGBA8)
	var best := PackedFloat32Array()
	best.resize(8)
	best.fill(INF)
	var comparison_frame := 72
	for frame in range(FRAME_COUNT):
		if frame > 0:
			game.step(1.0 / FPS)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.get_size() != NATIVE:
			printerr("Expected a 480 × 300 render. Launch with --resolution 480x300.")
			quit(1)
			return
		if image.save_png(args[0].path_join("%04d.png" % frame)) != OK:
			printerr("Could not save replay frame ", frame)
			quit(1)
			return
		if frame >= 30 and game.bite_amount < 0.05:
			add_direction(image, sheet, best)
		if frame in FIRST_BITE:
			image.convert(Image.FORMAT_RGBA8)
			bite_sheet.blit_rect(image, BITE_CROP,
				Vector2i(BITE_CROP.size.x * FIRST_BITE.find(frame), 0))
		if frame == 25:
			var report: Dictionary = game.snake_renderer.pose_report()
			var mouth: Vector2 = report["mouth_position"]
			var fruit: Vector2 = game.bite_target
			if game.bite_amount < 0.95 or mouth.distance_to(fruit - Vector2(0, 2)) > 2.0:
				printerr("Recorded plunge missed the first fruit: ", mouth, " vs ", fruit)
				quit(1)
				return
			if not save_review(image, "moonwell-plunge"):
				return
			print("PASS: painted muzzle lands on the first fruit in the native recording.")
		if frame == 178 and not save_review(image, "moonwell-gameplay"):
			return
		if frame == comparison_frame:
			if not save_review(image, "moonwell-dressed"):
				return
			game.toggle_bandana()
			await process_frame
			await RenderingServer.frame_post_draw
			var bare := root.get_texture().get_image()
			if not check_cloth_toggle(image, bare) or not save_review(bare, "moonwell-bare"):
				return
			if revision != "v1" and not compare_bandana(image, bare):
				return
			game.toggle_bandana()
	for error in best:
		if error > deg_to_rad(8.0):
			printerr("A native direction is missing from the replay.")
			quit(1)
			return
	if not save_review(sheet, "charlie-runtime-directions"):
		return
	if not save_review(bite_sheet, "charlie-plunge"):
		return
	print("PASS: recorded ", FRAME_COUNT, " native frames at ", FPS, " fps.")
	quit()


func add_direction(image: Image, sheet: Image, best: PackedFloat32Array) -> void:
	var heading: Vector2 = game.visual_heading
	var angle := fposmod(heading.angle(), TAU)
	var index := posmod(roundi(angle / (TAU / 8.0)), 8)
	var error := absf(angle_difference(angle, float(index) * TAU / 8.0))
	var head := Vector2i(game.visual_head)
	var crop := Rect2i(head - Vector2i(CARD.x / 2, 49), CARD)
	if error >= best[index] or not Rect2i(Vector2i.ZERO, NATIVE).encloses(crop):
		return
	best[index] = error
	image.convert(Image.FORMAT_RGBA8)
	var column := index % 4
	var row := 0 if index < 4 else 1
	sheet.blit_rect(image, crop, CARD * Vector2i(column, row))


func check_cloth_toggle(dressed: Image, bare: Image) -> bool:
	dressed.convert(Image.FORMAT_RGBA8)
	bare.convert(Image.FORMAT_RGBA8)
	var changes := 0
	var head: Vector2 = game.visual_head
	for y in range(NATIVE.y):
		for x in range(NATIVE.x):
			if dressed.get_pixel(x, y) == bare.get_pixel(x, y):
				continue
			changes += 1
			if Vector2(x, y).distance_to(head) > 42.0:
				printerr("Bandana toggle changed a pixel outside the neck area.")
				quit(1)
				return false
	if changes < 20:
		printerr("Bandana toggle made no meaningful visible change.")
		quit(1)
		return false
	print("PASS: bandana toggle changes ", changes, " pixels, all local to Charlie’s neck.")
	return true


func compare_bandana(dressed: Image, bare: Image) -> bool:
	var prior := Image.load_from_file(ProjectSettings.globalize_path(REVIEW + "moonwell-dressed-v1.png"))
	if prior == null or prior.get_size() != NATIVE * 2:
		printerr("Missing the initial dressed frame for this comparison.")
		quit(1)
		return false
	prior.resize(NATIVE.x, NATIVE.y, Image.INTERPOLATE_NEAREST)
	prior.convert(Image.FORMAT_RGBA8)
	var head := Vector2i(game.visual_head)
	var card := Vector2i(60, 54)
	var crop := Rect2i(head - Vector2i(30, 21), card)
	var strip := Image.create(card.x * 3 + 4, card.y, false, Image.FORMAT_RGBA8)
	strip.fill(Color("101d29"))
	strip.blit_rect(prior, crop, Vector2i.ZERO)
	strip.blit_rect(dressed, crop, Vector2i(card.x + 2, 0))
	strip.blit_rect(bare, crop, Vector2i(card.x * 2 + 4, 0))
	return save_review(strip, "bandana-fit")


func save_review(native: Image, name: String) -> bool:
	var enlarged := native.duplicate() as Image
	enlarged.resize(native.get_width() * 2, native.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var filename := "%s-%s.png" % [name, revision]
	if enlarged.save_png(ProjectSettings.globalize_path(REVIEW + filename)) != OK:
		printerr("Could not save review still ", filename)
		quit(1)
		return false
	return true
