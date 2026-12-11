extends SceneTree
## Sprite extraction only. No map positions, composite textures or motion data.
const SOURCE := "res://art/source/full-maps/autumn-sanctuary-v1/"
const SHEETS := SOURCE + "maple-kit/sources/"
const STUDY := SOURCE + "maple-sanctuary-study/"
const OUTPUT := "res://debug/sluice/autumn/maple/sprites/"
var failed := false
var count := 0

func _initialize() -> void:
	var master := _read(STUDY + "first-bites.png")
	var bare := _read(STUDY + "underpaint.png")
	if master.get_size() != Vector2i(1409,1117) or bare.get_size() != master.get_size():
		push_error("The altar and gate outlines require the original 1409 × 1117 registration.")
		quit(1)
		return
	_save("soil", _read(SHEETS + "soil.png"))
	# A sheet slot only supplies a silhouette. Pivot and depth belong to the component.
	var crowns := _read(SHEETS + "crowns.png")
	var names := ["amber","crimson","rust","gold","garnet","copper"]
	for i in 6:
		_slot(crowns, Rect2i(i%2*627, [60,443,841][i >> 1], 627, 351), "crown_"+names[i], 314)
	var wood := _read(SHEETS + "wood.png")
	_slot(wood, Rect2i(0,0,620,495), "trunk_curl", 258)
	_slot(wood, Rect2i(700,0,708,495), "trunk_fork", 300)
	_slot(wood, Rect2i(0,510,526,575), "trunk_lean", 220)
	_slot(wood, Rect2i(526,510,882,575), "trunk_elder", 644)
	var props := _read(SHEETS + "props.png")
	var prop_names := ["block","column","tablet","boulder","bracken","fern","fan","frond",
		"sedge","tuft","bush","sapling","scarlet","tangerine","honey","curled"]
	var widths := [60,45,79,81,121,90,115,132,42,55,98,81,31,30,24,22]
	for i in 16:
		var x := [0,321,619,942,1254]
		var y := [0,307,620,920,1254]
		var col := i%4
		var row := i >> 2
		_slot(props, Rect2i(x[col],y[row],x[col+1]-x[col],y[row+1]-y[row]),prop_names[i],widths[i])
	# Trace the empty tops, bevels and engraved faces, excluding the surrounding litter.
	_cut(bare,"terrace",[436,434,468,415,530,415,562,433,562,459,534,479,466,479,436,462])
	_cut(bare,"plinth",[840,437,867,417,927,417,954,438,954,461,931,479,864,479,840,461])
	_cut(bare,"dais",[648,682,678,662,732,662,761,682,761,706,735,723,675,723,648,706])
	_giant_maple(master)
	_gate(master)
	_sill_details(master)
	for spec in [["shade_tree",334,63],["shade_altar",150,26],["shade_prop",84,23],["shade_leaf",30,8],["shade_gate",355,53]]:
		_shadow(spec[0],spec[1],spec[2])
	print("Extracted ",count," independent Maple textures.")
	quit(1 if failed else 0)

func _read(path: String) -> Image:
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	return img

func _save(id: String, img: Image) -> void:
	if img.is_empty() or img.save_png(OUTPUT+id+".png") != OK:
		push_error("Cannot bake " + id)
		failed = true
	count += 1

func _slot(src: Image, box: Rect2i, id: String, width: int) -> void:
	var piece := src.get_region(box)
	# Remove almost transparent generation dust before measuring the silhouette.
	for y in piece.get_height():
		for x in piece.get_width():
			if piece.get_pixel(x,y).a < 0.35:
				piece.set_pixel(x,y,Color.TRANSPARENT)
	piece = piece.get_region(piece.get_used_rect())
	# Filter coverage and premultiplied color together. Transparent RGB and
	# Lanczos ringing otherwise leave light seams against the dark soil.
	piece.premultiply_alpha()
	piece.resize(width, roundi(float(width)*piece.get_height()/piece.get_width()), Image.INTERPOLATE_BILINEAR)
	for y in piece.get_height():
		for x in piece.get_width():
			var color := piece.get_pixel(x,y)
			piece.set_pixel(x,y,color / color.a if color.a >= 0.55 else Color.TRANSPARENT)
	_clean_outline(piece)
	_save(id,piece)

func _clean_outline(piece: Image) -> void:
	# Reuse local ink for neutral matte residue on a warm silhouette.
	var source := piece.duplicate() as Image
	var bounds := Rect2i(Vector2i.ZERO, piece.get_size())
	for y in piece.get_height():
		for x in piece.get_width():
			var at := Vector2i(x,y)
			var c := source.get_pixelv(at)
			if c.a == 0 or c.b8 < 55 or c.r8 - c.b8 > 92:
				continue
			var boundary := false
			var ink := Color.TRANSPARENT
			for dy in range(-1,2):
				for dx in range(-1,2):
					var point := at + Vector2i(dx,dy)
					if not bounds.has_point(point) or source.get_pixelv(point).a == 0:
						boundary = true
						continue
					var neighbor := source.get_pixelv(point)
					if neighbor.b < c.b and (ink.a == 0 or neighbor.b < ink.b):
						ink = neighbor
			if boundary:
				piece.set_pixelv(at, ink if ink.a > 0 else Color.TRANSPARENT)

func _cut(src: Image, id: String, points: Array) -> void:
	var outline := PackedVector2Array()
	var box := Rect2i(points[0],points[1],0,0)
	for i in range(0,points.size(),2):
		var p := Vector2i(points[i],points[i+1])
		outline.append(p)
		box = box.expand(p)
	var piece := Image.create_empty(box.size.x,box.size.y,false,Image.FORMAT_RGBA8)
	for y in box.size.y:
		for x in box.size.x:
			var p := box.position + Vector2i(x,y)
			if Geometry2D.is_point_in_polygon(Vector2(p)+Vector2(0.5,0.5),outline):
				piece.set_pixel(x,y,src.get_pixelv(p))
	if id.begins_with("giant_") or id.begins_with("post_") or id.begins_with("root_"):
		_bark_detail(piece)
	if id in ["terrace", "plinth", "dais"]:
		piece = _low_altar(piece, id)
	_save(id,piece)

func _low_altar(stone: Image, id: String) -> Image:
	# Keep the bevel and a narrow strip of unmarked stone at soil level.
	# Trace each diagonal edge independently to retain the facet angles.
	var profile: Vector4i = {
		"terrace": Vector4i(32, 94, 21, 39),
		"plinth": Vector4i(26, 89, 21, 38),
		"dais": Vector4i(28, 86, 21, 38),
	}[id]
	var width := stone.get_width()
	var slab := Image.create_empty(width, stone.get_height() - 18, false, Image.FORMAT_RGBA8)
	for x in width:
		var slope := minf(1.0, minf(float(x) / profile.x, float(width - 1 - x) / (width - 1 - profile.y)))
		var seam := roundi(lerpf(profile.z, profile.w, slope))
		for y in slab.get_height():
			var source := Vector2i(x, y if y < seam else y + 18)
			# The center of the original vertical face contains a carving.
			# Use the plain neighboring course across its entire footprint.
			if y >= seam and absi(x - (width >> 1)) <= 12:
				source.x += 13 if x >= (width >> 1) else -13
			slab.set_pixel(x,y,stone.get_pixelv(source))
	return slab

func _bark_detail(piece: Image) -> void:
	# Recover the painted ridges at native resolution. Exclude transparent
	# samples and limit contrast so silhouettes cannot acquire bright halos.
	var original := piece.duplicate() as Image
	var bounds := Rect2i(Vector2i.ZERO, piece.get_size())
	for y in piece.get_height():
		for x in piece.get_width():
			var at := Vector2i(x,y)
			var c := original.get_pixelv(at)
			if c.a == 0:
				continue
			var sum := 0.0
			var count := 0
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var sample := at + offset
				if bounds.has_point(sample) and original.get_pixelv(sample).a > 0:
					sum += original.get_pixelv(sample).get_luminance()
					count += 1
			if count > 0:
				var light := c.get_luminance()
				var ridge := light - sum / count
				var detail := clampf(ridge * smoothstep(0.008, 0.04, absf(ridge)) * 0.76, -0.05, 0.05)
				var gain := 1.0 + detail / maxf(light, 0.15)
				piece.set_pixelv(at, Color(c.r * gain, c.g * gain, c.b * gain, c.a).clamp())

func _sill_details(master: Image) -> void:
	# The doorway center is (270,40) in this native-scale detail study.
	var sill := master.get_region(Rect2i(434,240,540,78))
	_cut(sill,"root_west",[136,17,148,12,155,23,163,31,175,35,182,42,187,52,
		193,54,192,57,184,55,180,52,171,50,162,46,159,53,156,47,154,43,146,41,139,34])
	_cut(sill,"root_east",[374,56,378,46,383,39,392,32,399,28,402,20,414,21,409,33,
		401,39,396,47,390,52,386,55,379,57,376,54])
	_cut(sill,"root_runner",[35,60,39,56,44,55,48,52,53,52,58,46,62,43,68,39,
		77,34,88,31,93,36,85,43,79,49,71,50,63,54,58,54,55,57,48,56,45,60])
	_cut(sill,"root_tip",[357,60,360,56,364,54,368,53,368,55,363,57,360,61])
	_cut(sill,"moss_west",[160,15,169,18,173,23,177,22,181,29,185,31,182,33,
		189,34,195,38,188,38,190,43,195,41,201,43,203,47,208,45,212,46,216,42,
		221,41,219,46,224,47,228,50,221,49,218,52,212,49,205,49,198,47,193,47,
		191,43,185,45,181,41,177,35,172,34,167,31,160,27,166,26,170,28,166,21])
	_cut(sill,"moss_east",[317,54,322,51,326,51,329,47,335,48,333,44,340,42,343,39,
		348,38,351,42,347,44,343,43,340,47,347,50,341,50,337,49,334,54,329,55,327,53])
	_cut(sill,"moss_post",[360,34,362,26,367,23,366,18,371,20,377,15,382,15,388,11,
		397,10,400,15,394,21,388,22,382,26,379,24,375,34,373,30,371,26,368,27,367,34])

func _giant_maple(master: Image) -> void:
	# First Bites only. Local sill (469,280). Follow the negative space
	# around the roof and lintel so no architecture travels with the tree.
	var bark := master.get_region(Rect2i(235,0,940,310))
	_cut(bark, "giant_collar", [212,134,226,128,243,117,255,111,275,95,299,96,314,84,333,77,348,64,371,51,
		389,42,393,33,417,34,436,17,455,17,486,28,516,9,527,0,564,25,588,46,603,55,625,73,657,90,690,112,
		702,124,620,124,612,118,626,109,632,96,604,99,565,87,521,61,517,40,
		420,40,416,61,380,85,333,100,305,96,309,108,321,123,271,124,271,147,
		225,159,190,173,170,178,190,164,203,150,211,131])
	_cut(bark, "giant_west", [0,271,20,259,36,238,49,229,80,226,97,205,113,195,
		142,188,165,181,189,167,213,140,225,125,245,123,271,124,271,143,323,143,323,153,
		344,153,344,190,341,209,331,224,315,235,300,247,285,264,264,272,255,273,
		274,249,283,233,265,242,255,256,243,267,231,288,220,289,231,271,233,248,
		223,261,208,270,194,284,184,280,199,266,208,247,237,226,234,215,209,215,192,220,
		180,227,156,233,138,235,125,240,113,246,94,249,82,253,
		69,249,62,253,51,257,38,266,21,269])
	# Continue the ridges beneath the detached red leaf on the east root.
	# Copy parallel grain from the same buttress before extracting its shape.
	var leaf := PackedVector2Array([Vector2(708,194), Vector2(717,190), Vector2(724,185),
		Vector2(729,191), Vector2(742,188), Vector2(739,193), Vector2(750,199),
		Vector2(739,202), Vector2(734,210), Vector2(723,207), Vector2(715,202)])
	for y in range(185,211):
		for x in range(708,751):
			if Geometry2D.is_point_in_polygon(Vector2(x,y),leaf):
				bark.set_pixel(x,y,bark.get_pixel(x-35,y-9))
	_cut(bark, "giant_east", [594,153,616,153,616,143,668,143,668,122,698,118,
		729,127,731,150,742,169,757,183,781,191,801,205,808,216,792,214,
		775,222,752,218,739,209,733,219,748,235,753,249,774,255,790,276,
		767,270,752,264,741,265,735,252,716,237,705,235,698,248,680,237,
		657,232,643,219,630,214,641,228,652,243,635,231,615,220,604,209,596,191])

func _gate(src: Image) -> void:
	_cut(src,"roof",[540,94,566,100,615,87,651,62,655,41,751,41,756,62,795,87,839,100,868,94,
		858,110,824,125,790,133,714,140,603,134,561,120])
	_cut(src,"beam",[506,127,509,125,548,125,569,125,584,121,603,125,662,124,750,124,
		803,125,819,121,833,126,882,124,900,125,903,128,903,140,898,143,850,143,
		850,152,830,152,824,149,816,152,808,148,806,144,602,144,599,149,590,152,
		581,148,577,152,558,152,558,143,509,143,506,141])
	# Follow both root flares through to their individual tips at ground level.
	_cut(src,"post_left",[579,138,642,138,642,171,623,205,620,259,615,270,
		619,275,620,280,615,280,610,276,612,282,618,288,621,295,616,294,608,288,
		598,287,592,283,591,291,587,282,580,278,573,271,570,263,570,254,
		560,265,549,268,541,279,534,284,516,286,508,292,496,293,487,296,494,288,
		499,281,504,275,512,271,522,268,528,262,534,252,540,244,548,241,
		558,235,568,226,575,214,579,199,580,183])
	_cut(src,"post_right",[766,138,829,138,829,190,833,205,840,214,850,220,
		866,225,882,233,891,246,904,250,916,255,921,266,934,271,939,274,
		945,285,936,284,927,282,919,279,911,273,897,274,887,268,880,264,
		874,266,866,264,860,260,855,268,846,278,839,289,838,283,827,287,
		820,294,810,296,807,294,811,287,815,276,820,270,832,263,834,255,
		826,253,814,258,807,264,803,271,794,273,790,278,786,276,784,255,782,198,766,174])
	_cut(src,"arch",[611,280,611,198,618,169,631,147,656,127,683,116,688,112,719,112,727,116,
		756,127,778,148,793,172,797,201,797,280,765,280,765,204,761,184,750,168,
		733,156,718,151,704,149,688,151,674,156,656,170,645,187,642,205,642,280])
	for side in ["left","right"]:
		var x := 642 if side == "left" else 704
		var panel := src.get_region(Rect2i(x,148,62,132))
		# The arch hides the panel corners. Extend the planks and restore the grain
		# behind each knocker so removing the hardware never leaves a brass ghost.
		for col in 62:
			var radius := absf(col+0.5+x-704)
			var top := ceili(63.0-sqrt(maxf(0.0,62.0*62.0-radius*radius)))+3
			for y in top:
				panel.set_pixel(col,y,panel.get_pixel(col,top+(top-y)%20).darkened(0.25))
		var knob := 690 if side == "left" else 717
		var local := knob-x
		for y in range(61,87):
			for col in range(local-11,local+11):
				panel.set_pixel(col,y,panel.get_pixel(col,y+30))
		_save("panel_"+side,panel)
		var ring := src.get_region(Rect2i(knob-10,210,20,24))
		for y in 24:
			for col in 20:
				var d := Vector2(col-9.5,y-13.0).length()
				if (d > 9.8 and not (absf(col-9.5)<4 and y<8)) or (d < 5 and y>8):
					ring.set_pixel(col,y,Color.TRANSPARENT)
		_save("ring_"+side,ring)

func _shadow(id: String, w: int, h: int) -> void:
	var shade := Image.create_empty(w,h,false,Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var radius := ((Vector2(x,y)+Vector2(0.5,0.5))/Vector2(w,h)*2.0-Vector2.ONE).length()
			var opacity := snappedf(0.62*(1.0-smoothstep(0.46,1.0,radius)),0.06)
			shade.set_pixel(x,y,Color(0.105,0.027,0.039,opacity))
	_save(id,shade)
