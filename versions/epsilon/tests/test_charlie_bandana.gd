extends SceneTree
## Independent geometry/attachment acceptance; native appearance is a separate check.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Map := preload("res://presentation/charlie_map_arena.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-57-charlie-bandana/"
var failures := PackedStringArray()
var checks := 0
var poses := 0
var boundary_pairs := 0
var route_poses := 0
var maximum_center_error := 0.0
var maximum_knot_error := 0.0
var maximum_boundary_vertex_step := 0.0
var maximum_route_vertex_step := 0.0
var revision := "v1"
var rig
var path

func _initialize() -> void: call_deferred("run")

func check(valid: bool, message: String) -> void:
	checks += 1
	if not valid and not failures.has(message): failures.append(message)

func pose() -> Dictionary:
	var result: Dictionary = rig.bandana_pose_report()
	poses += 1
	var along: float = rig.body_length-25.0
	var reference: Dictionary = rig._sample(along)
	var display: Dictionary = rig._display_state(along)
	var tangent: Vector2 = reference.tangent
	var normal := Vector2(-tangent.y,tangent.x)
	var center: Vector2 = display.position
	var width: float = rig.HALF_WIDTH*float(reference.get("width_scale",1.0))*float(display.organic.width_scale)
	var taper: float = preload("res://presentation/charlie2d/head_led_tail_profile.gd").width_scale(along,rig.body_length)
	width *= taper
	var expected_knot := center-normal*(width+0.5)
	var center_error := Vector2(result.center).distance_to(center)
	var knot_error := Vector2(result.knot).distance_to(expected_knot)
	maximum_center_error = maxf(maximum_center_error,center_error)
	maximum_knot_error = maxf(maximum_knot_error,knot_error)
	check(center_error<0.0001,"collar center follows the actual lifted flexible neck")
	check(knot_error<0.0001,"knot stays on the negative normal edge plus cloth thickness")
	check(absf(float(result.along)-along)<0.0001,"collar remains exactly25px behind the leading skull")
	check(float(result.side)==-1.0,"one anatomical knot side is retained")
	check(Vector2(result.tangent).distance_to(tangent)<0.0001 and Vector2(result.normal).distance_to(normal)<0.0001,"cloth frame follows continuous local ground tangent")
	check((Vector2(result.knot)-Vector2(result.center)).dot(normal)<0.0,"knot never swaps to the opposite neck side")
	var points: PackedVector2Array = result.vertices
	check(not points.is_empty(),"cloth exposes actual nonempty painted mesh vertices")
	for point in points: check(point.is_finite(),"all painted cloth vertices stay finite")
	return result.duplicate(true)

func vertex_step(first: Dictionary, second: Dictionary) -> float:
	var a: PackedVector2Array = first.vertices
	var b: PackedVector2Array = second.vertices
	check(a.size()==b.size(),"cloth retains fixed topology across turns")
	if a.size()!=b.size(): return INF
	var maximum := 0.0
	for index in a.size(): maximum=maxf(maximum,a[index].distance_to(b[index]))
	return maximum

func circle_checks() -> void:
	for length in [48.0,144.0]:
		for lift in [0.0,6.0,12.0]:
			rig.head_lift_px=lift
			var previous: Dictionary = {}
			for step in range(721):
				rig.set_pose_override(deg_to_rad(float(step)*0.5),length)
				var current := pose()
				if not previous.is_empty():
					check(vertex_step(previous,current)<1.5,"half-degree rotation never teleports any cloth vertex")
				previous=current
	# Boundaries come from actual sorted retained frames; the omitted head view
	# is excluded, and the circular last/first boundary is tested explicitly.
	var angles: Array[float] = []
	for view: Dictionary in rig.views:
		if str(view.id) in preload("res://presentation/charlie2d/head_led_heading_views.gd").OMITTED_VIEW_IDS: continue
		angles.append(fposmod(float(view.angle),TAU))
	angles.sort()
	for index in angles.size():
		var next: float = angles[(index+1)%angles.size()]
		if index==angles.size()-1: next+=TAU
		var middle: float = (angles[index]+next)*0.5
		rig.set_pose_override(middle-0.000001,144.0)
		var before := pose()
		var first_head: String = rig.view_key
		rig.set_pose_override(middle+0.000001,144.0)
		var after := pose()
		check(first_head!=rig.view_key,"boundary pair crosses an actual painted-head selection")
		var step := vertex_step(before,after)
		maximum_boundary_vertex_step=maxf(maximum_boundary_vertex_step,step)
		check(step<0.001,"painted-head frame changes cannot move cloth geometry")
		boundary_pairs+=1
	rig.clear_pose_override()

func route_checks() -> void:
	for route in Map.MAP_ROUTES:
		var cells: Array[Vector2i] = []
		cells.assign(route.cells)
		for length in [1,2,3,6,10]:
			for lift in [0.0,6.0,12.0]:
				path.configure(cells,float(length)*48.0,72.0)
				check(path.issues.is_empty(),"map route configures for attachment regression")
				rig.head_lift_px=lift
				var distances: Array[float] = [0.0,path.maximum_travel]
				for index in range(ceili(path.maximum_travel/6.0)+1): distances.append(minf(path.maximum_travel,float(index)*6.0))
				# Dense neighborhoods catch both head and collar passing every
				# line/arc border, including consecutive opposite bends.
				for turn: Dictionary in path.turns:
					for landmark in [float(turn.entry_distance),float(turn.exit_distance)]:
						for lag in [0.0,25.0,20.5,29.5]:
							for index in range(-4,5):
								var distance: float = landmark+lag-path.initial_length+float(index)*0.25
								if distance>=0.0 and distance<=path.maximum_travel: distances.append(distance)
				distances.sort()
				var previous: Dictionary = {}
				var previous_distance := 0.0
				for distance in distances:
					path.seek(distance/path.speed)
					rig.refresh()
					var current := pose()
					route_poses+=1
					if not previous.is_empty():
						var movement := vertex_step(previous,current)
						maximum_route_vertex_step=maxf(maximum_route_vertex_step,movement)
						# A generous physical speed bound, proportional to distance,
						# still rejects any finite jump at tiny time differences.
						check(movement<=(distance-previous_distance)*8.0+0.001,"cloth motion is bounded continuously across route transitions")
					previous=current
					previous_distance=distance

func state_checks() -> void:
	path.configure(Routes.cells(11),144.0,72.0,Routes.meals(11,144.0))
	rig.head_lift_px=6.0
	for time in [1.35,1.6,1.9,2.3]:
		path.seek(time)
		rig.refresh()
		pose()
	path.seek(1.6)
	path.set_paused(true)
	rig.refresh()
	var held := pose()
	var body: PackedVector2Array = rig.vertices.duplicate()
	var head: Vector2 = rig.front_sprite.position
	path.advance(2.0)
	rig.refresh()
	check(rig.bandana_pose_report()==held,"pause freezes complete cloth geometry exactly")
	path.seek(2.5)
	rig.refresh()
	path.seek(1.6)
	rig.refresh()
	check(rig.bandana_pose_report()==held,"seek reproduces exact bandana geometry without state history")
	rig.show_bandana=false
	rig.refresh()
	check(not rig.bandana.visible,"bandana toggle actually hides garment node")
	check(rig.vertices==body and rig.front_sprite.position==head,"bandana toggle preserves body and skull geometry")
	rig.show_bandana=true
	rig.refresh()
	check(rig.bandana.visible and rig.bandana_pose_report()==held,"re-enabling bandana restores the same attachment and geometry")
	# The wrapper's actual signal and recreation path are part of the contract.
	var wrapper=load("res://presentation/charlie_map_review.tscn").instantiate()
	root.size=Vector2i(1360,920)
	root.add_child(wrapper)
	await process_frame
	wrapper.review.autoplay=false
	wrapper.review.set_motion_paused(true)
	check(wrapper.review.rig.show_bandana,"integrated map starts with the garment visible")
	var toggle=wrapper.get("bandana_button")
	check(toggle!=null,"map interface exposes a bandana toggle")
	if toggle!=null:
		toggle.button_pressed=false
		check(not wrapper.review.rig.show_bandana and not wrapper.review.rig.bandana.visible,"map toggle signal hides actual garment")
		wrapper.set_motion_mode(false)
		check(not wrapper.review.rig.show_bandana,"map mode recreation preserves hidden garment choice")
		toggle.button_pressed=true
		check(wrapper.review.rig.show_bandana and wrapper.review.rig.bandana.visible,"map toggle signal restores actual garment")
	wrapper.queue_free()
	await process_frame

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var report_path := OUT+"attachment-checks-"+revision+".json"
	if FileAccess.file_exists(report_path):
		push_error("Choose a new attachment report revision")
		quit(1)
		return
	path=Path.new()
	path.configure(Routes.cells(0),144.0)
	rig=Rig.new()
	root.add_child(rig)
	rig.configure(path)
	check(not rig.show_bandana,"standalone rig retains bare default")
	rig.show_bandana=true
	rig.show_guides=false
	rig.refresh()
	check(rig.issues.is_empty(),"head and bandana resources load")
	circle_checks()
	route_checks()
	await state_checks()
	var report := {"passed":failures.is_empty(),"failures":Array(failures),"checks":checks,"poses":poses,"route_poses":route_poses,"boundary_pairs":boundary_pairs,"maximum_center_error_px":maximum_center_error,"maximum_knot_error_px":maximum_knot_error,"maximum_boundary_vertex_step_px":maximum_boundary_vertex_step,"maximum_route_vertex_step_px":maximum_route_vertex_step,"native_cell_px":48,"coverage":"0.5degree circles at48/144px and lifts0/6/12; all3maproutes×5lengths×3lifts,6px route samples and0.25px transition neighborhoods; scripted growth; pause/seek/toggle and actual map signal/recreation.","limits":"Geometry and UI integration checks; appearance, native rendering and Web/phone acceptance are separate."}
	FileAccess.open(report_path,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s Charlie bandana: %dposes, %dboundaries, %droute poses" % ["PASS" if failures.is_empty() else "FAIL",poses,boundary_pairs,route_poses])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)
