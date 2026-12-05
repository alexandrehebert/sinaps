extends Node2D
## Animates the painted floor openings on the game clock.

const REVERSAL_SECONDS := 0.28
const Biome := preload("res://game/sluice/play/sluice_biome.gd")
const CORE_COLORS := {
	Biome.VortexArt.SNOW: [Color("#1673ed"), Color("#da3452")],
	Biome.VortexArt.SAND: [Color("#455f65"), Color("#8e402d")],
	Biome.VortexArt.VOLCANIC: [Color("#25a8f0"), Color("#ed481d")],
}

@onready var blue: Sprite2D = $Blue
@onready var amber: Sprite2D = $Amber

var _flow_phase := Vector2.ZERO
var _outflow_blend := 0.0
var _floor: ShaderMaterial


func _ready() -> void:
	animate(0.0)


func use_art(art: Biome.VortexArt) -> void:
	var palette: Array = CORE_COLORS[art]
	blue.material.set_shader_parameter(&"vortex_art", art)
	blue.material.set_shader_parameter(&"core_color", palette[0])
	amber.material.set_shader_parameter(&"vortex_art", art)
	amber.material.set_shader_parameter(&"core_color", palette[1])


func bind_floor(floor_material: ShaderMaterial, cell_size: float) -> void:
	_floor = floor_material
	_floor.set_shader_parameter(&"floor_vortices", true)
	var blue_tiles := blue.position / cell_size
	var amber_tiles := amber.position / cell_size
	_floor.set_shader_parameter(&"vortex_centers", Vector4(blue_tiles.x, blue_tiles.y, amber_tiles.x, amber_tiles.y))
	animate(0.0)


func set_exit_aperture(aperture: float) -> void:
	amber.material.set_shader_parameter(&"aperture", aperture)
	if _floor != null:
		_floor.set_shader_parameter(&"vortex_exit_aperture", aperture)


func animate(delta: float, contacts := Vector2.ZERO, approach := Vector2.ZERO,
		outflow_is_blue := false) -> void:
	var previous_blend := _outflow_blend
	_outflow_blend = move_toward(_outflow_blend, float(outflow_is_blue), delta / REVERSAL_SECONDS)
	var direction := cos(PI * _outflow_blend)
	var spin_time := direction * delta
	var blend_change := _outflow_blend - previous_blend
	if not is_zero_approx(blend_change):
		# Integrate the eased speed so large steps retain the same phase through a reversal.
		var reversal_time := absf(blend_change) * REVERSAL_SECONDS
		var speed_integral := (sin(PI * _outflow_blend) - sin(PI * previous_blend)) / PI
		var reversed_spin := speed_integral * signf(blend_change) * REVERSAL_SECONDS
		spin_time = reversed_spin + direction * maxf(0.0, delta - reversal_time)
	_flow_phase += Vector2(1.6 + contacts.x * 4.4, -1.9 - contacts.y * 4.4) * spin_time
	_flow_phase = Vector2(fposmod(_flow_phase.x, TAU), fposmod(_flow_phase.y, TAU))
	var expansion := contacts.max(approach)
	_set_current(blue.material, _flow_phase.x, contacts.x, expansion.x)
	_set_current(amber.material, _flow_phase.y, contacts.y, expansion.y)
	if _floor != null:
		_floor.set_shader_parameter(&"vortex_phase", _flow_phase)
		_floor.set_shader_parameter(&"vortex_direction", Vector2(direction, -direction))
		_floor.set_shader_parameter(&"vortex_strength", Vector2(0.30, 0.30) + 0.70 * expansion)


func _set_current(material: ShaderMaterial, phase: float, contact: float, expansion: float) -> void:
	material.set_shader_parameter(&"flow_phase", phase)
	material.set_shader_parameter(&"contact", contact)
	material.set_shader_parameter(&"core_expansion", expansion)
