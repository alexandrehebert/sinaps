extends Node2D
## Continuous strip sampled from the approved painting, with the fitted neck and head kept together.

const Pose := preload("res://presentation/arena_comparison_pose.gd")
const BodyShader := preload("res://presentation/arena_motion_body.gdshader")
const NeckShader := preload("res://presentation/arena_motion_neck.gdshader")
const EastArt := preload("res://presentation/motion/east_study_art.gd")
const MotionPath := preload("res://presentation/arena_motion_path.gd")
const RibbonMesh := preload("res://presentation/motion/ribbon_mesh.gd")
const TAIL_JOIN := EastArt.TAIL_JOIN
const BODY_WIDTH := EastArt.BODY_WIDTH
const SECTION_HEIGHT := EastArt.SECTION_HEIGHT


var motion: MotionPath
var source_anchor := Vector2(393, 30)
var head: Texture2D
var tail: Texture2D
var body: Texture2D
var body_material := ShaderMaterial.new()
var tail_material := ShaderMaterial.new()
var fitted_material := ShaderMaterial.new()
var neck_mask: Texture2D
var head_position := Vector2.ZERO
var splice := Vector2.ZERO
var sections: Array[Dictionary] = []
var meshes: Array[ArrayMesh] = []
var tail_strip := MeshInstance2D.new()
var body_strip := MeshInstance2D.new()
var fitted := Sprite2D.new()


func configure(paint: Image, anchor: Vector2, path: MotionPath) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	motion = path
	source_anchor = anchor
	var textures := EastArt.prepare(paint, anchor)
	head = textures.head
	body = textures.body
	tail = textures.tail
	neck_mask = textures.neck_mask
	body_material.shader = BodyShader
	tail_material.shader = BodyShader
	for material in [body_material, tail_material]:
		material.set_shader_parameter("section_height", SECTION_HEIGHT)
		material.set_shader_parameter("dorsal_start_row", EastArt.DORSAL_START_ROW)
	tail_material.set_shader_parameter("tail_width", float(EastArt.TAIL_TEXTURE_WIDTH))
	tail_material.set_shader_parameter("tail_blend_start", EastArt.TAIL_BLEND_START)
	tail_material.set_shader_parameter("tail_join", TAIL_JOIN)
	tail_material.set_shader_parameter("body_width", float(BODY_WIDTH))
	tail_material.set_shader_parameter("tail_piece", true)
	tail_material.set_shader_parameter("body_image", body)
	for strip in [tail_strip, body_strip]:
		strip.material = body_material
		strip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		add_child(strip)
	tail_strip.texture = tail
	tail_strip.material = tail_material
	body_strip.texture = body
	fitted.texture = head
	fitted.centered = false
	fitted.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	fitted_material.shader = NeckShader
	fitted_material.set_shader_parameter("body_image", body)
	fitted_material.set_shader_parameter("skin_mask", neck_mask)
	fitted.material = fitted_material
	add_child(fitted)
	refresh()




func refresh() -> void:
	if motion == null:
		return
	var front: Dictionary = motion.sample(motion.body_length)
	splice = front["position"]
	head_position = splice + Vector2(source_anchor.x - Pose.SPLICE_X, 0)
	fitted_material.set_shader_parameter("body_phase", (motion.body_length - TAIL_JOIN) / BODY_WIDTH)
	sections.clear()
	# The common section at the tail cut is included in both surfaces.
	var samples: Array[float] = [0.0, motion.body_length]
	for step in range(1, ceili(motion.body_length / 2.0)):
		samples.append(minf(step * 2.0, motion.body_length))
	if not samples.has(TAIL_JOIN):
		samples.append(TAIL_JOIN)
	samples.sort()
	for along in samples:
		var state: Dictionary = motion.sample(along)
		var tangent: Vector2 = state["tangent"]
		var visibility := smoothstep(0.20, 0.83, absf(tangent.y))
		var center: Vector2 = state["position"]
		var normal: Vector2 = state["normal"]
		var width: float = state["width_scale"]
		sections.append({
			"along": along, "center": center, "normal": normal, "width": width,
			"visibility": visibility, "material_distance": state["material_distance"],
		})
	meshes = [
		RibbonMesh.build(sections, 0.0, TAIL_JOIN, true, source_anchor.y, motion.body_length),
		RibbonMesh.build(sections, TAIL_JOIN, motion.body_length, false, source_anchor.y, motion.body_length),
	]
	tail_strip.mesh = meshes[0]
	body_strip.mesh = meshes[1]
	fitted.position = splice - Vector2(0, source_anchor.y)
