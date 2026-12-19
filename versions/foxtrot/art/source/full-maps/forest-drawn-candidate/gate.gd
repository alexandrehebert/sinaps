extends Node2D
var seats: Array[Node2D] = []
var closed: Array[Vector2] = []

func _ready() -> void:
    var recess: Sprite2D = find_child("door-recess_*",true,false)
    for label in ["WestHinge_*","EastHinge_*"]:
        var seat: Node2D = find_child(label,true,false)
        seats.append(seat)
        closed.append(seat.position)
        for piece: Sprite2D in seat.get_children():
            var cut := ShaderMaterial.new()
            cut.shader = preload("res://aperture.gdshader")
            cut.set_shader_parameter("aperture",recess.texture)
            cut.set_shader_parameter("aperture_size",recess.texture.get_size())
            cut.set_shader_parameter("piece_size",piece.texture.get_size())
            cut.set_shader_parameter("local_origin",to_local(piece.to_global(piece.offset))-to_local(recess.to_global(recess.offset)))
            piece.material = cut

func set_open_fraction(fraction: float) -> void:
    for i in seats.size():
        var dx := roundi(clampf(fraction,0,1)*72) * (-1 if i==0 else 1)
        seats[i].position=closed[i]+Vector2(dx,0)
        for piece: Sprite2D in seats[i].get_children():
            piece.material.set_shader_parameter("displacement",float(dx))
