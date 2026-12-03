extends SceneTree
## Compare the six live Movie Maker key poses and check for intervening renders.

const Review = preload("res://exact_pose_review.gd")
const REFERENCE := "res://art/review/sluice-b-exact-poses-v2"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not DirAccess.dir_exists_absolute(args[0]):
		fail("Pass the absolute directory of Movie Maker PNGs from the default launch.")
		return
	if ProjectSettings.get_setting("application/run/main_scene") != "res://exact_pose_review.tscn":
		fail("The exact turn must be the default scene.")
		return
	var names := PackedStringArray()
	for name in DirAccess.get_files_at(args[0]):
		if name.get_extension().to_lower() == "png":
			names.append(name)
	var expected_count := Review.POSE_COUNT * Review.FRAMES_PER_POSE
	if names.size() != expected_count:
		fail("Expected %d PNGs, got %d." % [expected_count, names.size()])
		return
	names.sort()
	var distinct: Dictionary = {}
	var changed_between: Array[int] = []
	var previous := PackedByteArray()
	for frame in range(names.size()):
		var path := args[0].path_join(names[frame])
		var image := read_image(path)
		if image == null:
			fail("Wrong frame dimensions: %s" % path)
			return
		var pose := floori(float(frame) / Review.FRAMES_PER_POSE)
		if frame % Review.FRAMES_PER_POSE == 0:
			var source := read_image(ProjectSettings.globalize_path(
				REFERENCE.path_join("pose-%02d.png" % (pose + 1))))
			if source == null or image.get_data() != source.get_data():
				fail("Live frame %d differs from reference pose %d." % [frame, pose + 1])
				return
			changed_between.append(0)
		var pixels := image.get_data()
		if frame % Review.FRAMES_PER_POSE != 0 and pixels != previous:
			changed_between[pose] += 1
		previous = pixels
		distinct[FileAccess.get_sha256(path)] = true
	for pose in range(Review.POSE_COUNT - 1):
		if changed_between[pose] < Review.FRAMES_PER_POSE / 2:
			fail("Pose %d did not produce live in-between frames." % (pose + 1))
			return
	print("PASS: %s, %d rendered frames, %d distinct; all six key poses match the original RGBA, "
		% [Review.CANVAS, expected_count, distinct.size()] + "changed intermediate frames %s." % [changed_between])
	quit()

func read_image(path: String) -> Image:
	var image := Image.load_from_file(path)
	if image == null or image.get_size() != Review.CANVAS:
		return null
	image.convert(Image.FORMAT_RGBA8)
	return image

func fail(message: String) -> void:
	printerr(message)
	quit(1)
