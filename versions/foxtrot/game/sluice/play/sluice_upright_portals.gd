extends Node2D

const OPEN_SCALE := Vector2(1.5, 1.5)
const AMBER_FRAMES: Array[Texture2D] = [
	preload("res://game/sluice/art/portals/amber-close/closed.png"),
	preload("res://game/sluice/art/portals/amber-close/embers.png"),
	preload("res://game/sluice/art/portals/amber-close/ribbon.png"),
	preload("res://game/sluice/art/portals/amber-close/parting.png"),
	preload("res://game/sluice/art/portals/orange.png"),
]
const AMBER_HEIGHTS := [8.0, 28.0, 59.0, 82.0, 89.0]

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


func place(entrance: Vector2, exit: Vector2, floor_material: ShaderMaterial) -> void:
	blue.position = entrance
	amber.position = exit
	blue.scale = OPEN_SCALE
	amber.scale = OPEN_SCALE
	# Turn previews draw the decals directly. The playable board paints them into the floor shader.
	floor_material.set_shader_parameter(&"portal_cracks", _blue_cracks.texture)
	_blue_cracks.hide()
	_amber_cracks.hide()
	_blue_aura.position = entrance - _blue_aura.size * 0.5
	_amber_aura.position = exit - _amber_aura.size * 0.5
	(_ink.material as ShaderMaterial).set_shader_parameter("portal_rim", Vector3(entrance.x, exit.x, entrance.y))
	_blue_front = _make_front(blue)
	_amber_front = _make_front(amber)
	amber_next = amber.texture


func animate(contacts: Vector2, crossing := Vector2.ZERO) -> void:
	(blue.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.x)
	(amber.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.y)
	(_blue_front.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.x)
	(_amber_front.material as ShaderMaterial).set_shader_parameter("mouth_contact", contacts.y)
	(blue.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.x)
	(amber.material as ShaderMaterial).set_shader_parameter("crossing_progress", crossing.y)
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
	amber_blend = Vector4(weight, AMBER_HEIGHTS[lower] / height, AMBER_HEIGHTS[upper] / height,
		float(lower >= 2))
	var paint := amber.material as ShaderMaterial
	paint.set_shader_parameter("portal_orange_next", amber_next)
	paint.set_shader_parameter("portal_orange_blend", amber_blend)
	(_ink.material as ShaderMaterial).set_shader_parameter("portal_floor_ink", 1.0 - smoothstep(0.0, 0.25, aperture))
	(_amber_aura.material as ShaderMaterial).set_shader_parameter("intensity", smoothstep(0.0, 0.7, aperture))


func amber_has_depth() -> bool:
	# The last embers are on the floor and cannot occlude Charlie.
	return _amber_aperture > 0.25


func _make_front(portal: Sprite2D) -> Sprite2D:
	var front := portal.duplicate() as Sprite2D
	front.material = portal.material.duplicate()
	(front.material as ShaderMaterial).set_shader_parameter("foreground_layer", true)
	front.z_index = 1
	front.hide()
	add_child(front)
	return front
