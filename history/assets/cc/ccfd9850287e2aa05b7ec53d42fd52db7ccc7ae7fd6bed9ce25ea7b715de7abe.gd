extends Node2D
## Per-head cloth sprites reproject to one continuous opposed pair of roots.
const ViewFinish:=preload("res://presentation/charlie2d/head_led_view_finish.gd")
const Layout:=preload("res://presentation/charlie2d/head_led_bandana_layout.gd")
const SOURCE:="res://art/exports/charlie-bandana-directional-v4/"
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
var manifest:={}
var issues:=PackedStringArray()
var _pose:={}

func configure() -> void:
	name="OpposedDirectionalBandana"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for part: String in paint_nodes():
		var node: MeshInstance2D=paint_nodes()[part]
		node.name=part.capitalize()
		add_child(node)
	manifest=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	for source: Dictionary in manifest.frames:
		var frame:=source.duplicate(true)
		for part: String in frame.parts:
			var image:=ViewFinish.read_image(SOURCE+str(frame.parts[part].image))
			if image==null:
				issues.append("Missing bandana "+str(frame.parts[part].image))
				continue
			frame.parts[part]["texture"]=ImageTexture.create_from_image(image)
			frame.parts[part]["transform"]=Layout.from_matrix(frame.parts[part].matrix)
			var crop: Array=frame.parts[part].crop
			frame.parts[part]["rect"]=Rect2(crop[0],crop[1],crop[2],crop[3])
		frames[str(frame.id)]=frame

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
	var frame: Dictionary=frames[view_id]
	var all_vertices:=PackedVector2Array()
	for part: String in paint_nodes():
		var data: Dictionary=frame.parts[part]
		var node: MeshInstance2D=paint_nodes()[part]
		node.texture=data.texture
		node.modulate=Color.WHITE
		var source_size:=Vector2(data.source_size[0],data.source_size[1])
		var current:=Layout.transform(part,tangent,width)
		var authored: Transform2D=data.transform
		var rect: Rect2=data.rect
		var vertices:=PackedVector2Array()
		var uvs:=PackedVector2Array()
		var columns:=8 if part=="wrap" else 1
		var rows:=2 if part=="wrap" else 1
		for y in range(rows+1):
			for x in range(columns+1):
				var point:=source_size*Vector2(float(x)/columns,float(y)/rows)
				var position: Vector2=center+current*point
				if part=="wrap":
					var offset: float=(point.x/source_size.x-0.5)*HALF_SPAN*2.0
					var local:=_section(rig,along+offset)
					position=Vector2(local.position)+Vector2(local.normal)*float(local.width)*(point.y/source_size.y-0.5)*2.0
				vertices.append(position)
				# Re-register this head's fitted sprite on continuous material
				# coordinates. Only UVs/texture change at a painted-head boundary.
				uvs.append((authored*point-rect.position)/rect.size)
		var indices:=PackedInt32Array()
		for y in rows:
			for x in columns:
				var p:=y*(columns+1)+x
				indices.append_array(PackedInt32Array([p,p+1,p+columns+1,p+1,p+columns+2,p+columns+1]))
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices
		arrays[Mesh.ARRAY_TEX_UV]=uvs
		arrays[Mesh.ARRAY_INDEX]=indices
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		node.mesh=mesh
		all_vertices.append_array(vertices)
	var triangle_tip:=center+Layout.transform("triangle",tangent,width)*Vector2(1.5,16.5)
	_pose={"center":center,"triangle_root":center+delta,"knot_root":center-delta,"knot":center-delta,"separation_axis":delta.normalized(),"tangent":tangent,"normal":section.normal,"along":along,"width":width,"view_id":view_id,"head_angle":float(rig.selected_view.angle),"neck_angle":tangent.angle(),"vertices":all_vertices,"triangle_visibility":1.0,"knot_visibility":1.0,"bib_root":center+delta,"bib_tip":triangle_tip,"bib_visibility":1.0,"side":1.0}

func pose_report() -> Dictionary:
	return _pose.duplicate(true)
