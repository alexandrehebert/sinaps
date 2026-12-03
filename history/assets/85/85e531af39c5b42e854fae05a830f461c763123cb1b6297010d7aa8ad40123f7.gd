extends SceneTree
## Native artwork-cohesion evidence; source paintings and ground paths are unchanged.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Workshop := preload("res://presentation/charlie2d/head_led_workshop.gd")
const Baseline := preload("res://art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_rig.gd")
const OUT := "res://art/previews/round-49-charlie-artwork-cohesion/"
var viewport:=SubViewport.new()
var rig:=Rig.new()
var baseline:=Baseline.new()
var floor_node:=Floor.new()
var protected_count:=0
var protected_errors:=0
var alpha_errors:=0
var feature_differences:=[]
var revision:="v1"
var failures:=PackedStringArray()
var hashes:={}
var effective_heights:=[]
class Floor extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0,0,768,384),Color("28232e"))
		for x in range(17): draw_line(Vector2(x*48,0),Vector2(x*48,384),Color("3a3443"),1)
		for y in range(9): draw_line(Vector2(0,y*48),Vector2(768,y*48),Color("3a3443"),1)
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok and not failures.has(message): failures.append(message)
func draw_frame() -> void:
	for i in range(2):
		await process_frame
		RenderingServer.force_draw(false)
func save_image(img: Image,name: String) -> void:
	check(not FileAccess.file_exists(OUT+name),"Never overwrite "+name)
	if not FileAccess.file_exists(OUT+name): check(img.save_png(OUT+name)==OK,"Save "+name)
func frame() -> Image:
	var image:=viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image
func source_hashes() -> Dictionary:
	var paths: Array[String]=["res://presentation/charlie2d/head_led_path.gd","res://presentation/charlie2d/head_led_rig.gd","res://presentation/charlie2d/head_led_palette.gdshader","res://presentation/charlie2d/head_led_workshop.gd","res://presentation/charlie2d/head_led_height_profile.gd","res://presentation/charlie2d/head_led_skin.gdshader","res://presentation/charlie2d/head_led_organic_motion.gd"]
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(rig.SOURCE+"manifest.json"))
	for view: Dictionary in manifest.views: paths.append(rig.SOURCE+str(view.closed))
	var result:={}
	for filename: String in paths: result[filename]=FileAccess.get_sha256(filename)
	return result
func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	viewport.size=Vector2i(768,384)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	viewport.add_child(floor_node)
	viewport.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	# Native head-only readback checks original alpha and protected face samples.
	floor_node.visible=false
	viewport.transparent_bg=true
	rig.position=Vector2.ZERO
	rig.body_strip.visible=false
	rig.show_ground_shadow=false
	for i in range(32):
		rig.set_pose_override(TAU*float(i)/32,144,Vector2(384,192))
		rig.front_material.set_shader_parameter("turn_flex",1.0)
		rig.front_material.set_shader_parameter("organic_phase",1.2)
		rig.front_sprite.material=null
		await draw_frame()
		var original:=frame()
		var source: Image=rig.front_sprite.texture.get_image()
		rig.front_sprite.material=rig.front_material
		await draw_frame()
		var actual:=frame()
		for y in range(144,240):
			for x in range(320,448):
				var first:=original.get_pixel(x,y)
				var second:=actual.get_pixel(x,y)
				if first.a!=second.a: alpha_errors+=1
				var local: Vector2=(Vector2(x+0.5,y+0.5)-rig.front_sprite.position)/rig.front_sprite.scale
				if local.x<0 or local.y<0 or local.x>=source.get_width() or local.y>=source.get_height():continue
				var source_color:=source.get_pixel(int(local.x),int(local.y))
				var skin: bool=source_color.g>source_color.r*1.015 and source_color.g>source_color.b*1.10
				var luma: float=source_color.r*0.2126+source_color.g*0.7152+source_color.b*0.0722
				if source_color.a>0.85 and (not skin or luma<=0.13):
					protected_count+=1
					if first!=second:
						protected_errors+=1
						if feature_differences.size()<32:feature_differences.append({"heading":i,"xy":[x,y],"original":first.to_html(),"actual":second.to_html(),"skin":skin,"luma":luma})
	check(alpha_errors==0,"head alpha unchanged across32headings")
	check(protected_errors==0,"opaque eye jaw ink samples unchanged across32headings")
	rig.visible=false
	baseline.visible=false
	var report:={"protected_samples":protected_count,"protected_errors":protected_errors,"alpha_errors":alpha_errors,"differences":feature_differences}
	var file:=FileAccess.open(OUT+"review-feature-probe-v3.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print(report)
	quit()
