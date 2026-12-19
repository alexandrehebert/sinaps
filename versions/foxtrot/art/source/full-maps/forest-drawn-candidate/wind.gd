extends Node2D
var material_by_role := {}
func set_wind(seconds: float, enabled: bool) -> void:
    for role in ["tip breeze","canopy breeze"]:
        if not material_by_role.has(role):
            var mat := ShaderMaterial.new()
            mat.shader=preload("res://wind.gdshader")
            mat.set_shader_parameter("amplitude",2 if role=="canopy breeze" else 3)
            material_by_role[role]=mat
        material_by_role[role].set_shader_parameter("clock",seconds*(1.25 if role=="canopy breeze" else 1.8))
    for piece in find_children("*","Sprite2D",true,false):
        var role=piece.get_meta("motion_owner","fixed")
        if material_by_role.has(role):piece.material=material_by_role[role] if enabled else null
