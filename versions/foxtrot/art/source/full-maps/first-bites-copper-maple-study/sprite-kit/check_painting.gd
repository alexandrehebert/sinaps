extends SceneTree

const Map := preload("res://debug/sluice/autumn/maple/first_bites.tscn")
const PREFIX := "res://debug/sluice/autumn/maple/painting/"

func _initialize() -> void:
    check_map.call_deferred()

func check_map() -> void:
    var map := Map.instantiate()
    root.add_child(map)
    var data = JSON.parse_string(FileAccess.get_file_as_string(PREFIX + "source_rects.json"))
    var scale_factor := float(data.scale)
    for sprite: Sprite2D in map.find_children("*", "Sprite2D", true, false):
        var name_key := sprite.texture.resource_path.get_file().get_basename()
        var rect: Array = data.pieces[name_key]
        var expected := (Vector2(rect[0], rect[1]) - Vector2(data.board_origin[0], data.board_origin[1])) * scale_factor
        if not sprite.texture.resource_path.begins_with(PREFIX) or sprite.global_position.distance_to(expected) > 0.001 or not sprite.scale.is_equal_approx(Vector2.ONE * scale_factor):
            push_error("Misregistered painted sprite " + str(sprite.get_path()))
            quit(1)
            return
    var gate = map.gate
    gate.set_opening(1.0)
    if gate.left.position.x >= gate.left_rest.x or gate.right.position.x <= gate.right_rest.x:
        push_error("Painted door failed to open")
        quit(1)
        return
    print("PASS: every painted scenery sprite uses its source position and scale, and both door panels open.")
    quit()
