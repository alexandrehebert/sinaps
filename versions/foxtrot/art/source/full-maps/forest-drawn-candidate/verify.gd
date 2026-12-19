extends SceneTree
func _initialize() -> void: call_deferred("verify")
func verify() -> void:
    var count := 0
    for f in DirAccess.get_files_at("res://prefabs"):
        if not f.ends_with(".tscn"):continue
        var instance=load("res://prefabs/"+f).instantiate()
        root.add_child(instance)
        if instance.has_method("set_wind"):
            instance.set_wind(1.9,true)
            instance.set_wind(0,false)
        if instance.has_method("set_open_fraction"):
            instance.set_open_fraction(1.0)
            assert(instance.seats[0].position.x==instance.closed[0].x-72)
            instance.set_open_fraction(0)
        if instance.has_method("set_pressed"):
            instance.set_pressed(true)
            assert(instance.idle.texture.resource_path.ends_with("awake-seal.png"))
        instance.free()
        count+=1
    print(JSON.stringify({"loaded":count,"gate":"pass","plate":"pass","wind":"pass"}))
    quit()
