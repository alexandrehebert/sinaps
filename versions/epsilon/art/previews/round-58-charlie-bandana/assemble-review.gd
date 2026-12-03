extends SceneTree
const OUT:="res://art/previews/round-58-charlie-bandana/"
const Read:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
func _initialize() -> void:
 var source:=Read.read_image("res://art/exports/arena-review-v4/charlie-east-finish-v1.png")
 source.resize(roundi(source.get_width()*0.75),roundi(source.get_height()*0.75),Image.INTERPOLATE_NEAREST)
 var reference:=Image.create(104,72,false,Image.FORMAT_RGBA8)
 reference.fill(Color.TRANSPARENT)
 reference.blit_rect(source,Rect2i(227,0,80,42),Vector2i(0,13))
 var previous:=Read.read_image("res://art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v2.png").get_region(Rect2i(40,24,104,72))
 var revised:=Read.read_image(OUT+"headings-dressed-above-bare-final-v1.png").get_region(Rect2i(40,24,104,72))
 var sheet:=Image.create(1248,288,false,Image.FORMAT_RGBA8)
 sheet.fill(Color(0.10,0.09,0.12,1))
 var column:=0
 for image: Image in [reference,previous,revised]:
  image.resize(416,288,Image.INTERPOLATE_NEAREST)
  sheet.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(column*416,0))
  column+=1
 sheet.save_png(OUT+"reference-previous-revised-4x-v1.png")
 revised.save_png(OUT+"east-detail-4x-v1.png")
 print("PASS nearest4x reference / rejected / revised comparison")
 quit()
