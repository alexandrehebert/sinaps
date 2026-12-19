extends SceneTree
var problems: Array[String] = []
var scenes := 0
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    for folder in ["assemblies","prefabs"]:
        for file in DirAccess.get_files_at("res://"+folder):
            if not file.ends_with(".tscn"):continue
            var path: String = "res://"+folder+"/"+file
            var packed = load(path)
            if not packed:
                problems.append(path)
                continue
            var scene:Node = packed.instantiate()
            root.add_child(scene)
            if file=="threefold-gate.tscn":
                var cells := [Vector2i(3,3),Vector2i(11,4),Vector2i(7,8)]
                for i in cells.size():
                    var trigger := scene.get_node("plate-%d/trigger" % (i+1)) as Marker2D
                    if trigger.global_position != Vector2(cells[i]*62+Vector2i(31,31)):
                        problems.append("Plate trigger misregistered")
            if scene.has_method("set_progress"):
                for progress in [0.0,0.5,1.0]:
                    scene.set_progress(progress)
                    var visible_states := 0
                    for child in scene.get_children():
                        if child.has_meta("state") and child.visible:visible_states+=1
                    if file=="hero-maple.tscn":
                        if scene.get_node("left-door").position.x!=scene.rest[scene.get_node("left-door")].x-roundi(progress*64):
                            problems.append("Maple door drift")
                    elif visible_states!=1:problems.append(file+" state "+str(progress))
            if scene.has_method("set_breeze"):
                scene.set_breeze(0.7,true)
                for sprite in scene.find_children("*","Sprite2D",true,false):
                    if sprite.material!=scene.material_cache:continue
                    if sprite.get_meta("motion_owner","") not in ["plant tips","wind optional"]:
                        problems.append(file+" wind on fixed surface")
                scene.set_breeze(0,false)
            scene.free()
            scenes+=1
    print(JSON.stringify({"loaded":scenes,"errors":problems}))
    quit(0 if problems.is_empty() else 1)
