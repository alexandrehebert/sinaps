extends SceneTree
const OUT:="res://art/previews/round-50-charlie-east-turn-join/"
const Rig:=preload("res://art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_rig.gd")
const Path:=preload("res://presentation/charlie2d/head_led_path.gd")
const Routes:=preload("res://presentation/charlie2d/perspective_routes.gd")
class Back extends Node2D:
	func _draw()->void:
		draw_rect(Rect2(0,0,1152,512),Color("28232e"))
		var labels:=["Approved East (old exception)","Turnaround frame0 (candidate)","345 deg (neighbor)"]
		for i in range(3):draw_string(ThemeDB.fallback_font,Vector2(i*384+12,28),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color.WHITE)
func _initialize()->void:call_deferred("run")
func run()->void:
	var sheet:=Image.new()
	sheet.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/source/round-26-snake-heads/turnaround-24-v1.png"))
	var crop:=sheet.get_region(Rect2i(0,0,sheet.get_width()/6,sheet.get_height()/4))
	var lo:=crop.get_size()
	var hi:=Vector2i(-1,-1)
	var threshold_opaque:=0
	var low_alpha:=0
	for y in crop.get_height():
		for x in crop.get_width():
			if crop.get_pixel(x,y).a<.55:
				crop.set_pixel(x,y,Color.TRANSPARENT)
				low_alpha+=1
			else:
				threshold_opaque+=1
				lo=lo.min(Vector2i(x,y));hi=hi.max(Vector2i(x,y))
	var original_bounds:=Rect2i(lo,hi-lo+Vector2i.ONE)
	crop=crop.get_region(original_bounds)
	var size:Vector2i=(Vector2(crop.get_size())*(64.0/maxf(crop.get_width(),crop.get_height()))).round()
	crop.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
	var canvas:=Image.create(160,160,false,Image.FORMAT_RGBA8)
	var position:Vector2i=Vector2i((Vector2(83,72)-Vector2(size)*.5).round())
	canvas.blit_rect(crop,Rect2i(Vector2i.ZERO,crop.get_size()),position)
	canvas.save_png(OUT+"diagnosis-frame0-derived-v2.png")
	var bounds:=canvas.get_used_rect()
	var center:=Vector2(bounds.position)+Vector2(bounds.size)*.5
	var green:=Vector3.ZERO
	var count:=0
	for y in canvas.get_height():
		for x in canvas.get_width():
			var c:=canvas.get_pixel(x,y)
			if c.a>.85 and c.g>c.r*1.015 and c.g>c.b*1.1 and c.get_luminance()>.13:
				green+=Vector3(c.r,c.g,c.b);count+=1
	green/=maxi(count,1)
	root.size=Vector2i(1152,512)
	root.content_scale_size=root.size
	root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(Back.new())
	var path:=Path.new()
	path.configure(Routes.cells(4),144,72)
	var turn:Dictionary=path.turns[1]
	var frac:float=(90.0-7.4)/90.0
	path.seek((lerpf(turn.entry_distance,turn.exit_distance,frac)-path.initial_length)/path.speed)
	for i in range(3):
		var rig:=Rig.new()
		root.add_child(rig)
		rig.configure(path)
		rig.show_guides=false
		rig.show_ground_shadow=false
		if i==1:
			for n in rig.views.size():
				if str(rig.views[n].id)=="e":
					rig.views[n].texture=ImageTexture.create_from_image(canvas)
					rig.views[n].bounds=bounds
					rig.views[n].center=center
		if i==2:
			var neighbor:=Image.new()
			neighbor.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/exports/snake-rig-v7/view-690-closed.png"))
			for n in rig.views.size():
				if str(rig.views[n].id)=="e":rig.views[n].texture=ImageTexture.create_from_image(neighbor);rig.views[n].bounds=Rect2i(52,57,62,37);rig.views[n].center=Vector2(83,75.5)
		rig.refresh()
		rig.scale=Vector2.ONE*2
		rig.position=Vector2(i*384+260,180)-rig.drawn_head_position*2
		var spr:=Sprite2D.new()
		spr.texture=rig.front_sprite.texture
		spr.scale=Vector2.ONE*2
		spr.position=Vector2(i*384+192,392)+(Vector2(80,80)-Vector2(rig.selected_view.center))*2
		root.add_child(spr)
	for n in range(3):
		await process_frame
		RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png(OUT+"diagnosis-frame0-comparison-v2.png")
	var f:=FileAccess.open(OUT+"diagnosis-frame0-v2.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"source_sheet_size":[sheet.get_width(),sheet.get_height()],"frame0_alpha_below_threshold":low_alpha,"frame0_alpha_atleast_threshold":threshold_opaque,"trim_bounds":[original_bounds.position.x,original_bounds.position.y,original_bounds.size.x,original_bounds.size.y],"resized_size":[size.x,size.y],"canvas_used_bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],"green_mean":[green.x,green.y,green.z],"green_count":count,"notes":"Identical alpha.55trim+Lanczos64px packing convention to original v7 turnaround. Middle shows candidate frame0 without color calibration."},"\t")+"\n")
	print("PASS native frame0 diagnostic ",bounds," green",green)
	quit()
