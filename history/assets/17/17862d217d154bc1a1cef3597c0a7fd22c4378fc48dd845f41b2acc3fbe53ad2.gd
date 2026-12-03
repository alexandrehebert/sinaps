extends SceneTree
const Rig:=preload("res://presentation/charlie2d/head_led_rig.gd")
const Path:=preload("res://presentation/charlie2d/head_led_path.gd")
const Routes:=preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT:="res://art/previews/round-62-bandana-game/"
func _initialize() -> void: call_deferred("run")
func run() -> void:
 root.size=Vector2i(768,768)
 var view:=SubViewport.new()
 view.size=Vector2i(192,160)
 view.transparent_bg=true
 view.disable_3d=true
 view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(view)
 var path:=Path.new()
 path.configure(Routes.cells(0),144.0)
 var rig:=Rig.new()
 view.add_child(rig)
 rig.configure(path)
 rig.show_bandana=true
 rig.show_guides=false
 rig.show_ground_shadow=false
 rig.legacy_heading_views=true
 var atlas:=Image.create(1536,640,false,Image.FORMAT_RGBA8)
 atlas.fill(Color(0.12,0.10,0.16,1))
 for index in rig.views.size():
  rig.set_pose_override(rig.views[index].angle,144.0,Vector2(96,80))
  for frame in range(3):
   await process_frame
   RenderingServer.force_draw(false)
  var image:=view.get_texture().get_image()
  image.convert(Image.FORMAT_RGBA8)
  atlas.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(index%8*192,index/8*160))
 var detail:=Image.create(768,384,false,Image.FORMAT_RGBA8)
 var east:=atlas.get_region(Rect2i(24,32,96,96))
 east.resize(384,384,Image.INTERPOLATE_NEAREST)
 var north:=atlas.get_region(Rect2i(48,512,96,96))
 north.resize(384,384,Image.INTERPOLATE_NEAREST)
 detail.blit_rect(east,Rect2i(Vector2i.ZERO,east.get_size()),Vector2i.ZERO)
 detail.blit_rect(north,Rect2i(Vector2i.ZERO,north.get_size()),Vector2i(384,0))
 detail.save_png(OUT+"east-north-nearest4x-v6b.png")
 print("PASS32nativefitteddirectionalclothposes")
 quit()
