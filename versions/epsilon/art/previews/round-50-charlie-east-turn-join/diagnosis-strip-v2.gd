extends SceneTree
const Rig:=preload("res://art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_rig.gd")
const Path:=preload("res://presentation/charlie2d/head_led_path.gd")
const Routes:=preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT:="res://art/previews/round-50-charlie-east-turn-join/"
class Sheet extends Node2D:
	var labels:=[]
	func _draw()->void:
		draw_rect(Rect2(0,0,1536,512),Color("28232e"))
		for i in range(6):
			draw_line(Vector2(i*256,0),Vector2(i*256,512),Color("504353"),1)
			for y in range(3):draw_line(Vector2(i*256,112+y*96),Vector2((i+1)*256,112+y*96),Color("3a3443"),1)
		for i in labels.size():
			draw_string(ThemeDB.fallback_font,Vector2(i*256+12,24),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color.WHITE)
			draw_string(ThemeDB.fallback_font,Vector2(i*256+12,280),"Source at runtime 2x",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("aaa0b0"))
func _initialize()->void:call_deferred("run")
func run()->void:
	root.size=Vector2i(1536,512)
	root.content_scale_size=Vector2i(1536,512)
	root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var sheet:=Sheet.new()
	root.add_child(sheet)
	var path:=Path.new()
	path.configure(Routes.cells(4),144,72)
	var turn:Dictionary=path.turns[1]
	var angles:=[-22.5,-15.0,-7.6,-7.5,-7.4,0.0]
	var records:=[]
	for i in range(6):
		var angle:float=angles[i]
		var rig:=Rig.new()
		root.add_child(rig)
		rig.configure(path)
		rig.show_guides=false
		rig.show_ground_shadow=false
		if angle<=0:
			var fraction:float=clampf((angle+90.0)/90.0,0,1)
			var distance:float=lerpf(turn.entry_distance,turn.exit_distance,fraction)
			path.seek((distance-path.initial_length)/path.speed)
		else:
			# Positive neighbors use same fixed straight path to isolate artwork change.
			rig.set_pose_override(deg_to_rad(angle),144,Vector2(600,192))
		rig.refresh()
		rig.scale=Vector2.ONE*2
		rig.position=Vector2(i*256+180,160)-rig.drawn_head_position*2
		sheet.labels.append("%.1f deg / %s"%[angle,rig.view_key])
		var sprite:=Sprite2D.new()
		sprite.texture=rig.front_sprite.texture
		sprite.scale=Vector2.ONE*1.5
		sprite.position=Vector2(i*256+128,378)+(Vector2(80,80)-Vector2(rig.selected_view.center))*1.5
		root.add_child(sprite)
		records.append({"heading_degrees":angle,"selected_id":rig.view_key,"skull_center":str(rig.selected_view.center),"world_head":str(rig.head_position),"drawn_head":str(rig.drawn_head_position),"turn_entry_distance":turn.entry_distance,"turn_exit_distance":turn.exit_distance})
	sheet.queue_redraw()
	for n in range(3):
		await process_frame
		RenderingServer.force_draw(false)
	assert(not FileAccess.file_exists(OUT+"diagnosis-strip-v2.png"))
	root.get_texture().get_image().save_png(OUT+"diagnosis-strip-v2.png")
	var f:=FileAccess.open(OUT+"diagnosis-strip-v2.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"states":records,"layout":"Upper2x actual baseline rig;loweroriginalsourceatmatchingdisplayheadsize. Allangles on actualtight_sNorth→East. Ties at nominal352.5deg may differ by floating-point path sample precision."},"\t")+"\n")
	print("PASS native baseline labelled east-neighbor strip")
	quit()
