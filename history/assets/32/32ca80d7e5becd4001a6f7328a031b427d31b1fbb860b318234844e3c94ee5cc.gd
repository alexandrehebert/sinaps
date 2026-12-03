extends SceneTree
## Actual-mesh regressions for true-point, floor-seated tails on all route fixtures.
const PathScript := preload("res://presentation/charlie2d/head_led_path.gd")
const RigScript := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const HeightProfile := preload("res://presentation/charlie2d/head_led_height_profile.gd")
const OUT := "res://art/previews/round-57-charlie-driven-tail/"
var checks:=0
var poses:=0
var triangles:=0
var reversed:=0
var degenerate:=0
var min_area:=INF
var ground_min_area:=INF
var ground_reversed:=0
var ground_degenerate:=0
var max_ground_error:=0.0
var max_attachment_error:=0.0
var max_tip_error:=0.0
var max_height_error:=0.0
var failures:=PackedStringArray()
var worst_fold:={}
var current_pose:={}
var turn_types:={}
var hashes:={}
var revision:="v1"
var selected_lift:=-1.0
var heights: Array[float]=[0.0,6.0,12.0]
var heights_exercised:=[]
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok and not failures.has(message): failures.append(message)
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
		if arg.begins_with("--lift="): selected_lift=float(arg.trim_prefix("--lift="))
	if selected_lift>=0: heights=[selected_lift]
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
	check(not rig.match_body and rig.native_pixel_step==0.0,"original source appearance remains default")
	for view: Dictionary in rig.views:
		var filename: String=rig.SOURCE+str(view.closed)
		hashes[filename]=FileAccess.get_sha256(filename)
	for lift in heights:
		rig.head_lift_px=lift
		check(absf(rig.head_lift_px-lift)<0.0001,"requested supported height is not silently clamped")
		heights_exercised.append(rig.head_lift_px)
		rig.organic_enabled=true
		for route_index in Routes.count():
			for cells in Routes.LENGTHS:
				path.configure(Routes.cells(route_index),float(cells)*48,72,Routes.meals(route_index,float(cells)*48))
				check(path.issues.is_empty(),"route and length configure")
				for turn: Dictionary in path.turns:
					turn_types[str(turn.incoming)+" -> "+str(turn.outgoing)]=true
					for key in ["entry","exit"]:
						var state: Dictionary=path.sample_rail(float(turn[key+"_distance"]))
						check(state.tangent.distance_to(turn["incoming" if key=="entry" else "outgoing"])<0.0001,"cell-border ground yaw is unchanged")
				var times: Array[float]=[]
				for i in range(25): times.append(path.duration*float(i)/24)
				for turn: Dictionary in path.turns:
					for fraction in [0.0,0.25,0.5,0.75,1.0]:
						var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
						if distance>=path.initial_length: times.append((distance-path.initial_length)/path.speed)
				for time in times:
					path.seek(time)
					rig.refresh()
					current_pose={"height":lift,"route":Routes.id_at(route_index),"cells":cells,"time":time,"organic":true}
					pose(path,rig)
		# An independent static heading sweep includes short lengths and all cardinals.
		for cells in [1,2,3,6,10]:
			for i in range(32):
				rig.set_pose_override(TAU*float(i)/32,float(cells)*48,Vector2(336,288))
				current_pose={"height":lift,"static_degrees":float(i)*360/32,"cells":cells,"organic":true}
				pose(null,rig)
			rig.clear_pose_override()
		# Organic-off tight bends test the new height profile on its own.
		rig.organic_enabled=false
		for route_index in [4,5]:
			for cells in [1,2,3]:
				path.configure(Routes.cells(route_index),float(cells)*48,72)
				for turn: Dictionary in path.turns:
					for fraction in [0.25,0.5,0.75]:
						var distance:=lerpf(float(turn.entry_distance),float(turn.exit_distance),fraction)
						if distance<path.initial_length: continue
						path.seek((distance-path.initial_length)/path.speed)
						rig.refresh()
						current_pose={"height":lift,"route":Routes.id_at(route_index),"cells":cells,"time":path.elapsed,"organic":false}
						pose(path,rig)
	rig.organic_enabled=true
	path.configure(Routes.cells(4),144,72)
	path.seek(1.0)
	rig.refresh()
	var held:=rig.vertices.duplicate()
	var head: Vector2=rig.drawn_head_position
	var yaw: Vector2=rig.heading
	path.set_paused(true)
	path.advance(0.5)
	rig.refresh()
	check(held==rig.vertices and head==rig.drawn_head_position and yaw==rig.heading,"pause freezes grounded posture and source view")
	path.seek(1.25)
	rig.refresh()
	path.seek(1.0)
	rig.refresh()
	check(held==rig.vertices and head==rig.drawn_head_position,"seek reproduces the complete higher pose")
	check(turn_types.size()==8,"all eight ordered cardinal turns exercised")
	for filename: String in hashes: check(FileAccess.get_sha256(filename)==hashes[filename],"source head PNGs unchanged")
	var report:={"passed":failures.is_empty(),"checks":checks,"poses":poses,"triangles":triangles,"heights_px":heights_exercised,"projected_reversed_overlap":reversed,"projected_degenerate_overlap":degenerate,"ground_reversed":ground_reversed,"ground_degenerate":ground_degenerate,"minimum_ground_signed_double_area":ground_min_area,"minimum_signed_double_area":min_area,"max_ground_error_px":max_ground_error,"max_attachment_error_px":max_attachment_error,"max_tail_height_error_px":max_tip_error,"max_effective_height_error_px":max_height_error,"worst_fold":worst_fold,"turn_types":turn_types.keys(),"source_sha256":hashes,"failures":Array(failures),"limits":"Final modest gameplay-art lift requires zero projected and ground-space folds; finite ordered topology and native appearance are checked separately. Configured actual-mesh/ground/attachment coverage. Artistic approval, exact reference likeness, collision/head occupancy, feeding and Web/phone remain separate."}
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	print("%s tail-wobble: %d checks / %d poses / %d triangles / %d reversed / %d degenerate; heights%s ground%.8fpx attachment%.8fpx"%["PASS" if failures.is_empty() else "FAIL",checks,poses,triangles,reversed,degenerate,str(heights_exercised),max_ground_error,max_attachment_error])
	for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)
func pose(path,rig) -> void:
	poses+=1
	check(rig.front_sprite.rotation==0.0,"head painting is not rotated to imply elevation")
	var expected_height: float=HeightProfile.effective_lift(rig.body_length,rig.head_lift_px)
	var height_error: float=absf((rig.head_position.y-rig.drawn_head_position.y)-expected_height)
	max_height_error=maxf(max_height_error,height_error)
	check(height_error<0.0001,"effective height follows the requested/short-body cap contract")
	check(absf(rig.effective_head_lift_px-expected_height)<0.0001,"explicit effective height matches the projected skull")
	if path!=null:
		var error: float=rig.head_position.distance_to(path.sample(path.body_length).position)
		max_ground_error=maxf(max_ground_error,error)
		check(error<0.0001,"ground skull reference remains the exact leading sample")
	var attachment: float=Vector2(rig.body_sections[-1].position).distance_to(rig.drawn_head_position)
	max_attachment_error=maxf(max_attachment_error,attachment)
	check(attachment<0.0001,"flexible ribbon reaches the raised skull without a gap")
	var tip: float=absf(float(rig.body_sections[0].height_px))
	max_tip_error=maxf(max_tip_error,tip)
	check(tip<0.0001,"tail tip remains on the ground")
	check(rig.body_sections[0].half_width==0.0,"tail terminates at one true point without a minimum-width line")
	check(rig.vertices[0]==rig.vertices[1],"tip pair collapses to one point")
	var tail: Dictionary=rig.body_sections[0]
	var lateral: Vector2=Vector2(-tail.ground_tangent.y,tail.ground_tangent.x)*float(tail.organic_offset_px)
	check(absf(tail.position.y-tail.ground_position.y-lateral.y-rig.HALF_WIDTH*tail.ground_tangent.x*tail.ground_tangent.x)<0.0001,"tail sways sideways on the floor without extra elevation")
	check(float(rig.body_sections[1].half_width)>0.95,"rounded cap opens to a visible radius within its first native pixel")
	check(float(tail.along)>0.0 and float(tail.along)<=6.0,"only the final six rendered pixels are trimmed")
	if path!=null:
		check(absf(rig.body_length-path.body_length)<0.0001,"rounded trim leaves logical occupied length unchanged")
	var previous_height:=-0.0001
	for section: Dictionary in rig.body_sections:
		var expected: Vector2=section.ground_position+Vector2(0,section.floor_offset_px-section.height_px)+Vector2(-section.ground_tangent.y,section.ground_tangent.x)*float(section.organic_offset_px)
		check(Vector2(section.position).distance_to(expected)<0.0001,"floor seating is presentation only; ground samples remain explicit")
		check(float(section.floor_offset_px)>=0.0 and float(section.floor_offset_px)<=rig.HALF_WIDTH+0.0001,"tail seating stays inside tube radius")
		if path!=null: check(Vector2(section.ground_position).distance_to(path.sample(section.along).position)<0.0001,"tail does not alter the occupied trail")
		if float(section.along)<=rig.body_length-HeightProfile.rise_length(rig.body_length):
			check(absf(float(section.height_px))<0.0001,"body behind local neck remains exactly on floor")
		check(section.height_px>=-0.0001 and section.height_px<=rig.head_lift_px+0.0001,"rise stays within requested head elevation")
		check(section.height_px+0.0001>=previous_height,"height rises continuously without going back down")
		previous_height=section.height_px
	for j in range(0,rig.indices.size(),3):
		var a: Vector2=rig.vertices[rig.indices[j]]
		var b: Vector2=rig.vertices[rig.indices[j+1]]
		var c: Vector2=rig.vertices[rig.indices[j+2]]
		var ia: int=rig.indices[j]/2
		var ib: int=rig.indices[j+1]/2
		var ic: int=rig.indices[j+2]/2
		var ga:=a+Vector2(0,float(rig.body_sections[ia].height_px))
		var gb:=b+Vector2(0,float(rig.body_sections[ib].height_px))
		var gc:=c+Vector2(0,float(rig.body_sections[ic].height_px))
		var ground_area: float=(gb-ga).cross(gc-ga)
		ground_min_area=minf(ground_min_area,ground_area)
		if ground_area < -0.00001: ground_reversed+=1
		elif absf(ground_area)<0.00001: ground_degenerate+=1
		check(a.is_finite() and b.is_finite() and c.is_finite(),"all projected vertices are finite")
		var area: float=(b-a).cross(c-a)
		min_area=minf(min_area,area)
		triangles+=1
		if area < -0.00001:
			reversed+=1
			if worst_fold.is_empty(): worst_fold=current_pose.merged({"triangle":j/3,"area":area})
		elif absf(area)<0.00001: degenerate+=1
	check(ground_reversed==0 and ground_degenerate==0,"ground ribbon has no reversed or degenerate triangles")
	check(reversed==0 and degenerate==0,"final local projected ribbon has no reversed or degenerate triangles")
	check(rig.indices.size()==(rig.body_sections.size()-1)*6-3,"one tip fan followed by two triangles per adjacent full section")
