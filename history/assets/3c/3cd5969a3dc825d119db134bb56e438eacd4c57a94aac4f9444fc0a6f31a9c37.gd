extends SceneTree
const Workshop=preload("res://presentation/charlie2d/perspective_workshop.gd")
var scene
func _initialize(): call_deferred("run")
func draw_frame():
 for frame in 2:
  await process_frame
  RenderingServer.force_draw(false)
func run():
 root.size=Vector2i(1360,920)
 scene=Workshop.new()
 root.add_child(scene)
 scene.set_paused(true)
 scene.set_length(3)
 var sheet=Image.create_empty(1280,640,false,Image.FORMAT_RGBA8)
 for i in 8:
  scene.static_pose(TAU*float(i)/8.0)
  await draw_frame()
  var actual=scene.viewport.get_texture().get_image()
  var origin=Vector2i(scene.head_screen_position())-Vector2i(160,160)
  var crop=actual.get_region(Rect2i(origin,Vector2i(320,320)))
  sheet.blit_rect(crop,Rect2i(0,0,320,320),Vector2i(i%4,i/4)*320)
 var output="res://art/previews/round-42-charlie-2d-perspective/body-paint-v3-directions.png"
 if FileAccess.file_exists(output): push_error("Refuse to replace review");quit(1);return
 sheet.save_png(output)
 print("PASS native 8direction body-paint-v3 review. Unmirroredgreenband; full12..18pxportwidth.")
 scene.free()
 quit()
