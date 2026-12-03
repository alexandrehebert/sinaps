extends Node2D
## One floor-shadow field: body contact and raised-head cast share a mask,
## then one opacity pass. Overlapping pieces never stack dark paint on the map.
const ShadowShader := preload("res://presentation/charlie2d/map_shadow.gdshader")
const ArenaRaster := preload("res://presentation/arena/arena_raster.gd")
const BOARD_SIZE := Vector2i(672,576)
const PIXEL := ArenaRaster.SHADOW_PIXEL
const BODY_CAST := Vector2(0,5)
const HEAD_CAST := Vector2(0,2)
const HEIGHT_CAST := 0.45
const BODY_WIDTH := 1.0
const HEAD_RADII := Vector2(21,12)
const FLOOR_COMPRESSION := 0.65
const MAX_OPACITY := ArenaRaster.SHADOW_LEVELS[5]
const CAST_OPACITY := ArenaRaster.SHADOW_LEVELS[4]
var shadow_view := SubViewport.new()
var shadow_world := Node2D.new()
var shadow_image := Sprite2D.new()
var body_mask := MeshInstance2D.new()
var contact_mask := MeshInstance2D.new()
var head_mask := Polygon2D.new()
var ground_vertices := PackedVector2Array()
var cast_vertices := PackedVector2Array()
var source_head_position := Vector2.ZERO
var head_cast := Vector2.ZERO
var ready_for_shadow := false
var finish := ShaderMaterial.new()

func _build() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_view.name="UnifiedFloorShadowMask"
	shadow_view.size=BOARD_SIZE
	shadow_view.transparent_bg=true
	shadow_view.disable_3d=true
	shadow_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	shadow_view.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(shadow_view)
	shadow_view.add_child(shadow_world)
	# Saturating mask channels combine coverage, not translucent shadow paint.
	# R is near-floor contact; G is the complete cast. Final alpha is applied once.
	var union_material:=CanvasItemMaterial.new()
	union_material.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
	union_material.light_mode=CanvasItemMaterial.LIGHT_MODE_UNSHADED
	body_mask.material=union_material
	contact_mask.material=union_material
	head_mask.material=union_material
	shadow_world.add_child(contact_mask)
	shadow_world.add_child(body_mask)
	shadow_world.add_child(head_mask)
	shadow_image.name="UnifiedFloorShadow"
	shadow_image.centered=false
	shadow_image.texture=shadow_view.get_texture()
	finish.shader=ShadowShader
	finish.set_shader_parameter("mask_image",shadow_view.get_texture())
	finish.set_shader_parameter("shadow_tint",Vector3(ArenaRaster.FLOOR_SHADOW_TINT.r,ArenaRaster.FLOOR_SHADOW_TINT.g,ArenaRaster.FLOOR_SHADOW_TINT.b))
	finish.set_shader_parameter("shadow_pixel",float(PIXEL))
	finish.set_shader_parameter("shadow_levels",PackedFloat32Array(ArenaRaster.SHADOW_LEVELS))
	finish.set_shader_parameter("contact_opacity",MAX_OPACITY)
	finish.set_shader_parameter("cast_opacity",CAST_OPACITY)
	shadow_image.material=finish
	add_child(shadow_image)
	ready_for_shadow=true

func refresh(rig,enabled: bool=true) -> void:
	if not ready_for_shadow: _build()
	visible=enabled
	shadow_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS if enabled else SubViewport.UPDATE_DISABLED
	if not enabled: return
	ground_vertices.clear()
	cast_vertices.clear()
	var colors:=PackedColorArray()
	var contacts:=PackedColorArray()
	var lift: float=rig.effective_head_lift_px
	for section: Dictionary in rig.body_sections:
		var axis: Vector2=section.ground_tangent
		var normal:=Vector2(-axis.y,axis.x)
		var center: Vector2=section.ground_position+normal*float(section.organic_offset_px)+Vector2(0,float(section.get("floor_offset_px",0.0)))
		var width: float=section.half_width
		var height: float=section.height_px
		ground_vertices.append_array(PackedVector2Array([center-normal*width,center+normal*width]))
		# Shorten the cast with the taper so it meets the contact at the tip.
		# Blend into the head footprint through the elevated neck.
		var body_cast := BODY_CAST*float(section.taper_scale)
		var neck_mix:=smoothstep(0.0,maxf(lift,0.001),height)
		var cast:=center+body_cast.lerp(HEAD_CAST,neck_mix)+Vector2(0,height*HEIGHT_CAST)
		cast_vertices.append_array(PackedVector2Array([cast-normal*width*BODY_WIDTH,cast+normal*width*BODY_WIDTH]))
		var contact:=1.0-smoothstep(0.0,4.0,height)
		colors.append_array(PackedColorArray([Color(0,1,0,1),Color(0,1,0,1)]))
		contacts.append_array(PackedColorArray([Color(contact,0,0,1),Color(contact,0,0,1)]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=cast_vertices
	arrays[Mesh.ARRAY_INDEX]=rig.indices
	arrays[Mesh.ARRAY_COLOR]=colors
	var mesh:=ArrayMesh.new()
	if not cast_vertices.is_empty(): mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	body_mask.mesh=mesh
	arrays[Mesh.ARRAY_VERTEX]=ground_vertices
	arrays[Mesh.ARRAY_COLOR]=contacts
	var contact_mesh:=ArrayMesh.new()
	if not ground_vertices.is_empty(): contact_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	contact_mask.mesh=contact_mesh
	source_head_position=rig.head_position
	head_cast=HEAD_CAST+Vector2(0,lift*HEIGHT_CAST)
	var axis: Vector2=rig.heading
	var normal:=Vector2(-axis.y,axis.x)
	var footprint:=PackedVector2Array()
	for i in range(32):
		var angle:=TAU*float(i)/32.0
		var plane:=axis*cos(angle)*HEAD_RADII.x+normal*sin(angle)*HEAD_RADII.y
		plane.y*=FLOOR_COMPRESSION
		footprint.append(source_head_position+head_cast+plane)
	head_mask.polygon=footprint
	head_mask.color=Color(1.0-smoothstep(0.0,4.0,lift),1,0,1)
	finish.set_shader_parameter("head_floor_center",source_head_position+head_cast)
	finish.set_shader_parameter("head_lift",lift)

func report() -> Dictionary:
	return {"enabled":visible,"pixel_size":PIXEL,"body_cast":BODY_CAST,"head_cast":head_cast,
		"ground_vertex_count":ground_vertices.size(),"head_ground_anchor":source_head_position,
		"body_uses_ground_sections":true,"head_uses_ground_anchor":true,"cpu_image_readback":false,
		"single_opacity_pass":true,"maximum_opacity":MAX_OPACITY,"cast_opacity":CAST_OPACITY,
		"mask_size":BOARD_SIZE,"authored_head_alpha_used":false,"height_cast_per_px":HEIGHT_CAST}
