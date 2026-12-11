extends SceneTree
## Pack the shared botanical studies and native river details. No map-sized regions.
var library := {}
var data := {"assets": {}, "maps": {}}
var source: String
var layers: Array
var output: String

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DirAccess.make_dir_absolute(args[1]) != OK:
		quit(1)
		return
	source = args[0] + "/../live-kit/"
	output = args[1]
	data.maps = JSON.parse_string(FileAccess.get_file_as_string(args[0]+"/placements.json"))
	var prior: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source+"kit.json")).assets
	var sandstone := Image.load_from_file(args[0]+"/sandstone/first-bites.png")
	for id in ["grass","fern","sumac","stone","gold-leaves","red-leaves","red-leaf","gold-leaf","contact","door-left","door-right"]:
		var pivot: Array = prior[id].pivot
		var piece := read(id)
		if id == "stone":
			cut_masonry(piece, sandstone)
		add(id,piece,Vector2i(pivot[0],pivot[1]))
	add("door-keyed",keyed_shutter(),Vector2i(47,102))
	tree("scarlet","scarlet-maple",239,[184,184,166,149,151,154,146,167,184,184])
	tree("copper","copper-maple",255,[191,193,167,164,171,150,156,180,195,195])
	tree("spruce","spruce",215,[213,213,202,192,183,183,192,202,213,213])
	var gate := read("housing")
	cut_arch(gate, sandstone)
	for part in [["roof",0,0,341,86],["left-post",0,86,124,136],["arch",124,86,94,136],["right-post",218,86,123,136]]:
		var rect := Rect2i(part[1],part[2],part[3],part[4])
		add(part[0],gate.get_region(rect),Vector2i(171,190)-rect.position)
	var earth := read("earth")
	var tile := repeatable(earth.get_region(Rect2i(72,86,576,576)),64)
	for i in 4:
		add("soil-"+str(i),tile.get_region(Rect2i(i%2*256,i/2*256,256,256)),Vector2i.ZERO)
	var offerings := Image.load_from_file(args[0]+"/altars/empty.png")
	offerings.convert(Image.FORMAT_RGBA8)
	# Each 4x cut has its fruit contact at (288, 192).
	for i in 3:
		var contact_y: int = [248,580,915][i]
		var slab := offerings.get_region(Rect2i(339,contact_y-192,576,384))
		slab.resize(144,96,Image.INTERPOLATE_LANCZOS)
		add("altar-"+str(i),slab,Vector2i(72,48))
	river_parts(Image.load_from_file(args[0]+"/../sources/portal-crossing.png"))
	for level in data.maps:
		compose(data.maps[level])
	pack()
	var manifest := FileAccess.open(output+"/kit.json",FileAccess.WRITE)
	manifest.store_string(JSON.stringify(data,"\t")+"\n")
	manifest.close()
	print("Packed ",library.size()," regions into a shared atlas")
	quit()

func read(id: String) -> Image:
	var image := Image.load_from_file(source+id+".png")
	image.convert(Image.FORMAT_RGBA8)
	return image

func add(id: String, image: Image, pivot: Vector2i) -> void:
	var area := Rect2i(Vector2i.ZERO,image.get_size()) if id.begins_with("door-") else image.get_used_rect()
	assert(area.has_area() and not library.has(id),id)
	library[id] = image.get_region(area)
	pivot -= area.position
	data.assets[id] = {"pivot":[pivot.x,pivot.y],"size":[area.size.x,area.size.y]}

func keyed_shutter() -> Image:
	# Five full-height oak boards. The middle board carries the lock at
	# (-1,-36) relative to the sill, matching the existing key contact.
	var wood := Image.create(94,102,false,Image.FORMAT_RGBA8)
	var edges := [0,17,35,59,77,94]
	for x in 94:
		var plank := 0
		while x >= edges[plank+1]:
			plank += 1
		var u: int = x-edges[plank]
		var span: int = edges[plank+1]-edges[plank]
		for y in 102:
			var dx := absf(x-46.5)
			var radius := Vector2(dx,minf(y-46.0,0.0)).length()
			if radius > 46.5:
				continue
			var knot := Vector2(u-8,(y-31-((plank*37)%53))*0.36).length()
			var grain := x+0.65*sin(y*0.10+plank)+1.6*exp(-knot*0.27)*sin(knot)
			var shade := 0.48+0.12*sin(grain*1.3)+0.07*sin(grain*3.2+y*0.13)
			shade += 0.14*sin(plank*5.1)+0.17*sin(y*0.041-0.6)
			if u == 0 or u == span-1:
				shade = -0.12
			elif u == 1:
				shade += 0.32
			var c := Color("#371d15").lerp(Color("#99502a"),snappedf(shade,0.08))
			# Continuous forged straps fasten all five boards to the same lift.
			if y in range(35,43) or y in range(88,96):
				var row := y-35 if y < 43 else y-88
				c = Color(["231512","a66a38","704126","603622","58301e","492719","281510","1b1010"][row])
				if absi(u-span/2) <= 1 and row >= 2 and row <= 5:
					c = Color("f4b655") if row == 2 else Color("362019")
			var rim := maxf(smoothstep(34,47,radius),smoothstep(93,102,y))
			wood.set_pixel(x,y,c.lerp(Color("#160f12"),0.84*rim))
	# A stepped brass plate with two rivets and a dark keyway.
	for y in range(-15,16):
		for x in range(-16,17):
			var dx := absi(x)
			var dy := absi(y)
			var edge := mini(mini(16-dx,15-dy),25-dx-dy)
			if edge < 0:
				continue
			var c := Color("ecaa46")
			if edge < 2:
				c = Color("190e0d")
			elif edge < 4:
				c = Color("ffdb84") if y < 1 else Color("86401d")
			elif edge == 4:
				c = Color("bb6827")
			if absi(dx-9) <= 1 and dy <= 1:
				c = Color("ffe194") if y == -1 else Color("75351b")
			if (dx <= 4 and dy <= 4 and dx+dy <= 7) or (y >= 4 and y <= 8 and dx <= 1+(y-4)/2):
				c = Color("241311")
			wood.set_pixel(46+x,66+y,c)
	return wood

func tree(id: String, art: String, foot: int, contour: Array) -> void:
	var original := read(art)
	var top := original.duplicate()
	var trunk := original.duplicate()
	var size := original.get_size()
	for x in size.x:
		var u := float(x)*(contour.size()-1)/size.x
		var split := roundi(lerpf(contour[int(u)],contour[int(u)+1],u-int(u)))
		for y in size.y:
			if y < split:
				trunk.set_pixel(x,y,Color.TRANSPARENT)
			else:
				top.set_pixel(x,y,Color.TRANSPARENT)
	var pivot := Vector2i(size.x/2,foot)
	add(id+"-trunk",trunk,pivot)
	add(id+"-crown",top,pivot)

func repeatable(image: Image, overlap: int) -> Image:
	# Blend only the overlap. The far edge leads into its original adjacent pixel.
	var size := image.get_size()-Vector2i.ONE*overlap
	for axis in 2:
		for i in overlap:
			var weight := 1.0-smoothstep(0,overlap,i)
			for k in image.get_size()[1-axis]:
				var p := Vector2i(i,k) if axis == 0 else Vector2i(k,i)
				var q := p
				q[axis] += size[axis]
				image.set_pixelv(p,image.get_pixelv(p).lerp(image.get_pixelv(q),weight))
	return image.get_region(Rect2i(Vector2i.ZERO,size))

func river_parts(master: Image) -> void:
	master.convert(Image.FORMAT_RGBA8)
	var stream := master.get_region(Rect2i(561,0,348,1024))
	# Preserve the painted current. Replace warm stones and shore pixels with
	# water from the same scanline before placing movable rocks on top.
	var water := Image.create(152,408,false,Image.FORMAT_RGBA8)
	for y in 408:
		var row := y+235
		for x in 152:
			var c := stream.get_pixel(84+x,row)
			var bend := x+21.0*sin(y*0.059)+9.0*sin(y*0.097)
			var current := smoothstep(0.0,1.0,0.52+0.32*sin(bend*0.083)+0.14*cos(bend*0.19))
			var fill := Color("0e2427").lerp(Color("294751"),snappedf(current,0.125))
			var weight := smoothstep(0.0,19.0,minf(x-25,126-x))
			for center in [Vector2(84,106),Vector2(107,207),Vector2(65,297),Vector2(65,405)]:
				weight *= smoothstep(24,36,Vector2(x,y).distance_to(center))
			if c.b8 <= c.r8+9 or c.g8 < c.r8+6:
				weight = 0.0
			water.set_pixel(x,y,fill.lerp(c,weight))
	for y in 24:
		for x in 152:
			water.set_pixel(x,y,water.get_pixel(x,y).lerp(water.get_pixel(x,y+384),1.0-smoothstep(0,24,y)))
	# Taper the wet margin under each bank, including the vertical tile joins.
	for row in 384:
		for x in 152:
			var edge := minf(x,151-x)
			var c := water.get_pixel(x,row)
			c.a = smoothstep(1,16,edge+3*sin(TAU*row/96.0))
			water.set_pixel(x,row,c)
	for i in 2:
		add("water-"+str(i),water.get_region(Rect2i(0,i*192,152,192)),Vector2i(76,0))
	for i in 3:
		var rect: Rect2i = [Rect2i(145,326,49,35),Rect2i(131,519,39,28),Rect2i(150,714,52,34)][i]
		var rock := stream.get_region(rect)
		for y in rect.size.y:
			for x in rect.size.x:
				var c := rock.get_pixel(x,y)
				if c.b8 > c.r8+8 and c.g8 > c.r8:
					rock.set_pixel(x,y,Color.TRANSPARENT)
		add("pebble-"+str(i),rock,rect.size/2)
	# Individual mossy outcrops. Both outer silhouettes and wet edges are masked.
	var cuts := [
		[60,225,[[0,9],[22,0],[46,15],[64,48],[68,78],[51,104],[29,86],[26,58],[9,42]]],
		[74,318,[[16,0],[45,14],[53,42],[37,75],[44,98],[25,110],[7,91],[12,55],[5,33]]],
		[187,334,[[28,0],[51,12],[49,45],[39,68],[51,94],[27,114],[4,92],[1,50]]],
		[191,219,[[34,5],[58,0],[53,37],[38,71],[42,94],[19,112],[7,89],[12,66],[0,50],[7,28]]],
		[50,617,[[35,0],[61,12],[74,40],[50,80],[35,116],[10,103],[1,73],[20,46]]]
	]
	for i in cuts.size():
		var cut: Array = cuts[i]
		var polygon := PackedVector2Array()
		for p in cut[2]:
			polygon.append(Vector2(p[0],p[1]))
		var bank := stream.get_region(Rect2i(cut[0],cut[1],80,120))
		for y in 120:
			for x in 80:
				var c := bank.get_pixel(x,y)
				if not Geometry2D.is_point_in_polygon(Vector2(x,y),polygon) or c.b8 > c.r8+7:
					bank.set_pixel(x,y,Color.TRANSPARENT)
		add("bank-"+str(i),bank,Vector2i(33,52))

func put(id: String,x: int,y: int,scale := 1.0,tint := "ffffff",flip := false) -> void:
	assert(library.has(id),id)
	layers.append([id,x,y,scale,tint,flip])

func compose(info: Dictionary) -> void:
	layers = []
	for tree_data in info.trees:
		var x := int(tree_data[1])
		var y := int(tree_data[2])
		var size := float(tree_data[3])
		put("contact",x,y,1.68*size)
		for part in ["-trunk","-crown"]:
			put(tree_data[0]+part,x,y,size,tree_data[4],x%3==0)
	if info.has("river"):
		var r: Dictionary = info.river
		for i in int(r.rows):
			put("water-"+str(i%2),r.center,r.top+i*192)
		for side in [-1,1]:
			for i in 16:
				var n: int = [1,3,4,2,0,3,1,2,4,1,3,0,2,4,3,1][(i+(5 if side==1 else 0))%16]
				var x : int = int(r.center)+side*(66+roundi(5*sin(i*1.7+side)))
				var y : int = i*68+side*11
				put("bank-"+str(n),x,y,1.04+0.09*sin(i*2.3),"e8d5ae" if i%3==1 else "ffffff",(n in [2,3]) != (side==1))
		for i in r.stones.size():
			put("pebble-"+str(i%3),r.stones[i][0],r.stones[i][1],1.0,"ffffff",i%2==1)
	var sill: Array = info.sill
	for id in ["contact","left-post","right-post","arch","roof"]:
		put(id,sill[0],sill[1])
	for prop in info.props:
		if prop[0] in ["fern","grass","sumac","stone"]:
			put("contact",prop[1],prop[2],prop[3]*0.8)
		var color := "ffffff"
		if prop[0] in ["grass","fern"]:
			color = ["dbc47f","c8b279","f4dfa6"][int(prop[1])%3]
		if prop[0].begins_with("pebble"):
			color = "e4b582"
		put(prop[0],prop[1],prop[2],prop[3],color,int(prop[1])%3==0)
	# Sort once at bake time by the ground pivot, never by the animated tip.
	# Preserve insertion order at equal depth (trunk/crown and gate parts).
	var ground := []
	var rows := {}
	for layer in layers:
		var id: String = layer[0]
		if id.begins_with("water-") or id == "contact":
			ground.append(layer)
			continue
		var depth: int = layer[2]
		if not rows.has(depth):
			rows[depth] = []
		rows[depth].append(layer)
	var depths := rows.keys()
	depths.sort()
	for depth in depths:
		ground.append_array(rows[depth])
	info.layers = ground
	info.erase("trees")
	info.erase("props")
	info.erase("river")

func pack() -> void:
	var ids := library.keys()
	ids.sort_custom(func(a,b): return library[a].get_height() > library[b].get_height())
	var atlas := Image.create(2048,1024,false,Image.FORMAT_RGBA8)
	var x := 6
	var y := 6
	var row := 0
	for id in ids:
		var art: Image = library[id]
		var size := art.get_size()
		if x+size.x+6 > atlas.get_width():
			x = 6
			y += row+12
			row = 0
		assert(y+size.y+6 <= atlas.get_height())
		atlas.blit_rect(art,Rect2i(Vector2i.ZERO,size),Vector2i(x,y))
		data.assets[id].xy = [x,y]
		row = maxi(row,size.y)
		x += size.x+12
	atlas.crop(atlas.get_width(),y+row+6)
	if atlas.save_png(output+"/atlas.png") != OK:
		quit(1)


func cut_arch(gate: Image, painting: Image) -> void:
	# Match the 94 px opening. Keep the original panel recess and soil below the sill.
	for y in range(65, 190):
		for x in range(101, 241):
			var radius := Vector2(x + 0.5 - 171, minf(y + 0.5 - 135, 0)).length()
			if radius >= 47 and radius < 69:
				gate.set_pixel(x, y, painting.get_pixel(x + 533, y + 78))


func cut_masonry(ruin: Image, painting: Image) -> void:
	# Trace the three dressed blocks left of the gate in the populated painting.
	var outline := PackedVector2Array([
		Vector2(19,62), Vector2(29,56), Vector2(60,55), Vector2(72,61),
		Vector2(72,85), Vector2(79,85), Vector2(79,77), Vector2(87,72),
		Vector2(109,72), Vector2(116,77), Vector2(116,100), Vector2(94,105),
		Vector2(94,114), Vector2(58,116), Vector2(46,110), Vector2(46,105),
		Vector2(33,106), Vector2(19,98)])
	for y in range(55,117):
		for x in range(19,117):
			if not Geometry2D.is_point_in_polygon(Vector2(x,y), outline):
				continue
			var dest := Vector2i(x-2,y-31)
			var old := ruin.get_pixelv(dest)
			if y > 96 and old.g > old.r * 0.83 and old.b < old.g * 0.45:
				continue
			ruin.set_pixelv(dest, painting.get_pixel(x+450,y+125))
