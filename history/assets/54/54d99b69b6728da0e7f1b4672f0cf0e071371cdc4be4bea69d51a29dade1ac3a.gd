extends SceneTree
const OUT:="res://art/previews/round-57-charlie-bandana/"
func _initialize() -> void:
	var rows:=[]
	var passed:=true
	for route in range(3):
		var a:=Image.load_from_file(OUT+"map-route-%d-dressed-v1.png"%route)
		var b:=Image.load_from_file(OUT+"map-route-%d-bare-v1.png"%route)
		var c:=Image.load_from_file(OUT+"map-route-%d-dressed-v2.png"%route)
		var d:=Image.load_from_file(OUT+"map-route-%d-bare-v2.png"%route)
		var full_changes:=0
		var garment_changes:=0
		var changed_min:=a.get_size()
		var changed_max:=Vector2i.ZERO
		for y in a.get_height():
			for x in a.get_width():
				var point:=Vector2i(x,y)
				var first:=a.get_pixelv(point)
				var second:=c.get_pixelv(point)
				if first!=second:
					full_changes+=1
					changed_min=changed_min.min(point)
					changed_max=changed_max.max(point)
				if first!=b.get_pixelv(point) or second!=d.get_pixelv(point):
					if first!=second or b.get_pixelv(point)!=d.get_pixelv(point): garment_changes+=1
		passed=passed and garment_changes==0
		rows.append({"route":route,"all_map_changed_pixels":full_changes,"garment_region_changed_pixels":garment_changes,"all_changes_bounds":[changed_min.x,changed_min.y,changed_max.x,changed_max.y]})
	var report:={"passed":passed,"comparisons":rows,"limit":"The complete maps can differ due to concurrent tail-motion work. This check compares dressed/bare garment regions only; the complete16-heading atlas is separately byte-identical."}
	FileAccess.open(OUT+"loader-garment-comparison-v1.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print(JSON.stringify(report))
	quit(0 if passed else 1)
