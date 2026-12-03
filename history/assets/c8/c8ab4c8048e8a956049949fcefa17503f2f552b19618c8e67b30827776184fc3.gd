extends Node2D
## Ground-aware floor cast for the current head-led rig. This node precedes the
## rig in the same native board viewport. It never changes Charlie's geometry.
const ShadowShader := preload("res://art/previews/round-53-charlie-map-shadow/baseline-map_shadow.gdshader")
const PIXEL := 3
const BOARD_SIZE := Vector2i(672,576)
const BODY_CAST := Vector2(0,3)
const HEAD_CAST := Vector2(0,13)
const LEVELS := [0.16,0.30,0.46]
const DEPTHS := [6.0,3.0,0.0]
const HEAD_COMPRESSION := Vector2(0.85,0.65)
var shadow_view := SubViewport.new()
var shadow_world := Node2D.new()
var shadow_image := Sprite2D.new()
var body_layers: Array[MeshInstance2D] = []
var head_layers: Array[Sprite2D] = []
var ground_vertices := PackedVector2Array()
var source_head_position := Vector2.ZERO
var ready_for_shadow := false

func _build() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_view.name="GroundShadowPixels"
	shadow_view.size=BOARD_SIZE/PIXEL
	shadow_view.transparent_bg=true
	shadow_view.disable_3d=true
	shadow_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	shadow_view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(shadow_view)
	shadow_view.add_child(shadow_world)
	shadow_world.scale=Vector2.ONE/float(PIXEL)
	# A native 3px raster avoids CPU image reads and retains the arena's stepped
	# floor-shadow style. Geometry itself follows the exact ground sections.
	for i in LEVELS.size():
		var body:=MeshInstance2D.new()
		body.material=_material(float(LEVELS[i]),false)
		body.position=BODY_CAST+Vector2(0,float(DEPTHS[i]))
		shadow_world.add_child(body)
		body_layers.append(body)
	for i in LEVELS.size():
		var head:=Sprite2D.new()
		head.centered=false
		head.material=_material(float(LEVELS[i])*0.82,true)
		head.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		shadow_world.add_child(head)
		head_layers.append(head)
	shadow_image.name="SteppedGroundShadow"
	shadow_image.centered=false
	shadow_image.texture=shadow_view.get_texture()
	shadow_image.scale=Vector2.ONE*float(PIXEL)
	add_child(shadow_image)
	ready_for_shadow=true

func _material(opacity: float,textured: bool) -> ShaderMaterial:
	var result:=ShaderMaterial.new()
	result.shader=ShadowShader
	result.set_shader_parameter("shadow_alpha",opacity)
	result.set_shader_parameter("textured",textured)
	return result

func refresh(rig,enabled: bool=true) -> void:
	if not ready_for_shadow: _build()
	visible=enabled
	shadow_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS if enabled else SubViewport.UPDATE_DISABLED
	if not enabled: return
	ground_vertices.clear()
	for section: Dictionary in rig.body_sections:
		var axis: Vector2=section.ground_tangent
		var normal:=Vector2(-axis.y,axis.x)
		# Keep the organic lateral motion in the footprint, but remove elevation.
		var center: Vector2=section.ground_position+normal*float(section.organic_offset_px)
		var width: float=section.half_width
		ground_vertices.append_array(PackedVector2Array([center-normal*width,center+normal*width]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=ground_vertices
	arrays[Mesh.ARRAY_INDEX]=rig.indices
	var mesh:=ArrayMesh.new()
	if not ground_vertices.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	for body: MeshInstance2D in body_layers: body.mesh=mesh
	source_head_position=rig.head_position
	if not rig.selected_view.is_empty():
		var center: Vector2=rig.selected_view.center
		var scale_px: Vector2=Vector2.ONE*rig.HEAD_SCALE*HEAD_COMPRESSION
		for i in head_layers.size():
			var head:=head_layers[i]
			head.texture=rig.selected_view.texture
			head.scale=scale_px
			head.position=source_head_position+HEAD_CAST+Vector2(0,float(DEPTHS[i]))-center*scale_px

func report() -> Dictionary:
	return {"enabled":visible,"pixel_size":PIXEL,"body_cast":BODY_CAST,"head_cast":HEAD_CAST,
		"ground_vertex_count":ground_vertices.size(),"head_ground_anchor":source_head_position,
		"body_uses_ground_sections":true,"head_uses_ground_anchor":true,"cpu_image_readback":false}
