extends SceneTree
## Independent geometry/clock and bare-anatomy acceptance for the 3D study.

const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const Rig := preload("res://presentation/charlie3d/charlie_rig_3d.gd")
var failures := PackedStringArray()
var pose_count := 0
var triangle_count := 0
var folded_triangles := 0
var minimum_orientation := INF
var max_temporal_position := 0.0
var max_temporal_radius := 0.0
var active_context := ""
var fold_examples: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition and not failures.has(message):
		failures.append(message)


func _run() -> void:
	_check_turns_and_short_bodies()
	_check_growth_and_clocks()
	for failure in failures:
		push_error(failure)
	for example in fold_examples:
		print("DIAGNOSTIC " + example)
	print("%s Charlie 3D geometry · %d poses, %d triangles, %d reversed/degenerate faces; max nearby-time point/radius %.6f/%.6f cells" % ["PASS" if failures.is_empty() else "FAIL",pose_count,triangle_count,folded_triangles,max_temporal_position,max_temporal_radius])
	quit(0 if failures.is_empty() else 1)


func _make_rig(path: Motion) -> Rig:
	var rig := Rig.new()
	root.add_child(rig)
	rig.configure(path)
	return rig


func _check_turns_and_short_bodies() -> void:
	for incoming: Vector2i in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
		for turn_sign in [-1,1]:
			var outgoing: Vector2i = Vector2i(-incoming.y,incoming.x) * int(turn_sign)
			var corner := Vector2i(8,8)
			var route: Array[Vector2i] = [corner-incoming*8,corner,corner+outgoing*8]
			for count in [1,2,3,6]:
				var path := Motion.new()
				path.configure(route,float(count)*48.0,72.0)
				_check(path.issues.is_empty(),"all eight turn fixtures configure")
				var rig := _make_rig(path)
				for feeding_trial in [false,true]:
					var meals: Array[Dictionary] = []
					if feeding_trial:
						meals.append({"id":"turn-berry","rail_distance":418.0,"contact_distance":376.0})
					path.configure(route,float(count)*48.0,72.0,meals)
					for step in range(49):
						active_context = "incoming=%s sign=%d length=%d feeding=%s step=%d" % [incoming,turn_sign,count,str(feeding_trial),step]
						var head_distance := 8.0*48.0-42.0+float(step)*2.5
						path.seek((head_distance-path.initial_length)/path.speed)
						rig.refresh()
						_audit_mesh(rig)
						_audit_neck_boundaries(rig)
						if step % 8 == 0:
							_audit_temporal(rig,path)
				# A separate minimal zigzag forces several nearby turn histories.
				path.configure([Vector2i(1,8),Vector2i(4,8),Vector2i(4,5),Vector2i(6,5),Vector2i(6,7),Vector2i(8,7),Vector2i(8,4),Vector2i(10,4),Vector2i(10,7)],float(count)*48.0,72.0)
				for phase in [0.05,0.2,0.37,0.51,0.68,0.83,0.97]:
					active_context = "zigzag length=%d phase=%.2f" % [count,phase]
					path.seek(path.maximum_travel/path.speed*float(phase))
					rig.refresh()
					_audit_mesh(rig)
					_audit_temporal(rig,path)
				rig.free()


func _audit_mesh(rig: Rig) -> void:
	pose_count += 1
	_audit_no_bandana(rig)
	_check(rig.surface.mesh.get_surface_count()==1,"tail, body, neck and snout share one indexed surface")
	var arrays := rig.surface.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	_check(vertices.size()==normals.size() and vertices.size()==uv.size(),"every vertex has a surface normal and material coordinate")
	for i in vertices.size():
		_check(vertices[i].is_finite() and normals[i].is_finite() and uv[i].is_finite(),"geometry and material coordinates remain finite")
		_check(absf(normals[i].length()-1.0)<0.002,"surface normals remain unit length")
	for i in range(0,indices.size(),3):
		var a := indices[i]
		var b := indices[i+1]
		var c := indices[i+2]
		var cross_value := (vertices[b]-vertices[a]).cross(vertices[c]-vertices[a])
		var area := cross_value.length()
		triangle_count += 1
		# Godot defines clockwise fronts: the mathematical cross product points
		# inward when compared with the supplied outward shading normals.
		var orientation := -cross_value.dot((normals[a]+normals[b]+normals[c]).normalized())
		minimum_orientation = minf(minimum_orientation,orientation)
		if orientation < -0.0000001 or area < 0.00000000001:
			folded_triangles += 1
			if fold_examples.size()<12:
				fold_examples.append("%s triangle=%d u=%.5f v=%.5f head_start=%.5f orientation=%.8f area=%.8f" % [active_context,i/3,(uv[a].x+uv[b].x+uv[c].x)/3.0,(uv[a].y+uv[b].y+uv[c].y)/3.0,rig.visible_length,orientation,area])
			_check(false,"all surface triangles have clockwise outward fronts and nonzero area")
	if pose_count == 1:
		_audit_closed_connected_surface(vertices,indices)


func _position_key(point: Vector3) -> String:
	return "%d,%d,%d" % [roundi(point.x*1000000),roundi(point.y*1000000),roundi(point.z*1000000)]


func _audit_closed_connected_surface(vertices: PackedVector3Array, indices: PackedInt32Array) -> void:
	# Weld only equal-position UV seam/cap duplicates for topology inspection.
	var canonical := {}
	var ids := PackedInt32Array()
	for point in vertices:
		var key := _position_key(point)
		if not canonical.has(key):
			canonical[key] = canonical.size()
		ids.append(canonical[key])
	var edges := {}
	var adjacency := {}
	for i in range(0,indices.size(),3):
		for pair in [[indices[i],indices[i+1]],[indices[i+1],indices[i+2]],[indices[i+2],indices[i]]]:
			var a: int = ids[pair[0]]
			var b: int = ids[pair[1]]
			var edge := Vector2i(mini(a,b),maxi(a,b))
			edges[edge] = int(edges.get(edge,0))+1
			if not adjacency.has(a):
				adjacency[a] = []
			adjacency[a].append(b)
	for face_count in edges.values():
		_check(face_count==2,"closed tail and nose caps leave no boundary or nonmanifold edges after UV welding")
	var visited := {0:true}
	var pending := [0]
	while not pending.is_empty():
		var at: int = pending.pop_back()
		for neighbor in adjacency.get(at,[]):
			if not visited.has(neighbor):
				visited[neighbor] = true
				pending.append(neighbor)
	_check(visited.size()==canonical.size(),"the anatomical mesh has one connected component")


func _audit_neck_boundaries(rig: Rig) -> void:
	var span := minf(1.6,rig.visible_length*0.90)
	for boundary in [rig.visible_length-span,rig.visible_length]:
		var left := rig.section_at(float(boundary)-0.00001)
		var right := rig.section_at(float(boundary)+0.00001)
		_check(Vector3(left.center).distance_to(right.center)<0.0001,"neck entrance and head share continuous center positions")
		_check(Vector3(left.tangent).distance_to(right.tangent)<0.002,"neck entrance and head share continuous tangents")
		_check(absf(float(left.radius)-float(right.radius))<0.0001,"neck entrance and head share continuous widths")
		_check(absf(float(left.height)-float(right.height))<0.0001,"neck entrance and head share continuous heights")


func _audit_temporal(rig: Rig, path: Motion) -> void:
	var before := []
	var before_time := path.elapsed
	for fraction in [0.1,0.4,0.7,0.85,0.95,1.0,1.05]:
		before.append(rig.section_at(rig.visible_length*float(fraction)))
	path.seek(before_time+0.0001)
	rig.refresh()
	for i in before.size():
		var fraction: float = [0.1,0.4,0.7,0.85,0.95,1.0,1.05][i]
		var after := rig.section_at(rig.visible_length*fraction)
		var delta_position := Vector3(before[i].center).distance_to(after.center)
		var delta_radius := absf(float(before[i].radius)-float(after.radius))
		max_temporal_position = maxf(max_temporal_position,delta_position)
		max_temporal_radius = maxf(max_temporal_radius,delta_radius)
		_check(delta_position<0.002 and delta_radius<0.002,"nearby-time samples do not jump at heading or neck transitions")
	path.seek(before_time)
	rig.refresh()


func _check_growth_and_clocks() -> void:
	var path := Motion.new()
	path.configure([Vector2i(1,5),Vector2i(25,5)],144.0,72.0,[{"id":"berry","rail_distance":442.0,"contact_distance":400.0}])
	var rig := _make_rig(path)
	var contact_time := (400.0-path.initial_length)/path.speed
	path.seek(contact_time+0.08)
	rig.refresh()
	var tail := path.tail_distance
	var fixed := rig.section_at(0.65)
	var held_u := _material_u_at(rig,0.65)
	var head_material := _head_material_coordinates(rig)
	path.seek(contact_time+0.38)
	rig.refresh()
	_check(absf(path.tail_distance-tail)<0.00001,"ordinary growth holds the tail for one movement step")
	_check(Vector3(fixed.center).distance_to(rig.section_at(0.65).center)<0.00001,"existing tail-side skin stays stationary during the growth hold")
	_check(absf(held_u-_material_u_at(rig,0.65))<0.00001,"held skin retains its lengthwise texture phase")
	var after_head_material := _head_material_coordinates(rig)
	_check(head_material.size()==after_head_material.size(),"growth retains head-local material tessellation")
	for i in mini(head_material.size(),after_head_material.size()):
		_check(head_material[i].distance_to(after_head_material[i])<0.00001,"skull material coordinates remain head-relative during growth")
	_check(path.ingestion_count==1 and path.events.size()==1,"accepted meal records one consumption event")
	_check(rig.reaction_at(contact_time-0.10).x>0.0 and rig.reaction_at(contact_time-0.10).y>0.0,"bite anticipates contact with progressive jaw/lift")
	_check(rig.reaction_at(contact_time+0.60).length()<0.00001,"bite recovers to neutral")
	path.seek(contact_time+0.05)
	rig.refresh()
	var before_arrays := rig.surface.mesh.surface_get_arrays(0)
	var before_jaw := rig.jaw.transform
	path.set_paused(true)
	path.advance(1.5)
	rig.refresh()
	_check(before_arrays[Mesh.ARRAY_VERTEX]==rig.surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"pause freezes anatomical vertices")
	_check(rig.jaw.transform==before_jaw,"pause freezes the jaw")
	_audit_no_bandana(rig)
	var fixed_time := path.elapsed
	path.seek(0.0)
	path.seek(fixed_time)
	rig.refresh()
	_check(before_arrays[Mesh.ARRAY_VERTEX]==rig.surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"seeking reconstructs identical geometry without history-dependent blending")
	# A retained compatibility flag must not resurrect deferred garment art.
	for legacy_flag in [false,true]:
		rig.bandana_visible = legacy_flag
		rig.refresh()
		_audit_no_bandana(rig)
		_check(before_arrays[Mesh.ARRAY_VERTEX]==rig.surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"legacy garment flags cannot alter bare anatomy")
	path.reset()
	rig.refresh()
	_check(path.elapsed==0.0 and path.ingestion_count==0 and rig.bite==0.0,"restart clears meals, lift and bite")
	rig.free()


func _audit_no_bandana(rig: Rig) -> void:
	_check(not rig.cloth.visible and not rig.cloth_outline.visible,"artwork review never displays a collar or cloth outline")
	_check(rig.cloth.mesh==null and rig.cloth_outline.mesh==null,"deferred bandana has no runtime garment mesh")
	_check(rig.find_child("BandanaKnot",true,false)==null,"deferred bandana has no runtime knot")


func _head_material_coordinates(rig: Rig) -> PackedVector2Array:
	var arrays := rig.surface.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var result := PackedVector2Array()
	for coordinate in uv:
		if coordinate.x >= rig.visible_length-0.00001:
			result.append(Vector2(coordinate.x-rig.visible_length,coordinate.y))
	return result


func _material_u_at(rig: Rig, distance: float) -> float:
	var arrays := rig.surface.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for coordinate in uv:
		if absf(coordinate.x-distance)<0.00001:
			return coordinate.x
	_check(false,"requested material sample exists in mesh")
	return NAN
