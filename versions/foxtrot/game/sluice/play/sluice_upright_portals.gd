extends Node2D

const BLUE_FRAME := preload("res://game/sluice/art/portals/native/blue.png")
const FLOOR_CRACKS := preload("res://game/sluice/art/portals/native/floor-cracks-v2.png")
const AMBER_FRAMES: Array[Texture2D] = [
	preload("res://game/sluice/art/portals/native/amber-close/closed.png"),
	preload("res://game/sluice/art/portals/native/amber-close/embers.png"),
	preload("res://game/sluice/art/portals/native/amber-close/ribbon.png"),
	preload("res://game/sluice/art/portals/native/amber-close/parting.png"),
	preload("res://game/sluice/art/portals/native/orange.png"),
]
const AMBER_HEIGHTS := [12.0, 42.0, 88.0, 122.0, 132.0]

@onready var blue: Sprite2D = $Ink/Blue
@onready var amber: Sprite2D = $Ink/Orange
@onready var _ink: CanvasGroup = $Ink
@onready var _blue_cracks: Sprite2D = $BlueCracks
@onready var _amber_cracks: Sprite2D = $OrangeCracks
@onready var _blue_aura: ColorRect = $BlueAura
@onready var _amber_aura: ColorRect = $OrangeAura
var _blue_front: Sprite2D
var _amber_front: Sprite2D
var amber_next: Texture2D
var amber_blend := Vector4(0.0, 1.0, 1.0, 1.0)
var _amber_aperture := 1.0


func _ready() -> void:
	blue.texture = BLUE_FRAME
	amber.texture = AMBER_FRAMES.back()
	_blue_cracks.texture = FLOOR_CRACKS
	_amber_cracks.texture = FLOOR_CRACKS


func place(entrance: Vector2, exit: Vector2) -> void:
	blue.position = entrance
	amber.position = exit
	# Turn previews draw the decals directly. The playable board paints them into the floor shader.
	_blue_cracks.hide()
	_amber_cracks.hide()
	_blue_aura.position = entrance - _blue_aura.size * 0.5
	_amber_aura.position = exit - _amber_aura.size * 0.5
	(_ink.material as ShaderMaterial).set_shader_parameter("portal_rim", Vector3(entrance.x, exit.x, entrance.y))
	_blue_front = _make_front(blue)
	_amber_front = _make_front(amber)
	amber_next = amber.texture


func animate(contacts: Vector2, crossing := Vector2.ZERO, reflection_progress := Vector2.ZERO) -> void:
	(blue.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.x)
	(amber.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.y)
	(_blue_front.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.x)
	(_amber_front.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.y)
	(blue.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.x)
	(blue.material as ShaderMaterial).set_shader_parameter("reflection_progress", reflection_progress.x)
	(amber.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.y)
	(amber.material as ShaderMaterial).set_shader_parameter("reflection_progress", reflection_progress.y)
	(_blue_front.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.x)
	(_amber_front.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.y)
	_blue_front.visible = contacts.x > 0.0
	_amber_front.visible = contacts.y > 0.0 and is_equal_approx(_amber_aperture, 1.0)
	(_ink.material as ShaderMaterial).set_shader_parameter("portal_rim_contacts", contacts)


func set_amber_aperture(aperture: float) -> void:
	_amber_aperture = aperture
	var position_in_frames := aperture * (AMBER_FRAMES.size() - 1)
	var lower := floori(position_in_frames)
	var upper := mini(lower + 1, AMBER_FRAMES.size() - 1)
	var weight := position_in_frames - lower
	var height := lerpf(AMBER_HEIGHTS[lower], AMBER_HEIGHTS[upper], weight)
	amber.texture = AMBER_FRAMES[lower]
	amber_next = AMBER_FRAMES[upper]
	amber.visible = aperture > 0.0
	var floor_weight := 1.0 - smoothstep(0.0, 0.25, aperture)
	amber.position = _amber_aura.get_rect().get_center() + Vector2.DOWN * 15.0 * floor_weight
	amber_blend = Vector4(weight, AMBER_HEIGHTS[lower] / height, AMBER_HEIGHTS[upper] / height,
		float(lower >= 2))
	var paint := amber.material as ShaderMaterial
	paint.set_shader_parameter("floor_ember", lower == 0)
	paint.set_shader_parameter("portal_orange_next", amber_next)
	paint.set_shader_parameter("portal_orange_blend", amber_blend)
	(_ink.material as ShaderMaterial).set_shader_parameter("portal_floor_ink", floor_weight)
	(_amber_aura.material as ShaderMaterial).set_shader_parameter("intensity", smoothstep(0.0, 0.7, aperture))
	(_amber_aura.material as ShaderMaterial).set_shader_parameter("ember_weight", floor_weight)


func amber_has_depth() -> bool:
	# The last embers are on the floor and cannot occlude Charlie.
	return _amber_aperture > 0.25


func set_forage_cover(sprite: Sprite2D, bounds: Rect2, sampling: Transform2D) -> void:
	var region := sprite.region_rect
	for front in [_blue_front, _amber_front]:
		var material := front.material as ShaderMaterial
		material.set_shader_parameter("forage_shape", sprite.texture)
		material.set_shader_parameter("forage_region", Vector4(region.position.x, region.position.y,
			region.size.x, region.size.y))
		material.set_shader_parameter("forage_bounds", Vector4(bounds.position.x, bounds.position.y,
			bounds.size.x, bounds.size.y))
		material.set_shader_parameter("forage_uv_basis",
			Vector4(sampling.x.x, sampling.x.y, sampling.y.x, sampling.y.y))
		material.set_shader_parameter("forage_uv_origin", sampling.origin)


func _make_front(portal: Sprite2D) -> Sprite2D:
	var front := portal.duplicate() as Sprite2D
	front.material = portal.material.duplicate()
	var material := front.material as ShaderMaterial
	material.set_shader_parameter("foreground_layer", true)
	material.set_shader_parameter("foreground_transform", Vector4(portal.position.x, portal.position.y,
		portal.scale.x, portal.scale.y))
	front.z_index = 1
	front.hide()
	add_child(front)
	return front
