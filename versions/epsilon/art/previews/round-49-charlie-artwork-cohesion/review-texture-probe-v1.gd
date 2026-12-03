extends SceneTree
const Rig:=preload("res://presentation/charlie2d/head_led_rig.gd")
const OUT:="res://art/previews/round-49-charlie-artwork-cohesion/"
class FrozenGeometry extends Rig:
	func _display_state(along: float) -> Dictionary:
		var state:=_sample(along)
		var height:=HeightProfile.height(along,body_length,head_lift_px)
		return {"position":Vector2(state.position)-Vector2(0,height),"height_px":height,"organic":{"offset_px":0.0,"derivative":0.0,"width_scale":1.0}}
var viewport:=SubViewport.new()
var rig:=FrozenGeometry.new()
func _initialize() -> void:call_deferred("run")
func draw_frame() -> void:
	for i in range(2):
		await process_frame
		RenderingServer.force_draw(false)
func frame() -> Image:
	var image:=viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image
func run() -> void:
	viewport.size=Vector2i(384,192)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	viewport.add_child(rig)
	rig.configure(null)
	rig.show_guides=false
	rig.show_ground_shadow=false
	rig.set_pose_override(0,288,Vector2(336,96))
	rig.front_sprite.visible=false
	var images:Array[Image]=[]
	var geometry:=PackedVector2Array()
	var unchanged_geometry:=true
	for travel in [24.0,66.0]:
		rig.organic_travel_override=travel
		rig.refresh()
		if geometry.is_empty():geometry=rig.vertices.duplicate()
		else:unchanged_geometry=geometry==rig.vertices
		await draw_frame()
		images.append(frame())
	var changed:=0
	var alpha_changes:=0
	for y in range(192):
		for x in range(384):
			if images[0].get_pixel(x,y)!=images[1].get_pixel(x,y):changed+=1
			if images[0].get_pixel(x,y).a!=images[1].get_pixel(x,y).a:alpha_changes+=1
	var detail:=Image.create(768,384,false,Image.FORMAT_RGBA8)
	for i in range(2):
		var crop:=images[i].get_region(Rect2i(144,72,192,48))
		crop.resize(768,192,Image.INTERPOLATE_NEAREST)
		detail.blit_rect(crop,Rect2i(0,0,768,192),Vector2i(0,i*192))
	var name:=OUT+"review-texture-only-detail-v1.png"
	assert(not FileAccess.file_exists(name))
	detail.save_png(name)
	var report:={"passed":unchanged_geometry and changed>0 and alpha_changes==0,"geometry_identical":unchanged_geometry,"changed_texture_pixels":changed,"alpha_changes":alpha_changes,"travel_phase_samples_px":[24,66],"limits":"FrozenGeometry subclass removes lateral/width geometry wave only. Shader receives normal travelphase; changed native pixels demonstrate texture-only scale motion independently of geometry. Artistic approval remains separate."}
	var file:=FileAccess.open(OUT+"review-texture-only-v1.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print(report)
	quit(0 if report.passed else 1)
