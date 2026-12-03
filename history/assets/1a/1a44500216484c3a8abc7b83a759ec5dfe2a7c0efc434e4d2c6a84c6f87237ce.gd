extends SceneTree
## Crop/calibrate generated RGBA artwork; no cloth paint is synthesized here.
const SOURCE := "res://art/source/round-57-bandana/cloth-components-v1.png"
const OUT := "res://art/exports/charlie-bandana-v1/"
func _initialize() -> void:
	var image:=Image.load_from_file(SOURCE)
	var parts:={
		"wrap":[Rect2i(40,175,665,300),Vector2i(32,10)],
		"knot":[Rect2i(805,170,340,310),Vector2i(9,9)],
		"end-long":[Rect2i(180,650,315,580),Vector2i(9,19)],
		"end-short":[Rect2i(810,705,260,445),Vector2i(8,15)]}
	var manifest:={"source":SOURCE,"parts":{}}
	for part: String in parts:
		var region: Rect2i=parts[part][0]
		var size: Vector2i=parts[part][1]
		var crop:=image.get_region(region)
		var bounds:=crop.get_used_rect()
		crop=crop.get_region(bounds)
		crop.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
		if crop.save_png(OUT+part+".png")!=OK:
			push_error("Cannot save "+part)
			quit(1)
			return
		manifest.parts[part]={"source_region":[region.position.x,region.position.y,region.size.x,region.size.y],"alpha_bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],"size":[size.x,size.y]}
	FileAccess.open(OUT+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(manifest,"\t")+"\n")
	print("PASS calibrated four generated cloth components")
	quit()
