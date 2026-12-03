extends SceneTree
const OUT:="res://art/previews/round-60-bandana-directional/"
func _initialize() -> void:
 var sheet:=Image.create(1536,256,false,Image.FORMAT_RGBA8)
 sheet.fill(Color(0.10,0.08,0.12,1))
 var indices:=[0,10,20,30,40,50,60,71]
 for route in [0,1]:
  for slot in indices.size():
   var image:=Image.load_from_file("/tmp/sinaps-bandana-directional-v1/native/frame-%04d.png"%(route*72+indices[slot]))
   image.convert(Image.FORMAT_RGBA8)
   sheet.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(slot*192,route*128))
 sheet.resize(3072,512,Image.INTERPOLATE_NEAREST)
 sheet.save_png(OUT+"opposite-turns-strip-nearest2x-v1.png")
 var source:=Image.load_from_file(OUT+"native32-dressed-above-bare-v1.png")
 var east:=source.get_region(Rect2i(56,48,104,72))
 east.resize(416,288,Image.INTERPOLATE_NEAREST)
 east.save_png(OUT+"east-detail-nearest4x-v1.png")
 print("PASS sampled opposite-turn strip and East detail; nearest only")
 quit()
