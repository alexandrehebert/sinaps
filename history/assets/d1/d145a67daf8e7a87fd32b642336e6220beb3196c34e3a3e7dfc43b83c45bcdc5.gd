extends "res://tests/test_bandana_directional.gd"
## Reuses independent route/mesh checks; verifies the new assembled source bank.
## Actual wrap/triangle connectivity is accepted separately from native pixels.
const EVIDENCE_OUT := "res://art/previews/round-62-bandana-game/"
const ASSEMBLED_ART := "res://art/exports/charlie-bandana-assembled-v6/"
var maximum_junction_error := 0.0
var source_counts := {}

func atlas_checks() -> void:
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ASSEMBLED_ART+"manifest.json"))
	check(str(manifest.version)=="assembled-v6","runtime source bank is the new assembled study")
	check(str(manifest.origin)=="res://art/source/round-61-bandana-study/assembled-cloth-v2.png","new garment derives from the requested assembled concept")
	check(FileAccess.get_sha256(str(manifest.origin))==str(manifest.origin_sha256),"assembled source provenance matches preserved image bytes")
	check(float(manifest.neck_distance)==30.0,"source bank records the existing30px neck attachment")
	check(str(rig.bandana.SOURCE)==ASSEMBLED_ART,"runtime loads the new assembled source bank")
	var nodes: Dictionary=rig.bandana.paint_nodes()
	check(nodes.size()==3,"one wrap, triangle and compact knot are rendered")
	for part in ["wrap","triangle","knot"]:
		var data: Dictionary=manifest.parts[part]
		var filename:=ASSEMBLED_ART+str(data.image)
		check(FileAccess.get_sha256(filename)==str(data.sha256),"new template bytes match manifest: "+part)
		var source:=Finish.read_image(filename)
		var actual: Image=nodes[part].texture.get_image()
		source.convert(Image.FORMAT_RGBA8)
		actual.convert(Image.FORMAT_RGBA8)
		check(actual.get_size()==source.get_size() and actual.get_data()==source.get_data(),"runtime paints the actual new extracted template: "+part)
		var components:=alpha_components(actual)
		var total:=0
		for count in components: total+=count
		check(total>0,"new template has actual opaque cloth paint: "+part)
		source_counts[part]={"pixels":total,"components":components,"size":[actual.get_width(),actual.get_height()]}
		if part=="knot" and not components.is_empty():
			var large:=0
			for count in components:
				if count>=9: large+=1
			check(large==1 and float(components[0])/float(total)>=0.90,"compact new tie is one connected assembly")

func pose() -> Dictionary:
	var result:=super.pose()
	var expected: Vector2=Vector2(result.center)+(Vector2(result.triangle_root)-Vector2(result.center))*0.25
	check(result.has("junction") or result.has("cloth_junction"),"runtime reports its real shared cloth junction")
	var actual: Vector2=result.get("junction",result.get("cloth_junction",Vector2.INF))
	var error:=actual.distance_to(expected)
	maximum_junction_error=maxf(maximum_junction_error,error)
	check(error<0.0001,"triangle base stays well inside the actual curved wrap")
	return result

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--revision="): revision=arg.trim_prefix("--revision=")
	DirAccess.make_dir_recursive_absolute(EVIDENCE_OUT)
	var destination:=EVIDENCE_OUT+"worker-geometry-"+revision+".json"
	if FileAccess.file_exists(destination):
		push_error("Choose a new assembled-garment report revision")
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
	check(rig.issues.is_empty(),"assembled runtime loads")
	atlas_checks()
	circles_and_boundaries()
	routes()
	controls()
	check(degenerate==0 and folded==0,"actual garment meshes have no zero-area or folded triangles")
	var report:={"passed":failures.is_empty(),"failures":Array(failures),"checks":checks,"poses":poses,"full_rig_poses":full_rig_poses,"direct_garment_poses":direct_poses,"head_boundaries":boundaries,"actual_triangles":triangles,"degenerate_triangles":degenerate,"folded_triangles":folded,"maximum_center_error_px":max_center_error,"maximum_root_error_px":max_root_error,"maximum_junction_error_px":maximum_junction_error,"maximum_boundary_mesh_vertex_step_px":max_boundary_vertex_step,"source_templates":source_counts,"duration_seconds":float(Time.get_ticks_msec()-started)/1000.0,"native_cell_px":48,"coverage":"Actual new assembled-study templates and provenance;360degree×2lengths×3lifts;31headboundaries;495fullmapposes plus dense garment samples across3routes×5lengths×3lifts;pause/seek/toggle;continuous shared junction.","limits":"Geometry/source checks do not establish a visible cloth connection. Native wrap+triangle alpha union and overlapping paint at the junction are required separately. Three new projected templates are not32new authored drawings. Artistic and Web/phone approval remain separate."}
	FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("%s assembled bandana:%dposes,%dtriangles,%dboundaries"%["PASS" if failures.is_empty() else "FAIL",poses,triangles,boundaries])
	for failure in failures: push_error(failure)
	rig.free()
	quit(0 if failures.is_empty() else 1)
