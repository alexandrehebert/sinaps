extends Node2D
var idle: Sprite2D
var origin: Vector2
func _ready() -> void:
    idle=find_child("sleeping-seal_*",true,false) as Sprite2D
    origin=idle.position
func set_pressed(pressed: bool) -> void:
    idle.texture=preload("res://sprites/awake-seal.png") if pressed else preload("res://sprites/sleeping-seal.png")
    idle.position=origin+Vector2(0,2 if pressed else 0)
