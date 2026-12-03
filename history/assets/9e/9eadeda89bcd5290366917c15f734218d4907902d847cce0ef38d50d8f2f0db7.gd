extends SceneTree
const Current := preload("res://presentation/charlie2d/head_led_rig.gd")
const Previous := preload("res://art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_rig.gd")
const OUT := "res://art/previews/round-50-charlie-east-turn-join/"
var viewport:=SubViewport.new()
var current:=Current.new()
var previous:=Previous.new()
func _initialize() -> void: call_deferred("run")
func draw_frame() -> void:
	for i in range(2):
		await process_frame
		RenderingServer.force_draw(false)
func stats(img: Image, mask: Image) -> Dictionary:
	var low:=Vector2i(img.get_size())
	var high:=Vector2i(-1,-1)
	var count:=0
	var sum:=Vector3.ZERO
	var opaque:=0
	for y in img.get_height():
		for x in img.get_width():
			var c:=img.get_pixel(x,y)
			if c.a>0.85:
				low=low.min(Vector2i(x,y))
				high=high.max(Vector2i(x,y))
				opaque+=1
			if mask.get_pixel(x,y).a>0.5:
				sum+=Vector3(c.r,c.g,c.b)/maxf(c.a,0.01)
				count+=1
	var mean:=sum/maxf(count,1)
	return {"bounds":[low.x,low.y,high.x-low.x+1,high.y-low.y+1],"opaque_pixels":opaque,"green_samples":count,"green_mean":[mean.x,mean.y,mean.z]}
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(1);return
	viewport.size=Vector2i(160,120)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	viewport.add_child(previous)
	viewport.add_child(current)
	previous.configure(null)
	current.configure(null)
	for rig in [previous,current]:
		rig.show_guides=false
		rig.show_ground_shadow=false
		rig.body_strip.visible=false
		rig.organic_enabled=false
	var material:=ShaderMaterial.new()
	material.shader=load(OUT+"review-green-mask-v2.gdshader")
	var rows:=[]
	var sheet:=Image.create(1280,960,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("28232e"))
	for which in range(2):
		for col in range(2):
			var angle:=deg_to_rad(-15.0 if col==0 else 0.0)
			previous.visible=which==0
			current.visible=which==1
			var rig=previous if which==0 else current
			rig.set_pose_override(angle,144,Vector2(80,66))
			await draw_frame()
			var img:=viewport.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			var saved=rig.front_sprite.material
			rig.front_sprite.material=material
			await draw_frame()
			var mask:=viewport.get_texture().get_image()
			rig.front_sprite.material=saved
			var result:=stats(img,mask)
			result["state"]="previous" if which==0 else "current"
			result["degrees"]=-15 if col==0 else 0
			result["view"]=rig.view_key
			rows.append(result)
			img.resize(640,480,Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(img,Rect2i(0,0,640,480),Vector2i(col*640,which*480))
	var color_old:=Vector3(rows[0].green_mean[0],rows[0].green_mean[1],rows[0].green_mean[2]).distance_to(Vector3(rows[1].green_mean[0],rows[1].green_mean[1],rows[1].green_mean[2]))
	var color_new:=Vector3(rows[2].green_mean[0],rows[2].green_mean[1],rows[2].green_mean[2]).distance_to(Vector3(rows[3].green_mean[0],rows[3].green_mean[1],rows[3].green_mean[2]))
	var report:={"passed":color_new<color_old,"rows":rows,"old_green_mean_distance_rgb":color_old,"new_green_mean_distance_rgb":color_new,"limits":"GPU-source-classified green-region unpremultiplied mean is a relative pose-pair continuity diagnostic, not pixel-perfect reference matching or a lighting invariant. Shape/yaw legitimately differ between15degree views."}
	assert(not FileAccess.file_exists(OUT+"review-head-pair-metrics-v2.json"))
	FileAccess.open(OUT+"review-head-pair-metrics-v2.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	sheet.save_png(OUT+"review-head-pair-metrics-v2.png")
	print("PASS head pair color continuity old ",color_old," new ",color_new)
	quit(0 if color_new<color_old else 1)
