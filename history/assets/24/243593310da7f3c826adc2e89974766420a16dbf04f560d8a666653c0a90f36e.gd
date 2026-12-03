extends SceneTree
## Reassemble retained artwork layers without repainting or resampling them.
const SOURCE:="res://art/exports/snake-rig-v2/"
const OUT:="res://art/exports/charlie-bandana-v2/"
const Read:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
func _initialize() -> void:
	var master:=Read.read_image(SOURCE+"bandana-master.png")
	var collar:=Read.read_image(SOURCE+"bandana-collar.png")
	var point:=Read.read_image(SOURCE+"bandana-tip-1.png")
	var bow:=Read.read_image(SOURCE+"bandana-tip-0.png")
	var bib: Image=collar.duplicate()
	for y in master.get_height():
		for x in master.get_width():
			if point.get_pixel(x,y).a>0: bib.set_pixel(x,y,point.get_pixel(x,y))
	var recomposed: Image=bib.duplicate()
	for y in master.get_height():
		for x in master.get_width():
			if bow.get_pixel(x,y).a>0: recomposed.set_pixel(x,y,bow.get_pixel(x,y))
	if recomposed.get_data()!=master.get_data():
		push_error("Original garment recomposition differs")
		quit(1)
		return
	var bib_bounds:=bib.get_used_rect()
	var bow_bounds:=bow.get_used_rect()
	var crops:={"bib":bib.get_region(bib_bounds),"bow":bow.get_region(bow_bounds),"wrap":collar.get_region(Rect2i(27,54,8,27))}
	for part: String in crops:
		if crops[part].save_png(OUT+part+".png")!=OK:
			push_error("Cannot save "+part)
			quit(1)
			return
	var bottom:=Vector2.ZERO
	var gold:=0
	for y in bib.get_height():
		for x in bib.get_width():
			var color:=bib.get_pixel(x,y)
			if color.a<0.55: continue
			if y>bottom.y: bottom=Vector2(x+0.5,y+0.5)
			if color.r>0.45 and color.g>0.35 and color.b<color.g*0.75: gold+=1
	var manifest:={"source":SOURCE,"source_master_sha256":FileAccess.get_sha256(SOURCE+"bandana-master.png"),"method":"Exact collar+tip1 union retains broad triangular bib; tip0 is the upper tied flap. Crops only; no resampling, recoloring or generated replacement paint.","bib_crop":[bib_bounds.position.x,bib_bounds.position.y,bib_bounds.size.x,bib_bounds.size.y],"bow_crop":[bow_bounds.position.x,bow_bounds.position.y,bow_bounds.size.x,bow_bounds.size.y],"collar_origin":[31.5,70.2],"knot_origin":[26.55,51.75],"bib_tip":[bottom.x,bottom.y],"gold_pixels":gold,"recomposition_exact":true}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"\t")+"\n")
	print("PASS original garment recomposes exactly; broad bib and %d gold pixels retained"%gold)
	quit()
