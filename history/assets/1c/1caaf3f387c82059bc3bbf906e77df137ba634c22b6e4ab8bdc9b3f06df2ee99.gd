extends SceneTree
const Selection := preload("res://presentation/charlie2d/head_led_heading_views.gd")
const SOURCE := "res://art/exports/snake-rig-v7/"
const OUT := "res://art/previews/round-46-charlie-organic-turn/"
var viewport := SubViewport.new()
var views: Array[Dictionary] = []
var results := []
var revision := "v2"
func _initialize() -> void: call_deferred("run")
func nearest(angle: float) -> Dictionary:
	var best: Dictionary={}
	var error:=INF
	for view in views:
		var d:=absf(wrapf(angle-float(view.angle),-PI,PI))
		if d<error:
			error=d
			best=view
	return best
func text_at(value: String,point: Vector2,size: int=18) -> void:
	var label:=Label.new()
	label.text=value
	label.position=point
	label.add_theme_font_size_override("font_size",size)
	viewport.add_child(label)
func pose(view: Dictionary,center: Vector2) -> void:
	var sprite:=Sprite2D.new()
	sprite.centered=false
	sprite.texture=view.texture
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale=Vector2.ONE*3.0
	sprite.position=center-Vector2(view.center)*3.0
	viewport.add_child(sprite)
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(1);return
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="): revision=argument.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	for source: Dictionary in manifest.views:
		var image:=Image.new()
		image.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE+str(source.closed)))
		var bounds:=image.get_used_rect()
		var view:=source.duplicate(true)
		view.texture=ImageTexture.create_from_image(image)
		view.center=Vector2(bounds.position)+Vector2(bounds.size)*0.5
		views.append(view)
	viewport.size=Vector2i(1600,600)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	var background:=ColorRect.new()
	background.size=Vector2(1600,600)
	background.color=Color("28232e")
	viewport.add_child(background)
	text_at("Original frame order / requested heading labeled below",Vector2(20,10),24)
	text_at("Corrected / bypass the misoriented127.5deg drawing",Vector2(20,310),24)
	var angles: Array[float]=[90,105,120,127.5,135,150,165,180]
	for row in range(2):
		for i in angles.size():
			var angle:=deg_to_rad(angles[i])
			var view:=nearest(angle) if row==0 else Selection.select(views,angle)
			var center:=Vector2(100+i*200,150+row*300)
			pose(view,center)
			text_at("%.1f deg"%angles[i],Vector2(center.x-65,center.y+82))
			text_at(str(view.id),Vector2(center.x-65,center.y+106))
			results.append({"row":row,"requested_degrees":angles[i],"view_id":view.id,"authored_degrees":rad_to_deg(float(view.angle))})
	for i in range(3):
		await process_frame
		RenderingServer.force_draw(false)
	var destination:=OUT+"direction-order-before-after-"+revision+".png"
	assert(not FileAccess.file_exists(destination))
	viewport.get_texture().get_image().save_png(destination)
	var file:=FileAccess.open(OUT+"direction-order-capture-"+revision+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":true,"rows":results,"selection":Selection.report(),"source_sha256":FileAccess.get_sha256(SOURCE+"manifest.json"),"limits":"Visual source-pose diagnosis, not artistic approval of all frames."},"\t")+"\n")
	print("PASS native direction source/corrected strip")
	quit()
