extends SceneTree
const OUT:="/Users/axoune/Projects/axoon/sinaps/versions/epsilon/art/previews/round-60-bandana-directional/"
var failures:=PackedStringArray()
func _initialize() -> void: call_deferred("run")
func check(ok: bool,label: String) -> void:
 if not ok: failures.append(label)
func digest(image: Image) -> String:
 image.convert(Image.FORMAT_RGBA8)
 var context:=HashingContext.new()
 context.start(HashingContext.HASH_SHA256)
 context.update(image.get_data())
 return context.finish().hex_encode()
func run() -> void:
 var reference: bool="--reference" in OS.get_cmdline_user_args()
 if not reference: check(ProjectSettings.load_resource_pack("/tmp/sinaps-bandana-directional-v4.pck"),"load final exported map pack")
 root.size=Vector2i(1360,920)
 var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
 root.add_child(wrapper)
 await process_frame
 var arena=wrapper.review
 arena.autoplay=false
 arena.set_motion_paused(true)
 check(wrapper.issues.is_empty() and arena.rig.bandana.issues.is_empty(),"all packaged resources load")
 check(arena.rig.bandana.frames.size()==32,"all32registeredheadframes load")
 var pixels:={}
 for id: String in arena.rig.bandana.frames:
  for part: String in arena.rig.bandana.frames[id].parts:
   var texture: Texture2D=arena.rig.bandana.frames[id].parts[part].texture
   check(texture!=null,"texture exists "+id+part)
   pixels[id+"/"+part]=digest(texture.get_image())
 check(pixels.size()==96,"all96parttextures decoded")
 arena.seek_motion(3.0)
 var pose: Dictionary=arena.rig.bandana_pose_report()
 check((Vector2(pose.triangle_root)-Vector2(pose.center)).dot(Vector2(pose.knot_root)-Vector2(pose.center))<0,"packaged triangle/knot remain opposite")
 check(arena.rig.bandana.triangle_mesh.visible and arena.rig.bandana.knot_mesh.visible,"both packaged parts present")
 wrapper.bandana_button.button_pressed=false
 check(not arena.rig.bandana.visible,"packaged map toggle hides whole garment")
 wrapper.set_motion_mode(false)
 check(not wrapper.review.rig.show_bandana,"packaged mode switch remembers hidden garment")
 if reference:
  FileAccess.open(OUT+"pack-texture-reference-v1.json",FileAccess.WRITE).store_string(JSON.stringify(pixels,"\t")+"\n")
 else:
  var expected: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OUT+"pack-texture-reference-v1.json"))
  check(pixels==expected,"all96decoded sprite pixels match checkout exactly")
  var report:={"passed":failures.is_empty(),"failures":Array(failures),"decoded_sprite_count":pixels.size(),"pixels_match_checkout":pixels==expected,"limits":"Native isolated resourcepack load; not a WebGL/browser or phone run."}
  FileAccess.open(OUT+"pack-checks-v1.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
 print("%s directional bandana resourcepack%s"%["PASS" if failures.is_empty() else "FAIL"," reference" if reference else ""])
 for failure in failures: push_error(failure)
 quit(0 if failures.is_empty() else 1)
