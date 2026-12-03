extends Node2D
## Original coral artwork, fitted wrap, gravity-hung triangular front bib.
## The upper tied flap retains one fixed negative-normal anatomical root.
const ViewFinish := preload("res://presentation/charlie2d/head_led_view_finish.gd")
const Hem := preload("res://presentation/charlie2d/head_led_bandana_hem.gdshader")
const SOURCE := "res://art/exports/charlie-bandana-v2/"
const NECK_DISTANCE := 25.0
const HALF_SPAN := 4.5
const SIDE := -1.0
const ORIGINAL_CENTER:=Vector2(31.5,70.2)
const ORIGINAL_KNOT:=Vector2(26.55,51.75)
var wrap_mesh := MeshInstance2D.new()
var bib_mesh := MeshInstance2D.new()
var bow_mesh := MeshInstance2D.new()
var end_long := bib_mesh
var end_short := bow_mesh
var _pose := {}
var _bib_crop:=Rect2(18,42,28,55)
var _bow_crop:=Rect2(14,36,20,19)
var _bib_tip:=Vector2(22.5,96.5)

func configure() -> void:
	name="NeckRegisteredBandana"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	wrap_mesh.texture=_texture("wrap")
	var hem:=ShaderMaterial.new()
	hem.shader=Hem
	wrap_mesh.material=hem
	bib_mesh.texture=_texture("bib")
	bow_mesh.texture=_texture("bow")
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(SOURCE+"manifest.json"))
	_bib_tip=Vector2(manifest.bib_tip[0],manifest.bib_tip[1])
	for child in paint_meshes(): add_child(child)

func _texture(part: String) -> Texture2D:
	var image:=ViewFinish.read_image(SOURCE+part+".png")
	return ImageTexture.create_from_image(image) if image!=null else null

func paint_meshes() -> Array:
	return [wrap_mesh,bib_mesh,bow_mesh]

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
		uvs.append_array(PackedVector2Array([Vector2(fraction,0),Vector2(fraction,1)]))
	wrap_mesh.mesh=_mesh(vertices,uvs)
	var artwork_scale: float=(width+0.5)/(ORIGINAL_CENTER.y-ORIGINAL_KNOT.y)
	# Uniform original paint. Do not squeeze the triangular bib into a thin strip
	# or rotate the front flap upside down when Charlie faces West.
	var bib_vertices:=_quad(_bib_crop,ORIGINAL_CENTER,center,Vector2.RIGHT,Vector2.DOWN,artwork_scale)
	bib_mesh.mesh=_mesh(bib_vertices,_quad_uvs())
	var bib_visibility:=smoothstep(-0.8,-0.15,tangent.y)
	bib_mesh.modulate.a=bib_visibility
	# Only the small upper tied flap orbits with the anatomical knot.
	var bow_vertices:=_quad(_bow_crop,ORIGINAL_KNOT,knot,tangent,normal,artwork_scale)
	bow_mesh.mesh=_mesh(bow_vertices,_quad_uvs())
	vertices.append_array(bib_vertices)
	vertices.append_array(bow_vertices)
	_pose={"center":center,"knot":knot,"tangent":tangent,"normal":normal,"along":along,"side":SIDE,"width":width,"cloth_half_width":width+0.5,"vertices":vertices,"bib_root":center+Vector2(0,-width-0.5),"bib_tip":center+(_bib_tip-ORIGINAL_CENTER)*artwork_scale,"bib_visibility":bib_visibility,"artwork_scale":artwork_scale}

func _quad(crop: Rect2,pivot: Vector2,anchor: Vector2,x_axis: Vector2,y_axis: Vector2,artwork_scale: float) -> PackedVector2Array:
	var vertices:=PackedVector2Array()
	for point in [crop.position,crop.position+Vector2(crop.size.x,0),crop.position+Vector2(0,crop.size.y),crop.end]:
		var local: Vector2=(Vector2(point)-pivot)*artwork_scale
		vertices.append(anchor+x_axis*local.x+y_axis*local.y)
	return vertices

func _quad_uvs() -> PackedVector2Array:
	return PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE])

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
