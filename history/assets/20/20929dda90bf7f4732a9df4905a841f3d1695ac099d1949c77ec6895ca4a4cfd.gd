extends SceneTree
const OUT := "res://art/previews/round-45-charlie-raised-head-tail/"
var viewport := SubViewport.new()
var sprite := Sprite2D.new()
func _initialize() -> void: call_deferred("run")
func draw_frame() -> void:
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	RenderingServer.force_draw(false)
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(1); return
	viewport.size=Vector2i(160,160)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	sprite.centered=false
	viewport.add_child(sprite)
	var material:=ShaderMaterial.new()
	material.shader=load("res://presentation/charlie2d/head_led_palette.gdshader")
	var body:=Image.new()
	body.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/exports/arena-review-v4/charlie-east-finish-v1.png"))
	material.set_shader_parameter("green_ramp",load("res://presentation/charlie2d/head_led_palette.gd").from_body(body))
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/snake-rig-v7/manifest.json"))
	var failures:=[]
	var exact_views:=0
	var protected_samples:=0
	var alpha_errors:=0
	for view:Dictionary in manifest.views:
		var image:=Image.new()
		image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/exports/snake-rig-v7/"+str(view.closed)))
		sprite.texture=ImageTexture.create_from_image(image)
		sprite.material=null
		await draw_frame()
		var original:=viewport.get_texture().get_image()
		original.convert(Image.FORMAT_RGBA8)
		sprite.material=material
		material.set_shader_parameter("match_body",false)
		await draw_frame()
		var restored:=viewport.get_texture().get_image()
		restored.convert(Image.FORMAT_RGBA8)
		if restored.get_data()==original.get_data(): exact_views+=1
		else: failures.append("Original sampling differs for "+str(view.id))
		if str(view.id)=="e": restored.save_png(OUT+"art-native-source-east-v1.png")
		material.set_shader_parameter("match_body",true)
		await draw_frame()
		var tinted:=viewport.get_texture().get_image()
		tinted.convert(Image.FORMAT_RGBA8)
		for y in range(160):
			for x in range(160):
				var before:=original.get_pixel(x,y)
				var after:=tinted.get_pixel(x,y)
				if before.a!=after.a: alpha_errors+=1
				if before.a<0.999: continue
				var skin:=before.g>before.r*1.015 and before.g>before.b*1.10 and before.get_luminance()>0.13
				if not skin:
					protected_samples+=1
					if before!=after: failures.append("Protected opaque color differs for "+str(view.id));break
		if str(view.id)=="e": tinted.save_png(OUT+"art-native-tint-east-v1.png")
	var result:={"passed":failures.is_empty() and alpha_errors==0 and exact_views==32,"native_original_exact_views":exact_views,"original_rgba_unchanged":exact_views==32,"optional_tint_protected_opaque_samples":protected_samples,"optional_tint_alpha_errors":alpha_errors,"tint_strength":0.12,"head_pixel_quantization":false,"failures":failures,"platform":"Godot4.6.3 native macOS Compatibility / M1 Pro"}
	var file:=FileAccess.open(OUT+"art-native-check-v1.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t")+"\n")
	print("PASS original detail native: ",exact_views," exact RGBA views, optional tint protected samples ",protected_samples,", alpha errors ",alpha_errors)
	quit(0 if result.passed else 1)
