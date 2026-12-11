extends SceneTree
## Native sprite cuts from the full crossing and its clean material studies.
const SRC := "res://art/source/full-maps/autumn-sanctuary-v1/portal-crossing-study/"
const OUT := "res://debug/sluice/autumn/maple/sprites/"
var master: Image
var failed := false
var curtains: Array[PackedVector2Array] = []

func save_piece(id: String, part: Image, divisor := 1) -> void:
	if divisor > 1:
		part.resize(part.get_width()/divisor,part.get_height()/divisor,Image.INTERPOLATE_LANCZOS)
		part.fix_alpha_edges()
	if part.save_png(OUT + id + ".png") != OK:
		failed = true
		push_error(id)

func cut(id: String, coords: Array) -> void:
	var path := PackedVector2Array()
	for i in range(0,coords.size(),2):
		path.append(Vector2(coords[i],coords[i+1]))
	var box := Rect2i(path[0],Vector2i.ZERO)
	for point in path:
		box = box.expand(point)
	var image := Image.create_empty(box.size.x,box.size.y,false,Image.FORMAT_RGBA8)
	for y in box.size.y:
		for x in box.size.x:
			var p := box.position + Vector2i(x,y)
			if Geometry2D.is_point_in_polygon(Vector2(p)+Vector2(0.5,0.5),path):
				var exposed := true
				if id == "falls_ledge":
					for curtain in curtains:
						if Geometry2D.is_point_in_polygon(Vector2(p)+Vector2(0.5,0.5),curtain):
							exposed = false
				if exposed:
					image.set_pixel(x,y,master.get_pixelv(p))
	if id in ["falls_upper", "falls_lower"]:
		curtains.append(path)
	save_piece(id,image)

func _initialize() -> void:
	master = Image.load_from_file(SRC+"portal-crossing-pines.png")
	var sheet := Image.load_from_file(SRC+"pines.png")
	var water := Image.load_from_file(SRC+"current.png")
	if master.get_size()!=Vector2i(1540,1021) or sheet.get_size()!=Vector2i(1536,1024) or water.get_size()!=Vector2i(1024,1536):
		push_error("Register contours against the approved sources")
		quit(1)
		return
	for part in [["pine_crown",0,0,600,520],["pine_trunk",0,520,600,500],
			["fir_crown",600,0,330,510],["fir_trunk",600,520,330,480],
			["pine_spray",930,0,606,510],["pine_limb",930,520,606,480]]:
		save_piece(part[0],sheet.get_region(Rect2i(part[1],part[2],part[3],part[4])),2)
	# Sample the large pine directly from the source, preserving the root pivot.
	for part in [["tall_pine_crown",0,520],["tall_pine_trunk",520,500]]:
		var piece := sheet.get_region(Rect2i(0,part[1],600,part[2]))
		piece.resize(360,part[2]*3/5,Image.INTERPOLATE_LANCZOS)
		save_piece(part[0],piece)
	save_piece("current",water,6)
	# Two overhangs, stone shelves and falling curtains share a local origin.
	cut("falls_upper",[713,120,721,110,734,107,749,98,744,113,744,159,753,175,772,177,761,183,734,190,706,186,685,178,703,173,711,161])
	cut("falls_lower",[704,191,720,197,747,189,746,223,753,244,771,253,790,262,760,272,722,278,692,271,665,262,691,253,703,242])
	cut("falls_ledge",[596,181,618,154,645,146,660,136,679,112,702,97,730,86,773,97,796,135,823,151,832,175,816,198,830,212,813,244,782,263,759,257,740,249,704,253,679,263,659,265,644,242,613,224,600,212])
	cut("bank_bend",[590,309,601,300,600,291,613,283,626,281,640,267,653,265,666,275,670,292,649,310,641,321,646,354,643,364,627,354,619,335,604,334,592,326])
	cut("bank_lip",[768,344,775,321,790,312,805,309,817,315,831,329,823,344,811,349,804,363,794,368,779,362,768,356])
	cut("bank_wall",[773,643,782,628,796,618,813,614,830,617,836,625,821,634,818,651,843,653,857,659,864,680,856,705,849,720,824,731,810,756,796,733,793,703,774,685,769,672])
	cut("bank_step",[772,459,783,446,797,439,815,442,809,460,821,473,813,495,803,516,793,519,772,503,767,492])
	cut("bank_shelf",[608,678,620,657,637,643,643,621,658,615,675,622,681,641,672,658,651,672,633,700,635,713,619,708,608,695])
	cut("river_stone",[728,436,736,425,749,420,762,424,771,433,778,439,769,446,747,450,733,445])
	cut("river_pebble",[689,538,696,525,711,517,723,524,732,536,725,544,708,547,695,544])
	print("Portal Crossing pieces extracted")
	quit(int(failed))
