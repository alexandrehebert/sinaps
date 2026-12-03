extends RefCounted
## One drawn family in motion; frozen originals stay available for comparison.
const TextureLoader := preload("res://presentation/assets/texture_loader.gd")
const TURNAROUND_SOURCE := "res://art/source/round-26-snake-heads/turnaround-24-v1.png"
const GAMEPLAY_SOURCE := "res://art/previews/round-01/a-twilight-v1.png"
const GAMEPLAY_HEAD := Rect2i(1360,408,60,39)

static func read_image(path: String) -> Image:
	# Keep exact source PNG pixels in a checkout; exported PNGs are imported
	# resources, so raw FileAccess paths alone cannot load them from a pack.
	if FileAccess.file_exists(path):
		var raw := Image.new()
		if raw.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK: return raw
	var texture := TextureLoader.read_texture(path)
	return texture.get_image() if texture!=null else null

static func drawn_east() -> Image:
	var sheet := read_image(TURNAROUND_SOURCE)
	if sheet==null: return null
	var crop := sheet.get_region(Rect2i(0,0,sheet.get_width()/6,sheet.get_height()/4))
	# Same alpha trimming and resampling as the retained turnaround exporter.
	var lo := crop.get_size()
	var hi := Vector2i(-1,-1)
	for y in crop.get_height():
		for x in crop.get_width():
			if crop.get_pixel(x,y).a<0.55: crop.set_pixel(x,y,Color.TRANSPARENT)
			else:
				lo=lo.min(Vector2i(x,y))
				hi=hi.max(Vector2i(x,y))
	if hi.x<lo.x: return null
	crop=crop.get_region(Rect2i(lo,hi-lo+Vector2i.ONE))
	var size := (Vector2(crop.get_size())*(64.0/maxf(crop.get_width(),crop.get_height()))).round()
	crop.resize(int(size.x),int(size.y),Image.INTERPOLATE_LANCZOS)
	var result := Image.create(160,160,false,Image.FORMAT_RGBA8)
	var position := Vector2i((Vector2(83,72)-size*0.5).round())
	result.blit_rect(crop,Rect2i(Vector2i.ZERO,crop.get_size()),position)
	return result

static func green_mean(image: Image) -> Vector3:
	var total := Vector3.ZERO
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x,y)
			if c.a>0.85 and c.g>c.r*1.015 and c.g>c.b*1.10 and c.get_luminance()>0.13:
				total+=Vector3(c.r,c.g,c.b)
				count+=1
	return total/maxf(count,1)

static func gameplay_green_mean() -> Vector3:
	var image := read_image(GAMEPLAY_SOURCE)
	if image==null: return Vector3.ONE*0.4
	return green_mean(image.get_region(GAMEPLAY_HEAD))

static func green_gain(image: Image, reference_mean: Vector3) -> Vector3:
	var mean := green_mean(image)
	var ratio := Vector3(reference_mean.x/maxf(mean.x,0.01),reference_mean.y/maxf(mean.y,0.01),reference_mean.z/maxf(mean.z,0.01))
	return Vector3.ONE.lerp(ratio.clamp(Vector3.ONE*0.75,Vector3.ONE*1.25),0.85)
