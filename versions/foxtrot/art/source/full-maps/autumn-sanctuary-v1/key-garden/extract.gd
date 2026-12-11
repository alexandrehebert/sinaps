extends SceneTree
## Native contours in the populated Lantern Garden study.
const OUT := "res://debug/sluice/autumn/maple/key_garden/sprites/"
var master: Image
var failed := false

func save(id: String, image: Image) -> void:
	if image.save_png(OUT + id + ".png") != OK:
		failed = true
		push_error(id)

func cut(id: String, points: Array) -> void:
	var path := PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	var box := Rect2i(path[0],Vector2i.ZERO)
	for point in path:
		box = box.expand(point)
	var part := Image.create_empty(box.size.x,box.size.y,false,Image.FORMAT_RGBA8)
	for y in box.size.y:
		for x in box.size.x:
			var p := box.position + Vector2i(x,y)
			if Geometry2D.is_point_in_polygon(Vector2(p)+Vector2(0.5,0.5),path):
				part.set_pixel(x,y,master.get_pixelv(p))
	save(id,part)

func _initialize() -> void:
	master = Image.load_from_file("res://art/source/full-maps/autumn-sanctuary-v1/key-garden/lantern-garden.png")
	if master.get_size() != Vector2i(1407,1118):
		push_error("Register the source contours before baking")
		quit(1)
		return
	cut("crest",[528,157,530,135,544,125,563,121,577,106,622,80,657,71,670,60,691,54,717,54,739,62,751,72,781,76,816,98,826,117,851,126,874,132,880,150,871,167,852,161,842,178,824,165,781,146,716,136,678,138,632,146,572,179,549,161,532,166])
	cut("arch",[544,152,577,135,638,121,703,112,778,123,840,143,864,157,856,194,866,214,853,232,857,257,843,280,842,313,849,317,848,364,783,364,783,239,778,218,768,201,754,186,736,175,716,169,691,169,670,175,653,185,637,202,626,220,624,241,624,364,559,364,559,316,567,311,567,284,556,266,566,245,555,222,551,198])
	cut("lamp_cap",[414,226,427,231,442,219,457,203,463,199,459,188,473,172,486,187,482,200,496,207,513,227,530,226,527,241,509,251,475,254,440,252,425,247])
	cut("lamp_base",[448,246,498,246,498,282,507,286,506,298,500,300,507,331,515,339,515,364,431,364,431,340,439,336,447,301,440,296,440,286,448,281])
	cut("wall",[219,268,227,258,269,256,277,244,304,242,304,219,315,213,354,216,364,225,365,247,387,251,389,268,383,296,376,308,368,326,328,334,314,317,311,291,280,288,274,283,229,284])
	cut("masonry",[1090,223,1103,215,1139,215,1153,224,1153,241,1174,238,1180,254,1194,252,1198,259,1235,262,1242,283,1228,292,1190,289,1184,314,1161,314,1160,328,1134,328,1125,313,1111,313,1106,289,1073,285,1061,271,1061,244,1072,237,1090,238])
	cut("pillar",[146,619,187,541,185,528,197,516,215,521,242,535,254,558,244,570,229,568,203,622,209,634,192,650,143,632])
	cut("stones",[1139,577,1155,550,1183,543,1192,547,1209,540,1221,546,1239,546,1249,566,1244,598,1233,600,1201,619,1184,628,1157,626,1145,610])
	cut("maple",[14,324,50,280,79,246,106,213,104,167,128,158,145,178,172,179,202,150,237,136,270,105,301,85,324,62,351,59,313,96,296,115,281,137,272,166,218,189,190,219,159,241,135,290,134,324,151,344,180,351,204,372,251,381,299,396,315,410,286,406,247,398,224,399,251,425,299,436,328,458,342,469,307,460,275,452,259,446,278,472,261,464,259,475,270,515,295,535,260,525,241,497,218,479,199,443,154,423,128,401,101,385,89,363,61,358])
	# Each bronze half rides its own panel. Keep the low gameplay lock independent of the wood.
	for side in 2:
		var panel := master.get_region(Rect2i(624 + 80*side,166,80,190))
		var seal := Image.create_empty(32,64,false,Image.FORMAT_RGBA8)
		for x in 80:
			var dx := x + side*80 - 80
			var top := 6 + ceili(78.0 - sqrt(maxf(0.0, 78.0*78.0-dx*dx)))
			for y in top:
				panel.set_pixel(x,y,panel.get_pixel(x,top+8+(y%10)).darkened(0.3))
			for y in range(63,127):
				if Vector2(dx+0.5,y-94.5).length() <= 31.5:
					seal.set_pixel(dx+32-32*side,y-63,panel.get_pixel(x,y))
			# Continue the same vertical boards between their seams. The strip
			# below the studs contains only wood, with no hardware or cast shadow.
			if absi(dx) < 49:
				for y in range(44,143):
					var grain := panel.get_pixel(x, 143 + absi((143 - y + 34) % 68 - 34))
					var blend := smoothstep(44.0, 60.0, y) * (1.0 - smoothstep(131.0, 143.0, y))
					panel.set_pixel(x,y,panel.get_pixel(x,y).lerp(grain,blend))
		var suffix := "_left" if side == 0 else "_right"
		save("panel"+suffix,panel)
		save("seal"+suffix,seal)
	print("Lantern Garden sprites extracted")
	quit(int(failed))
