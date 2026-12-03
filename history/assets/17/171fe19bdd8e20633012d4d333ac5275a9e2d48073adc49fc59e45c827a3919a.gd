extends SceneTree
const Path = preload("res://presentation/charlie2d/head_led_path.gd")
const Routes = preload("res://presentation/charlie2d/perspective_routes.gd")
func _initialize():
	var checked = 0
	var boundary_checked = 0
	for route in Routes.count():
		for length in Routes.LENGTHS:
			var motion = Path.new()
			motion.configure(Routes.cells(route),float(length)*48.0,72.0,Routes.meals(route,float(length)*48.0))
			assert(motion.issues.is_empty(),str(motion.issues))
			for turn in motion.turns:
				var entry = motion.sample_rail(turn.entry_distance)
				var exit = motion.sample_rail(turn.exit_distance)
				assert(entry.position.distance_to(turn.entry)<0.0001)
				assert(exit.position.distance_to(turn.exit)<0.0001)
				assert(entry.tangent.distance_to(turn.incoming)<0.0001)
				assert(exit.tangent.distance_to(turn.outgoing)<0.0001)
				var center = (Vector2(turn.cell)+Vector2(0.5,0.5))*48.0
				assert(entry.position.distance_to(center-turn.incoming*24.0)<0.0001)
				assert(exit.position.distance_to(center+turn.outgoing*24.0)<0.0001)
				boundary_checked += 1
			for step in 97:
				motion.seek(motion.duration*float(step)/96.0)
				var head = motion.sample(motion.body_length)
				var rail = motion.sample_rail(motion.front_distance)
				assert(head.position.distance_to(rail.position)<0.0001)
				assert(abs(head.tangent.length()-1.0)<0.0001)
				for local in 17:
					var along = motion.body_length*float(local)/16.0
					var state = motion.sample(along)
					assert(state.position.distance_to(motion.sample_rail(motion.tail_distance+along).position)<0.0001)
				checked += 1
	var invalid = Path.new()
	invalid.configure([Vector2i(0,0),Vector2i(1,0),Vector2i(0,0)],48.0)
	assert(not invalid.issues.is_empty())
	assert(invalid.segments.is_empty())
	var exact = Path.new()
	exact.configure([Vector2i(0,0),Vector2i(10,0)],480.0)
	assert(exact.issues.is_empty())
	print("HEAD_LED_PATH_PASS poses=",checked," turn_boundaries=",boundary_checked)
	quit()
