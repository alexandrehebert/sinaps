extends "res://wind.gd"

var lab: Node2D
var moving_tree: Node2D
var second_position := false
var gate_open := false
var map_nodes: Array[CanvasItem] = []

func add_specimen(scene: PackedScene, parent: Node2D, at: Vector2) -> Node2D:
    var part := scene.instantiate() as Node2D
    parent.add_child(part)
    part.position=at
    return part

func _ready() -> void:
    for node in get_children():
        if node is CanvasItem: map_nodes.append(node)
    lab=Node2D.new()
    lab.name="RelocationStudy"
    add_child(lab)
    add_specimen(preload("res://prefabs/woodland-floor.tscn"),lab,Vector2.ZERO)
    moving_tree=add_specimen(preload("res://prefabs/brook-grove.tscn"),lab,Vector2(350,590))
    add_specimen(preload("res://prefabs/ravine-ledge.tscn"),lab,Vector2(705,490))
    add_specimen(preload("res://prefabs/sanctuary-seat.tscn"),lab,Vector2(720,700))
    var hint:=Label.new()
    hint.text="RELOCATION STUDY     F3   Move grove      F4   Lift / plant      F2   First Bites"
    hint.position=Vector2(32,28)
    lab.add_child(hint)
    lab.hide()

func _unhandled_key_input(event: InputEvent) -> void:
    if not (event is InputEventKey and event.pressed and not event.echo):return
    match event.keycode:
        KEY_F2:
            lab.visible=not lab.visible
            for item in map_nodes:item.visible=not lab.visible
        KEY_F3:
            if not lab.visible:return
            second_position=not second_position
            moving_tree.position=Vector2(1050,600) if second_position else Vector2(350,590)
        KEY_F4:
            if lab.visible:moving_tree.visible=not moving_tree.visible
        KEY_G:
            if lab.visible:return
            gate_open=not gate_open
            var gate=find_child("maple-door_*",true,false)
            gate.set_open_fraction(1.0 if gate_open else 0.0)
