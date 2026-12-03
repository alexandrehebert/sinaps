extends SceneTree
## Independent attachment, actual-surface and original triangular-bib checks.
## Dense samples rebuild only the garment; full-rig map coverage stays bounded.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Map := preload("res://presentation/charlie_map_arena.gd")
const Heading := preload("res://presentation/charlie2d/head_led_heading_views.gd")
const Finish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const Tail := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
const OUT := "res://art/previews/round-58-charlie-bandana/"
var rig
var path
var failures := PackedStringArray()
var checks := 0
var poses := 0
var full_rig_poses := 0
var direct_poses := 0
var boundary_pairs := 0
var actual_triangles := 0
var degenerate := 0
var inconsistent_winding := 0
var minimum_area := INF
var maximum_center_error := 0.0
var maximum_knot_error := 0.0
var maximum_boundary_step := 0.0
var maximum_visibility_step := 0.0
var source_gold_pixels := 0
var source_opaque_pixels := 0
var revision := "v1"

func _initialize() -> void: call_deferred("run")

func check(valid: bool,message: String) -> void:
	checks+=1
	if not valid and not failures.has(message): failures.append(message)

func actual_meshes() -> void:
	var meshes: Array=rig.bandana.paint_meshes()
	check(meshes.size()==3,"wrap, triangular bib and upper tied bow expose actual painted meshes")
	for node in meshes:
		check(node.mesh!=null and node.texture!=null,"every painted garment part has a mesh and texture")
		if node.mesh==null: continue
		var arrays: Array=node.mesh.surface_get_arrays(0)
		var points: PackedVector2Array=arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		var orientation:=0.0
		for index in range(0,indices.size(),3):
			var a: Vector2=points[indices[index]]
			var b: Vector2=points[indices[index+1]]
			var c: Vector2=points[indices[index+2]]
			check(a.is_finite() and b.is_finite() and c.is_finite(),"actual painted mesh vertices remain finite")
			var area: float=(b-a).cross(c-a)
			minimum_area=minf(minimum_area,absf(area))
			actual_triangles+=1
			if absf(area)<=0.00001: degenerate+=1
			elif orientation==0.0: orientation=signf(area)
			elif area*orientation<0.0: inconsistent_winding+=1

func pose(inspect_mesh: bool=true) -> Dictionary:
	poses+=1
	var result: Dictionary=rig.bandana_pose_report()
	var along: float=rig.body_length-25.0
	var sample: Dictionary=rig._sample(along)
	var display: Dictionary=rig._display_state(along)
	var tangent: Vector2=sample.tangent
	var normal:=Vector2(-tangent.y,tangent.x)
	var width: float=rig.HALF_WIDTH*Tail.width_scale(along,rig.body_length)*float(sample.get("width_scale",1.0))*float(display.organic.width_scale)
	var expected_knot: Vector2=Vector2(display.position)-normal*(width+0.5)
	var center_error:=Vector2(result.center).distance_to(display.position)
	var knot_error:=Vector2(result.knot).distance_to(expected_knot)
	maximum_center_error=maxf(maximum_center_error,center_error)
	maximum_knot_error=maxf(maximum_knot_error,knot_error)
	check(center_error<0.0001,"collar stays on actual lifted flexible neck")
	check(knot_error<0.0001,"knot keeps the same negative-normal neck edge")
	check(absf(float(result.along)-along)<0.0001 and float(result.side)==-1.0,"fixed25px head distance and anatomical knot side are retained")
	check(Vector2(result.tangent).distance_to(tangent)<0.0001 and Vector2(result.normal).distance_to(normal)<0.0001,"garment follows continuous local ground frame")
	check((Vector2(result.knot)-Vector2(result.center)).dot(normal)<0.0,"knot cannot swap to the opposite neck side")
	check(Vector2(result.bib_tip).y>Vector2(result.bib_root).y+6.0,"triangular front bib always hangs screen-down")
	check(float(result.bib_visibility)>=0.0 and float(result.bib_visibility)<=1.0,"ventral bib visibility stays bounded")
	var points: PackedVector2Array=result.vertices
	check(not points.is_empty(),"pose report contains painted garment vertices")
	for point in points: check(point.is_finite(),"reported garment vertices remain finite")
	if inspect_mesh: actual_meshes()
	return result.duplicate(true)

func vertex_step(first: Dictionary,second: Dictionary) -> float:
	var a: PackedVector2Array=first.vertices
	var b: PackedVector2Array=second.vertices
	check(a.size()==b.size(),"garment topology remains fixed across headings and turns")
	if a.size()!=b.size(): return INF
	var maximum:=0.0
	for index in a.size(): maximum=maxf(maximum,a[index].distance_to(b[index]))
	maximum_visibility_step=maxf(maximum_visibility_step,absf(float(first.bib_visibility)-float(second.bib_visibility)))
	return maximum

func direct_refresh() -> void:
	rig.bandana.refresh(rig)
	direct_poses+=1

func full_refresh() -> void:
	rig.refresh()
	full_rig_poses+=1

func circle_and_boundary_checks() -> void:
	# Direct overrides avoid rebuilding thousands of unrelated body meshes.
	rig._override=true
	rig._override_anchor=Vector2(336,288)
	for length in [48.0,144.0]:
		for lift in [0.0,6.0,12.0]:
			rig.body_length=length
			rig._override_length=length
			rig.head_lift_px=lift
			var previous: Dictionary={}
			for index in range(361):
				rig._override_angle=deg_to_rad(float(index))
				direct_refresh()
				var current:=pose()
				if not previous.is_empty():
					check(vertex_step(previous,current)<2.5,"one-degree rotation never teleports cloth vertices")
					check(absf(float(previous.bib_visibility)-float(current.bib_visibility))<0.12,"front bib occlusion changes smoothly through North")
				previous=current
	var angles: Array[float]=[]
	for view: Dictionary in rig.views:
		if str(view.id) in Heading.OMITTED_VIEW_IDS: continue
		angles.append(fposmod(float(view.angle),TAU))
	angles.sort()
	rig.head_lift_px=6.0
	for index in angles.size():
		var following: float=angles[(index+1)%angles.size()]
		if index==angles.size()-1: following+=TAU
		var boundary: float=(angles[index]+following)*0.5
		rig.set_pose_override(boundary-0.000001,144.0)
		full_rig_poses+=1
		var before:=pose()
		var previous_view: String=rig.view_key
		rig.set_pose_override(boundary+0.000001,144.0)
		full_rig_poses+=1
		var after:=pose()
		check(previous_view!=rig.view_key,"boundary sample actually changes painted head frame")
		var movement:=vertex_step(before,after)
		maximum_boundary_step=maxf(maximum_boundary_step,movement)
		check(movement<0.001,"head frame boundaries cannot move garment geometry")
		check(absf(float(before.bib_visibility)-float(after.bib_visibility))<0.0001,"head frame boundaries cannot switch bib visibility")
		boundary_pairs+=1
	rig.clear_pose_override()

func map_checks() -> void:
	for route in Map.MAP_ROUTES:
		var cells: Array[Vector2i]=[]
		cells.assign(route.cells)
		for length in [1,2,3,6,10]:
			for lift in [0.0,6.0,12.0]:
				path.configure(cells,float(length)*48.0,72.0)
				check(path.issues.is_empty(),"map fixture fits all five lengths")
				rig.head_lift_px=lift
				# 495 complete rig poses across all map/length/lift cases.
				for index in range(11):
					path.seek(path.duration*float(index)/10.0)
					full_refresh()
					pose()
				# Fixed body length permits independent dense garment sampling;
				# this uses the same actual path and display-state functions.
				rig.body_length=path.body_length
				for turn: Dictionary in path.turns:
					var distances: Array[float]=[]
					for index in range(33):
						distances.append(lerpf(float(turn.entry_distance)-4.5,float(turn.exit_distance)+4.5,float(index)/32.0)+25.0-path.initial_length)
					for landmark in [float(turn.entry_distance),float(turn.exit_distance)]:
						for offset in [20.5,25.0,29.5]:
							for epsilon in [-0.0001,0.0001]: distances.append(landmark+offset-path.initial_length+epsilon)
					distances.sort()
					var previous: Dictionary={}
					var previous_distance:=0.0
					for distance in distances:
						if distance<0.0 or distance>path.maximum_travel: continue
						path.seek(distance/path.speed)
						direct_refresh()
						var current:=pose()
						if not previous.is_empty():
							check(vertex_step(previous,current)<=(distance-previous_distance)*8.0+0.001,"all painted cloth moves continuously across tight curve boundaries")
						previous=current
						previous_distance=distance

func original_bib_checks() -> void:
	var source:=Finish.read_image("res://art/exports/snake-rig-v2/bandana-master.png")
	var allowed:={}
	for y in source.get_height():
		for x in source.get_width():
			var color:=source.get_pixel(x,y)
			if color.a>0.0: allowed[color]=true
	var bib: Image=rig.bandana.bib_mesh.texture.get_image()
	var bounds:=bib.get_used_rect()
	check(bounds.size.x>=20 and bounds.size.y>=35,"source retains a broad original bib rather than a narrow red strip")
	check(float(bounds.size.x)/float(maxi(1,bounds.size.y))>0.40,"source preserves original broad triangular proportions")
	var bottom_width:=0
	for y in bib.get_height():
		for x in bib.get_width():
			var color:=bib.get_pixel(x,y)
			if color.a<=0.0: continue
			source_opaque_pixels+=1
			check(allowed.has(color),"bib preserves original coral, gold and dark outline RGBA values")
			if color.a>0.8 and color.r>color.g*1.05 and color.g>color.b*1.4 and color.g>100.0/255.0: source_gold_pixels+=1
			if y==bounds.end.y-1: bottom_width+=1
	check(source_gold_pixels>=50,"gold-bearing triangular front point is retained")
	check(bottom_width>0 and bottom_width<float(bounds.size.x)*0.5,"bib ends in the original tapered triangular point")
	check(source_opaque_pixels>=700,"the broad original collar and lower bib remain present")

func state_checks() -> void:
	var cells: Array[Vector2i]=[]
	cells.assign(Map.MAP_ROUTES[2].cells)
	path.configure(cells,144.0)
	rig.head_lift_px=6.0
	path.seek(1.6)
	path.set_paused(true)
	full_refresh()
	var held:=pose()
	var held_body: PackedVector2Array=rig.vertices.duplicate()
	var held_head: Vector2=rig.front_sprite.position
	path.advance(1.0)
	full_refresh()
	check(rig.bandana_pose_report()==held,"pause freezes complete cloth pose exactly")
	path.seek(2.5)
	full_refresh()
	path.seek(1.6)
	full_refresh()
	check(rig.bandana_pose_report()==held,"seek restores exact cloth geometry and bib visibility")
	rig.show_bandana=false
	full_refresh()
	check(not rig.bandana.visible and rig.vertices==held_body and rig.front_sprite.position==held_head,"toggle hides garment while preserving head and body geometry")
	rig.show_bandana=true
	full_refresh()
	check(rig.bandana.visible and rig.bandana_pose_report()==held,"toggle restores exact attachment, front bib and visibility")
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.size=Vector2i(1360,920)
	root.add_child(wrapper)
	await process_frame
	wrapper.review.autoplay=false
	wrapper.review.set_motion_paused(true)
	var toggle=wrapper.get("bandana_button")
	check(toggle!=null,"map still exposes its bandana control")
	if toggle!=null:
		toggle.button_pressed=false
		check(not wrapper.review.rig.show_bandana and not wrapper.review.rig.bandana.visible,"map signal hides actual revised garment")
		wrapper.set_motion_mode(false)
		check(not wrapper.review.rig.show_bandana,"map mode recreation preserves garment choice")
		toggle.button_pressed=true
		check(wrapper.review.rig.show_bandana and wrapper.review.rig.bandana.visible,"map signal restores actual revised garment")
	wrapper.queue_free()
	await process_frame

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var destination:=OUT+"geometry-checks-"+revision+".json"
	if FileAccess.file_exists(destination):
		push_error("Choose a new geometry report revision")
		quit(1)
		return
	var started:=Time.get_ticks_msec()
	path=Path.new()
	var cells: Array[Vector2i]=[]
	cells.assign(Map.MAP_ROUTES[0].cells)
	path.configure(cells,144.0)
	rig=Rig.new()
	root.add_child(rig)
	rig.configure(path)
	rig.show_bandana=true
	rig.show_guides=false
	check(rig.issues.is_empty(),"revised original-art garment loads")
	original_bib_checks()
	circle_and_boundary_checks()
	map_checks()
	await state_checks()
	check(degenerate==0,"actual garment meshes contain no zero-area triangles")
	check(inconsistent_winding==0,"actual garment surfaces retain consistent triangle orientation without folds")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"checks":checks,"poses":poses,"full_rig_poses":full_rig_poses,"direct_garment_poses":direct_poses,"head_frame_boundary_pairs":boundary_pairs,"actual_triangles":actual_triangles,"degenerate_triangles":degenerate,"inconsistent_winding":inconsistent_winding,"minimum_absolute_double_area_px2":minimum_area,"maximum_center_error_px":maximum_center_error,"maximum_knot_error_px":maximum_knot_error,"maximum_head_frame_vertex_step_px":maximum_boundary_step,"maximum_neighbor_visibility_step":maximum_visibility_step,"original_bib_opaque_pixels":source_opaque_pixels,"original_bib_gold_pixels":source_gold_pixels,"duration_seconds":float(Time.get_ticks_msec()-started)/1000.0,"native_cell_px":48,"coverage":"Fullcircle1degree×2lengths×3lifts;31actualheadframeboundaries;495fullmaprigposes across3routes×5lengths×3lifts;denseactualgarmentarc/boundarysamples;originalRGBA/gold/triangularpoint;screen-downbib;pause/seek/toggle/mapmode.","limits":"Geometry, original-art and control checks; native appearance, artistic approval and Web/phone verification are separate. Dense samples refresh garment directly rather than rebuilding body."}
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s bandana v2: %dposes,%dfullrig,%dtriangles,%dheadboundaries"%["PASS" if failures.is_empty() else "FAIL",poses,full_rig_poses,actual_triangles,boundary_pairs])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)
