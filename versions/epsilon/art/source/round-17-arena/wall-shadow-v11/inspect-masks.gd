extends SceneTree
func _initialize():
    call_deferred('_run')
func _run():
    var scene = load('res://presentation/arena_review_v4.tscn').instantiate()
    root.add_child(scene)
    for start in scene.finished_border_shadows:
        var shadow = scene.finished_border_shadows[start].get_image()
        var paint = scene.border_textures[start].get_image()
        print('WALL ',start)
        for y in range(48,68):
            var alpha = 0.0
            var height = 0.0
            for x in range(80,120):
                alpha += shadow.get_pixel(x+6,y+6).a/40.0
                height += paint.get_pixel(x,y).a/40.0
            print(y,' shadow ',alpha,' paint ',height)
    quit()
