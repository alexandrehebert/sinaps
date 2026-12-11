extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	for level in ["first_bites","portal_crossing","first_bites","portal_crossing"]:
		var game = load("res://game/sluice/play/sluice_"+level+".tscn").instantiate()
		root.add_child(game)
		var forest = preload("res://review/forest.gd").new()
		forest.install(game,level)
		assert(game._low_power and forest._reduced)
		for i in 120:
			game.step(0.1)
			assert(forest._floor.get_shader_parameter("autumn_clock") < 0.0)
			for material in forest._breezes.values():
				assert(material.get_shader_parameter("seconds") < 0.0)
			for index in range(2,6):
				assert(not forest._leaves[index].visible)
		game._restart()
		assert(forest._elapsed == 0.0)
		game.free()
		assert(not is_instance_valid(forest))
	print("PASS: low power and repeat teardown")
	quit()
