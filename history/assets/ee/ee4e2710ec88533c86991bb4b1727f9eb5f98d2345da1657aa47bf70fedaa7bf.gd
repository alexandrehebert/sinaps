extends SceneTree
## Independent shadow-only contracts; does not approve the artwork.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Shadow := preload("res://presentation/charlie2d/map_shadow.gd")
const OUT := "res://art/previews/round-54-charlie-shadow-style/"
var failures:=PackedStringArray()
var checks:=0
var poses:=0
var max_ground_projection_error:=0.0
var revision:="v1"
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message):failures.append(message)
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="):revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var filename:=OUT+"review-checks-"+revision+".json"
	if FileAccess.file_exists(filename):
		push_error("Choose new shadow test revision")
		quit(1)
		return
	var rig:=Rig.new()
	var shadow:=Shadow.new()
	root.add_child(shadow)
	root.add_child(rig)
	rig.configure(null)
	var hashes:={}
	for f in ["head_led_rig.gd","head_led_path.gd","head_led_tail_profile.gd","head_led_palette.gdshader","head_led_skin.gdshader","map_shadow.gd","map_shadow.gdshader"]:
		var p: String="res://presentation/charlie2d/"+f
		hashes[p]=FileAccess.get_sha256(p)
	for cells in [1,2,3,10]:
		for lift in [0.0,6.0,12.0]:
			rig.head_lift_px=lift
			for i in range(32):
				rig.set_pose_override(TAU*float(i)/32,float(cells)*48,Vector2(336,288))
				var vertices:=rig.vertices.duplicate()
				var head:=rig.head_position
				shadow.refresh(rig,true)
				var report: Dictionary=shadow.report()
				check(report.enabled,"enabled shadow")
				check(report.single_opacity_pass and is_equal_approx(report.maximum_opacity,0.82) and report.pixel_size==3,"single bounded opacity pass")
				check(not report.authored_head_alpha_used,"no authored head silhouette steps in floor footprint")
				check(report.ground_vertex_count==rig.vertices.size(),"all body ground vertices represented")
				for j in rig.body_sections.size():
					var section: Dictionary=rig.body_sections[j]
					var actual: Vector2=(shadow.ground_vertices[j*2]+shadow.ground_vertices[j*2+1])*0.5
					var expected: Vector2=section.position+Vector2(0,float(section.height_px))
					var error:=actual.distance_to(expected)
					max_ground_projection_error=maxf(max_ground_projection_error,error)
					check(error<0.001,"ground footprint removes elevation while retaining floor/tail offset exactly once")
				check(absf(report.head_cast.x)<0.0001 and report.head_cast.y>=report.body_cast.y and report.head_cast.y<=7.5,"fixed southward cast bounded by actual lift")
				check(report.head_ground_anchor==head,"shadow anchored to ground head for every heading")
				check(report.body_uses_ground_sections,"shadow body uses ground positions")
				check(not report.cpu_image_readback,"no CPU image readback")
				check(rig.vertices==vertices and rig.head_position==head,"shadow does not modify snake geometry or leading reference")
				shadow.refresh(rig,false)
				check(not shadow.visible,"shadow toggle hides current node")
				poses+=1
	for p: String in hashes:check(hashes[p]==FileAccess.get_sha256(p),"runtime and path sources stable")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"checks":checks,"poses":poses,"maximum_ground_projection_error_px":max_ground_projection_error,"headings":32,"lengths":[1,2,3,10],"lifts":[0,6,12],"source_sha256":hashes,"limits":"Shadow metadata/geometry invariants only. Native alpha/appearance/pause require graphical capture; artistic approval remains separate."}
	FileAccess.open(filename,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	rig.queue_free()
	shadow.queue_free()
	await process_frame
	await process_frame
	print("%s map shadow: %d checks / %d poses" % ["PASS" if failures.is_empty() else "FAIL",checks,poses])
	for failure in failures:push_error(failure)
	quit(0 if failures.is_empty() else 1)
