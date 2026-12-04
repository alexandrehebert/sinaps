extends Node2D
## Animates the painted floor openings on the game clock.

@onready var blue: Sprite2D = $Blue
@onready var amber: Sprite2D = $Amber

var _time := 0.0
var _flow_phase := Vector2.ZERO
var _floor: ShaderMaterial
var _amber_aperture := 1.0


func _ready() -> void:
	animate(0.0)


func bind_floor(floor_material: ShaderMaterial, cell_size: float) -> void:
	_floor = floor_material
	_floor.set_shader_parameter(&"floor_vortices", true)
	var blue_tiles := blue.position / cell_size
	var amber_tiles := amber.position / cell_size
	_floor.set_shader_parameter(&"vortex_centers", Vector4(blue_tiles.x, blue_tiles.y, amber_tiles.x, amber_tiles.y))
	animate(0.0)


func animate(delta: float, contacts := Vector2.ZERO, approach := Vector2.ZERO) -> void:
	_time = fposmod(_time + delta * 1.9, TAU)
	_flow_phase += (Vector2(1.6, 1.9) + contacts * 4.4) * delta
	_flow_phase = Vector2(fposmod(_flow_phase.x, TAU), fposmod(_flow_phase.y, TAU))
	var expansion := contacts.max(approach)
	_set_current(blue.material, _flow_phase.x, contacts.x, expansion.x)
	_set_current(amber.material, _flow_phase.y, contacts.y, expansion.y)
	if _floor != null:
		_floor.set_shader_parameter(&"vortex_phase", _flow_phase)
		_floor.set_shader_parameter(&"vortex_strength", Vector2(
			0.30 + 0.70 * expansion.x, (0.30 + 0.70 * expansion.y) * _amber_aperture))


func set_amber_aperture(aperture: float) -> void:
	_amber_aperture = aperture
	(amber.material as ShaderMaterial).set_shader_parameter(&"aperture", aperture)


func _set_current(material: ShaderMaterial, phase: float, contact: float, expansion: float) -> void:
	material.set_shader_parameter(&"pool_time", _time)
	material.set_shader_parameter(&"flow_phase", phase)
	material.set_shader_parameter(&"contact", contact)
	material.set_shader_parameter(&"core_expansion", expansion)
