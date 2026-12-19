extends Node2D
var fern:Node2D
var rest:Vector2
var copy:Node2D
var step:=0
func _ready()->void:
    fern=find_child("Fern",true,false)
    rest=fern.position
    copy=fern.duplicate() as Node2D
    copy.name="SecondFern"
    fern.get_parent().add_child(copy)
    copy.position=rest+Vector2(164,70)
    copy.hide()
func _unhandled_key_input(event:InputEvent)->void:
    if event is not InputEventKey or not event.pressed or event.echo:return
    if event.keycode==KEY_SPACE:
        step=(step+1)%4
        fern.visible=step in [0,2]
        copy.visible=step in [1,2]
    if event.keycode==KEY_R:
        var root:=find_child("FrontFork",true,false) as Node2D
        root.visible=not root.visible
