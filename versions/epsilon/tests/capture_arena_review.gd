extends SceneTree
## Capture the same Godot frame with and without technical overlays.

const Scene := preload("res://presentation/arena_review.tscn")
const Review := preload("res://presentation/arena_review.gd")
const OUTPUT := "res://art/previews/round-14-arena/engine/"
const WALL_EXPORT := Review.ART_ROOT + "walls/"
var scene: Node2D
var failed := false
var output_directory := OUTPUT
var wall_directory := WALL_EXPORT


func _initialize() -> void:
	call_deferred("_run")


func _save_png(image: Image, path: String) -> void:
	if image.save_png(path) != OK:
		failed = true
		push_error("Export impossible · " + path)
	else:
		print("PNG " + path)


func _capture(filename: String, crop := false) -> void:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if crop:
		image = image.get_region(Review.ART_RECT)
	_save_png(image, output_directory + filename)


func _export_walls() -> void:
	DirAccess.make_dir_recursive_absolute(wall_directory)
	for mask in range(16):
		var texture: Texture2D = scene.wall_tiles[mask]
		_save_png(texture.get_image(), wall_directory + "neighbors-%02d.png" % mask)
	for index in Review.WALL_SAMPLE_FILES.size():
		var key: String = Review.WALL_SAMPLES.keys()[index]
		var image: Image = scene.assembled_wall_image(Review.WALL_SAMPLES[key])
		_save_png(image, wall_directory + Review.WALL_SAMPLE_FILES[index] + ".png")


func _capture_refined_walls() -> void:
	scene.set_clean_capture()
	scene._select_review_mode(2)
	await _capture("arena-small-walls-v3.png", true)
	scene.set_grid(true)
	await _capture("arena-small-walls-grid-v3.png", true)
	scene.set_grid(false)
	scene._select_review_mode(1)
	await _capture("wall-kit-v3.png")
	scene.set_grid(true)
	await _capture("wall-kit-grid-v3.png")


func _run() -> void:
	root.size = Review.VIEWPORT_SIZE
	root.content_scale_size = Review.VIEWPORT_SIZE
	var review_scene := Scene
	var version := OS.get_cmdline_user_args()
	if version.has("--v4"):
		output_directory = "res://art/previews/round-17-arena/" + ("audit/" if version.has("--comparison") else "engine-contact/")
		if version.has("--actors"):
			output_directory = "res://art/previews/round-17-arena/actor-pixels/"
		elif version.has("--food-centering"):
			output_directory = "res://art/previews/round-17-arena/food-centering/"
		elif version.has("--finish"):
			output_directory = "res://art/previews/round-17-arena/finish/"
		elif version.has("--reference-pose"):
			output_directory = "res://art/previews/round-17-arena/reference-pose/"
		review_scene = load("res://presentation/arena_review_v4.tscn") as PackedScene
	elif version.has("--v3"):
		output_directory = "res://art/previews/round-16-arena/engine/"
		review_scene = load("res://presentation/arena_review_v3.tscn") as PackedScene
	elif version.has("--v2"):
		output_directory = "res://art/previews/round-15-arena/engine/"
		wall_directory = "res://art/exports/arena-review-v2/walls/"
		review_scene = load("res://presentation/arena_review_v2.tscn") as PackedScene
	if review_scene == null:
		push_error("Review scene not found")
		quit(1)
		return
	var override := OS.get_environment("SINAPS_CAPTURE_DIR")
	if not override.is_empty():
		output_directory = override.trim_suffix("/") + "/"
		wall_directory = output_directory
	if DirAccess.make_dir_recursive_absolute(output_directory) != OK:
		push_error("Could not create capture directory: " + output_directory)
		quit(1)
		return
	scene = review_scene.instantiate()
	root.add_child(scene)
	if not scene.issues.is_empty():
		for issue in scene.issues:
			push_error(issue)
		quit(1)
		return
	if version.has("--v4"):
		if version.has("--food-centering"):
			scene.set_clean_capture()
			await _capture("arena-food-centered-v1.png", true)
			scene.set_grid(true)
			await _capture("arena-food-centers-v1.png", true)
		elif version.has("--finish"):
			scene.set_clean_capture()
			await _capture("arena-finish-v5.png", true)
			scene.set_grid(true)
			await _capture("arena-finish-grid-v5.png", true)
			scene.set_grid(false)
			scene.set_shadows(false)
			await _capture("arena-finish-without-shadows-v5.png", true)
		elif version.has("--reference-pose"):
			scene.set_clean_capture()
			scene._select_review_mode(3)
			await _capture("godot-pose-v10.png", true)
			scene.set_grid(true)
			await _capture("godot-pose-grid-v10.png", true)
			scene.set_grid(false)
			scene.set_shadows(false)
			await _capture("godot-pose-no-shadows-v10.png", true)
		elif version.has("--actors"):
			scene.set_clean_capture()
			scene._select_review_mode(2)
			scene.set_actor_pixel_style(false)
			await _capture("actors-before-v1.png", true)
			scene.set_actor_pixel_style(true)
			await _capture("actors-pixel-v2.png", true)
		elif version.has("--comparison"):
			scene.set_clean_capture()
			await _capture("godot-current-v1.png", true)
			scene.set_grid(true)
			await _capture("godot-current-grid-v1.png", true)
		else:
			await _capture_refined_walls()
		quit(1 if failed else 0)
		return
	if not version.has("--v3"):
		_export_walls()
	await _capture("arena-review-v1.png")
	scene.set_clean_capture()
	await _capture("arena-clean-v1.png", true)
	scene.set_grid(true)
	await _capture("arena-grid-v1.png", true)
	scene.set_grid(false)
	scene.set_shadows(false)
	await _capture("arena-without-shadows-v1.png", true)
	scene.set_shadows(true)
	for direction in ["n", "s", "w"]:
		scene.set_direction(direction)
		await _capture("arena-shadow-%s-v1.png" % direction, true)
	scene.set_direction("e")
	scene.set_wall_gallery(true)
	await _capture("wall-kit-v1.png")
	scene.set_grid(true)
	await _capture("wall-kit-grid-v1.png")
	quit(1 if failed else 0)
