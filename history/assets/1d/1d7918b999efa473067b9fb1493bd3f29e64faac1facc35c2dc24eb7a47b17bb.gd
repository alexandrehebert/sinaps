extends SceneTree
var failures:=PackedStringArray()
func _initialize() -> void: call_deferred("run")
func check(value: bool,message: String) -> void:
	if not value: failures.append(message)
func run() -> void:
	check(ProjectSettings.load_resource_pack("/tmp/sinaps-charlie-bandana-v3.pck"),"load current resourcepack")
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.size=Vector2i(1360,920)
	root.add_child(wrapper)
	await process_frame
	var arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	check(wrapper.issues.is_empty(),"all packaged map resources load")
	check(arena.rig.show_bandana and arena.rig.bandana.visible,"packaged garment enabled")
	for texture: Texture2D in [arena.rig.bandana.wrap_mesh.texture,arena.rig.bandana.knot_sprite.texture,arena.rig.bandana.end_long.texture,arena.rig.bandana.end_short.texture]:
		check(texture!=null and texture.get_width()>0,"packaged cloth texture loads")
	arena.seek_motion(2.5)
	check(Vector2(arena.rig.bandana_pose_report().knot).is_finite(),"packaged cloth follows motion")
	wrapper.bandana_button.button_pressed=false
	check(not arena.rig.bandana.visible,"packaged toggle hides garment")
	wrapper.set_motion_mode(false)
	check(not wrapper.review.rig.show_bandana,"packaged mode switch remembers garment off")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"limits":"Isolated native resourcepack load; not browser/WebGL or phone verification."}
	FileAccess.open("/Users/axoune/Projects/axoon/sinaps/versions/epsilon/art/previews/round-57-charlie-bandana/pack-checks-v3.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s isolated bandana map resourcepack"%["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
