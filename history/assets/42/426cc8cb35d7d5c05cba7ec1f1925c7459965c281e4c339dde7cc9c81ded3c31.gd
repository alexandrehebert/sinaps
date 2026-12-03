extends "res://tests/capture_bandana_directional.gd"
## Actual shared cloth paint must overlap; stable separate roots are insufficient.
const EVIDENCE_OUT := "res://art/previews/round-62-bandana-game/"
var junction_records := []
var minimum_junction_overlap := 1000000
var minimum_connected_fraction := 1.0
var connected_atlas := Image.create(768,384,false,Image.FORMAT_RGBA8)
var connected_tiles := 0

func save_image(image: Image,name: String) -> void:
	var filename:=EVIDENCE_OUT+"worker-"+name+"-"+revision+".png"
	check(not FileAccess.file_exists(filename),"Never overwrite "+filename)
	if not FileAccess.file_exists(filename): check(image.save_png(filename)==OK,"Save "+filename)

func isolation(enabled: bool,part: String="") -> void:
	super.isolation(enabled,"wrap" if part=="cloth" else part)
	if enabled and part=="cloth": rig.bandana.paint_nodes().triangle.visible=true

func actual_parts() -> Dictionary:
	var result:=await super.actual_parts()
	var report: Dictionary=rig.bandana_pose_report()
	var rect:=cloth_rect()
	var junction: Vector2=report.junction
	isolation(true,"wrap")
	await settle()
	var wrap:=snake_image().get_region(rect)
	isolation(true,"cloth")
	await settle()
	var cloth:=snake_image().get_region(rect)
	var components:=alpha_components(cloth)
	var total:=0
	var large:=0
	for count in components:
		total+=count
		if count>=3: large+=1
	var fraction:=float(components[0])/float(maxi(1,total)) if not components.is_empty() else 0.0
	minimum_connected_fraction=minf(minimum_connected_fraction,fraction)
	check(large==1 and fraction>=0.98,"actual wrap and triangle form one connected cloth silhouette without outer-outline bridging")
	var overlap:=0
	var triangle: Image=last_masks.triangle
	for y in cloth.get_height():
		for x in cloth.get_width():
			var point:=Vector2(rect.position)+Vector2(x+0.5,y+0.5)
			if point.distance_to(junction)>3.0: continue
			if wrap.get_pixel(x,y).a>=0.55 and triangle.get_pixel(x,y).a>=0.55: overlap+=1
	minimum_junction_overlap=mini(minimum_junction_overlap,overlap)
	check(overlap>=2,"actual wrap and triangle share at least2opaque native paint pixels near their junction")
	if connected_tiles<32:
		connected_atlas.blit_rect(cloth,Rect2i(Vector2i.ZERO,Vector2i(96,96)),Vector2i((connected_tiles%8)*96,(connected_tiles/8)*96))
		connected_tiles+=1
	junction_records.append({"view":report.view_id,"head_angle_degrees":rad_to_deg(report.head_angle),"neck_angle_degrees":rad_to_deg(report.neck_angle),"overlap_pixels_near_junction":overlap,"connected_fraction":fraction,"components":components,"native_opaque_pixels":total})
	isolation(false)
	await settle()
	return result

func film() -> Dictionary:
	# Keep prior captures intact while retaining the proven closeup recorder.
	var saved:=revision
	revision="assembled-worker-"+revision
	var result:=await super.film()
	revision=saved
	return result

func verify_worker_film(movie: Dictionary) -> Dictionary:
	var observations:=[]
	var maximum_distance:=0.0
	var maximum_step:=0.0
	var count:=0
	var number:=0
	for segment: Dictionary in movie.segments:
		arena.select_route(int(segment.route))
		arena.set_length(3)
		arena.set_motion_paused(true)
		var previous:={}
		for index in range(72):
			arena.seek_motion(float(segment.start)+float(index)/24.0*float(segment.simulation_rate))
			var pose: Dictionary=rig.bandana_pose_report()
			var filename:=str(movie.native_directory)+"/frame-%04d.png"%number
			var image:=Image.load_from_file(filename)
			check(image!=null and image.get_size()==Vector2i(192,128),"actual recorded frame preserves native crop pixels")
			if image==null: continue
			var origin:=Vector2(Vector2i(rig.drawn_head_position.floor())-Vector2i(112,64))
			var state:={"frame":number,"source_sha256":FileAccess.get_sha256(filename)}
			for part in ["triangle","knot"]:
				var expected: Vector2=pose[part+"_root"]
				var actual:=nearest_film_cloth(image,expected-origin)
				count+=1
				maximum_distance=maxf(maximum_distance,float(actual.distance))
				check(actual.pixels>0 and actual.distance<=2.5,"both cloth landmarks retain actual coral paint in every recorded frame")
				var world: Vector2=Vector2(actual.point)+origin
				var residual:=world-expected
				var side: float=(world-Vector2(pose.center)).dot(Vector2(pose.separation_axis))
				check(side>0.0 if part=="triangle" else side<0.0,"recorded cloth landmarks remain on opposite neck sides")
				var step:=0.0
				if previous.has(part):
					step=residual.distance_to(previous[part])
					maximum_step=maxf(maximum_step,step)
					check(step<=3.0,"recorded cloth landmark paint follows continuous attachment without a raster jump")
				previous[part]=residual
				state[part]={"root_distance_px":actual.distance,"residual_step_px":step,"paint_pixels_near_root":actual.pixels}
			observations.append(state)
			number+=1
	check(number==144 and count==288,"both painted landmarks are checked in every recorded frame")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"frames":number,"actual_raster_landmarks":count,"maximum_root_pixel_distance_px":maximum_distance,"maximum_consecutive_raster_residual_step_px":maximum_step,"observations":observations,"limits":"CPU inspection of recorded native coral/gold pixels near known opposite landmarks. Full cloth connectivity is verified from isolated GPU paint separately; no new render or artistic approval inferred."}
	FileAccess.open(EVIDENCE_OUT+"worker-film-raster-"+revision+".json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	return report

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
		if arg=="--record": record=true
	if DisplayServer.get_name()=="headless":
		push_error("Native renderer required for assembled-cloth raster checks")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(EVIDENCE_OUT)
	var filename:=EVIDENCE_OUT+"worker-native-"+revision+".json"
	if FileAccess.file_exists(filename):
		push_error("Choose a new worker native revision")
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
	connected_atlas.fill(Color(0.10,0.08,0.12,1))
	check(wrapper.issues.is_empty() and arena.issues.is_empty(),"current map loads new assembled cloth")
	await retained_atlas()
	save_image(connected_atlas,"connected-wrap-triangle-native32")
	await raster_boundaries()
	await motion_rasters()
	check(changed_face_pixels==0,"assembled cloth preserves protected front face, eyes and muzzle")
	var movie:={}
	var film_check:={}
	if record:
		movie=await film()
		film_check=verify_worker_film(movie)
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"renderer":RenderingServer.get_video_adapter_name(),"source":"assembled-cloth-v2 generated study / assembled-v6 extracted templates","native_cell_px":48,"head_positions":atlas_states,"painted_head_boundaries":boundary_states,"motion_poses":motion_states,"junction_checks":junction_records,"minimum_opaque_junction_overlap_pixels":minimum_junction_overlap,"minimum_connected_cloth_fraction":minimum_connected_fraction,"minimum_final_visible_triangle_pixels":minimum_visible_triangle_pixels,"minimum_final_visible_knot_pixels":minimum_visible_knot_pixels,"maximum_actual_root_pixel_distance_px":maximum_raster_root_distance,"maximum_actual_head_boundary_centroid_step_px":maximum_raster_boundary_centroid_step,"protected_face_comparisons":protected_face_pixels,"changed_protected_face_pixels":changed_face_pixels,"paused_pixels_exact":paused_pixels_exact,"movie":movie,"film_raster_check":film_check,"limits":"32rendered retained head positions use3new extracted generated templates with continuous projection, not32new authored drawings. Native checks cover replay fixtures and true overlapping wrap/triangle paint with outer outline disabled. No artistic, arbitrary-steering, Web or phone acceptance inferred."}
	FileAccess.open(filename,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s assembled cloth native:32headpositions,31headboundaries,18motionposes,%djunctions%s"%["PASS" if failures.is_empty() else "FAIL",junction_records.size(),",144recordedframes" if record else ""])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
