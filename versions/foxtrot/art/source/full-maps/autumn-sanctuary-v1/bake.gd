extends SceneTree
## Standalone source compiler. No scene imports or runtime dependencies.
var output: String
var kit := {}
var catalog := {"assets": {}, "maps": {}}
var placements: Array
var failed := false

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DirAccess.dir_exists_absolute(args[1]):
		push_error("Expected study root and a new output directory")
		quit(1)
		return
	output = args[1]
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(1)
		return
	var root := args[0]
	var first := read(root + "/../first-bites-forest-directions-v1/autumn-sanctuary.png", Vector2i(1402,1122))
	var portal := read(root + "/sources/portal-crossing.png", Vector2i(1536,1024))
	var soil := read(root + "/sources/soil.png", Vector2i(1254,1254))
	var plants := read(root + "/sources/botanicals.png", Vector2i(1536,1024))
	if failed:
		quit(1)
		return
	catalog.maps = JSON.parse_string(FileAccess.get_file_as_string(root + "/placements.json"))
	if catalog.maps.size() != 2 or not catalog.maps.has_all(["first_bites","portal_crossing"]):
		quit(1)
		return
	botanicals(plants)
	# Isolate individual maple leaves from the transparent ground scatters.
	for hue in ["red", "gold"]:
		var region := Rect2i(22,0,33,24) if hue == "red" else Rect2i(16,0,24,18)
		var leaf: Image = kit[hue+"-leaves"].get_region(region)
		leaf.resize(14,roundi(14.0*region.size.y/region.size.x),Image.INTERPOLATE_NEAREST)
		asset(hue+"-leaf",leaf,Vector2i(7,5))
	gate(portal)
	soil.resize(1480,1480,Image.INTERPOLATE_NEAREST)
	asset("earth", soil.get_region(Rect2i(0,0,1440,1078)), Vector2i.ZERO)
	assemble(first, false)
	assemble(portal, true)
	var manifest := FileAccess.open(output + "/kit.json", FileAccess.WRITE)
	manifest.store_string(JSON.stringify(catalog, "\t") + "\n")
	manifest.close()
	print("Autumn bake · ", kit.size(), " assets, ", catalog.maps.size(), " maps")
	quit(1 if failed else 0)

func read(path: String, size: Vector2i) -> Image:
	var source := Image.load_from_file(path)
	if source == null or source.get_size() != size:
		failed = true
	else:
		source.convert(Image.FORMAT_RGBA8)
	return source

func save(name: String, art: Image) -> void:
	if art.save_png(output + "/" + name + ".png") != OK:
		failed = true

func asset(name: String, art: Image, pivot: Vector2i) -> void:
	if art.get_used_rect().has_area() == false or kit.has(name):
		push_error("Invalid sprite " + name)
		failed = true
	kit[name] = art
	catalog.assets[name] = {"pivot":[pivot.x,pivot.y], "size":[art.get_width(),art.get_height()]}
	save(name, art)

func place(name: String, x: int, y: int) -> void:
	if not kit.has(name):
		push_error("Missing placement " + name)
		failed = true
	placements.append([name,x,y])

func botanicals(sheet: Image) -> void:
	var names := ["scarlet-maple","copper-maple","spruce","sumac","stone","fern","grass","red-leaves","gold-leaves"]
	var widths := [292,310,211,165,132,130,82,72,58]
	var columns := [0,528,1030,1536]
	var rows := [0,464,744,1024]
	for i in names.size():
		var col := i % 3
		var row := floori(i / 3.0)
		var region := Rect2i(columns[col],rows[row],columns[col+1]-columns[col],rows[row+1]-rows[row])
		var sprite := sheet.get_region(region)
		for y in sprite.get_height():
			for x in sprite.get_width():
				var c := sprite.get_pixel(x,y)
				c.a = 1.0 if c.a > 0.50 else 0.0
				sprite.set_pixel(x,y,c)
		sprite = sprite.get_region(sprite.get_used_rect())
		sprite.resize(widths[i],roundi(float(sprite.get_height())*widths[i]/sprite.get_width()),Image.INTERPOLATE_NEAREST)
		asset(names[i],sprite,Vector2i(widths[i]/2,roundi(sprite.get_height()*0.89)))
	var shadow := Image.create(150,34,false,Image.FORMAT_RGBA8)
	for y in 34:
		for x in 150:
			var radius := Vector2((x-75)/75.0,(y-17)/17.0).length()
			shadow.set_pixel(x,y,Color(0.075,0.024,0.035,0.47*(1.0-smoothstep(0.2,1.0,radius))))
	asset("contact",shadow,Vector2i(75,17))

func gate(source: Image) -> void:
	# Original Portal Crossing pixel coordinates. The arch stays fixed as the leaves part.
	var bounds := Rect2i(855,52,341,222)
	var shell := source.get_region(bounds)
	var contour := PackedVector2Array([Vector2(895,103),Vector2(927,101),Vector2(984,74),
		Vector2(985,58),Vector2(1068,58),Vector2(1069,75),Vector2(1127,102),Vector2(1157,102),
		Vector2(1147,124),Vector2(1130,125),Vector2(1121,153),Vector2(1130,206),
		Vector2(1180,252),Vector2(1127,252),Vector2(1094,244),Vector2(1055,247),
		Vector2(948,246),Vector2(863,260),Vector2(914,220),Vector2(931,192),
		Vector2(931,144),Vector2(919,140),Vector2(915,124),Vector2(899,120)])
	var panels := Image.create(94,102,false,Image.FORMAT_RGBA8)
	for y in bounds.size.y:
		for x in bounds.size.x:
			var p := Vector2i(x,y) + bounds.position
			if not Geometry2D.is_point_in_polygon(p,contour):
				shell.set_pixel(x,y,Color.TRANSPARENT)
			elif p.x >= 979 and p.x < 1073 and p.y >= 140 and p.y < 242:
				var rel := p - Vector2i(979,140)
				if rel.y >= 46 or Vector2(rel.x-47,rel.y-46).length() <= 46.0:
					panels.set_pixelv(rel,source.get_pixelv(p))
					shell.set_pixel(x,y,Color("160f11"))
	asset("housing",shell,Vector2i(171,190))
	asset("door-left",panels.get_region(Rect2i(0,0,47,102)),Vector2i(47,102))
	asset("door-right",panels.get_region(Rect2i(47,0,47,102)),Vector2i(0,102))

func is_maple(c: Color) -> bool:
	return c.r8 > 95 and c.r8-c.g8 > 51 and c.r8 > c.b8*2.7

func split_crown(piece: Image, area: Rect2i, name: String, pos: Vector2i) -> void:
	# Keep bark fixed. Fill behind dense leaf interiors with deep autumn shade,
	# and let the real ground show through where the silhouette moves.
	var crown := Image.create(area.size.x,area.size.y,false,Image.FORMAT_RGBA8)
	var original := piece.get_region(area)
	for y in area.size.y:
		for x in area.size.x:
			var color := original.get_pixel(x,y)
			if color.a == 0.0 or not is_maple(color):
				continue
			color.a = 1.0
			crown.set_pixel(x,y,color)
			# The underpaint must stay outside the maple key where two masks meet.
			var inside := x >= 3 and x+3 < area.size.x \
				and is_maple(original.get_pixel(x-3,y)) and is_maple(original.get_pixel(x+3,y))
			piece.set_pixelv(area.position+Vector2i(x,y),Color("532317") if inside else Color.TRANSPARENT)
	var pivot := Vector2i(area.size.x/2, area.size.y)
	asset(name,crown,pivot)
	var foot := pos+area.position+pivot
	place(name,foot.x,foot.y)

func extract(source: Image, name: String, bounds: Rect2i, offset: Vector2i, river: bool, part: String) -> void:
	var piece := source.get_region(bounds)
	for y in piece.get_height():
		for x in piece.get_width():
			var p := Vector2i(x,y) + bounds.position
			var edge := 1.0
			match part:
				"north":
					edge = 1.0-smoothstep(255,300,p.y)
					var center := 1026 if river else 701
					edge *= smoothstep(135,180,abs(p.x-center))
				"south":
					edge = smoothstep(755,781,p.y) if river else smoothstep(812,844,p.y)
					# Exclude the concept snake but retain the complete south maple.
					if not river and p.x >= 178 and p.x < 416:
						edge *= smoothstep(858,877,p.y)
				"west":
					edge = 1.0-smoothstep(190,258,p.x)
					if not river and p.y > 674:
						edge *= 1.0-smoothstep(141,180,p.x)
				"east":
					edge = smoothstep(source.get_width()-256,source.get_width()-178,p.x)
				"stream":
					# Keep the two painted vortices off the bank cut at midstream.
					var middle := smoothstep(325,418,p.y)*(1.0-smoothstep(560,664,p.y))
					var left := lerpf(561,626,middle)
					var right := lerpf(909,811,middle)
					edge = smoothstep(left,left+21,p.x)*(1.0-smoothstep(right-15,right,p.x))
			# The channel owns its full length, including both border crossings.
			if river and part in ["north","south"] and p.x >= 601 and p.x < 835:
				edge = 0.0
			if edge < 1.0:
				var color := piece.get_pixel(x,y)
				if edge > 0.0 and is_maple(color) and part in ["west","east","south"] \
						and (part == "south" or edge > 0.055):
					edge = 1.0
				color.a = edge
				piece.set_pixel(x,y,color)
	var pos := bounds.position + offset
	var base_index := placements.size()
	var crowns: Array = catalog.maps["portal_crossing" if river else "first_bites"].crowns.get(part,[])
	for index in crowns.size():
		var rect: Array = crowns[index]
		var area := Rect2i(rect[0],rect[1],rect[2],rect[3])
		split_crown(piece,area,name+"-crown-"+str(index),pos)
	if name == "first_bites-south":
		# Probe the original fade band in the central maple at full resolution.
		var crown: Image = kit["first_bites-south-crown-0"]
		for row in [870,885,894,908]:
			var point := Vector2i(700,row)
			if crown.get_pixelv(point-bounds.position-Vector2i(crowns[0][0],crowns[0][1])) != source.get_pixelv(point):
				push_error("Lost opaque maple at " + str(point))
				failed = true
	asset(name,piece,Vector2i.ZERO)
	# The cutouts must draw above their fixed branch layer.
	placements.insert(base_index,[name,pos.x,pos.y])

func assemble(source: Image, river: bool) -> void:
	var name := "portal_crossing" if river else "first_bites"
	var size := Vector2i(1440,954) if river else Vector2i(1360,1078)
	var origin := Vector2i(255,260) if river else Vector2i(277,260)
	var center := 968 if river else 680
	var offset := Vector2i(-58,-34) if river else Vector2i(-21,-22)
	placements = []
	place("earth",0,0)
	var width := source.get_width()
	var height := source.get_height()
	var south := 755 if river else 812
	# Edge groups retain the source's intertwined roots and adjacent leaves.
	extract(source,name+"-west",Rect2i(0,0,258,height),offset,river,"west")
	extract(source,name+"-east",Rect2i(width-256,0,256,height),offset,river,"east")
	extract(source,name+"-south",Rect2i(0,south,width,height-south),offset,river,"south")
	extract(source,name+"-north",Rect2i(0,0,width,300),offset,river,"north")
	if river:
		extract(source,"riverbank",Rect2i(561,0,348,height),offset+Vector2i(24,0),true,"stream")
	place("scarlet-maple",center-68,162)
	place("copper-maple",center+98,176)
	place("contact",center,258)
	place("housing",center,260)
	for item in catalog.maps[name].details:
		if item[0] in ["stone","spruce","sumac","fern","grass"]:
			place("contact",item[1],item[2])
		place(item[0],item[1],item[2])
	var info: Dictionary = catalog.maps[name]
	info["canvas"] = [size.x,size.y]
	info.erase("crowns")
	info["layers"] = placements
	info["origin"] = [origin.x,origin.y]
	info["sill"] = [center,260]
	info["source_translation"] = [offset.x,offset.y]
	info["door_layers"] = ["door-left","door-right"]
	info.erase("details")
