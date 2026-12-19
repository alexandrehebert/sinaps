extends Node2D
@export var shutter: Shader
var previous:float=-1.0
var panels: Array[ShaderMaterial]=[]
var widths: Array[float]=[]
func _ready() -> void:
    for key in ["west-door","east-door"]:
        var fixture:Node2D=$Gate.find_child(key+"-*",false,false)
        var panel:Sprite2D=fixture.get_node("Art")
        var recess:=panel.duplicate() as Sprite2D
        recess.name="Recess"
        recess.modulate=Color("#472426")
        fixture.add_child(recess)
        fixture.move_child(recess,0)
        var slide:=ShaderMaterial.new()
        slide.shader=shutter
        panel.material=slide
        panels.append(slide)
        widths.append(panel.texture.get_width()*(-1.0 if key=="west-door" else 1.0))
func open_gate(progress:float)->void:
    if previous==progress:return
    previous=progress
    for i in panels.size():
        panels[i].set_shader_parameter("offset_px",roundf(clampf(progress,0,1)*widths[i]))
