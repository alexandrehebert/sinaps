extends SceneTree
## Independent configured turn/organic presentation checks; ground motion stays exact.
const PathScript := preload("res://presentation/charlie2d/head_led_path.gd")
const RigScript := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-46-charlie-organic-turn/"
var checks:=0
var poses:=0
var triangles:=0
var reversed:=0
var degenerate:=0
var min_area:=INF
var max_ground_error:=0.0
var max_attachment_error:=0.0
var max_wobble:=0.0
var max_tip_error:=0.0
var failures:=PackedStringArray()
var turn_types:={}
var hashes:={}
var revision:="v1"
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message): failures.append(message)
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var output:=OUT+"review-checks-"+revision+".json"
	if FileAccess.file_exists(output):
		push_error("Choose a new report revision")
		quit(1)
		return
	var path:=PathScript.new()
	path.configure(Routes.cells(0),144)
	var rig:=RigScript.new()
	root.add_child(rig)
	rig.configure(path)
	check(rig.issues.is_empty(),"source artwork loads")
	check(rig.organic_enabled,"subtle organic presentation is enabled by default")
	check(not rig.legacy_heading_views,"corrected view selection is default")
	check(not rig.match_body and rig.native_pixel_step==0.0,"original artwork sampling remains default")
	for view: Dictionary in rig.views:
		var source: String=rig.SOURCE+str(view.closed)
		hashes[source]=FileAccess.get_sha256(source)
	for route_index in Routes.count():
		for cells in Routes.LENGTHS:
			path.configure(Routes.cells(route_index),float(cells)*48,72,Routes.meals(route_index,float(cells)*48))
			check(path.issues.is_empty(),"all retained route/length fixtures configure")
			for turn: Dictionary in path.turns:
				turn_types[str(turn.incoming)+" -> "+str(turn.outgoing)]=true
				for key in ["entry","exit"]:
					var s: Dictionary=path.sample_rail(float(turn[key+"_distance"]))
					check(s.tangent.distance_to(turn["incoming" if key=="entry" else "outgoing"])<0.0001,"cell-border ground heading is unchanged")
			var times: Array[float]=[]
			for i in range(25): times.append(path.duration*float(i)/24)
			for turn: Dictionary in path.turns:
				for f in [0.0,0.25,0.5,0.75,1.0]:
					var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),f)
					if distance>=path.initial_length: times.append((distance-path.initial_length)/path.speed)
			for time in times:
				path.seek(time)
				pose(path,rig)
	# A fine complete heading sweep checks selection wrap/cardinal stability.
	for degrees in range(720):
		rig.set_pose_override(deg_to_rad(float(degrees)*0.5),144,Vector2(336,288))
		check(rig.heading.distance_to(Vector2.from_angle(deg_to_rad(float(degrees)*0.5)))<0.0001,"presentation does not steer static ground heading")
		check(rig.front_sprite.rotation==0.0,"authored head is never rotated to fake a view")
	for degrees in [0,90,180,270]:
		rig.set_pose_override(deg_to_rad(float(degrees)),144,Vector2(336,288))
		var selected: float=rig.selected_view.angle
		check(absf(wrapf(selected-deg_to_rad(float(degrees)),-PI,PI))<0.0001,"cardinal views remain exact")
	rig.clear_pose_override()
	path.configure(Routes.cells(4),144,72)
	var time:=maxf(0.0,(float(path.turns[0].entry_distance)-path.initial_length)/path.speed+0.2)
	path.seek(time)
	rig.refresh()
	var before:=rig.vertices.duplicate()
	var head: Vector2=rig.drawn_head_position
	var key: String=rig.view_key
	path.set_paused(true)
	path.advance(0.75)
	rig.refresh()
	check(before==rig.vertices and head==rig.drawn_head_position and key==rig.view_key,"pause freezes organic mesh, head position and view")
	path.seek(time+0.25)
	rig.refresh()
	path.seek(time)
	rig.refresh()
	check(before==rig.vertices and head==rig.drawn_head_position and key==rig.view_key,"seeking back reproduces exact organic pose")
	check(turn_types.size()==8,"all eight ordered cardinal turns exercised")
	for source: String in hashes: check(FileAccess.get_sha256(source)==hashes[source],"original head PNG bytes remain unchanged")
	var report:={"passed":failures.is_empty(),"checks":checks,"poses":poses,"triangles":triangles,"reversed":reversed,"degenerate":degenerate,"minimum_signed_double_area":min_area,"max_ground_error_px":max_ground_error,"max_attachment_error_px":max_attachment_error,"max_body_surface_displacement_px":max_wobble,"max_tail_endpoint_displacement_px":max_tip_error,"heading_sweep_samples":720,"turn_types":turn_types.keys(),"source_sha256":hashes,"failures":Array(failures),"limits":"Configured geometry, deterministic presentation and source preservation. Logical angle tests do not alone prove painted facing order; native visual review remains separate. Artistic approval, gameplay collisions/input, feeding, Web/phone and material advection remain open."}
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s organic-turn: %d checks / %d poses / %d triangles / %d reversed / %d degenerate; ground %.8fpx, body wobble %.5fpx"%["PASS" if failures.is_empty() else "FAIL",checks,poses,triangles,reversed,degenerate,max_ground_error,max_wobble])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
func pose(path,rig) -> void:
	poses+=1
	rig.organic_enabled=false
	rig.refresh()
	var base: Array=rig.body_sections.duplicate(true)
	var ground_head: Vector2=rig.head_position
	var draw_head: Vector2=rig.drawn_head_position
	var heading: Vector2=rig.heading
	rig.organic_enabled=true
	rig.refresh()
	check(rig.head_position==ground_head and rig.drawn_head_position==draw_head and rig.heading==heading,"organic surface motion does not move or turn the skull")
	var error: float=rig.head_position.distance_to(path.sample(path.body_length).position)
	max_ground_error=maxf(max_ground_error,error)
	check(error<0.0001,"leading skull ground reference remains exact trail sample")
	check(rig.body_sections.size()==base.size(),"organic surface preserves rail sampling count")
	for i in range(base.size()):
		var section: Dictionary=rig.body_sections[i]
		var original: Dictionary=base[i]
		check(section.ground_position==original.ground_position and section.ground_tangent==original.ground_tangent,"organic motion preserves every ground rail sample")
		var displacement: float=Vector2(section.position).distance_to(original.position)
		max_wobble=maxf(max_wobble,displacement)
		check(displacement<=0.5001,"body/tail surface movement remains below half a native pixel")
	var tip: float=Vector2(rig.body_sections[0].position).distance_to(base[0].position)
	max_tip_error=maxf(max_tip_error,tip)
	check(tip<0.0001,"tail tip is anchored rather than swimming off its route")
	var attachment: float=Vector2(rig.body_sections[-1].position).distance_to(rig.drawn_head_position)
	max_attachment_error=maxf(max_attachment_error,attachment)
	check(attachment<0.0001,"organic body remains attached under raised skull")
	for j in range(0,rig.indices.size(),3):
		var a: Vector2=rig.vertices[rig.indices[j]]
		var b: Vector2=rig.vertices[rig.indices[j+1]]
		var c: Vector2=rig.vertices[rig.indices[j+2]]
		var area: float=(b-a).cross(c-a)
		min_area=minf(min_area,area)
		triangles+=1
		if area < -0.00001: reversed+=1
		elif absf(area)<0.00001: degenerate+=1
	check(reversed==0 and degenerate==0,"organic projected mesh has no reversed or degenerate triangles")
