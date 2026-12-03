extends SceneTree
const OUT:="res://art/previews/round-62-bandana-game/"
const SOURCES:=["res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_skin.gdshader","res://presentation/charlie2d/map_shadow.gd","res://presentation/charlie2d/whole_snake_outline.gdshader","res://presentation/charlie2d/head_led_bandana.gd","res://presentation/charlie2d/head_led_bandana_assembled_layout.gd"]

func hashes() -> Dictionary:
	var result:={}
	for path in SOURCES: result[path]=FileAccess.get_sha256(path)
	return result

func settle() -> void:
	for frame in range(3):
		await process_frame
		RenderingServer.force_draw(false)

func run() -> void:
	var before:=hashes()
	root.size=Vector2i(1360,920)
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	var arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.rig.show_bandana=true
	arena.set_debug(false)
	var names:=["current-map-detail-v3","current-map-north-detail-v3"]
	for index in range(2):
		if index==0:
			arena.select_route(0)
			arena.seek_motion(2.6)
		else:
			arena.rig.set_pose_override(-PI/2.0,144.0,Vector2(480,360))
		wrapper.detail_button.button_pressed=true
		await settle()
		assert(root.get_texture().get_image().save_png(OUT+names[index]+".png")==OK)
	var after:=hashes()
	var report:={"passed":before==after,"source_sha256":after,"stable_during_capture":before==after,"meaning":"Two current native map/detail captures after the concurrent skin shader edit. Static supplement to the v2 cloth motion proof, whose loaded body shader revision is recorded separately."}
	FileAccess.open(OUT+"current-map-checks-v3.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print(JSON.stringify(report))
	quit(0 if before==after else 1)

func _initialize() -> void: call_deferred("run")
