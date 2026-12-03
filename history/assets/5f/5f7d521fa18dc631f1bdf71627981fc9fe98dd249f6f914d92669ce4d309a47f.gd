extends SceneTree
## Extract only new cloth paint from the assembled v5 master; never snake pixels.
const INPUT:="res://art/source/round-61-bandana-study/assembled-cloth-v2.png"
const SOURCE:="res://art/source/round-62-bandana-game/"
const OUT:="res://art/exports/charlie-bandana-assembled-v6/"

func fabric(color: Color) -> bool:
	return color.r>0.12 and color.r>color.g*1.18 and color.r>color.b*1.08

func cut(image: Image,rect: Rect2i) -> Image:
	var result:=image.get_region(rect)
	result.convert(Image.FORMAT_RGBA8)
	var width:=result.get_width()
	var height:=result.get_height()
	var mask:=PackedByteArray()
	mask.resize(width*height)
	for y in height:
		for x in width:
			if fabric(result.get_pixel(x,y)): mask[y*width+x]=1
	# Preserve enclosed dark creases; remove the outside skin/background.
	var outside:=PackedByteArray()
	outside.resize(width*height)
	var queue:=PackedInt32Array()
	for y in height:
		for x in width:
			if (x==0 or y==0 or x==width-1 or y==height-1) and mask[y*width+x]==0:
				outside[y*width+x]=1
				queue.append(y*width+x)
	var cursor:=0
	while cursor<queue.size():
		var here:=queue[cursor]
		cursor+=1
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var point: Vector2i=Vector2i(here%width,here/width)+step
			if point.x<0 or point.y<0 or point.x>=width or point.y>=height: continue
			var next: int=point.y*width+point.x
			if outside[next]==0 and mask[next]==0:
				outside[next]=1
				queue.append(next)
	for y in height:
		for x in width:
			if outside[y*width+x]!=0: result.set_pixel(x,y,Color.TRANSPARENT)
	return result

func run() -> void:
	DirAccess.make_dir_recursive_absolute(SOURCE)
	DirAccess.make_dir_recursive_absolute(OUT)
	var master:=Image.load_from_file(INPUT)
	assert(master!=null)
	var triangle_rect:=Rect2i(1240,576,226,122)
	var knot_rect:=Rect2i(206,331,111,72)
	var triangle:=cut(master,triangle_rect)
	var knot:=cut(master,knot_rect)
	triangle.save_png(SOURCE+"triangle-extracted-v1.png")
	knot.save_png(SOURCE+"knot-extracted-v1.png")
	triangle.resize(42,33,Image.INTERPOLATE_NEAREST)
	knot.resize(24,18,Image.INTERPOLATE_NEAREST)
	# Reuse the curved pink/rust fold's actual pigment as the collar material.
	# x is neck-longitudinal; y is cross-neck. No gold/skin is in this strip.
	var wrap:=Image.create(27,78,false,Image.FORMAT_RGBA8)
	for y in wrap.get_height():
		var across: float=(float(y)+0.5)/78.0
		var raw_x:=1265.0+across*185.0
		for x in wrap.get_width():
			var raw_y:=549.0+sin(across*PI)*25.0+(float(x)+0.5)/27.0*23.0
			var color:=master.get_pixel(roundi(raw_x),roundi(raw_y))
			if not fabric(color):
				for offset in range(1,20):
					var candidate:=master.get_pixel(roundi(raw_x),roundi(raw_y)+offset)
					if fabric(candidate):
						color=candidate
						break
			assert(fabric(color))
			wrap.set_pixel(x,y,color)
	wrap.save_png(SOURCE+"wrap-fold-sampled-v1.png")
	var templates:={"wrap":wrap,"triangle":triangle,"knot":knot}
	for part: String in templates:
		assert(templates[part].save_png(OUT+part+"-v1.png")==OK)
	var manifest:={"version":"assembled-v6","origin":INPUT,"origin_sha256":FileAccess.get_sha256(INPUT),"density":3.0,"neck_distance":30.0,"source_method":"Extract new coral/gold cloth from the assembled v5 master, nearest resize, continuous broad overlap between wrap and triangle. No old collar/tip assets and no head-index texture swaps.","triangle_crop":[1240,576,226,122],"knot_crop":[206,331,111,72],"parts":{}}
	for part: String in templates:
		manifest.parts[part]={"image":part+"-v1.png","size":[templates[part].get_width(),templates[part].get_height()],"sha256":FileAccess.get_sha256(OUT+part+"-v1.png")}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"\t")+"\n")
	print("PASS assembled-v6: new wrap fold, joined triangle, compact single knot from v5 master")
	quit()

func _initialize() -> void: call_deferred("run")
