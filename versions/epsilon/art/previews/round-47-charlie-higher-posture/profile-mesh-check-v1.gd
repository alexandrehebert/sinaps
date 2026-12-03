extends SceneTree
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const Height := preload("res://presentation/charlie2d/head_led_height_profile.gd")
class Probe extends Rig:
	var requested_lift := 12.0
	func _display_state(along: float) -> Dictionary:
		var state := _sample(along)
		var height := Height.height(along,body_length,requested_lift)
		var organic := {"offset_px":0.0,"derivative":0.0,"width_scale":1.0}
		if organic_enabled:
			organic=Organic.sample(along,body_length,_travel_distance(),_ground_curvature(along))
		var axis: Vector2=state.tangent
		var normal:=Vector2(-axis.y,axis.x)
		return {"position":Vector2(state.position)-Vector2(0,height)+normal*float(organic.offset_px),"height_px":height,"organic":organic}
var issues:=[]
var rows:=[]
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var path:=Path.new()
	path.configure(Routes.cells(0),144)
	var rig:=Probe.new()
	root.add_child(rig)
	rig.configure(path)
	for lift in [6.0,10.0,12.0]:
		var poses:=0
		var reversed:=0
		var degenerate:=0
		var triangles:=0
		var min_area:=INF
		var worst:={}
		rig.requested_lift=lift
		for route in Routes.count():
			for cells in Routes.LENGTHS:
				path.configure(Routes.cells(route),float(cells)*48,72,Routes.meals(route,float(cells)*48))
				var times:Array[float]=[]
				for i in range(25): times.append(path.duration*float(i)/24)
				for turn:Dictionary in path.turns:
					for f in [0.0,0.25,0.5,0.75,1.0]:
						var d:=lerpf(float(turn.entry_distance),float(turn.exit_distance),f)
						if d>=path.initial_length:times.append((d-path.initial_length)/path.speed)
				for time in times:
					path.seek(time)
					rig.refresh()
					poses+=1
					for i in range(0,rig.indices.size(),3):
						var a:Vector2=rig.vertices[rig.indices[i]]
						var b:Vector2=rig.vertices[rig.indices[i+1]]
						var c:Vector2=rig.vertices[rig.indices[i+2]]
						var area:float=(b-a).cross(c-a)
						triangles+=1
						if area<min_area:
							min_area=area
							worst={"route":route,"cells":cells,"time":time,"triangle":i/3,"area":area}
						if area< -0.00001: reversed+=1
						elif absf(area)<0.00001: degenerate+=1
		var row:={"requested_lift_px":lift,"poses":poses,"triangles":triangles,"reversed":reversed,"degenerate":degenerate,"minimum_signed_double_area":min_area,"worst":worst}
		rows.append(row)
		if reversed or degenerate:issues.append(row)
		print("PROFILE ",row)
	var output:="res://art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.json"
	assert(not FileAccess.file_exists(output))
	var file:=FileAccess.open(output,FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":issues.is_empty(),"rows":rows,"limits":"Probe overrides only display height against the current renderer; parent integration must validate actual drawn-head attachment and native appearance."},"\t")+"\n")
	quit(0 if issues.is_empty() else 1)
