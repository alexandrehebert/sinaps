extends SceneTree
## Comparison layout only: retained source crop and exact native Godot pixels.
const OUT := "res://art/previews/round-53-charlie-grounded-tail/"
func _initialize() -> void:
	var source:=Image.load_from_file("res://art/previews/round-01/a-twilight-v1.png")
	var crop:=source.get_region(Rect2i(1115,440,85,90))
	crop.resize(340,360,Image.INTERPOLATE_NEAREST)
	var result:=Image.create(768,720,false,Image.FORMAT_RGBA8)
	result.fill(Color("241d2a"))
	result.blit_rect(crop,Rect2i(0,0,340,360),Vector2i(214,0))
	for row in range(2):
		var image:=Image.load_from_file(OUT+"map-tail-4x-"+["before-v1","after-v2"][row]+".png")
		result.blit_rect(image,Rect2i(0,0,768,160),Vector2i(0,376+row*176))
	var filename:=OUT+"reference-before-after-v2.png"
	assert(not FileAccess.file_exists(filename))
	assert(result.save_png(filename)==OK)
	print("PASS retained source / before / after comparison; crops and nearest enlargement only")
	quit()
