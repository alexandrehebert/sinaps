extends SceneTree
func _initialize() -> void:
	var image:=Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes('res://art/previews/round-01/a-twilight-v1.png'))
	var rows:=[]
	for y in range(415,451):
		var green:=0
		var cream:=0
		var mean:=Color(0,0,0)
		for x in range(1290,1338):
			var c:=image.get_pixel(x,y)
			if c.g>c.r*1.015 and c.g>c.b*1.10: green+=1
			if c.r>c.g and c.g>c.b*1.20 and c.r>0.3:cream+=1
			mean+=c/48.0
		rows.append({'y':y,'green':green,'cream':cream,'mean':[mean.r,mean.g,mean.b]})
	var file:=FileAccess.open('res://art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.json',FileAccess.WRITE)
	file.store_string(JSON.stringify(rows,'\t'))
	print(rows)
	quit()
