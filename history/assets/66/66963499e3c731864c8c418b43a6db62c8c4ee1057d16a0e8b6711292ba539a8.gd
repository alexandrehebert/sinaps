extends SceneTree
## Independent acceptance checks for the skull-led trail; no visual approval inferred.
const PathScript := preload("res://presentation/charlie2d/head_led_path.gd")
const RigScript := preload("res://presentation/charlie2d/head_led_rig.gd")
const Routes := preload("res://presentation/charlie2d/perspective_routes.gd")
const OUT := "res://art/previews/round-43-charlie-head-led/"
var failures := PackedStringArray()
var checks := 0
var poses := 0
var triangles := 0
var reversed := 0
var degenerate := 0
var max_head_error := 0.0
var max_trail_error := 0.0
var minimum_area := INF
var max_skull_dimension := 0.0
var min_skull_dimension := INF
var max_neck_bend := 0.0
var turn_types := {}
var views := {}
var snapshots := {}
var endpoint_coverage := []
var report_suffix := "v1"

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool,message: String) -> void:
	checks += 1
	if not condition and not failures.has(message): failures.append(message)

func _run() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--revision="): report_suffix = argument.trim_prefix("--revision=")
	var path := PathScript.new()
	path.configure(Routes.cells(0),144.0)
	var rig := RigScript.new()
	root.add_child(rig)
	rig.configure(path)
	check(rig.issues.is_empty(),"all head-only artwork loads")
	check(rig.views.size()==32,"retained 32-view head-only turnaround is loaded")
	for entry: Dictionary in rig.views:
		var source := "res://art/exports/snake-rig-v7/"+str(entry.closed)
		snapshots[source] = FileAccess.get_sha256(source)
	_art_checks(rig)
	for route_index in Routes.count():
		for length_cells in Routes.LENGTHS:
			path.configure(Routes.cells(route_index),float(length_cells)*48.0,72.0,Routes.meals(route_index,float(length_cells)*48.0))
			check(path.issues.is_empty(),"fixture configures: %s/%d" % [Routes.id_at(route_index),length_cells])
			_turn_checks(path)
			# Uniform time samples plus exact corner landmarks catch adjacent turns.
			var times: Array[float] = []
			for step in 41: times.append(path.duration*float(step)/40.0)
			for turn: Dictionary in path.turns:
				for fraction in [0.0,0.25,0.5,0.75,1.0]:
					var distance: float = lerpf(turn.entry_distance,turn.exit_distance,fraction)
					if distance>=path.initial_length:
						times.append((distance-path.initial_length)/path.speed)
			for time in times:
				path.seek(time)
				rig.refresh()
				_pose_checks(path,rig)
	_growth_checks(path,rig)
	_state_checks(path,rig)
	_invalid_checks()
	for source in snapshots:
		check(FileAccess.get_sha256(source)==snapshots[source],"retained head source unchanged: "+source)
	check(turn_types.size()==8,"all eight ordered cardinal corners covered")
	check(views.size()==32,"all 32 directional heads exercised")
	check(max_neck_bend>3.0,"trail near head bends instead of being a straight rigid extension")
	rig.free()
	await process_frame
	_finish()

func _art_checks(rig: Node2D) -> void:
	for entry: Dictionary in rig.views:
		var angle: float = entry.angle
		rig.set_pose_override(angle,144.0,Vector2(336,288))
		views[rig.view_key] = true
		check(rig.front_sprite.rotation==0.0,"authored directional heads remain unrotated")
		check(rig.front_sprite.scale.is_equal_approx(Vector2(0.75,0.75)),"all skulls use one common 0.75 scale")
		var source_center: Vector2 = entry.center
		var actual_center: Vector2 = rig.front_sprite.position+source_center*rig.front_sprite.scale
		check(actual_center.distance_to(rig.head_position)<0.0001,"visible skull center is the moving head reference")
		var dimension: float = maxf(rig.skull_bounds.size.x,rig.skull_bounds.size.y)
		min_skull_dimension = minf(min_skull_dimension,dimension)
		max_skull_dimension = maxf(max_skull_dimension,dimension)
		check(dimension>=35.0 and dimension<=54.0,"skull fits approximately one 48px cell: "+str(entry.id))
		var image: Image = entry.texture.get_image()
		var covered := 0
		var axis := Vector2.from_angle(angle)
		var normal := Vector2(-axis.y,axis.x)
		for index in 21:
			var offset := lerpf(-10.25,10.25,float(index)/20.0)
			var source := source_center+normal*offset/0.75
			var ix := clampi(floori(source.x),0,image.get_width()-1)
			var iy := clampi(floori(source.y),0,image.get_height()-1)
			if image.get_pixel(ix,iy).a>=0.8: covered+=1
		endpoint_coverage.append({"view":entry.id,"covered_of_21":covered})
		check(covered==21,"head paint covers body endpoint width at skull center: "+str(entry.id))
	# Half-degree sweep independently checks the closest retained head is chosen.
	for step in 720:
		var angle := deg_to_rad(float(step)*0.5)
		rig.set_pose_override(angle,48.0)
		var selected_error := absf(wrapf(float(rig.selected_view.angle)-angle,-PI,PI))
		for entry: Dictionary in rig.views:
			var alternative := absf(wrapf(float(entry.angle)-angle,-PI,PI))
			check(selected_error<=alternative+0.000001,"head artwork selection is nearest authored yaw")
	rig.clear_pose_override()

func _turn_checks(path) -> void:
	for turn: Dictionary in path.turns:
		var incoming: Vector2 = turn.incoming
		var outgoing: Vector2 = turn.outgoing
		turn_types[str(incoming)+" -> "+str(outgoing)] = true
		var center := (Vector2(turn.cell)+Vector2(0.5,0.5))*48.0
		var entry := center-incoming*24.0
		var exit := center+outgoing*24.0
		check(Vector2(turn.entry).distance_to(entry)<0.0001,"corner starts at cell entry border midpoint")
		check(Vector2(turn.exit).distance_to(exit)<0.0001,"corner ends at cell exit border midpoint")
		var before: Dictionary = path.sample_rail(turn.entry_distance)
		var after: Dictionary = path.sample_rail(turn.exit_distance)
		check(Vector2(before.position).distance_to(entry)<0.0002,"actual head rail starts corner at entry border")
		check(Vector2(after.position).distance_to(exit)<0.0002,"actual head rail reaches exit border")
		check(Vector2(before.tangent).distance_to(incoming)<0.00001,"head faces incoming exactly at turn entry")
		check(Vector2(after.tangent).distance_to(outgoing)<0.00001,"head faces outgoing exactly at turn exit")
		var arc_center := entry+outgoing*24.0
		for step in 9:
			var state: Dictionary = path.sample_rail(lerpf(turn.entry_distance,turn.exit_distance,float(step)/8.0))
			check(absf(Vector2(state.position).distance_to(arc_center)-24.0)<0.0002,"corner stays on 24px circle")
			check(absf(Vector2(state.tangent).length()-1.0)<0.00001,"corner direction remains unit length")
			check(absf((Vector2(state.position)-arc_center).normalized().dot(state.tangent))<0.00001,"head faces travel tangent through entire turn")

func _pose_checks(path,rig: Node2D) -> void:
	poses += 1
	var expected: Dictionary = path.sample_rail(path.front_distance)
	var head_error := Vector2(expected.position).distance_to(rig.head_position)
	max_head_error = maxf(max_head_error,head_error)
	check(head_error<0.0001,"head center leads at front travel distance")
	check(Vector2(expected.tangent).distance_to(rig.heading)<0.00001,"head heading follows its own travel tangent")
	check(Vector2(rig.body_sections[-1].position).distance_to(rig.head_position)<0.0001,"flexible ribbon reaches skull center beneath artwork")
	for section: Dictionary in rig.body_sections:
		var reference: Dictionary = path.sample_rail(path.tail_distance+float(section.along))
		var center: Vector2 = (Vector2(section.left)+Vector2(section.right))*0.5
		var error := center.distance_to(reference.position)
		max_trail_error = maxf(max_trail_error,error)
		check(error<0.0001,"every rendered body/neck section remains on travelled head trail")
		check(Vector2(section.tangent).distance_to(reference.tangent)<0.00001,"each flexible section uses local trail direction")
		if float(section.along)>rig.body_length-24.0 and float(section.along)<rig.body_length-8.0:
			var rigid: Vector2 = Vector2(rig.head_position)-Vector2(rig.heading)*(float(rig.body_length)-float(section.along))
			max_neck_bend = maxf(max_neck_bend,center.distance_to(rigid))
	for index in range(0,rig.indices.size(),3):
		var a: Vector2 = rig.vertices[rig.indices[index]]
		var b: Vector2 = rig.vertices[rig.indices[index+1]]
		var c: Vector2 = rig.vertices[rig.indices[index+2]]
		var area := (b-a).cross(c-a)
		minimum_area = minf(minimum_area,area)
		triangles += 1
		if area < -0.00001: reversed += 1
		elif area <= 0.00001: degenerate += 1
	check(reversed==0,"body mesh never folds/reverses")
	check(degenerate==0,"body mesh has no degenerate triangles")

func _growth_checks(path,rig: Node2D) -> void:
	path.configure(Routes.cells(11),144.0,72.0,Routes.meals(11,144.0))
	var times := [(96.0+7.2)/72.0,(96.0+28.8)/72.0]
	var tails := []
	var fixed_uv := []
	for time in times:
		path.seek(time)
		rig.refresh()
		tails.append(path.tail_distance)
		# A fixed body point lies at this tail-relative material coordinate.
		var target := 120.0
		var closest := 0
		var delta := INF
		for index in rig.body_sections.size():
			var candidate := absf(float(rig.body_sections[index].along)-target)
			if candidate<delta:
				delta=candidate
				closest=index
		var section: Dictionary = rig.body_sections[closest]
		var uv: Vector2 = rig.uvs[closest*2]
		fixed_uv.append(uv.x*249.0*0.75-float(section.along))
	check(absf(float(tails[0])-float(tails[1]))<0.00001,"scripted growth holds the tail on its trail")
	check(absf(float(fixed_uv[0])-float(fixed_uv[1]))<0.00001,"growth preserves body material coordinate")

func _state_checks(path,rig: Node2D) -> void:
	path.configure(Routes.cells(4),144.0)
	path.seek(0.75)
	rig.refresh()
	var head: Vector2 = rig.head_position
	var mesh: PackedVector2Array = rig.vertices.duplicate()
	path.set_paused(true)
	path.advance(0.5)
	rig.refresh()
	check(rig.head_position==head and rig.vertices==mesh,"pause freezes head and all flexible body sections")
	path.reset()
	rig.refresh()
	var first: Vector2 = rig.head_position
	path.seek(1.0)
	path.reset()
	rig.refresh()
	check(first==rig.head_position,"reset returns head to identical initial state")

func _invalid_checks() -> void:
	var path := PathScript.new()
	var reverse: Array[Vector2i] = [Vector2i(0,0),Vector2i(2,0),Vector2i(1,0)]
	path.configure(reverse,48.0)
	check(not path.issues.is_empty() and path.segments.is_empty(),"immediate reversal rejected before a partial path is exposed")

func _finish() -> void:
	var report := {"checks":checks,"poses":poses,"actual_mesh_triangles":triangles,"reversed":reversed,"degenerate":degenerate,
		"minimum_signed_double_area":minimum_area,"maximum_skull_center_to_travel_error_px":max_head_error,
		"maximum_body_section_to_trail_error_px":max_trail_error,"skull_max_dimension_range_px":[min_skull_dimension,max_skull_dimension],
		"maximum_neck_deviation_from_rigid_extension_px":max_neck_bend,"ordered_turns":turn_types.keys(),"authored_views":views.keys(),
		"skull_center_endpoint_source_coverage":endpoint_coverage,"preserved_head_sources_sha256":snapshots,"failures":Array(failures),
		"limits":"Checks validate configured head/trail geometry, retained head-only source coverage and deterministic clock behavior. They do not establish artistic approval, continuity of scale paint across skull/body, gameplay collision clearance, live steering, food contact geometry or phone/Web performance."}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var output := OUT+"review-checks-"+report_suffix+".json"
	if not FileAccess.file_exists(output):
		var file := FileAccess.open(output,FileAccess.WRITE)
		file.store_string(JSON.stringify(report,"\t")+"\n")
	for failure in failures: push_error(failure)
	print("%s head-led independent: %d checks / %d poses / %d triangles / %d reversed / %d degenerate; head %.8fpx, trail %.8fpx; skull %.2f..%.2fpx; neck bend %.3fpx" % ["PASS" if failures.is_empty() else "FAIL",checks,poses,triangles,reversed,degenerate,max_head_error,max_trail_error,min_skull_dimension,max_skull_dimension,max_neck_bend])
	quit(0 if failures.is_empty() else 1)
