extends "res://tests/test_bandana_directional.gd"
## Native raster acceptance. Uses the independent alpha-component helper above,
## but reads actual GPU paint and final head/body occlusion, not report vertices.
var wrapper
var arena
var record := false
var verify_film_only := false
var atlas_states := []
var boundary_states := []
var motion_states := []
var minimum_triangle_pixels := 1000000
var minimum_knot_pixels := 1000000
var minimum_visible_triangle_pixels := 1000000
var minimum_visible_knot_pixels := 1000000
var maximum_raster_root_distance := 0.0
var maximum_raster_boundary_centroid_step := 0.0
var protected_face_pixels := 0
var changed_face_pixels := 0
var paused_pixels_exact := false
var last_masks := {}

func _initialize() -> void: call_deferred("run")

func settle() -> void:
	for index in range(2):
		await process_frame
		RenderingServer.force_draw(false)

func snake_image() -> Image:
	var result: Image=arena.snake_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result

func board_image() -> Image:
	var result: Image=wrapper.board_view.get_texture().get_image()
	result.convert(Image.FORMAT_RGBA8)
	return result

func save_image(image: Image,name: String) -> void:
	var destination:=OUT+name+"-"+revision+".png"
	check(not FileAccess.file_exists(destination),"Never overwrite "+destination)
	if not FileAccess.file_exists(destination): check(image.save_png(destination)==OK,"Save "+destination)

func all_parts(enabled: bool) -> void:
	for node in rig.bandana.paint_nodes().values(): node.visible=enabled

func isolation(enabled: bool,part: String="") -> void:
	rig.bandana.visible=true
	rig.body_strip.visible=not enabled
	rig.front_sprite.visible=not enabled
	arena.map_shadow.visible=not enabled and arena.show_shadows
	rig.outline_material.set_shader_parameter("contour_enabled",not enabled and rig.contour_enabled)
	for key in rig.bandana.paint_nodes(): rig.bandana.paint_nodes()[key].visible=not enabled or key==part

func cloth_rect() -> Rect2i:
	var center: Vector2=rig.bandana_pose_report().center
	return Rect2i(Vector2i(center.floor())-Vector2i(48,48),Vector2i(96,96))

func head_crop(image: Image) -> Image:
	return image.get_region(Rect2i(Vector2i(rig.drawn_head_position.floor())-Vector2i(112,80),Vector2i(192,160)))

func raster_stats(image: Image,rect: Rect2i,root_point: Vector2) -> Dictionary:
	var count:=0
	var sum:=Vector2.ZERO
	var nearest:=INF
	var nearest_point:=Vector2.ZERO
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x,y).a<0.55: continue
			var point:=Vector2(rect.position)+Vector2(x+0.5,y+0.5)
			count+=1
			sum+=point
			var distance:=point.distance_to(root_point)
			if distance<nearest: nearest=distance;nearest_point=point
	var components:=alpha_components(image)
	var large:=0
	for size in components:
		if size>=3: large+=1
	return {"pixels":count,"centroid":sum/float(maxi(1,count)),"root_distance":nearest,"root_pixel":nearest_point,"components":components,"large_components":large}

func encoded_stats(stats: Dictionary) -> Dictionary:
	return {"pixels":stats.pixels,"centroid":[stats.centroid.x,stats.centroid.y],"root_distance_px":stats.root_distance,"root_pixel":[stats.root_pixel.x,stats.root_pixel.y],"components":stats.components,"large_components":stats.large_components}

func actual_parts() -> Dictionary:
	var report: Dictionary=rig.bandana_pose_report()
	var rect:=cloth_rect()
	var result:={}
	last_masks.clear()
	for part in ["triangle","knot"]:
		isolation(true,part)
		await settle()
		var image:=snake_image().get_region(rect)
		last_masks[part]=image
		var root_point: Vector2=report[part+"_root"]
		var stats:=raster_stats(image,rect,root_point)
		result[part]=stats
		check(stats.pixels>=3,"both parts have actual opaque native paint at every tested pose")
		check(stats.root_distance<=2.5,"actual rendered cloth stays within2.5px of its declared attachment")
		maximum_raster_root_distance=maxf(maximum_raster_root_distance,float(stats.root_distance))
		var signed: float=(Vector2(stats.root_pixel)-Vector2(report.center)).dot(Vector2(report.separation_axis))
		check(signed>0.0 if part=="triangle" else signed<0.0,"actual painted attachment patches occupy opposite neck sides")
		if part=="triangle": minimum_triangle_pixels=mini(minimum_triangle_pixels,stats.pixels)
		else:
			minimum_knot_pixels=mini(minimum_knot_pixels,stats.pixels)
			check(stats.large_components==1,"native knot contains one substantial connected assembly")
			if not stats.components.is_empty(): check(float(stats.components[0])/float(maxi(1,stats.pixels))>=0.80,"one connected knot assembly accounts for at least80percent of native knot paint")
	isolation(false)
	await settle()
	return result

func difference(first: Image,second: Image,rect: Rect2i) -> int:
	var count:=0
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			if first.get_pixel(x,y)!=second.get_pixel(x,y): count+=1
	return count

func protected_face(dressed: Image,bare: Image) -> void:
	var view: Dictionary=rig.selected_view
	var source: Image=view.texture.get_image()
	var bounds:=source.get_used_rect()
	for y in range(bounds.position.y,bounds.end.y):
		for x in range(bounds.position.x,bounds.end.x):
			var color:=source.get_pixel(x,y)
			if color.a<0.9: continue
			var local: Vector2=(Vector2(x+0.5,y+0.5)-Vector2(view.center))*rig.HEAD_SCALE
			var amber:=color.r>color.g*1.10 and color.g>color.b*1.4 and color.r>0.45 and color.g>0.2
			if local.dot(rig.heading)<=4.0 and not amber: continue
			var point:=Vector2i((rig.front_sprite.position+Vector2(x+0.5,y+0.5)*rig.HEAD_SCALE).floor())
			if not Rect2i(Vector2i.ZERO,dressed.get_size()).has_point(point): continue
			protected_face_pixels+=1
			if dressed.get_pixelv(point)!=bare.get_pixelv(point): changed_face_pixels+=1

func final_visibility() -> Dictionary:
	isolation(false)
	await settle()
	var dressed:=snake_image()
	var visible:={}
	var rect:=cloth_rect()
	for part in ["triangle","knot"]:
		rig.bandana.paint_nodes()[part].visible=false
		await settle()
		var count:=difference(dressed,snake_image(),rect)
		visible[part]=count
		check(count>=3,"each part contributes at least3native pixels after actual head/body occlusion")
		if part=="triangle":
			minimum_visible_triangle_pixels=mini(minimum_visible_triangle_pixels,count)
			var no_triangle:=snake_image()
			var cream_overlap:=0
			for y in range(rect.position.y,rect.end.y):
				for x in range(rect.position.x,rect.end.x):
					var color:=no_triangle.get_pixel(x,y)
					if color.a>0.8 and color.r>color.g*1.015 and color.g>color.b*1.05 and color.get_luminance()>0.30 and color!=dressed.get_pixel(x,y): cream_overlap+=1
			visible["triangle_cream_overlap"]=cream_overlap
		else: minimum_visible_knot_pixels=mini(minimum_visible_knot_pixels,count)
		rig.bandana.paint_nodes()[part].visible=true
		await settle()
	all_parts(false)
	await settle()
	var bare:=snake_image()
	protected_face(dressed,bare)
	all_parts(true)
	await settle()
	return {"dressed":dressed,"bare":bare,"visible":visible}

func retained_atlas() -> void:
	var sheet:=Image.create(1536,1280,false,Image.FORMAT_RGBA8)
	sheet.fill(Color(0.10,0.08,0.12,1))
	var parts_sheet:=Image.create(768,768,false,Image.FORMAT_RGBA8)
	parts_sheet.fill(Color(0.10,0.08,0.12,1))
	rig.legacy_heading_views=true
	for index in rig.views.size():
		var view: Dictionary=rig.views[index]
		rig.set_pose_override(float(view.angle),144.0,Vector2(336,288))
		arena.map_shadow.refresh(rig,true)
		await settle()
		check(str(rig.bandana_pose_report().view_id)==str(view.id),"native atlas exercises this exact retained head sprite")
		var parts:=await actual_parts()
		var destination:=Vector2i((index%8)*96,(index/8)*192)
		parts_sheet.blit_rect(last_masks.triangle,Rect2i(Vector2i.ZERO,Vector2i(96,96)),destination)
		parts_sheet.blit_rect(last_masks.knot,Rect2i(Vector2i.ZERO,Vector2i(96,96)),destination+Vector2i(0,96))
		var final:=await final_visibility()
		if absf(sin(float(view.angle)))<0.0001:
			check(int(final.visible.triangle_cream_overlap)>=3,"East/West triangle actually covers at least3 cream neck pixels")
		var location:=Vector2i((index%8)*192,(index/8)*320)
		sheet.blit_rect(head_crop(final.dressed),Rect2i(Vector2i.ZERO,Vector2i(192,160)),location)
		sheet.blit_rect(head_crop(final.bare),Rect2i(Vector2i.ZERO,Vector2i(192,160)),location+Vector2i(0,160))
		atlas_states.append({"view":view.id,"head_angle_degrees":rad_to_deg(float(view.angle)),"triangle":encoded_stats(parts.triangle),"knot":encoded_stats(parts.knot),"final_visible_pixels":final.visible})
	save_image(sheet,"native32-dressed-above-bare")
	save_image(parts_sheet,"native32-triangle-above-single-knot")
	rig.legacy_heading_views=false
	rig.clear_pose_override()

func raster_boundaries() -> void:
	var angles: Array[float]=[]
	for view: Dictionary in rig.views:
		if str(view.id) not in Heading.OMITTED_VIEW_IDS: angles.append(fposmod(float(view.angle),TAU))
	angles.sort()
	for index in angles.size():
		var following: float=angles[(index+1)%angles.size()]+(TAU if index==angles.size()-1 else 0.0)
		var middle: float=(angles[index]+following)*0.5
		rig.set_pose_override(middle-0.000001,144.0,Vector2(336,288))
		var before_id:=str(rig.selected_view.id)
		var before:=await actual_parts()
		rig.set_pose_override(middle+0.000001,144.0,Vector2(336,288))
		var after_id:=str(rig.selected_view.id)
		var after:=await actual_parts()
		check(before_id!=after_id,"native boundary pair crosses an actual head/cloth sprite change")
		var state:={"angle_degrees":rad_to_deg(middle),"before":before_id,"after":after_id}
		for part in ["triangle","knot"]:
			var movement:=Vector2(before[part].centroid).distance_to(after[part].centroid)
			maximum_raster_boundary_centroid_step=maxf(maximum_raster_boundary_centroid_step,movement)
			check(movement<=2.5,"actual painted centroid cannot teleport at head-frame boundary")
			var area_ratio:=float(mini(before[part].pixels,after[part].pixels))/float(maxi(1,maxi(before[part].pixels,after[part].pixels)))
			check(area_ratio>=0.60,"sprite changes retain at least60percent comparable actual part coverage")
			state[part]={"centroid_step_px":movement,"area_ratio":area_ratio,"before":encoded_stats(before[part]),"after":encoded_stats(after[part])}
		boundary_states.append(state)
	rig.clear_pose_override()

func set_turn(route: int,length_cells: int,fraction: float) -> void:
	arena.select_route(route)
	arena.set_length(length_cells)
	arena.set_motion_paused(true)
	for turn: Dictionary in arena.motion.turns:
		var distance: float=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
		if distance>=arena.motion.initial_length:
			arena.seek_motion((distance-arena.motion.initial_length)/arena.motion.speed)
			return

func motion_rasters() -> void:
	for route in arena.route_count():
		for length_cells in [1,3,10]:
			for fraction in [0.25,0.75]:
				set_turn(route,length_cells,fraction)
				var parts:=await actual_parts()
				var final:=await final_visibility()
				var report: Dictionary=rig.bandana_pose_report()
				motion_states.append({"route":route,"length_cells":length_cells,"fraction":fraction,"time":arena.motion.elapsed,"head_angle_degrees":rad_to_deg(report.head_angle),"neck_angle_degrees":rad_to_deg(report.neck_angle),"triangle":encoded_stats(parts.triangle),"knot":encoded_stats(parts.knot),"final_visible_pixels":final.visible})
		set_turn(route,3,0.5)
		await settle()
		save_image(board_image(),"map-route-%d"%route)
	set_turn(0,3,0.5)
	await settle()
	var held:=snake_image().get_data()
	arena.advance_motion(1.0)
	await settle()
	paused_pixels_exact=snake_image().get_data()==held
	check(paused_pixels_exact,"pause freezes actual native garment/snake pixels")
	save_image(root.get_texture().get_image(),"desktop-bandana")

func film() -> Dictionary:
	var folder:="/tmp/sinaps-bandana-directional-"+revision
	for sub in ["native","comparison"]: DirAccess.make_dir_recursive_absolute(folder+"/"+sub)
	var segments:=[]
	for route in [0,1]:
		set_turn(route,3,0.5)
		var start:=maxf(0.0,arena.motion.elapsed-0.75)
		segments.append({"route":route,"start":start,"simulation_rate":0.7})
		for index in range(72):
			arena.seek_motion(start+float(index)/24.0*0.7)
			isolation(false)
			await settle()
			var rect:=Rect2i(Vector2i(rig.drawn_head_position.floor())-Vector2i(112,64),Vector2i(192,128))
			var dressed:=snake_image().get_region(rect)
			all_parts(false)
			await settle()
			var bare:=snake_image().get_region(rect)
			all_parts(true)
			var native: Image=dressed.duplicate()
			dressed.resize(576,384,Image.INTERPOLATE_NEAREST)
			bare.resize(576,384,Image.INTERPOLATE_NEAREST)
			var paired:=Image.create(1152,384,false,Image.FORMAT_RGBA8)
			paired.fill(Color(0.10,0.08,0.12,1))
			paired.blend_rect(dressed,Rect2i(Vector2i.ZERO,dressed.get_size()),Vector2i.ZERO)
			paired.blend_rect(bare,Rect2i(Vector2i.ZERO,bare.get_size()),Vector2i(576,0))
			var number: int=int(route)*72+index
			for sub in ["native","comparison"]:
				var destination: String=folder+"/"+str(sub)+"/frame-%04d.png"%number
				check(not FileAccess.file_exists(destination),"Never overwrite a native motion frame")
				if not FileAccess.file_exists(destination): check((native if sub=="native" else paired).save_png(destination)==OK,"Save actual native motion frame")
	return {"frames":144,"fps":24,"seconds":6,"native_directory":folder+"/native","native_size":[192,128],"comparison_directory":folder+"/comparison","comparison_size":[1152,384],"comparison_layout":"Same native192x128 dressed left/bare right, each nearest3x; actual48pxgrid.","segments":segments}

func nearest_film_cloth(image: Image,point: Vector2) -> Dictionary:
	var nearest:=INF
	var actual:=Vector2.ZERO
	var count:=0
	for y in range(maxi(0,floori(point.y)-4),mini(image.get_height(),floori(point.y)+5)):
		for x in range(maxi(0,floori(point.x)-4),mini(image.get_width(),floori(point.x)+5)):
			var color:=image.get_pixel(x,y)
			# Actual coral/gold cloth paint, excluding green skin, cream scutes
			# and the transparent/plum surroundings of the recorded native crop.
			if color.a<0.55 or color.r<=color.g*1.15 or color.r<=color.b*1.15 or color.r<=0.12: continue
			count+=1
			var candidate:=Vector2(x+0.5,y+0.5)
			var distance:=candidate.distance_to(point)
			if distance<nearest: nearest=distance;actual=candidate
	return {"distance":nearest,"point":actual,"pixels":count}

func verify_recorded_film() -> void:
	var destination:=OUT+"film-raster-checks-"+revision+".json"
	if FileAccess.file_exists(destination):
		push_error("Never overwrite a recorded-film raster report")
		quit(1)
		return
	var native_report_path:=OUT+"native-checks-"+revision+".json"
	check(FileAccess.file_exists(native_report_path),"native capture report exists for the recorded film")
	if not FileAccess.file_exists(native_report_path): quit(1);return
	var capture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(native_report_path))
	var movie: Dictionary=capture.movie
	check(int(movie.frames)==144 and int(movie.fps)==24,"recorded film contains the agreed144native frames")
	path=Path.new()
	rig=Rig.new()
	root.add_child(rig)
	var cells: Array[Vector2i]=[]
	cells.assign(Map.MAP_ROUTES[0].cells)
	path.configure(cells,144.0,72.0)
	rig.configure(path)
	rig.show_bandana=true
	rig.show_guides=false
	var observed:=[]
	var maximum_distance:=0.0
	var maximum_residual_step:=0.0
	var landmarks:=0
	var frame_number:=0
	for segment: Dictionary in movie.segments:
		cells.assign(Map.MAP_ROUTES[int(segment.route)].cells)
		path.configure(cells,144.0,72.0)
		var previous:={}
		for index in range(72):
			path.seek(float(segment.start)+float(index)/24.0*float(segment.simulation_rate))
			rig.refresh()
			var pose_report: Dictionary=rig.bandana_pose_report()
			var filename:=str(movie.native_directory)+"/frame-%04d.png"%frame_number
			var image:=Image.load_from_file(filename)
			check(image!=null and image.get_size()==Vector2i(192,128),"recorded frame retains original native192x128 pixels")
			if image==null: continue
			var origin:=Vector2(Vector2i(rig.drawn_head_position.floor())-Vector2i(112,64))
			var state:={"frame":frame_number,"source_sha256":FileAccess.get_sha256(filename),"route":segment.route}
			for part in ["triangle","knot"]:
				var expected: Vector2=pose_report[part+"_root"]
				var actual:=nearest_film_cloth(image,expected-origin)
				landmarks+=1
				maximum_distance=maxf(maximum_distance,float(actual.distance))
				check(actual.pixels>0 and actual.distance<=2.5,"every actual movie frame retains cloth paint near both opposite roots")
				var world_pixel: Vector2=Vector2(actual.point)+origin
				var residual:=world_pixel-expected
				var side: float=(world_pixel-Vector2(pose_report.center)).dot(Vector2(pose_report.separation_axis))
				check(side>0.0 if part=="triangle" else side<0.0,"movie raster roots remain on opposite neck sides")
				var step:=0.0
				if previous.has(part):
					step=residual.distance_to(previous[part])
					maximum_residual_step=maxf(maximum_residual_step,step)
					check(step<=3.0,"actual movie root paint follows smooth attachment within3px raster residual change")
				previous[part]=residual
				state[part]={"root_distance_px":actual.distance,"coral_pixels_near_root":actual.pixels,"raster_residual_step_px":step,"actual_world_pixel":[world_pixel.x,world_pixel.y],"expected_root":[expected.x,expected.y]}
			observed.append(state)
			frame_number+=1
	check(frame_number==144 and landmarks==288,"both roots are checked in all144recorded frames")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"frames":frame_number,"tracked_actual_raster_roots":landmarks,"maximum_actual_cloth_root_distance_px":maximum_distance,"maximum_consecutive_raster_residual_step_px":maximum_residual_step,"native_cell_px":48,"observations":observed,"limits":"CPU inspection of already recorded native PNG pixels at expected opposite attachment neighborhoods, not a new render. Coral/gold paint classification excludes green/cream/plum; complete part masks and protectedface tests are in the native capture report. This validates recorded fixtures, not arbitrary gameplay or artistic approval."}
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s recorded directional bandana:%dframes,%dactualrasterroots,maxdistance%.4f,maxresidualstep%.4f"%["PASS" if failures.is_empty() else "FAIL",frame_number,landmarks,maximum_distance,maximum_residual_step])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
		if arg=="--record": record=true
		if arg=="--verify-film-only": verify_film_only=true
	if verify_film_only:
		verify_recorded_film()
		return
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required for actual raster acceptance")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	var destination:=OUT+"native-checks-"+revision+".json"
	if FileAccess.file_exists(destination):
		push_error("Choose a new native directional-bandana revision")
		quit(1)
		return
	root.size=Vector2i(1360,920)
	root.content_scale_size=Vector2i.ZERO
	wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.add_child(wrapper)
	await settle()
	arena=wrapper.review
	arena.autoplay=false
	arena.set_motion_paused(true)
	arena.set_debug(false)
	arena.set_grid(false)
	arena.set_shadows(true)
	rig=arena.rig
	rig.show_bandana=true
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"native current map and fitted sprites load")
	await retained_atlas()
	await raster_boundaries()
	await motion_rasters()
	check(changed_face_pixels==0,"front face, iris and muzzle pixels remain unchanged by garment")
	var movie:={}
	if record: movie=await film()
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"renderer":RenderingServer.get_video_adapter_name(),"native_cell_px":48,"atlas_layout":"32retainedheads,8columns×4pairedrows; native192x160 dressed above same bare. Partatlas96x96 triangle above knot; noresampling.","headings":atlas_states,"painted_frame_boundaries":boundary_states,"motion_poses":motion_states,"minimum_isolated_triangle_pixels":minimum_triangle_pixels,"minimum_isolated_knot_pixels":minimum_knot_pixels,"minimum_final_visible_triangle_pixels":minimum_visible_triangle_pixels,"minimum_final_visible_knot_pixels":minimum_visible_knot_pixels,"maximum_actual_root_pixel_distance_px":maximum_raster_root_distance,"maximum_actual_frame_centroid_step_px":maximum_raster_boundary_centroid_step,"protected_face_pixel_comparisons":protected_face_pixels,"changed_protected_face_pixels":changed_face_pixels,"paused_pixels_exact":paused_pixels_exact,"movie":movie,"limits":"Actual native GPU alpha, finalocclusion and rasterlandmark checks on currentmap/turnfixtures. Pixelgridquantization allows2.5px root/centroid tolerance. Artistic approval, arbitrary steering, Web and phone acceptance remain separate."}
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s native directional bandana:32retainedheads,31rasterboundaries,18motionposes,protectedface,pause%s"%["PASS" if failures.is_empty() else "FAIL",",144closeupframes" if record else ""])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
