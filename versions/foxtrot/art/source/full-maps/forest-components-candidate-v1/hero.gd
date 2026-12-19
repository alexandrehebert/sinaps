extends Node2D

const MASK = preload("res://aperture.gdshader")
var rest := {}
var panels: Array[Sprite2D] = []
var rings: Array[Sprite2D] = []

func _ready() -> void:
    var opening := get_node("passage") as Sprite2D
    var origin := opening.global_position + opening.offset
    for side in [["left-door","west-ring"],["right-door","east-ring"]]:
        var panel := get_node(str(side[0])) as Sprite2D
        var ring := panel.find_child(str(side[1]),true,false) as Sprite2D
        panels.append(panel)
        rings.append(ring)
        rest[panel] = panel.position
        for piece: Sprite2D in [panel,ring]:
            var material := ShaderMaterial.new()
            material.shader = MASK
            material.set_shader_parameter("opening_mask",opening.texture)
            material.set_shader_parameter("opening_size",opening.texture.get_size())
            material.set_shader_parameter("part_size",piece.texture.get_size())
            material.set_shader_parameter("relative_origin",piece.global_position+piece.offset-origin)
            piece.material = material

func set_progress(progress: float) -> void:
    var distance := roundi(64 * clampf(progress,0,1))
    for i in panels.size():
        var dx := -distance if i==0 else distance
        panels[i].position = rest[panels[i]]+Vector2(dx,0)
        for piece: Sprite2D in [panels[i],rings[i]]:
            piece.material.set_shader_parameter("travel",float(dx))
