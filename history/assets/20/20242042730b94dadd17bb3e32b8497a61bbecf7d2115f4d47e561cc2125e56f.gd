extends "res://tests/capture_belly_jaw_motion.gd"
## Diagnostic only: preserve the four known curved contact cases and inspect
## color-threshold sensitivity without changing runtime paint or gap tolerance.
var min_red:=0.35
var min_rg:=0.025
func _cream(color:Color)->bool:
 return color.a>0.9 and color.r>min_red and color.r-color.g>min_rg and color.r-color.g<0.25 and color.g-color.b>0.005 and color.g-color.b<0.25
func _run()->void:
 root.size=Review.VIEWPORT_SIZE
 root.content_scale_size=Review.VIEWPORT_SIZE
 scene=Scene.instantiate()
 root.add_child(scene)
 scene.autoplay=false
 scene.set_clean_capture()
 scene.set_feeding(true)
 var reports=[]
 var cases=[[1,0,15.15],[2,0,14.7],[3,0,14.025],[6,0,12.025]]
 for index in cases.size():
  var fixture=cases[index]
  scene.set_length(fixture[0])
  scene.select_route(fixture[1])
  scene.seek_motion(fixture[2])
  scene.set_bandana(false)
  await _render()
  var bare:Image=scene.snake_view.get_texture().get_image()
  scene.rig.head_mesh.hide()
  await _render()
  var body:Image=scene.snake_view.get_texture().get_image()
  scene.rig.head_mesh.show()
  scene.rig.body_strip.hide()
  scene.rig.tail_strip.hide()
  await _render()
  var head:Image=scene.snake_view.get_texture().get_image()
  scene.rig.body_strip.show()
  scene.rig.tail_strip.show()
  var center:Vector2=scene.rig.head_position
  var axis:Vector2=scene.rig.heading
  min_red=0.35
  min_rg=0.025
  var base:=_surface_record(head,body,bare,center,axis,scene.rig.body_socket)
  var posterior:float=base["painted_throat_posterior"]
  var crop:=Rect2i(Vector2i(center)-Vector2i(64,64),Vector2i(128,128))
  for layer in [["head",head],["body",body],["bare",bare]]:
   layer[1].get_region(crop).save_png(DEST+"rim-shadow-%d-%s-v18.png"%[index,layer[0]])
  var variants=[]
  for red in [0.35,0.30,0.25,0.20]:
   for rg in [0.025,0.015,0.005]:
    min_red=red
    min_rg=rg
    var connection:=_cream_connection(head,body,bare,center,axis,posterior)
    variants.append({"min_r":red,"min_rg":rg,"connection":connection})
  var record={"case":fixture,"center":[center.x,center.y],"axis":[axis.x,axis.y],"posterior":posterior,"strict":base["cream_connection"],"variants":variants}
  reports.append(record)
  print(record)
 var file:=FileAccess.open(DEST+"rim-shadow-diagnosis-v18.json",FileAccess.WRITE)
 file.store_string(JSON.stringify({"cases":reports},"\t")+"\n")
 quit()
