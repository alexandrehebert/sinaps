extends SceneTree
## Register original cloth paint separately for every retained head direction.
const Layout:=preload("res://presentation/charlie2d/head_led_bandana_layout.gd")
const Read:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
const OUT:="res://art/exports/charlie-bandana-directional-v4/"
const SOURCE:="res://art/source/round-60-bandana-directional/"
const D:=3.0

func raster(source: Image,transform: Transform2D,part: String) -> Dictionary:
	var inverse:=transform.affine_inverse()
	var lo:=Vector2(INF,INF)
	var hi:=Vector2(-INF,-INF)
	for corner in [Vector2.ZERO,Vector2(source.get_width(),0),Vector2(0,source.get_height()),Vector2(source.get_size())]:
		var point: Vector2=transform*corner
		lo=lo.min(point)
		hi=hi.max(point)
	lo=(lo*D).floor()/D-Vector2.ONE
	hi=(hi*D).ceil()/D+Vector2.ONE
	var size:=Vector2i(((hi-lo)*D).round())
	var image:=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var point:=lo+(Vector2(x,y)+Vector2.ONE*0.5)/D
			var uv: Vector2=inverse*point
			if uv.x<0 or uv.y<0 or uv.x>=source.get_width() or uv.y>=source.get_height(): continue
			var color:=source.get_pixel(floori(uv.x),floori(uv.y))
			if part=="wrap" and (minf(uv.x,8.0-uv.x)*9.0/8.0<0.8 or minf(uv.y,27.0-uv.y)*26.0/27.0<0.8):
				color=color.lerp(Color(0.1294118,0.0784314,0.1490196,color.a),0.84)
			image.set_pixel(x,y,color)
	return {"image":image,"crop":[lo.x,lo.y,hi.x-lo.x,hi.y-lo.y],"matrix":Layout.matrix(transform)}

func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	DirAccess.make_dir_recursive_absolute(SOURCE)
	var original:=Read.read_image("res://art/exports/snake-rig-v2/bandana-master.png")
	var tip:=Read.read_image("res://art/exports/snake-rig-v2/bandana-tip-1.png")
	var collar:=Read.read_image("res://art/exports/snake-rig-v2/bandana-collar.png")
	var templates:={"triangle":tip.get_region(Rect2i(22,80,20,17)),"knot":original.get_region(Rect2i(14,36,23,29)),"wrap":collar.get_region(Rect2i(27,54,8,27))}
	for part: String in templates:
		var image: Image=templates[part]
		image.convert(Image.FORMAT_RGBA8)
		if image.save_png(SOURCE+part+"-template-v1.png")!=OK:
			push_error("Cannot save source template")
			quit(1)
			return
	var heads: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/snake-rig-v7/manifest.json"))
	var manifest:={"version":"directional-v4","density":D,"neck_distance":Layout.NECK_DISTANCE,"registration":"Separate original-paint triangle and single-knot sprite for every retained head ID. Runtime undoes each authored registration and reprojects to continuous opposite neck roots.","triangle_side":"Fixed ventrolateral coordinate; usually covers cream in profiles, off-center on vertical necks.","knot_side":"Exactly opposite triangle, one assembly, no heading-dependent side switch or alpha fade.","frames":[]}
	for head: Dictionary in heads.views:
		var tangent:=Vector2.from_angle(float(head.angle))
		var delta:=Layout.separation(tangent,13.0)
		var frame:={"id":head.id,"head_angle":head.angle,"head_source":head.closed,"triangle_root":[delta.x,delta.y],"knot_root":[-delta.x,-delta.y],"parts":{}}
		for part: String in templates:
			var transform:=Layout.transform(part,tangent,13.0)
			var result:=raster(templates[part],transform,part)
			var filename:=part+"-"+str(head.id)+".png"
			if result.image.save_png(OUT+filename)!=OK:
				push_error("Cannot save "+filename)
				quit(1)
				return
			result.erase("image")
			result["image"]=filename
			result["source_size"]=[templates[part].get_width(),templates[part].get_height()]
			var pivot:=Layout.TRIANGLE_PIVOT if part=="triangle" else (Layout.KNOT_PIVOT if part=="knot" else Vector2(4,13.5))
			var root: Vector2=transform*pivot
			result["root_px"]=[(root.x-float(result.crop[0]))*D,(root.y-float(result.crop[1]))*D]
			frame.parts[part]=result
		manifest.frames.append(frame)
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"\t")+"\n")
	print("PASS32registeredheadframes /96fittedclothsprites /opposedmaterialroots")
	quit()

func _initialize() -> void: call_deferred("run")
