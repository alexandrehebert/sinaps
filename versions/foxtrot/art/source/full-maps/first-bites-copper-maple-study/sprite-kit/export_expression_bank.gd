extends SceneTree
## Export the blink painter in image space, before its GPU texture upload.
const Art = preload("res://game/sluice/presentation/sluice_art.gd")
const Blink = preload("res://game/sluice/presentation/sluice_blink.gd")
const Profiles = preload("res://game/startup/bandana/bandana_choice.gd")


func _initialize() -> void:
	var output := OS.get_cmdline_user_args()[0]
	var painter_source := GDScript.new()
	var source: String = FileAccess.get_file_as_string("res://game/sluice/presentation/sluice_blink.gd")
	# The native painter and profile constants are shared with the player.
	# An image-returning copy permits all samples to export on a headless renderer.
	var methods := source.substr(source.find("func _paint_lids("))
	methods = methods.replace(" -> Texture2D:", " -> Image:").replace("ImageTexture.create_from_image(face)", "face")
	painter_source.source_code = source.left(source.find("func texture_for(")) + methods
	if painter_source.reload() != OK:
		quit(1)
		return
	var painter = painter_source.new()
	for profile_idx in Profiles.ART_PROFILES.size():
		var profile: String = Profiles.ART_PROFILES[profile_idx]
		painter.set_profile(profile)
		var profile_id: String = Profiles.profile_id(profile_idx)
		for pose: String in Art.SOCKETS:
			var base_path: String = Art.HEAD_ART if profile.is_empty() else Art.profile_path(profile, "heads")
			var source_image := Image.load_from_file(ProjectSettings.globalize_path(base_path.path_join(pose + "-skin.png")))
			var folder := output.path_join(profile_id).path_join(pose)
			if source_image == null or DirAccess.make_dir_recursive_absolute(folder) != OK:
				quit(1)
				return
			if source_image.save_png(folder.path_join("open.png")) != OK:
				quit(1)
				return
			if not Blink.EYES.has(pose):
				continue
			for lid: String in ["half", "closed"]:
				var face: Image = painter._paint_lids(source_image, pose, lid == "closed")
				if face.save_png(folder.path_join(lid + ".png")) != OK:
					quit(1)
					return
			for x in range(-3, 4):
				for y in range(-2, 3):
					if x == 0 and y == 0:
						continue
					var face: Image = painter._paint_glance(source_image, pose, Vector2i(x, y))
					if face.save_png(folder.path_join("look_%d_%d.png" % [x, y])) != OK:
						quit(1)
						return
	print("Exported First Bites eye samples for all registered poses and profiles.")
	quit()
