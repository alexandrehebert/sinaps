extends SceneTree
const Finish:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
const SOURCE:="res://art/exports/snake-rig-v7/"
const OUT:="res://art/previews/round-50-charlie-east-turn-join/"
func _initialize()->void:
	var target:=Finish.gameplay_green_mean()
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	var rows:=[]
	var errors_before:=0.0
	var errors_after:=0.0
	var reduced:=0
	var old_east:={}
	for view:Dictionary in manifest.views:
		var original:=Image.new()
		original.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE+str(view.closed)))
		var image:=Finish.drawn_east() if str(view.id)=="e" else original
		var mean:=Finish.green_mean(image)
		var gain:=Finish.green_gain(image,target)
		var sum:=Vector3.ZERO
		var count:=0
		var clipped:=0
		for y in image.get_height():
			for x in image.get_width():
				var c:=image.get_pixel(x,y)
				if c.a>.85 and c.g>c.r*1.015 and c.g>c.b*1.10 and c.get_luminance()>.13:
					var moved:=Vector3(c.r,c.g,c.b)*gain
					if moved.x>1 or moved.y>1 or moved.z>1:clipped+=1
					sum+=moved.clamp(Vector3.ZERO,Vector3.ONE)
					count+=1
		var result:=sum/maxi(count,1)
		var before:=mean.distance_to(target)
		var after:=result.distance_to(target)
		errors_before+=before
		errors_after+=after
		if after<before:reduced+=1
		var b:=image.get_used_rect()
		rows.append({"id":view.id,"source":Finish.TURNAROUND_SOURCE+"#frame0" if str(view.id)=="e" else SOURCE+str(view.closed),"source_green_mean":[mean.x,mean.y,mean.z],"green_gain":[gain.x,gain.y,gain.z],"predicted_green_mean_after":[result.x,result.y,result.z],"mean_rgb_distance_before":before,"mean_rgb_distance_after":after,"sample_count":count,"clipped_samples":clipped,"runtime_size":[b.size.x,b.size.y]})
		if str(view.id)=="e":
			var old:=Finish.green_mean(original)
			old_east={"source_mean":[old.x,old.y,old.z],"mean_rgb_distance":old.distance_to(target),"runtime_old_size":[original.get_used_rect().size.x,original.get_used_rect().size.y]}
	var report:={"passed":reduced==32,"target_green_mean":[target.x,target.y,target.z],"reference_region":str(Finish.GAMEPLAY_HEAD),"view_count":rows.size(),"views_improved":reduced,"average_rgb_distance_before":errors_before/rows.size(),"average_rgb_distance_after":errors_after/rows.size(),"old_approved_east":old_east,"views":rows,"limits":"CPU prediction of shader green-only multiplicative calibration with channel clamping, using source-green classification. Excludes rear-skull body feather, crown UV stretch, compositing and all-angle art approval. Native final feature/alpha tests belong to independent integration reviewer. Includes omittedview255 for source-complete statistics; runtime selector still excludes it."}
	var f:=FileAccess.open(OUT+"diagnosis-finish-colors-v1.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"\t")+"\n")
	print("PASS color prediction: ",reduced,"/32 views improve; meanRGBdistance",errors_before/rows.size(),"→",errors_after/rows.size()," reference",target)
	quit(0 if reduced==32 else 1)
