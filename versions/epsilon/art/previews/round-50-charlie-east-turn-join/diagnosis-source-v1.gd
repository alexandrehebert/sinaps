extends SceneTree
const SOURCE := "res://art/exports/snake-rig-v7/"
const OUT := "res://art/previews/round-50-charlie-east-turn-join/"
func _initialize() -> void:
	var rows:=[]
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	for entry:Dictionary in manifest.views:
		if not str(entry.id) in ["e","view-690","view-660","view-030","view-060"]:continue
		var img:=Image.new()
		img.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE+str(entry.closed)))
		var b:=img.get_used_rect()
		var green:=Vector3.ZERO
		var green_count:=0
		var amber:=Vector2.ZERO
		var amber_count:=0
		var cream:=Vector2.ZERO
		var cream_count:=0
		var pixels:=0
		for y in range(b.position.y,b.end.y):
			for x in range(b.position.x,b.end.x):
				var c:=img.get_pixel(x,y)
				if c.a<0.85:continue
				pixels+=1
				if c.g>c.r*1.015 and c.g>c.b*1.10 and c.get_luminance()>0.13:
					green+=Vector3(c.r,c.g,c.b)
					green_count+=1
				if c.r>0.4 and c.g>0.2 and c.r>c.g*1.10 and c.g>c.b*1.4 and y<b.position.y+b.size.y*0.75:
					amber+=Vector2(x+0.5,y+0.5)
					amber_count+=1
				if c.r>0.38 and c.g>0.3 and c.b>0.18 and c.r>c.g and c.g>c.b and c.r-c.g<0.24 and c.g-c.b<0.22 and y>b.position.y+b.size.y*.6:
					cream+=Vector2(x+0.5,y+0.5)
					cream_count+=1
		green/=maxi(1,green_count)
		amber/=maxi(1,amber_count)
		cream/=maxi(1,cream_count)
		var center:=Vector2(b.position)+Vector2(b.size)*.5
		rows.append({"id":entry.id,"degrees":rad_to_deg(entry.angle),"source_sheet":entry.source_sheet,"bounds":[b.position.x,b.position.y,b.size.x,b.size.y],"center":[center.x,center.y],"native_size":[b.size.x*.75,b.size.y*.75],"green_mean_rgb":[green.x,green.y,green.z],"green_pixels":green_count,"opaque_pixels":pixels,"amber_candidate_centroid":[amber.x,amber.y],"amber_native_offset":[(amber.x-center.x)*.75,(amber.y-center.y)*.75],"cream_candidate_centroid":[cream.x,cream.y],"cream_native_offset":[(cream.x-center.x)*.75,(cream.y-center.y)*.75],"sha256":FileAccess.get_sha256(SOURCE+str(entry.closed))})
	var f:=FileAccess.open(OUT+"diagnosis-source-v1.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"views":rows,"note":"Color masks are diagnostic candidates, not manually approved landmarks."},"\t")+"\n")
	print(JSON.stringify(rows))
	quit()
