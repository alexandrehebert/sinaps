extends ColorRect
## All glass panels sample the same pre-HUD image from HudCopy.

const GLASS := preload("res://game/sluice/play/hud_glass.gdshader")

var _glass := ShaderMaterial.new()


func _init() -> void:
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.shader = GLASS
	material = _glass


func fit(bounds: Rect2, radius: float, stick := false, idle := false) -> void:
	position = bounds.position
	size = bounds.size
	_glass.set_shader_parameter(&"extent", size * 0.5)
	_glass.set_shader_parameter(&"radius", radius)
	_glass.set_shader_parameter(&"stick", stick)
	_glass.set_shader_parameter(&"idle", idle)


func move_grip(offset: Vector2) -> void:
	_glass.set_shader_parameter(&"grip", offset)
