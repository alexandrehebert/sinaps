extends SceneTree
## Use with native --write-movie and --fixed-fps 30, not --headless.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(720, 1080)
	root.content_scale_size = Vector2i(720, 1080)
	var scene: Node = load("res://presentation/coordination_scene.tscn").instantiate()
	root.add_child(scene)
	scene.set_clean_capture()
