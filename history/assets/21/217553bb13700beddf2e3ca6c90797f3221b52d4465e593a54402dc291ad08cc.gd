extends SceneTree
## Independent readback of actual garment surfaces, not pose-report copies.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Map := preload("res://presentation/charlie_map_arena.gd")
const OUT := "res://art/previews/round-57-charlie-bandana/"
var failures := PackedStringArray()
var poses := 0
var triangles := 0
var minimum_area := INF
var reversed := 0
var degenerate := 0

func _initialize() -> void: call_deferred("run")

func inspect(rig) -> void:
	poses+=1
	for node in [rig.bandana.wrap_mesh,rig.bandana.end_long,rig.bandana.end_short]:
		var arrays: Array=node.mesh.surface_get_arrays(0)
		var points: PackedVector2Array=arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		for index in range(0,indices.size(),3):
			var a: Vector2=points[indices[index]]
			var b: Vector2=points[indices[index+1]]
			var c: Vector2=points[indices[index+2]]
			var area: float=(b-a).cross(c-a)
			minimum_area=minf(minimum_area,area)
			triangles+=1
			if not a.is_finite() or not b.is_finite() or not c.is_finite():
				if not failures.has("Nonfinite actual mesh vertex"): failures.append("Nonfinite actual mesh vertex")
			if area< -0.00001: reversed+=1
			elif area<=0.00001: degenerate+=1

func run() -> void:
	var report_path:=OUT+"actual-mesh-triangles-v1.json"
	if FileAccess.file_exists(report_path):
		push_error("Never overwrite triangle report")
		quit(1)
		return
	var path:=Path.new()
	var cells: Array[Vector2i]=[]
	cells.assign(Map.MAP_ROUTES[0].cells)
	path.configure(cells,144.0)
	var rig:=Rig.new()
	root.add_child(rig)
	rig.configure(path)
	for length in [48.0,144.0]:
		for lift in [0.0,6.0,12.0]:
			rig.head_lift_px=lift
			for index in range(16):
				rig.set_pose_override(TAU*float(index)/16.0,length)
				inspect(rig)
	rig.clear_pose_override()
	for route in Map.MAP_ROUTES:
		cells.assign(route.cells)
		for length in [1,2,3,6,10]:
			for lift in [0.0,6.0,12.0]:
				path.configure(cells,float(length)*48.0)
				rig.head_lift_px=lift
				rig.body_length=path.body_length
				for turn: Dictionary in path.turns:
					for index in range(33):
						# Place collar center across the full arc; surrounding wrap
						# sections enter/leave that arc at different times.
						var distance: float=lerpf(float(turn.entry_distance)-4.5,float(turn.exit_distance)+4.5,float(index)/32.0)+25.0
						if distance<path.initial_length or distance>path.route_length: continue
						path.seek((distance-path.initial_length)/path.speed)
						rig.bandana.refresh(rig)
						inspect(rig)
	if reversed>0: failures.append("Actual garment mesh has reversed triangles")
	if degenerate>0: failures.append("Actual garment mesh has degenerate triangles")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"poses":poses,"actual_triangles":triangles,"minimum_signed_double_area_px2":minimum_area,"reversed":reversed,"degenerate":degenerate,"coverage":"Actual wrap/longend/shortend MeshInstance2D surfaces at16headings×2lengths×3lifts plus33samples across eachreachablecollararc on all3maproutes×5lengths×3lifts. Dense audit calls garment refresh directly; the separate attachment suite checks integrated fullrig.","limits":"Geometry readback only; sourceidentity and artisticapproval are not inferred."}
	FileAccess.open(report_path,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s actual bandana mesh: %dposes,%dtriangles,reversed%d,degenerate%d"%["PASS" if failures.is_empty() else "FAIL",poses,triangles,reversed,degenerate])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)
