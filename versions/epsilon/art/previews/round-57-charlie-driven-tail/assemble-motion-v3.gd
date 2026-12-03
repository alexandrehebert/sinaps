extends SceneTree
const OUT := "res://art/previews/round-57-charlie-driven-tail/"
func _initialize() -> void:
	var folder:="/tmp/sinaps-driven-tail-comparison-v3"
	DirAccess.make_dir_recursive_absolute(folder)
	var strip:=Image.create(1152,384,false,Image.FORMAT_RGBA8)
	strip.fill(Color("241d2a"))
	for i in range(240):
		var composite:=Image.create(768,384,false,Image.FORMAT_RGBA8)
		for col in range(2):
			var version: String=["before-v1","after-v3"][col]
			var image:=Image.new()
			assert(image.load_png_from_buffer(FileAccess.get_file_as_bytes("/tmp/sinaps-driven-tail-"+version+"/frame-%04d.png"%i))==OK)
			image.convert(Image.FORMAT_RGBA8)
			assert(image.get_size()==Vector2i(384,384))
			composite.blit_rect(image,Rect2i(0,0,384,384),Vector2i(col*384,0))
		var filename:=folder+"/frame-%04d.png"%i
		assert(not FileAccess.file_exists(filename))
		assert(composite.save_png(filename)==OK)
		if i in [12,36,60,84,108,132]:
			var index: int=[12,36,60,84,108,132].find(i)
			var crop:=composite.get_region(Rect2i(0,256,768,128))
			crop.resize(576,96,Image.INTERPOLATE_NEAREST)
			strip.blit_rect(crop,Rect2i(0,0,576,96),Vector2i((index%2)*576,(index/2)*128))
		if i==48:
			assert(not FileAccess.file_exists(OUT+"comparison-frame-048-v3.png"))
			assert(composite.save_png(OUT+"comparison-frame-048-v3.png")==OK)
	assert(not FileAccess.file_exists(OUT+"comparison-motion-strip-v3.png"))
	assert(strip.save_png(OUT+"comparison-motion-strip-v3.png")==OK)
	print("PASS comparison assembly:240before/after native pairs; no repainting or interpolation")
	quit()
