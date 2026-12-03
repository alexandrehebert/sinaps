extends SceneTree
## Independent geometry/atlas acceptance; native raster fit is checked separately.
const Rig := preload("res://presentation/charlie2d/head_led_rig.gd")
const Path := preload("res://presentation/charlie2d/head_led_path.gd")
const Map := preload("res://presentation/charlie_map_arena.gd")
const Heading := preload("res://presentation/charlie2d/head_led_heading_views.gd")
const Tail := preload("res://presentation/charlie2d/head_led_tail_profile.gd")
const Height := preload("res://presentation/charlie2d/head_led_height_profile.gd")
const Finish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const ART := "res://art/exports/charlie-bandana-directional-v4/"
const OUT := "res://art/previews/round-60-bandana-directional/"
var rig
var path
var failures := PackedStringArray()
var checks := 0
var poses := 0
var full_rig_poses := 0
var direct_poses := 0
var boundaries := 0
var triangles := 0
var degenerate := 0
var folded := 0
var min_area := INF
var max_center_error := 0.0
var max_root_error := 0.0
var max_boundary_root_step := 0.0
var max_vertex_step := 0.0
var max_boundary_vertex_step := 0.0
var revision := "v1"
var frame_ids := {}

func _initialize() -> void: call_deferred("run")
func check(valid: bool,message: String) -> void:
	checks+=1
	if not valid and not failures.has(message): failures.append(message)

func alpha_components(image: Image) -> Array[int]:
	image.convert(Image.FORMAT_RGBA8)
	var width:=image.get_width()
	var height:=image.get_height()
	var data:=image.get_data()
	var seen:=PackedByteArray()
	seen.resize(width*height)
	var sizes: Array[int]=[]
	for point in range(width*height):
		if seen[point]!=0 or data[point*4+3]<140: continue
		var queue:=PackedInt32Array([point])
		seen[point]=1
		var cursor:=0
		while cursor<queue.size():
			var here:=queue[cursor]
			cursor+=1
			var x:=here%width
			var y:=here/width
			for dy in [-1,0,1]:
				for dx in [-1,0,1]:
					var nx: int=x+int(dx)
					var ny: int=y+int(dy)
					if nx<0 or nx>=width or ny<0 or ny>=height: continue
					var neighbor:=ny*width+nx
					if seen[neighbor]==0 and data[neighbor*4+3]>=140:
						seen[neighbor]=1
						queue.append(neighbor)
		sizes.append(queue.size())
	sizes.sort()
	sizes.reverse()
	return sizes

func atlas_checks() -> void:
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ART+"manifest.json"))
	check(float(manifest.density)==3.0 and float(manifest.neck_distance)==30.0,"atlas records3x density and30px neck distance")
	check(manifest.frames.size()==32,"every retained head has a fitted three-part sprite frame")
	for frame: Dictionary in manifest.frames:
		var id:=str(frame.id)
		check(not frame_ids.has(id),"atlas IDs are unique")
		frame_ids[id]=true
		for part in ["wrap","triangle","knot"]:
			check(frame.parts.has(part),"each head frame has wrap, triangle and exactly one knot layer")
			var source: Dictionary=frame.parts[part]
			var image:=Finish.read_image(ART+str(source.image))
			check(image!=null and image.get_used_rect().has_area(),"fitted sprite has nonempty actual paint: "+id+"/"+part)
			if image==null or part=="wrap": continue
			var root:=Vector2(source.root_px[0],source.root_px[1])
			var nearest:=INF
			for y in image.get_height():
				for x in image.get_width():
					if image.get_pixel(x,y).a>=0.55: nearest=minf(nearest,root.distance_to(Vector2(x+0.5,y+0.5)))
			check(nearest<=4.5,"declared root lies within1.5native pixels of actual source paint: "+id+"/"+part)
			if part=="knot":
				var components:=alpha_components(image)
				var total:=0
				var large:=0
				for size in components:
					total+=size
					if size>=18: large+=1
				check(large==1 and total>0 and float(components[0])/float(total)>=0.90,"source knot is one connected assembly, not duplicated ties: "+id)
	for view: Dictionary in rig.views: check(frame_ids.has(str(view.id)),"atlas covers retained head ID: "+str(view.id))

func mesh_checks() -> void:
	var nodes: Dictionary=rig.bandana.paint_nodes()
	check(nodes.size()==3 and nodes.has("wrap") and nodes.has("triangle") and nodes.has("knot"),"runtime exposes one wrap, one triangle and one knot node")
	for part in nodes:
		var node=nodes[part]
		check(node.modulate.a==1.0 and node.self_modulate.a==1.0,"no part is faded or hidden by direction")
		check(node.mesh!=null and node.texture!=null,"every garment node paints a real fitted sprite")
		if node.mesh==null: continue
		var arrays: Array=node.mesh.surface_get_arrays(0)
		var points: PackedVector2Array=arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		var orientation:=0.0
		for index in range(0,indices.size(),3):
			var a: Vector2=points[indices[index]]
			var b: Vector2=points[indices[index+1]]
			var c: Vector2=points[indices[index+2]]
			check(a.is_finite() and b.is_finite() and c.is_finite(),"actual sprite mesh vertices stay finite")
			var area: float=(b-a).cross(c-a)
			triangles+=1
			min_area=minf(min_area,absf(area))
			if absf(area)<=0.00001: degenerate+=1
			elif orientation==0.0: orientation=signf(area)
			elif area*orientation<0.0: folded+=1

func pose() -> Dictionary:
	poses+=1
	var result: Dictionary=rig.bandana_pose_report()
	var along: float=rig.body_length-30.0
	var ground: Dictionary=rig._sample(along)
	var display: Dictionary=rig._display_state(along)
	var tangent: Vector2=ground.tangent
	var normal:=Vector2(-tangent.y,tangent.x)
	var width: float=rig.HALF_WIDTH*Tail.width_scale(along,rig.body_length)*float(ground.get("width_scale",1.0))*float(display.organic.width_scale)
	var delta:=width*(Vector2(normal.x,normal.y*0.20)*0.75+Vector2.DOWN*0.60)
	var center: Vector2=display.position
	max_center_error=maxf(max_center_error,Vector2(result.center).distance_to(center))
	var error:=maxf(Vector2(result.triangle_root).distance_to(center+delta),Vector2(result.knot_root).distance_to(center-delta))
	max_root_error=maxf(max_root_error,error)
	check(max_center_error<0.0001 and error<0.0001,"actual neck center drives diametrically opposed projected material roots")
	check(absf(float(result.along)-along)<0.0001,"collar stays30px behind the skull on the actual trail")
	check(Vector2(result.triangle_root).distance_to(result.knot_root)>2.0,"triangle and knot never collapse onto the same side")
	check((Vector2(result.triangle_root)-center).dot(delta)>0.0 and (Vector2(result.knot_root)-center).dot(delta)<0.0,"one fixed ventrolateral triangle and opposite knot sides are retained")
	check(float(result.triangle_visibility)==1.0 and float(result.knot_visibility)==1.0,"both garment parts stay opaque at every heading")
	check(str(result.view_id)==str(rig.selected_view.id),"fitted sprite frame follows the same actual retained head ID")
	mesh_checks()
	return result.duplicate(true)

func direct_refresh() -> void:
	var state: Dictionary=rig._sample(rig.body_length)
	rig.heading=state.tangent
	rig.head_position=state.position
	rig.effective_head_lift_px=Height.effective_lift(rig.body_length,rig.head_lift_px)
	rig.drawn_head_position=rig.head_position-Vector2(0,rig.effective_head_lift_px)
	rig.selected_view=Heading.select(rig.views,rig.heading.angle())
	rig.view_key=str(rig.selected_view.id)
	rig.bandana.refresh(rig)
	direct_poses+=1

func full_refresh() -> void:
	rig.refresh()
	full_rig_poses+=1

func compare(first: Dictionary,second: Dictionary,distance: float) -> void:
	for root in ["center","triangle_root","knot_root"]:
		check(Vector2(first[root]).distance_to(second[root])<=distance*8.0+0.001,"neck/root motion stays bounded across curve boundaries")
	# Canonical source planes retain their geometry across texture/UV switches.
	# Actual versions/alpha/landmark continuity is checked independently in native pixels.
	var a: PackedVector2Array=first.vertices
	var b: PackedVector2Array=second.vertices
	check(a.size()==b.size(),"canonical sprite topology remains fixed across head frames")
	if a.size()!=b.size(): return
	for index in a.size():
		var movement:=a[index].distance_to(b[index])
		max_vertex_step=maxf(max_vertex_step,movement)
		check(movement<=distance*10.0+0.001,"canonical painted sprite planes move continuously across frames")

func circles_and_boundaries() -> void:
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
				if not previous.is_empty(): compare(previous,current,1.0)
				previous=current
	var angles: Array[float]=[]
	for view: Dictionary in rig.views:
		if str(view.id) not in Heading.OMITTED_VIEW_IDS: angles.append(fposmod(float(view.angle),TAU))
	angles.sort()
	for index in angles.size():
		var following: float=angles[(index+1)%angles.size()]+(TAU if index==angles.size()-1 else 0.0)
		var middle: float=(angles[index]+following)*0.5
		rig.set_pose_override(middle-0.000001,144.0)
		full_rig_poses+=1
		var before:=pose()
		rig.set_pose_override(middle+0.000001,144.0)
		full_rig_poses+=1
		var after:=pose()
		check(before.view_id!=after.view_id,"boundary pair crosses an actual painted head frame")
		for root in ["triangle_root","knot_root"]:
			var movement:=Vector2(before[root]).distance_to(after[root])
			max_boundary_root_step=maxf(max_boundary_root_step,movement)
			check(movement<0.001,"discrete artwork cannot teleport either attachment root")
		var before_vertices: PackedVector2Array=before.vertices
		var after_vertices: PackedVector2Array=after.vertices
		check(before_vertices.size()==after_vertices.size(),"frame switches retain canonical mesh topology")
		if before_vertices.size()==after_vertices.size():
			for point in before_vertices.size():
				var movement:=before_vertices[point].distance_to(after_vertices[point])
				max_boundary_vertex_step=maxf(max_boundary_vertex_step,movement)
				check(movement<0.001,"head sprite switches cannot teleport actual garment mesh vertices")
		boundaries+=1
	rig.clear_pose_override()

func routes() -> void:
	for route in Map.MAP_ROUTES:
		var cells: Array[Vector2i]=[]
		cells.assign(route.cells)
		for length in [1,2,3,6,10]:
			for lift in [0.0,6.0,12.0]:
				path.configure(cells,float(length)*48.0)
				rig.head_lift_px=lift
				for index in range(11):
					path.seek(path.duration*float(index)/10.0)
					full_refresh()
					pose()
				rig.body_length=path.body_length
				for turn: Dictionary in path.turns:
					var distances: Array[float]=[]
					for index in range(33): distances.append(lerpf(float(turn.entry_distance)-4.5,float(turn.exit_distance)+4.5,float(index)/32.0)+30.0-path.initial_length)
					for landmark in [float(turn.entry_distance),float(turn.exit_distance)]:
						for lag in [25.5,30.0,34.5]:
							for epsilon in [-0.0001,0.0001]: distances.append(landmark+lag-path.initial_length+epsilon)
					distances.sort()
					var previous: Dictionary={}
					var previous_distance:=0.0
					for distance in distances:
						if distance<0.0 or distance>path.maximum_travel: continue
						path.seek(distance/path.speed)
						direct_refresh()
						var current:=pose()
						if not previous.is_empty(): compare(previous,current,distance-previous_distance)
						previous=current
						previous_distance=distance

func controls() -> void:
	path.seek(1.6)
	path.set_paused(true)
	full_refresh()
	var held:=pose()
	var body: PackedVector2Array=rig.vertices.duplicate()
	var head: Vector2=rig.front_sprite.position
	path.advance(1.0)
	full_refresh()
	check(rig.bandana_pose_report()==held,"pause freezes actual garment pose")
	path.seek(2.5)
	full_refresh()
	path.seek(1.6)
	full_refresh()
	check(rig.bandana_pose_report()==held,"seek restores exact fitted sprites and attachment")
	rig.show_bandana=false
	full_refresh()
	check(not rig.bandana.visible and rig.vertices==body and rig.front_sprite.position==head,"toggle hides garment without changing snake geometry")
	rig.show_bandana=true
	full_refresh()
	check(rig.bandana.visible and rig.bandana_pose_report()==held,"toggle restores both opposite garment parts exactly")

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(OUT)
	var destination:=OUT+"geometry-checks-"+revision+".json"
	if FileAccess.file_exists(destination):
		push_error("Choose a new directional-bandana report revision")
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
	check(rig.issues.is_empty(),"directional garment and current head resources load")
	atlas_checks()
	circles_and_boundaries()
	routes()
	controls()
	check(degenerate==0 and folded==0,"actual painted meshes have no zero-area triangles or folds")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"checks":checks,"poses":poses,"full_rig_poses":full_rig_poses,"direct_garment_poses":direct_poses,"atlas_head_ids":frame_ids.size(),"head_frame_boundaries":boundaries,"actual_triangles":triangles,"degenerate_triangles":degenerate,"folded_triangles":folded,"minimum_absolute_double_area_px2":min_area,"maximum_center_error_px":max_center_error,"maximum_root_error_px":max_root_error,"maximum_boundary_root_step_px":max_boundary_root_step,"maximum_boundary_mesh_vertex_step_px":max_boundary_vertex_step,"maximum_mesh_vertex_step_px":max_vertex_step,"duration_seconds":float(Time.get_ticks_msec()-started)/1000.0,"native_cell_px":48,"coverage":"32head×3part actualsourceassets/rootpaint/singleknotassembly;360degree×2lengths×3lifts;31frameboundaries including allactualmeshvertices;495fullmapposes and denseactualgarmentarc/boundarysamples across3routes×5lengths×3lifts;pause/seek/toggle.","limits":"Geometry and source-alpha checks, including continuous canonical mesh vertices across texture/UV switches. Actual painted landmark continuity, finalvisibility and visual fit require separate native raster checks. No artistic or Web/phone approval inferred."}
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s directional bandana:%dposes,%dsourceframes,%dtriangles,%dboundaries"%["PASS" if failures.is_empty() else "FAIL",poses,frame_ids.size(),triangles,boundaries])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)
