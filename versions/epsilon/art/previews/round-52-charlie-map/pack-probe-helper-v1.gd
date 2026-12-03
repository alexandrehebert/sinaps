extends SceneTree
## Test the exported pack in an empty project, without checkout resource fallback.
var failures:=PackedStringArray()
const OUT:="/Users/axoune/Projects/axoon/sinaps/versions/epsilon/art/previews/round-52-charlie-map/"
func _initialize() -> void: call_deferred("run")
func check(ok: bool,label: String) -> void:
	if not ok: failures.append(label)
func run() -> void:
	root.size=Vector2i(1360,920)
	check(ProjectSettings.load_resource_pack("/tmp/sinaps-charlie-map-web-v1/index.pck"),"load exported resourcepack")
	var required:=["res://art/previews/round-01/a-twilight-v1.png","res://art/source/round-26-snake-heads/turnaround-24-v1.png","res://art/exports/snake-rig-v7/manifest.json"]
	var hashes:={}
	for file: String in required:
		check(FileAccess.file_exists(file),"raw runtime file "+file)
		hashes[file]=FileAccess.get_sha256(file)
	check(not DirAccess.dir_exists_absolute("res://art/previews/round-51-charlie-neck-seam"),"historical frame archive omitted")
	var scene: Control=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.review.autoplay=false
	check(scene.issues.is_empty(),"packaged map all resources load")
	check(scene.review.rig.views.size()>=31,"head view family loaded frompack")
	check(scene.review.food_assets.size()>=3,"map food paint loaded frompack")
	scene.review.seek_motion(3.0)
	check(scene.review.rig.head_position.is_finite(),"packaged motion finite")
	scene.queue_free()
	await process_frame
	await process_frame
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"raw_runtime_sha256":hashes,"isolated_project":true,"exported_pack":"/tmp/sinaps-charlie-map-web-v1/index.pck","limit":"Native resourcepack load, not a browser/WebGL or phone run."}
	FileAccess.open(OUT+"pack-probe-v1.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s isolated map resourcepack" % ["PASS" if failures.is_empty() else "FAIL"])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
