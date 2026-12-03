extends Node3D
## One indexed surface from tail to snout; a procedural ring rig, not sprite fitting.

const Motion := preload("res://presentation/motion/snake_motion_path.gd")
const SIDES := 24
const STEP := 0.065
const RADIUS := 0.3125
const HEAD_LENGTH := 0.94

var motion: Motion
var plain_mode := false
var bandana_visible := true
var feeding_enabled := true
var bite := 0.0
var lift := 0.0
var rings: Array[Dictionary] = []
var surface := MeshInstance3D.new()
var outline := MeshInstance3D.new()
var skull := Node3D.new()
var jaw := Node3D.new()
var cloth := MeshInstance3D.new()
var cloth_outline := MeshInstance3D.new()
var eye_nodes: Array[Node3D] = []
var skin := ShaderMaterial.new()
var outline_material := ShaderMaterial.new()
var cream := StandardMaterial3D.new()
var red := StandardMaterial3D.new()
var dark := StandardMaterial3D.new()
var gold := StandardMaterial3D.new()
var face_position := Vector3.ZERO
var face_basis := Basis.IDENTITY
var jaw_amount := 0.0
var visible_length := 0.0


func configure(path: Motion) -> void:
	motion = path
	skin.shader = load("res://presentation/charlie3d/charlie_skin.gdshader")
	var edge := Shader.new()
	edge.code = "shader_type spatial; render_mode unshaded, cull_front; void vertex(){VERTEX += NORMAL * 0.018;} void fragment(){ALBEDO=vec3(0.055,0.075,0.035); ROUGHNESS=1.0;}"
	outline_material.shader = edge
	for node in [surface, outline, skull, cloth, cloth_outline]:
		add_child(node)
	surface.material_override = skin
	outline.material_override = outline_material
	cloth.material_override = _bandana_material()
	cloth_outline.material_override = outline_material
	cream = _material(Color("d5bb7a"))
	red = _material(Color("8e353a"))
	dark = _material(Color("243326"))
	gold = _material(Color("bf8432"))
	skull.add_child(jaw)
	# The lower jaw hinges at the rear of the head in head-local coordinates.
	jaw.position = Vector3(0.03, -0.07, 0)
	var lower := _ellipsoid(Vector3(0.47, -0.12, 0), Vector3(0.50, 0.095, 0.285), cream, jaw)
	lower.name = "LowerJaw"
	for sign_value in [-1.0, 1.0]:
		var socket := _ellipsoid(Vector3(0.43, 0.135, sign_value * 0.305), Vector3(0.17, 0.135, 0.095), dark, skull)
		var iris := _ellipsoid(Vector3(0.455, 0.15, sign_value * 0.365), Vector3(0.108, 0.105, 0.043), gold, skull)
		var pupil := _ellipsoid(Vector3(0.47, 0.19, sign_value * 0.400), Vector3(0.030, 0.078, 0.022), dark, skull)
		var glint := _ellipsoid(Vector3(0.49, 0.225, sign_value * 0.418), Vector3(0.015, 0.018, 0.010), _material(Color("fff0b1")), skull)
		eye_nodes.append_array([socket, iris, pupil, glint])
		_ellipsoid(Vector3(0.82, 0.045, sign_value * 0.245), Vector3(0.04, 0.025, 0.025), dark, skull)
		# A continuous mouth line on each side, hidden naturally in rear views.
		var mouth := _ellipsoid(Vector3(0.62, -0.078, sign_value * 0.277), Vector3(0.28, 0.014, 0.021), dark, skull)
		mouth.rotation.y = sign_value * 0.04
	refresh()


func _bandana_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode specular_disabled, cull_disabled;
void fragment(){
 float hem = step(0.075,UV.x) * (1.0-step(0.925,UV.x));
 float panel = step(0.0,UV.x);
 float diamond = abs(UV.x-0.5)*2.9 + abs(fract(UV.y*6.0)-0.5)*2.0;
 float stitch = (1.0-smoothstep(0.08,0.16,abs(diamond-0.62))) * panel;
 float folds = 0.94 + 0.06*cos(UV.y*18.84956);
 vec3 coral = vec3(0.42,0.12,0.13)*folds;
 vec3 border = vec3(0.32,0.10,0.13);
 ALBEDO = mix(mix(border,coral,hem),vec3(0.62,0.43,0.18),stitch*0.85);
 ROUGHNESS=1.0;
}
"""
	material.shader = shader
	return material


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	return material


func _ellipsoid(at: Vector3, size: Vector3, material: Material, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	node.mesh = mesh
	node.position = at
	node.scale = size
	node.material_override = material
	parent.add_child(node)
	return node


func reaction_at(time: float) -> Vector2:
	var amount := 0.0
	if feeding_enabled:
		for event: Dictionary in motion.foods:
			var contact_time := (float(event.contact_distance) - motion.initial_length) / motion.speed
			var age := time - contact_time
			var anticipation := smoothstep(-0.48, -0.06, age)
			var recovery := 1.0 - smoothstep(0.08, 0.48, age)
			amount = maxf(amount, anticipation * recovery)
	return Vector2(amount, amount * 0.17)


func refresh() -> void:
	if motion == null:
		return
	var reaction := reaction_at(motion.elapsed)
	bite = reaction.x
	lift = reaction.y
	jaw.rotation.z = -bite * 0.38
	jaw_amount = bite
	visible_length = motion.body_length / 48.0
	var head_sample := motion.sample(motion.body_length)
	var heading: Vector2 = head_sample.tangent
	var forward := Vector3(heading.x, 0, heading.y)
	var side := Vector3(-heading.y, 0, heading.x)
	face_basis = Basis(forward, Vector3.UP, side)
	face_position = _ground(head_sample.position) + Vector3.UP * (0.38 + lift)
	skull.transform = Transform3D(face_basis, face_position)
	skin.set_shader_parameter("plain_mode", plain_mode)
	skin.set_shader_parameter("head_start", visible_length)
	_build_surface()
	_build_bandana()
	cloth.visible = bandana_visible
	cloth_outline.visible = bandana_visible and not plain_mode
	outline.visible = not plain_mode


func _ground(point: Vector2) -> Vector3:
	return Vector3(point.x / 48.0 - 7.0, 0.0, point.y / 48.0 - 6.0)


func section_at(distance: float) -> Dictionary:
	var head := distance - visible_length
	var center := Vector3.ZERO
	var tangent := Vector3.RIGHT
	var radius := RADIUS
	var height := RADIUS * 0.82
	if head >= 0.0:
		center = face_position + face_basis.x * head
		tangent = face_basis.x
		# Broad cheek behind the eyes, tapered blunt muzzle, closed nose cap.
		radius = _profile(head, [0.0, 0.16, 0.40, 0.64, 0.86, HEAD_LENGTH], [RADIUS, 0.365, 0.40, 0.355, 0.29, 0.20])
		height = _profile(head, [0.0, 0.20, 0.45, 0.72, 0.86, HEAD_LENGTH], [RADIUS * 0.82, 0.265, 0.25, 0.205, 0.16, 0.105])
		center.y += sin(head / HEAD_LENGTH * PI) * 0.015
	else:
		var state := motion.sample(clampf(distance * 48.0, 0.0, motion.body_length))
		center = _ground(state.position) + Vector3.UP * 0.30
		var dir: Vector2 = state.tangent
		tangent = Vector3(dir.x, 0, dir.y)
		var tail := smoothstep(0.0, minf(0.90, visible_length * 0.52), distance)
		radius *= lerpf(0.025, 1.0, tail) * float(state.width_scale)
		height *= lerpf(0.025, 1.0, tail) * float(state.width_scale)
		# Preserve the rail's curvature margin in XZ. A short fitted cubic can
		# turn more tightly than the tube radius even when its endpoints match.
		# Only elevation changes: a C2 lift reaches zero slope at the skull.
		var neck_span := minf(1.6, visible_length * 0.90)
		var start := visible_length - neck_span
		if distance > start:
			var t := (distance - start) / neck_span
			var rise := 0.08 + lift
			var weight := t*t*t*(t*(t*6.0-15.0)+10.0)
			var slope := 30.0*t*t*(t-1.0)*(t-1.0) / neck_span
			center.y += rise * weight
			tangent = (tangent + Vector3.UP * rise * slope).normalized()
	var side := Vector3(-tangent.z, 0, tangent.x).normalized()
	var up := side.cross(tangent).normalized()
	return {"center": center, "tangent": tangent, "side": side, "up": up, "radius": radius, "height": height, "distance": distance}


func _profile(at: float, positions: Array, values: Array) -> float:
	for i in range(positions.size() - 1):
		if at <= float(positions[i + 1]):
			return lerpf(float(values[i]), float(values[i + 1]), smoothstep(float(positions[i]), float(positions[i + 1]), at))
	return float(values[-1])


func _build_surface() -> void:
	rings.clear()
	var distances: Array[float] = []
	var count := ceili(visible_length / STEP)
	for i in range(count + 1):
		distances.append(minf(float(i) * STEP, visible_length))
	# Explicit shared ring fixes the anatomical connection independent of tessellation.
	distances.append(visible_length)
	# Skull topology stays fixed in head-local coordinates while growth reveals
	# new body rings. Otherwise re-tessellation makes rigid scales shimmer.
	for i in range(1,ceili(HEAD_LENGTH / STEP)+1):
		distances.append(visible_length+minf(float(i)*STEP,HEAD_LENGTH))
	distances.sort()
	for distance in distances:
		if rings.is_empty() or absf(distance - float(rings[-1].distance)) > 0.00001:
			rings.append(section_at(distance))
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	for ring: Dictionary in rings:
		for j in range(SIDES + 1):
			var angle := TAU * float(j) / SIDES
			var normal: Vector3 = (Vector3(ring.up) * cos(angle) / float(ring.height) + Vector3(ring.side) * sin(angle) / float(ring.radius)).normalized()
			vertices.append(Vector3(ring.center) + Vector3(ring.up) * cos(angle) * float(ring.height) + Vector3(ring.side) * sin(angle) * float(ring.radius))
			normals.append(normal)
			uv.append(Vector2(float(ring.distance), float(j) / SIDES))
	var indices := PackedInt32Array()
	for i in range(rings.size() - 1):
		for j in SIDES:
			var a := i * (SIDES + 1) + j
			var b := a + SIDES + 1
			indices.append_array([a, b, a + 1, a + 1, b, b + 1])
	# Explicit end fans close the small terminal circles without a painted cap.
	for end_index in [0, rings.size() - 1]:
		var ring: Dictionary = rings[end_index]
		var center_index := vertices.size()
		vertices.append(ring.center)
		normals.append(Vector3(ring.tangent) * (-1.0 if end_index == 0 else 1.0))
		uv.append(Vector2(float(ring.distance),0.0))
		for j in SIDES:
			var a: int = end_index * (SIDES + 1) + j
			if end_index == 0:
				indices.append_array([center_index,a,a+1])
			else:
				indices.append_array([center_index,a+1,a])
	var mesh := _mesh(vertices, normals, uv, indices)
	surface.mesh = mesh
	outline.mesh = mesh


func _mesh(vertices: PackedVector3Array, normals: PackedVector3Array, uv: PackedVector2Array, indices: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _build_bandana() -> void:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var center_distance := maxf(0.15, visible_length - 0.20)
	for i in range(5):
		var distance := center_distance + (float(i) / 4.0 - 0.5) * 0.22
		var ring := section_at(distance)
		for j in range(SIDES + 1):
			var angle := TAU * float(j) / SIDES
			var normal: Vector3 = (Vector3(ring.up) * cos(angle) + Vector3(ring.side) * sin(angle)).normalized()
			var fold := 0.029 + 0.008 * sin(float(i) / 4.0 * PI) + 0.005 * cos(angle * 3.0)
			var at: Vector3 = Vector3(ring.center) + Vector3(ring.up) * cos(angle) * (float(ring.height) + fold) + Vector3(ring.side) * sin(angle) * (float(ring.radius) + fold)
			vertices.append(at)
			normals.append(normal)
			uv.append(Vector2(float(i)/4.0, float(j)/SIDES))
	for i in range(4):
		for j in SIDES:
			var a := i * (SIDES + 1) + j
			var b := a + SIDES + 1
			indices.append_array([a,b,a+1,a+1,b,b+1])
	# Outline only the closed collar: an inverted hull on open cloth triangles
	# covers their visible face instead of making an edge.
	cloth_outline.mesh = _mesh(vertices,normals,uv,indices)
	# Two cloth tips have actual rooted 3D geometry, staying attached while turning.
	var root_ring := section_at(center_distance)
	var knot: Vector3 = Vector3(root_ring.center) - Vector3(root_ring.side) * (float(root_ring.radius) + 0.035)
	var knot_mesh := skull.get_node_or_null("BandanaKnot") as MeshInstance3D
	if knot_mesh == null:
		knot_mesh = _ellipsoid(Vector3.ZERO,Vector3(0.105,0.09,0.10),red,skull)
		knot_mesh.name = "BandanaKnot"
	knot_mesh.global_position = to_global(knot)
	knot_mesh.visible = bandana_visible
	var forward: Vector3 = root_ring.tangent
	var side: Vector3 = root_ring.side
	for sign_value in [-1.0, 1.0]:
		var first := vertices.size()
		vertices.append_array([knot + forward * 0.08, knot - forward * 0.12 + Vector3.UP * 0.06, knot - forward * (0.35 if sign_value > 0 else 0.27) - side * 0.19 + Vector3.UP * sign_value * 0.12])
		normals.append_array([Vector3.UP,Vector3.UP,Vector3.UP])
		uv.append_array([Vector2(-1,0), Vector2(-1,0.5), Vector2(-1,1)])
		indices.append_array([first, first+2, first+1])
	var mesh := _mesh(vertices, normals, uv, indices)
	cloth.mesh = mesh


func geometry_report() -> Dictionary:
	var arrays := surface.mesh.surface_get_arrays(0)
	return {"rings": rings.size(), "vertices": arrays[Mesh.ARRAY_VERTEX].size(), "triangles": arrays[Mesh.ARRAY_INDEX].size()/3, "length_cells": visible_length, "bite": bite, "lift": lift, "head_position": face_position, "head_basis": face_basis, "single_surface": surface.mesh.get_surface_count() == 1}
