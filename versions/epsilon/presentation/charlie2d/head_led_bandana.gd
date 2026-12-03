extends Node2D
## New assembled cloth fold, continuously connected over the flexible neck.
const ViewFinish:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
const Layout:=preload("res://presentation/charlie2d/head_led_bandana_assembled_layout.gd")
const SOURCE:="res://art/exports/charlie-bandana-assembled-v6/"
const NECK_DISTANCE:=Layout.NECK_DISTANCE
const HALF_SPAN:=Layout.HALF_SPAN
var wrap_mesh:=MeshInstance2D.new()
var triangle_mesh:=MeshInstance2D.new()
var knot_mesh:=MeshInstance2D.new()
var bib_mesh:=triangle_mesh
var bow_mesh:=knot_mesh
var end_long:=triangle_mesh
var end_short:=knot_mesh
var frames:={}
var textures:={}
var manifest:={}
var issues:=PackedStringArray()
var _pose:={}

func configure() -> void:
	name="AssembledClothBandana"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for part: String in paint_nodes():
		var node: MeshInstance2D=paint_nodes()[part]
		node.name=part.capitalize()
		add_child(node)
	manifest=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	for part: String in manifest.parts:
		var image:=ViewFinish.read_image(SOURCE+str(manifest.parts[part].image))
		if image==null:
			issues.append("Missing assembled cloth "+part)
			continue
		textures[part]=ImageTexture.create_from_image(image)
	# Retained for review tooling; these IDs do not select or swap cloth paint.
	var heads: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/exports/snake-rig-v7/manifest.json"))
	for head: Dictionary in heads.views: frames[str(head.id)]={"id":head.id}

func paint_nodes() -> Dictionary:
	return {"wrap":wrap_mesh,"triangle":triangle_mesh,"knot":knot_mesh}

func paint_meshes() -> Array:
	return [wrap_mesh,triangle_mesh,knot_mesh]

func _section(rig,along: float) -> Dictionary:
	var ground: Dictionary=rig._sample(along)
	var display: Dictionary=rig._display_state(along)
	var tangent: Vector2=ground.tangent
	var width: float=rig.HALF_WIDTH if rig.artwork_cohesion else 11.25
	var taper: float=rig.TailProfile.width_scale(along,rig.body_length) if rig.long_tail else smoothstep(0.0,minf(27.0,rig.body_length*0.6),along)
	width*=taper*float(ground.get("width_scale",1.0))*float(display.organic.width_scale)
	return {"position":display.position,"tangent":tangent,"normal":Vector2(-tangent.y,tangent.x),"width":width}

func refresh(rig) -> void:
	if frames.is_empty() or rig.selected_view.is_empty(): return
	var along: float=maxf(HALF_SPAN,rig.body_length-NECK_DISTANCE)
	var section:=_section(rig,along)
	var center: Vector2=section.position
	var tangent: Vector2=section.tangent
	var width: float=section.width
	var delta:=Layout.separation(tangent,width)
	var view_id:=str(rig.selected_view.id)
	
	var all_vertices:=PackedVector2Array()
	for part: String in paint_nodes():
		var data: Dictionary=manifest.parts[part]
		var node: MeshInstance2D=paint_nodes()[part]
		node.texture=textures[part]
		node.modulate=Color.WHITE
		var source_size:=Vector2(data.size[0],data.size[1])
		var current:=Layout.transform(part,tangent,width)
		var vertices:=PackedVector2Array()
		var uvs:=PackedVector2Array()
		var columns:=8 if part=="wrap" else 1
		var rows:=8 if part=="wrap" else 1
		for y in range(rows+1):
			for x in range(columns+1):
				var point:=source_size*Vector2(float(x)/columns,float(y)/rows)
				var position: Vector2=center+current*point
				if part=="wrap":
					var across: float=point.y/source_size.y
					var hem: float=(sin(across*PI)-0.5)*1.4*width/Layout.REFERENCE_WIDTH
					var offset: float=(point.x/source_size.x-0.5)*HALF_SPAN*2.0+hem
					var local:=_section(rig,along+offset)
					position=Vector2(local.position)+Vector2(local.normal)*float(local.width)*(point.y/source_size.y-0.5)*2.0
				vertices.append(position)
				# A single material texture moves continuously; head sprite
				# selection cannot relocate or resample the garment.
				uvs.append(point/source_size)
		var indices:=PackedInt32Array()
		for y in rows:
			for x in columns:
				var p:=y*(columns+1)+x
				indices.append_array(PackedInt32Array([p,p+1,p+columns+1,p+1,p+columns+2,p+columns+1]))
		if part=="knot":
			# A short fold leads from the collar into the one pinched tie.
			# It is paint in the same knot mesh, never another knot sprite.
			var q:=delta.normalized()
			var side:=Vector2(q.y,-q.x)*1.15*width/Layout.REFERENCE_WIDTH
			var start:=center-delta*0.25
			var finish:=center-delta
			var offset:=vertices.size()
			vertices.append_array(PackedVector2Array([start-side,start+side,finish-side,finish+side]))
			uvs.append_array(PackedVector2Array([Vector2(0.72,0.72),Vector2(0.80,0.72),Vector2(0.72,0.80),Vector2(0.80,0.80)]))
			indices.append_array(PackedInt32Array([offset,offset+2,offset+1,offset+1,offset+2,offset+3]))
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices
		arrays[Mesh.ARRAY_TEX_UV]=uvs
		arrays[Mesh.ARRAY_INDEX]=indices
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		node.mesh=mesh
		all_vertices.append_array(vertices)
	var triangle_tip:=center+Layout.transform("triangle",tangent,width)*Vector2(31,32)
	_pose={"center":center,"junction":center+delta*0.25,"junction_axis":Vector2(delta.y,-delta.x).normalized(),"triangle_root":center+delta,"knot_root":center-delta,"knot":center-delta,"separation_axis":delta.normalized(),"tangent":tangent,"normal":section.normal,"along":along,"width":width,"view_id":view_id,"head_angle":float(rig.selected_view.angle),"neck_angle":tangent.angle(),"vertices":all_vertices,"triangle_visibility":1.0,"knot_visibility":1.0,"bib_root":center+delta,"bib_tip":triangle_tip,"bib_visibility":1.0,"side":1.0}

func pose_report() -> Dictionary:
	return _pose.duplicate(true)
