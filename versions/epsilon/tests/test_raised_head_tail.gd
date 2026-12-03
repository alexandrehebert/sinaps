extends SceneTree
## Independent ground-path, projected elevation and continuous tail review.
const PathScript := preload("res://presentation/charlie2d/head_led_path.gd")
const RigScript := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-45-charlie-raised-head-tail/"
var checks := 0
var failures := PackedStringArray()
var poses := 0
var triangles := 0
var reversed := 0
var degenerate := 0
var minimum_area := INF
var max_ground_error := 0.0
var max_attachment_error := 0.0
var max_projection_error := 0.0
var turn_types := {}
var source_hashes := {}
var revision := "v1"
var requested_lift_px := 6.0
var matrix_lift_px := 6.0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks += 1
	if not ok and not failures.has(message): failures.append(message)
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
		if arg.begins_with("--lift="): requested_lift_px=float(arg.trim_prefix("--lift="))
	DirAccess.make_dir_recursive_absolute(OUT)
	var path := PathScript.new()
	path.configure(Routes.cells(0),144)
	var rig := RigScript.new()
	root.add_child(rig)
	rig.configure(path)
	rig.head_lift_px=10.0
	check(rig.head_lift_px==6.0,"unsafe greater height is clamped to independently verified six pixels")
	rig.head_lift_px=-1.0
	check(rig.head_lift_px==0.0,"negative height is clamped to the floor")
	rig.head_lift_px=requested_lift_px
	matrix_lift_px=rig.head_lift_px
	check(matrix_lift_px==clampf(requested_lift_px,0.0,6.0),"actual matrix lift is the supported clamped value")
	rig.refresh()
	check(rig.issues.is_empty(),"artwork loads without issues")
	check(not rig.match_body,"original artwork rendering is the default")
	check(rig.native_pixel_step==0.0,"forced head pixel blocks are disabled")
	check(rig.long_tail,"graceful adaptive tail is the default")
	for entry: Dictionary in rig.views:
		var filename: String=rig.SOURCE+str(entry.closed)
		source_hashes[filename]=FileAccess.get_sha256(filename)
	for route_index in Routes.count():
		for cells in Routes.LENGTHS:
			path.configure(Routes.cells(route_index),float(cells)*48,72,Routes.meals(route_index,float(cells)*48))
			check(path.issues.is_empty(),"route/length configures without issues")
			for turn: Dictionary in path.turns:
				turn_types[str(turn.incoming)+" -> "+str(turn.outgoing)]=true
				for key in ["entry","exit"]:
					var distance: float=turn[key+"_distance"]
					var state: Dictionary=path.sample_rail(distance)
					var expected: Vector2=turn["incoming" if key=="entry" else "outgoing"]
					check(state.tangent.distance_to(expected)<0.0001,"exact ground border turn heading")
			var times: Array[float]=[]
			for frame in range(25): times.append(path.duration*float(frame)/24)
			for turn: Dictionary in path.turns:
				for f in [0.0,0.25,0.5,0.75,1.0]:
					var d:=lerpf(float(turn.entry_distance),float(turn.exit_distance),f)
					if d>=path.initial_length: times.append((d-path.initial_length)/path.speed)
			for time in times:
				path.seek(time)
				rig.refresh()
				pose(path,rig)
	for cells in [1,2,3,6,10]:
		for i in range(32):
			rig.set_pose_override(float(i)*TAU/32,float(cells)*48,Vector2(336,288))
			pose(null,rig)
		check(rig.body_sections[0].half_width<1.0,"tail has one small terminal tip")
		rig.set_pose_override(0,float(cells)*48,Vector2(336,288))
		var widths:=[]
		for section: Dictionary in rig.body_sections: widths.append(float(section.half_width))
		for i in range(1,widths.size()):
			check(float(widths[i])+0.0001>=float(widths[i-1]),"straight unbulged tail width increases without a second taper")
	var held_ground: Vector2=rig.head_position
	var held_heading: Vector2=rig.heading
	rig.head_lift_px=0.0
	rig.refresh()
	check(rig.head_position==held_ground and rig.heading==held_heading,"height never steers or moves ground reference")
	check(rig.drawn_head_position==held_ground,"zero lift rests skull at the ground reference")
	rig.head_lift_px=6.0
	rig.refresh()
	check(rig.head_position==held_ground,"restoring elevation leaves head ground trail unchanged")
	rig.clear_pose_override()
	path.configure(Routes.cells(11),144,72,Routes.meals(11,144))
	var contact: float=path.foods[0].contact_distance
	var tail_hold:=[]
	for distance in [contact+1.0,contact+20.0]:
		path.seek((distance-path.initial_length)/path.speed)
		rig.refresh()
		tail_hold.append(path.tail_distance)
	check(absf(float(tail_hold[0])-float(tail_hold[1]))<0.0001,"growth still holds ground tail")
	path.set_paused(true)
	var before:=rig.vertices.duplicate()
	var head_before: Vector2=rig.drawn_head_position
	path.advance(0.5)
	rig.refresh()
	check(before==rig.vertices and head_before==rig.drawn_head_position,"pause freezes projected body and raised head")
	# Continuity under infinitesimal length growth, independently of an event clock.
	var widest_step:=0.0
	for length in [96.0,144.0,192.0,240.0,288.0,480.0]:
		rig.set_pose_override(0,length,Vector2(336,288))
		var a:=[]
		for frac in [0.1,0.25,0.5,0.75]:
			var j:=int(float(rig.body_sections.size()-1)*frac)
			a.append(float(rig.body_sections[j].half_width))
		rig.set_pose_override(0,length+0.0001,Vector2(336,288))
		for i in range(4):
			var frac: float=[0.1,0.25,0.5,0.75][i]
			var j:=int(float(rig.body_sections.size()-1)*frac)
			widest_step=maxf(widest_step,absf(float(a[i])-float(rig.body_sections[j].half_width)))
	check(widest_step<0.15,"adaptive taper has no cell-boundary width pop")
	for filename: String in source_hashes:
		check(FileAccess.get_sha256(filename)==source_hashes[filename],"original head source unchanged")
	check(turn_types.size()==8,"all eight ordered cardinal turns exercised")
	rig.free()
	await process_frame
	var report:={"passed":failures.is_empty(),"checks":checks,"requested_lift_px":requested_lift_px,"actual_matrix_lift_px":matrix_lift_px,"poses":poses,"triangles":triangles,"reversed":reversed,"degenerate":degenerate,"minimum_signed_double_area":minimum_area,"max_ground_error_px":max_ground_error,"max_projected_attachment_error_px":max_attachment_error,"max_projection_formula_error_px":max_projection_error,"tail_width_growth_step_px":widest_step,"turn_types":turn_types.keys(),"source_sha256":source_hashes,"failures":Array(failures),"limits":"Configured presentation path and projected geometry only. Art approval, collisions/input, real food contact, Web/phone and new physical lighting remain separate."}
	var output:=OUT+"review-checks-"+revision+".json"
	assert(not FileAccess.file_exists(output))
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s raised-head/tail: %d checks / %d poses / %d triangles / %d reversed / %d degenerate; ground %.8fpx attachment %.8fpx"%["PASS" if failures.is_empty() else "FAIL",checks,poses,triangles,reversed,degenerate,max_ground_error,max_attachment_error])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
func pose(path,rig) -> void:
	poses+=1
	if path!=null:
		var state: Dictionary=path.sample(path.body_length)
		var error: float=rig.head_position.distance_to(state.position)
		max_ground_error=maxf(max_ground_error,error)
		check(error<0.0001,"skull ground reference remains the exact leading trail point")
	check(rig.drawn_head_position.distance_to(rig.head_position+Vector2(0,-rig.head_lift_px))<0.0001,"head elevation is a camera projection, not movement direction")
	var last_height:=-1.0
	for section: Dictionary in rig.body_sections:
		var expected: Vector2=section.ground_position+Vector2(0,-float(section.height_px))
		var error: float=Vector2(section.position).distance_to(expected)
		max_projection_error=maxf(max_projection_error,error)
		check(error<0.0001,"body screen position is ground trail minus its own continuous height")
		check(float(section.height_px)+0.0001>=last_height,"height rises monotonically through flexible neck")
		last_height=float(section.height_px)
		if path!=null:
			var ground: Vector2=path.sample(float(section.along)).position
			check(ground.distance_to(section.ground_position)<0.0001,"every ground body section remains on actual head trail")
	var last: Dictionary=rig.body_sections[-1]
	var attachment: float=Vector2(last.position).distance_to(rig.drawn_head_position)
	max_attachment_error=maxf(max_attachment_error,attachment)
	check(attachment<0.0001,"flexible ribbon reaches underneath raised skull center")
	for i in range(0,rig.indices.size(),3):
		var a: Vector2=rig.vertices[rig.indices[i]]
		var b: Vector2=rig.vertices[rig.indices[i+1]]
		var c: Vector2=rig.vertices[rig.indices[i+2]]
		var area: float=(b-a).cross(c-a)
		minimum_area=minf(minimum_area,area)
		triangles+=1
		if area < -0.00001: reversed+=1
		elif absf(area)<0.00001: degenerate+=1
	check(reversed==0 and degenerate==0,"projected body mesh has no reversed or degenerate faces")
