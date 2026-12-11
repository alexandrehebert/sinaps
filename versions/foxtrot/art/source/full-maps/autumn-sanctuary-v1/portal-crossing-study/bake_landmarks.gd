extends SceneTree
## The silhouette comes from the authored transparent sheet. Divide the water
## from the stone after sampling so their boundaries meet on the native grid.
const SRC := "res://art/source/full-maps/autumn-sanctuary-v1/portal-crossing-study/housing-and-spring.png"
const OUT := "res://debug/sluice/autumn/maple/sprites/"
var failed := false

func save_piece(id: String, im: Image) -> void:
	# Discard almost invisible matte specks in the hollow and outside the art.
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x,y).a8 < 12:
				im.set_pixel(x,y,Color.TRANSPARENT)
	im.fix_alpha_edges()
	if im.save_png(OUT + id + ".png") != OK:
		push_error(id)
		failed = true

func _initialize() -> void:
	var sheet := Image.load_from_file(SRC)
	if sheet.get_size() != Vector2i(1774,887):
		push_error("Check the registered housing and spring source")
		quit(1)
		return
	var trunk := sheet.get_region(Rect2i(0,0,1040,880))
	trunk.resize(650,550,Image.INTERPOLATE_LANCZOS)
	save_piece("hollow_maple",trunk)
	var stone := sheet.get_region(Rect2i(1040,160,720,660))
	stone.resize(240,220,Image.INTERPOLATE_LANCZOS)
	for pair in [["spring_upper",[1354,304,1417,303,1428,339,1423,357,1427,460,1443,493,1463,508,1440,525,1407,544,1352,545,1310,529,1270,518,1312,502,1328,476,1328,354,1345,332]],["spring_lower",[1315,539,1345,543,1394,549,1426,538,1421,573,1420,668,1447,694,1484,718,1456,739,1400,754,1329,749,1248,729,1279,700,1314,683]]]:
		var polygon := PackedVector2Array()
		for i in range(0,pair[1].size(),2):
			polygon.append((Vector2(pair[1][i],pair[1][i+1])-Vector2(1040,160))/3.0)
		var water := Image.create_empty(240,220,false,Image.FORMAT_RGBA8)
		for y in 220:
			for x in 240:
				if Geometry2D.is_point_in_polygon(Vector2(x+.5,y+.5),polygon):
					water.set_pixel(x,y,stone.get_pixel(x,y))
					stone.set_pixel(x,y,Color.TRANSPARENT)
		save_piece(pair[0],water)
	save_piece("spring_rock",stone)
	quit(int(failed))
