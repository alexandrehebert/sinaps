extends SceneTree
func _initialize() -> void:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes('res://art/exports/arena-review-v4/charlie-east-finish-v1.png'))
	var rows:=[]
	for y in range(5,43):
		var minimum:=1.0
		var count:=0
		for x in range(66,315):
			var alpha:=image.get_pixel(x,y).a
			minimum=minf(minimum,alpha)
			if alpha>0.8: count+=1
		rows.append({'row':y,'minimum_alpha':minimum,'opaque_samples':count,'samples':249})
	var file:=FileAccess.open('res://art/previews/round-49-charlie-artwork-cohesion/motion-source-rows-v1.json',FileAccess.WRITE)
	file.store_string(JSON.stringify(rows,'\t'))
	print(rows)
	quit()
