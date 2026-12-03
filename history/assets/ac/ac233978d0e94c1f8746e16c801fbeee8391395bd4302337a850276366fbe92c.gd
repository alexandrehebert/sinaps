extends Node2D
## Cloth is registered to the flexible neck, never to a selected head image.
## The negative local normal is one anatomical side for the entire route.
const ViewFinish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const SOURCE := "res://art/exports/charlie-bandana-v1/"
const NECK_DISTANCE := 25.0
const HALF_SPAN := 4.5
const SIDE := -1.0
var wrap_mesh := MeshInstance2D.new()
var end_long := MeshInstance2D.new()
var end_short := MeshInstance2D.new()
var knot_sprite := Sprite2D.new()
var _pose := {}

func configure() -> void:
	name="NeckRegisteredBandana"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	wrap_mesh.texture=_texture("wrap")
	end_long.texture=_texture("end-long")
	end_short.texture=_texture("end-short")
	knot_sprite.texture=_texture("knot")
	# Fixed layering: the actual head alpha occludes far cloth. No yaw-driven
	# z swap, mirror or alternate attachment can move the knot across the neck.
	for child in [wrap_mesh,end_short,end_long,knot_sprite]: add_child(child)

func _texture(part: String) -> Texture2D:
	var image:=ViewFinish.read_image(SOURCE+part+".png")
	return ImageTexture.create_from_image(image) if image!=null else null

func _section(rig,along: float) -> Dictionary:
	var ground: Dictionary=rig._sample(along)
	var display: Dictionary=rig._display_state(along)
	var tangent: Vector2=ground.tangent
	var width: float=rig.HALF_WIDTH if rig.artwork_cohesion else 11.25
	var taper: float=rig.TailProfile.width_scale(along,rig.body_length) if rig.long_tail else smoothstep(0.0,minf(27.0,rig.body_length*0.6),along)
	width*=taper*float(ground.get("width_scale",1.0))*float(display.organic.width_scale)
	return {"position":display.position,"tangent":tangent,"normal":Vector2(-tangent.y,tangent.x),"width":width}

func refresh(rig) -> void:
	var along: float=maxf(HALF_SPAN,rig.body_length-NECK_DISTANCE)
	var section:=_section(rig,along)
	var center: Vector2=section.position
	var tangent: Vector2=section.tangent
	var normal: Vector2=section.normal
	var width: float=section.width
	var knot:=center+normal*SIDE*(width+0.5)
	var vertices:=PackedVector2Array()
	var uvs:=PackedVector2Array()
	for i in range(11):
		var fraction:=float(i)/10.0
		var local:=_section(rig,along+lerpf(-HALF_SPAN,HALF_SPAN,fraction))
		var side: Vector2=Vector2(local.normal)*(float(local.width)+0.5)
		vertices.append_array(PackedVector2Array([Vector2(local.position)-side,Vector2(local.position)+side]))
		uvs.append_array(PackedVector2Array([Vector2(0,fraction),Vector2(1,fraction)]))
	wrap_mesh.mesh=_mesh(vertices,uvs)
	# The two sewn ends share the exact root. Gravity is screen-down and drag
	# is along the rear tangent, so all headings use one continuous construction.
	var long_direction: Vector2=(Vector2(0,1.0)-tangent*0.35-normal*0.12).normalized()
	var short_direction: Vector2=(Vector2(0,0.9)-tangent*0.45+normal*0.35).normalized()
	var long_vertices:=_end(end_long,knot,long_direction,19.0,9.0)
	var short_vertices:=_end(end_short,knot,short_direction,14.0,8.0)
	knot_sprite.position=knot
	knot_sprite.rotation=tangent.angle() # periodic across the +/-PI seam
	vertices.append_array(long_vertices)
	vertices.append_array(short_vertices)
	_pose={"center":center,"knot":knot,"tangent":tangent,"normal":normal,"along":along,"side":SIDE,"width":width,"cloth_half_width":width+0.5,"vertices":vertices}

func _end(node: MeshInstance2D,root_point: Vector2,direction: Vector2,length_px: float,width_px: float) -> PackedVector2Array:
	var side:=Vector2(-direction.y,direction.x)
	var vertices:=PackedVector2Array()
	var uvs:=PackedVector2Array()
	for i in range(9):
		var t:=float(i)/8.0
		var center:=root_point+direction*length_px*t
		vertices.append_array(PackedVector2Array([center-side*width_px*0.5,center+side*width_px*0.5]))
		uvs.append_array(PackedVector2Array([Vector2(0,t),Vector2(1,t)]))
	node.mesh=_mesh(vertices,uvs)
	return vertices

func _mesh(vertices: PackedVector2Array,uvs: PackedVector2Array) -> ArrayMesh:
	var indices:=PackedInt32Array()
	for i in range(vertices.size()/2-1):
		var p:=i*2
		indices.append_array(PackedInt32Array([p,p+2,p+1,p+1,p+2,p+3]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func pose_report() -> Dictionary:
	return _pose.duplicate(true)
