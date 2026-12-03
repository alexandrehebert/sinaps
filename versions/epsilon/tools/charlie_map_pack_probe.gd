extends SceneTree
## Compare decoded runtime pixels and scene loading in an isolated exported pack.
const OUT:="/Users/axoune/Projects/axoon/sinaps/versions/epsilon/art/previews/round-52-charlie-map/"
var failures:=PackedStringArray()
var reference:=false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,label: String) -> void:
	if not ok: failures.append(label)
func image_hash(image: Image) -> String:
	image.convert(Image.FORMAT_RGBA8)
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(image.get_data())
	return context.finish().hex_encode()
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="--reference":reference=true
	root.size=Vector2i(1360,920)
	if not reference: check(ProjectSettings.load_resource_pack("/tmp/sinaps-charlie-map-web-v2/index.pck"),"load exported resourcepack")
	var finish=load("res://presentation/charlie2d/head_led_view_finish.gd")
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/snake-rig-v7/manifest.json"))
	var files: Array[String]=[finish.GAMEPLAY_SOURCE,finish.TURNAROUND_SOURCE,"res://art/exports/arena-review-v4/charlie-east-finish-v1.png"]
	for view: Dictionary in manifest.views: files.append("res://art/exports/snake-rig-v7/"+str(view.closed))
	var pixels:={}
	for file: String in files:
		var image: Image=finish.read_image(file)
		check(image!=null,"runtime image "+file)
		if image!=null:pixels[file]=image_hash(image)
	pixels["derived-east"]=image_hash(finish.drawn_east())
	if not reference:
		var expected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OUT+"pack-pixel-reference-v2.json"))
		check(pixels==expected,"all36decoded runtime images exact RGBA match checkout")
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
	if reference:
		FileAccess.open(OUT+"pack-pixel-reference-v2.json",FileAccess.WRITE).store_string(JSON.stringify(pixels,"\t")+"\n")
	else:
		var report:={"passed":failures.is_empty(),"failures":Array(failures),"decoded_runtime_pixel_sha256":pixels,"isolated_project":true,"exported_pack":"/tmp/sinaps-charlie-map-web-v2/index.pck","limit":"Native resourcepack load, not a browser/WebGL or phone run."}
		FileAccess.open(OUT+"pack-probe-v2.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s isolated map resourcepack%s" % ["PASS" if failures.is_empty() else "FAIL"," reference" if reference else ""])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
