extends "res://tests/capture_belly_jaw_motion.gd"
## Native same-geometry A/B: internal dark-rim material handoff only.
## The fifth pose is the approved East control; top row off, bottom row on.
func _run() -> void:
 root.size=Review.VIEWPORT_SIZE
 root.content_scale_size=Review.VIEWPORT_SIZE
 scene=Scene.instantiate()
 root.add_child(scene)
 scene.autoplay=false
 scene.set_clean_capture()
 scene.set_feeding(true)
 var cases=[[1,0,15.1],[1,2,2.75],[3,0,14.0],[6,0,12.025],[3,0,0.0]]
 var sheet:=Image.create_empty(128*cases.size(),128*2,false,Image.FORMAT_RGBA8)
 var report=[]
 for index in cases.size():
  var case=cases[index]
  scene.set_length(case[0])
  scene.select_route(case[1])
  scene.seek_motion(case[2])
  scene.set_bandana(false)
  var count:int=scene.rig.neck_material.get_shader_parameter("rim_body_count")
  scene.rig.neck_material.set_shader_parameter("rim_body_count",0)
  await _render()
  var before:Image=scene.snake_view.get_texture().get_image()
  sheet.blit_rect(_screen_crop(Vector2i(128,128)),Rect2i(0,0,128,128),Vector2i(index*128,0))
  scene.rig.body_strip.hide()
  scene.rig.tail_strip.hide()
  await _render()
  var head_before:Image=scene.snake_view.get_texture().get_image()
  scene.rig.body_strip.show()
  scene.rig.tail_strip.show()
  scene.rig.neck_material.set_shader_parameter("rim_body_count",count)
  await _render()
  var after:Image=scene.snake_view.get_texture().get_image()
  sheet.blit_rect(_screen_crop(Vector2i(128,128)),Rect2i(0,0,128,128),Vector2i(index*128,128))
  scene.rig.body_strip.hide()
  scene.rig.tail_strip.hide()
  await _render()
  var head_after:Image=scene.snake_view.get_texture().get_image()
  scene.rig.body_strip.show()
  scene.rig.tail_strip.show()
  scene.rig.head_mesh.hide()
  await _render()
  var body:Image=scene.snake_view.get_texture().get_image()
  scene.rig.head_mesh.show()
  scene.rig.neck_material.set_shader_parameter("show_bandana",true)
  scene.rig.neck_material.set_shader_parameter("rim_body_count",0)
  await _render()
  var dressed_before:Image=scene.snake_view.get_texture().get_image()
  scene.rig.neck_material.set_shader_parameter("rim_body_count",count)
  await _render()
  var dressed_after:Image=scene.snake_view.get_texture().get_image()
  scene.rig.neck_material.set_shader_parameter("show_bandana",false)
  var entry:Dictionary=scene.rig.art[scene.rig.view_key]
  var cloth:Image=entry["cloth_texture"].get_image()
  var to_source:Transform2D=(Transform2D(scene.rig.heading.angle(),scene.rig.head_position)*scene.rig._head_paint_transform(entry)).affine_inverse()
  var protected_cloth:=0
  var changed_cloth:=0
  var protected_face:=0
  var changed_face:=0
  var changed:=0
  var unsupported:=0
  var coverage_loss:=0
  var outside_face:=0
  for y in before.get_height():
   for x in before.get_width():
    var a:=before.get_pixel(x,y)
    var b:=after.get_pixel(x,y)
    var point:=Vector2(x+0.5,y+0.5)
    var source:=Vector2i((to_source*point).floor())
    if Rect2i(Vector2i.ZERO,cloth.get_size()).has_point(source) and cloth.get_pixelv(source).a>.999:
     protected_cloth+=1
     changed_cloth+=int(dressed_before.get_pixel(x,y)!=dressed_after.get_pixel(x,y))
    var face_local:Vector2=(point-scene.rig.head_position).rotated(-scene.rig.heading.angle())
    if face_local.x>-10 and head_before.get_pixel(x,y).a>.99:
     protected_face+=1
     changed_face+=int(head_before.get_pixel(x,y)!=head_after.get_pixel(x,y))
    if head_before.get_pixel(x,y)!=head_after.get_pixel(x,y):
     changed+=1
     unsupported+=int(body.get_pixel(x,y).a<=0.9)
     var local:Vector2=(Vector2(x+0.5,y+0.5)-scene.rig.body_socket).rotated(-scene.rig.heading.angle())
     outside_face+=int(local.x>2.001 or local.x < -20.001)
    coverage_loss+=int(b.a!=a.a)
  var record={"length":case[0],"route":case[1],"seconds":case[2],"changed_head_pixels":changed,"changed_without_body_coverage":unsupported,"composed_alpha_changes":coverage_loss,"changed_outside_posterior_range":outside_face,"protected_face_pixels":protected_face,"changed_face_pixels":changed_face,"protected_cloth_pixels":protected_cloth,"changed_cloth_pixels":changed_cloth}
  report.append(record)
  print(record)
  _check(protected_face>0 and changed_face==0 and protected_cloth>0 and changed_cloth==0,"face and opaque cloth pixels remain exact")
  _check(unsupported==0 and coverage_loss==0 and outside_face==0,"rim only yields to actual underlying body coverage")
  _check(changed>0 if index<4 else changed==0,"target rim changes and East remains exact")
 sheet.resize(sheet.get_width()*3,sheet.get_height()*3,Image.INTERPOLATE_NEAREST)
 sheet.save_png(DEST+"rim-proof-v18.png")
 var file:=FileAccess.open(DEST+"rim-proof-v18.json",FileAccess.WRITE)
 file.store_string(JSON.stringify({"cases":report,"failures":Array(failures)},"\t")+"\n")
 print("PASS" if failures.is_empty() else "FAIL")
 quit(0 if failures.is_empty() else 1)
