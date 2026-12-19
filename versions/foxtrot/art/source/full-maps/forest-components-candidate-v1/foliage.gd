extends Node2D
## Optional preview wind. An explicit clock lets a host coordinate distant plants.
const WIND = preload("res://wind.gdshader")
var material_cache: ShaderMaterial
var tips: Array[Node] = []
func set_breeze(seconds: float, enabled: bool) -> void:
    if material_cache == null:
        material_cache = ShaderMaterial.new()
        material_cache.shader = WIND
        for sprite in find_children("*","Sprite2D",true,false):
            if sprite.get_meta("motion_owner","") in ["plant tips","wind optional"]:
                tips.append(sprite)
    material_cache.set_shader_parameter("wind_time",seconds)
    for sprite in tips:
        sprite.material = material_cache if enabled else null
