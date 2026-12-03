extends SceneTree
## Original task-baseline geometry and new geometry use the same live paint.
const Before := preload("res://art/previews/round-54-charlie-soft-tail/comparison-baseline-rig.gd")
const After := preload("res://presentation/charlie2d/head_led_rig.gd")
const OUT := "res://art/previews/round-54-charlie-soft-tail/"
var viewport := SubViewport.new()
var original_head := PackedByteArray()
var original_sections := {}
var unchanged_head := false
var unchanged_body := true
func _initialize() -> void: call_deferred("run")
func run() -> void:
	assert(DisplayServer.get_name()!="headless")
	viewport.size=Vector2i(768,576)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	var floor:=ColorRect.new()
	floor.color=Color("49354c")
	floor.size=Vector2(768,576)
	viewport.add_child(floor)
	var pair:=Image.create(768,528,false,Image.FORMAT_RGBA8)
	pair.fill(Color("241d2a"))
	for row in range(2):
		var rig=Before.new() if row==0 else After.new()
		viewport.add_child(rig)
		rig.configure(null)
		rig.show_guides=false
		rig.show_ground_shadow=false
		rig.organic_enabled=false
		rig.set_pose_override(0,144,Vector2(480,288))
		for i in range(3):
			await process_frame
			RenderingServer.force_draw(false)
		var image:=viewport.get_texture().get_image()
		image.convert(Image.FORMAT_RGBA8)
		var protected:=image.get_region(Rect2i(448,256,80,64)).get_data()
		if row==0:
			original_head=protected
			for section: Dictionary in rig.body_sections: original_sections[float(section.along)]=section
		else:
			unchanged_head=protected==original_head
			for section: Dictionary in rig.body_sections:
				if float(section.along)<=rig.TailProfile.tip_trim(144)*2: continue
				var original: Dictionary=original_sections.get(float(section.along),{})
				unchanged_body=unchanged_body and not original.is_empty() and section.position==original.position and section.half_width==original.half_width
		var detail:=image.get_region(Rect2i(320,264,192,64))
		detail.resize(768,256,Image.INTERPOLATE_NEAREST)
		var filename: String=OUT+"matched-"+["before","after"][row]+"-v6.png"
		assert(not FileAccess.file_exists(filename))
		assert(detail.save_png(filename)==OK)
		pair.blit_rect(detail,Rect2i(0,0,768,256),Vector2i(0,row*272))
		rig.free()
	assert(not FileAccess.file_exists(OUT+"matched-before-after-v6.png"))
	assert(pair.save_png(OUT+"matched-before-after-v6.png")==OK)
	var hashes:={}
	for path in ["res://presentation/charlie2d/head_led_skin.gdshader","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_tail_profile.gd","res://art/previews/round-54-charlie-soft-tail/comparison-baseline-rig.gd","res://art/previews/round-54-charlie-soft-tail/comparison-baseline-tail.gd"]: hashes[path]=FileAccess.get_sha256(path)
	assert(not FileAccess.file_exists(OUT+"matched-native-v6.json"))
	FileAccess.open(OUT+"matched-native-v6.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":unchanged_head and unchanged_body,"head_and_neck_pixels_exact":unchanged_head,"body_samples_beyond_cap_exact":unchanged_body,"source_sha256":hashes,"native_tile_px":48,"detail_enlargement":4,"same_current_paint":true,"organic_enabled":false,"limits":"Native geometry comparison; outline task paint used identically in both rows. Art approval and Web/phone not established."},"\t")+"\n")
	print("%s matched native pair: baseline/current tail, identical paint; head pixels %s; body samples %s"%["PASS" if unchanged_head and unchanged_body else "FAIL",unchanged_head,unchanged_body])
	quit(0 if unchanged_head and unchanged_body else 1)
