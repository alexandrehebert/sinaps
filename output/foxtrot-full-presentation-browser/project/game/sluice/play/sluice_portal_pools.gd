extends Node2D
## Animates the painted floor openings on the game clock.

const REVERSAL_SECONDS := 0.28
const RELEASE_SECONDS := 0.095
const Biome := preload("res://game/sluice/play/sluice_biome.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const OPEN_SECONDS := VortexDeformation.OPEN_SECONDS
const SEAL_SECONDS := VortexDeformation.SEAL_SECONDS
const CORE_COLORS := {
	Biome.VortexArt.GALAXY: [Color(0.24, 0.42, 0.56), Color(0.24, 0.42, 0.56)],
	Biome.VortexArt.SNOW: [Color("#1673ed"), Color("#da3452")],
	Biome.VortexArt.SAND: [Color("#455f65"), Color("#8e402d")],
	Biome.VortexArt.VOLCANIC: [Color("#25a8f0"), Color("#ed481d")],
}

@onready var blue: Sprite2D = $Blue
@onready var amber: Sprite2D = $Amber
@onready var _blue_rim: Sprite2D = $BlueRim
@onready var _amber_rim: Sprite2D = $AmberRim

var _flow_phase := Vector2.ZERO
var _outflow_blend := 0.0
var _expansion := Vector2.ZERO
var _warp: ShaderMaterial
var _floor_warp: ShaderMaterial
var _split_amber_warp := false
var _painted_floor: ShaderMaterial


func has_painted_surface() -> bool:
	return _painted_floor != null


func _ready() -> void:
	animate(0.0)


func use_art(art: Biome.VortexArt) -> void:
	var palette: Array = CORE_COLORS[art]
	blue.material.set_shader_parameter(&"vortex_art", art)
	blue.material.set_shader_parameter(&"core_color", palette[0])
	amber.material.set_shader_parameter(&"vortex_art", art)
	amber.material.set_shader_parameter(&"core_color", palette[1])


func use_rim(texture: Texture2D) -> void:
	_blue_rim.position = blue.position
	_amber_rim.position = amber.position
	_blue_rim.texture = texture
	_amber_rim.texture = texture


func use_surface(texture: Texture2D, floor_material: ShaderMaterial, black_hole: bool,
		split_amber_warp: bool) -> void:
	_painted_floor = floor_material if texture != null else null
	_split_amber_warp = split_amber_warp
	floor_material.set_shader_parameter(&"has_vortex_surface", texture != null)
	floor_material.set_shader_parameter(&"vortex_surface", texture)
	floor_material.set_shader_parameter(&"vortex_black_hole", black_hole)
	if _warp != null:
		_warp.set_shader_parameter(&"has_painted_vortices", texture != null)
		_warp.set_shader_parameter(&"vortex_black_hole", black_hole)
		_warp.set_shader_parameter(&"split_amber_warp", split_amber_warp)
		_floor_warp.set_shader_parameter(&"vortex_black_hole", black_hole)
		_floor_warp.set_shader_parameter(&"split_amber_warp", split_amber_warp)
		_floor_warp.set_shader_parameter(&"vortex_exit_aperture", amber.material.get_shader_parameter(&"aperture"))
		_update_warp_flow()
	blue.visible = texture == null
	amber.visible = texture == null
	if _painted_floor != null:
		_painted_floor.set_shader_parameter(&"vortex_surface_centers",
			Vector4(blue.position.x, blue.position.y, amber.position.x, amber.position.y))
		_painted_floor.set_shader_parameter(&"vortex_surface_phase", _flow_phase)
		_painted_floor.set_shader_parameter(&"vortex_entry_aperture",
			blue.material.get_shader_parameter(&"aperture"))
		_painted_floor.set_shader_parameter(&"vortex_surface_aperture",
			amber.material.get_shader_parameter(&"aperture"))


func bind_warp(warp_material: ShaderMaterial, floor_warp_material: ShaderMaterial, cell_size: float) -> void:
	_warp = warp_material
	_floor_warp = floor_warp_material
	var blue_tiles := blue.position / cell_size
	var amber_tiles := amber.position / cell_size
	for material: ShaderMaterial in [_warp, _floor_warp]:
		material.set_shader_parameter(&"cell_size", cell_size)
		material.set_shader_parameter(&"vortex_centers", Vector4(blue_tiles.x, blue_tiles.y, amber_tiles.x, amber_tiles.y))
	animate(0.0)


func set_exit_aperture(aperture: float) -> void:
	amber.material.set_shader_parameter(&"aperture", aperture)
	if _painted_floor != null:
		_painted_floor.set_shader_parameter(&"vortex_surface_aperture", aperture)
	if _warp != null:
		_warp.set_shader_parameter(&"vortex_exit_aperture", aperture)
		if _split_amber_warp:
			_floor_warp.set_shader_parameter(&"vortex_exit_aperture", aperture)


func set_entry_aperture(aperture: float) -> void:
	blue.material.set_shader_parameter(&"aperture", aperture)
	if _painted_floor != null:
		_painted_floor.set_shader_parameter(&"vortex_entry_aperture", aperture)
	if _warp != null:
		_warp.set_shader_parameter(&"vortex_entry_aperture", aperture)


func reset_flow() -> void:
	_flow_phase = Vector2.ZERO
	_outflow_blend = 0.0
	_expansion = Vector2.ZERO
	animate(0.0)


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
	var target := contacts.max(approach)
	# Preserve the widening already on screen while a canceled approach falls away.
	_expansion = target.max(target + (_expansion - target) * exp(-delta / RELEASE_SECONDS))
	_set_current(blue.material, _flow_phase.x, contacts.x, _expansion.x)
	_set_current(amber.material, _flow_phase.y, contacts.y, _expansion.y)
	if _painted_floor != null:
		_painted_floor.set_shader_parameter(&"vortex_surface_phase", _flow_phase)
	if _warp != null:
		_update_warp_flow()


func _update_warp_flow() -> void:
	var direction := cos(PI * _outflow_blend)
	var spin := Vector2(direction, -direction)
	var strength := Vector2(0.30, 0.30) + 0.70 * _expansion
	_set_warp_flow(_warp, spin, strength)
	if _split_amber_warp:
		_set_warp_flow(_floor_warp, spin, strength)


func _set_warp_flow(material: ShaderMaterial, spin: Vector2, strength: Vector2) -> void:
	material.set_shader_parameter(&"vortex_phase", _flow_phase)
	material.set_shader_parameter(&"vortex_direction", spin)
	material.set_shader_parameter(&"vortex_strength", strength)


func _set_current(material: ShaderMaterial, phase: float, contact: float, expansion: float) -> void:
	material.set_shader_parameter(&"flow_phase", phase)
	material.set_shader_parameter(&"contact", contact)
	material.set_shader_parameter(&"core_expansion", expansion)
