extends SceneTree
const Rig=preload("res://presentation/charlie2d/perspective_rig_2d.gd")
const Path=preload("res://presentation/motion/snake_motion_path.gd")
func _initialize(): call_deferred("run")
func run():
 var p=Path.new()
 var route:Array[Vector2i]=[Vector2i(2,8),Vector2i(10,8),Vector2i(10,2),Vector2i(4,2),Vector2i(4,7),Vector2i(8,7)]
 p.configure(route,144.0,72.0,[])
 var r=Rig.new()
 root.add_child(r)
 r.configure(p)
 var poses=0
 var triangles=0
 for length in [48.0,96.0,144.0,288.0,480.0]:
  for i in 144:
   r.set_pose_override(float(i)*TAU/144.0,length)
   var d=r.geometry_report()
   if not d.finite_vertices or d.reversed_triangles!=0 or d.degenerate_triangles!=0:
    push_error(str(d));quit(1);return
   poses+=1
   triangles+=d.triangles
 r.clear_pose_override()
 for i in 361:
  p.seek(p.maximum_travel/p.speed*float(i)/360.0)
  r.refresh()
  var d=r.geometry_report()
  if not d.finite_vertices or d.reversed_triangles!=0 or d.degenerate_triangles!=0:
   push_error(str(d));quit(1);return
  poses+=1
  triangles+=d.triangles
 print("PASS rig geometry ",poses," poses, ",triangles," triangles; no reversed/degenerate triangles")
 print("Asset readiness issues (expected before packing): ",r.issues)
 r.free()
 quit()
