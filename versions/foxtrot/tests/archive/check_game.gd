extends SceneTree

const FPS := 60.0
const BOARD := Rect2i(0, 0, 12, 9)
var game: Node
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var scene_path: String = "res://archive/moonwell/moonwell_painted.tscn" if "--painted" in OS.get_cmdline_user_args() \
		else "res://archive/moonwell/moonwell_original.tscn"
	var scene := load(scene_path) as PackedScene
	if scene == null or not scene.can_instantiate():
		printerr("Could not load the Foxtrot gameplay scene.")
		quit(1)
		return
	game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	var first_pose: Dictionary = game.snake_renderer.pose_report()
	if first_pose.get("mouth_position", Vector2.ZERO) == Vector2.ZERO:
		printerr("Foxtrot's raised painted pose could not render. Import the project assets before running this check.")
		quit(1)
		return
	var starting_length: int = game.body.size()
	var pose_diversity := {}
	var last_head: Vector2 = game.visual_head
	var last_score := 0
	var last_fruit: Vector2i = game.fruit
	var bite_contacts := 0
	var greatest_mouth_error := 0.0
	for frame in range(720):
		game.step(1.0 / FPS)
		check(not game.lost and game.demo, "Replay stays in bounds at frame %d" % frame)
		check(game.score >= last_score and game.body.size() == starting_length + game.score,
			"Only accepted fruit grows the logical body at frame %d" % frame)
		check((game.visual_head as Vector2).distance_to(last_head) < 2.6,
			"Head stays spatially continuous at frame %d" % frame)
		var occupied := {}
		for cell: Vector2i in game.body:
			occupied[cell] = true
			check(BOARD.has_point(cell), "Body stays in bounds at frame %d" % frame)
		check(occupied.size() == game.body.size(), "Body occupancy is unique at frame %d" % frame)
		check(game.fruit == Vector2i(-1, -1) or not occupied.has(game.fruit),
			"Fruit remains off the occupied cells at frame %d" % frame)
		if game.score > last_score:
			var cleared_target := Vector2(108, 54) + Vector2(last_fruit) * 24.0
			check(game.bite_amount >= 0.99 and game.bite_target == cleared_target,
				"Every meal reaches the bite pose at the cleared fruit at frame %d" % frame)
			var rendered_pose: Dictionary = game.snake_renderer.pose_report()
			var mouth: Vector2 = rendered_pose["mouth_position"]
			var fruit_center := cleared_target - Vector2(0.0, 2.0)
			var mouth_error := mouth.distance_to(fruit_center)
			greatest_mouth_error = maxf(greatest_mouth_error, mouth_error)
			check(mouth_error <= 4.0, "Painted muzzle reaches fruit at frame %d (error %.2f px)" % [frame, mouth_error])
			bite_contacts += 1
		var angle := (game.visual_heading as Vector2).angle()
		pose_diversity[posmod(roundi(angle / (TAU / 8.0)), 8)] = true
		last_head = game.visual_head
		last_score = game.score
		last_fruit = game.fruit
	check(pose_diversity.size() == 8, "All eight heading sectors reached in replay")
	check(last_score >= 6, "Several replay meals accepted")

	await press(KEY_SPACE)
	check(game.paused, "Space pauses through normal input dispatch")
	var paused_pose: Vector2 = game.visual_head
	game.step(0.5)
	check(game.visual_head == paused_pose, "Paused pose is exact after a half-second step")
	await press(KEY_B)
	check(not game.dressed and game.visual_head == paused_pose, "B toggles only the garment while paused")
	await press(KEY_R)
	check(not game.demo and not game.paused and game.score == 0, "R starts a playable round")
	game.step(0.85)
	check(game.score == 1 and game.body.size() == starting_length + 1, "Player round reaches and collects the first fruit")
	await press(KEY_UP)
	game.step(0.60)
	check(game.body[0].y < 6 and not game.lost, "Arrow input turns during play")
	game.step(3.0)
	check(game.lost, "Playable round detects the boundary")
	await press(KEY_T)
	check(game.demo and not game.lost and game.score == 0, "T restores the demo")
	await press(KEY_W)
	game.step(0.30)
	check(not game.demo and game.body[0].y < 6, "W steers out of replay into play")
	await press(KEY_R)
	await press(KEY_UP)
	game.step(0.28)
	await press(KEY_LEFT)
	game.step(0.28)
	await press(KEY_DOWN)
	game.step(0.56)
	check(game.lost, "A turn into an occupied cell triggers self-collision")
	check_bite_timing()
	if failures.is_empty():
		print("PASS: 720 replay poses, ", pose_diversity.size(), " heading sectors, ", last_score,
			" replay meals, ", bite_contacts, " aligned bite contacts, normal keyboard input, pause, cloth, growth, wall and self-collision.")
		print("PASS: greatest painted-muzzle contact error %.2f native px." % greatest_mouth_error)
		print("PASS: raised approach, plunged contact, pause, recoil, turn bite, adjacent fruit and partition-independent timing.")
	else:
		for failure in failures:
			printerr("FAIL: ", failure)
	quit(0 if failures.is_empty() else 1)


func check_bite_timing() -> void:
	var first_target := Vector2(276, 198)
	game.restart(true)
	game.step(0.64)
	check(game.bite_amount == 0.0, "Rest of approach keeps Charlie raised")
	var raised_lift: float = game.snake_renderer.pose_report()["lift"]
	game.step(0.15)
	var plunge: float = game.bite_amount
	check(plunge > 0.6 and plunge < 1.0 and game.bite_target == first_target and game.score == 0,
		"Charlie visibly plunges before the fruit is removed")
	game.toggle_pause()
	game.step(0.75)
	check(is_equal_approx(game.bite_amount, plunge) and game.bite_target == first_target and game.score == 0,
		"Pause freezes an in-progress plunge")
	game.toggle_pause()
	game.step(0.04)
	check(game.bite_amount >= 0.99 and game.fruit == Vector2i(7, 6) and game.score == 0,
		"Fruit stays in place through the lowest pre-contact pose")
	game.step(0.01)
	check(game.score == 1 and game.bite_amount >= 0.99 and game.bite_target == first_target,
		"Fruit consumption is authoritative at cell entry")
	var plunged_lift: float = game.snake_renderer.pose_report()["lift"]
	var minimum_drop := 4.8 if game.snake_renderer.original_pixel_art else 8.0
	check(raised_lift - plunged_lift >= minimum_drop, "Rendered neck descends visibly from rest to contact")
	game.step(0.11)
	var recoil: float = game.bite_amount
	check(recoil > 0.0 and recoil < 1.0 and game.bite_target == first_target,
		"Charlie recoils smoothly after contact")
	game.restart(true)
	game.step(0.95)
	check(is_equal_approx(game.bite_amount, recoil) and game.bite_target == first_target and game.score == 1,
		"Recoil is identical when driven by one large time step")
	game.step(0.11)
	check(is_zero_approx(game.bite_amount) and game.bite_target == Vector2.ZERO,
		"Head returns fully to rest after the bite")

	game.restart(false, Vector2i.UP)
	game.fruit = Vector2i(4, 5)
	game.step(0.27)
	check(game.bite_target == Vector2(204, 174) and game.bite_amount >= 0.99 and game.visual_heading.y < -0.95,
		"An immediate turn aims at its actual fruit before contact")
	game.step(0.01)
	check(game.score == 1, "A turn plunge accepts its fruit")

	game.restart(false)
	game.step(0.84)
	game.fruit = Vector2i(8, 6)
	game.step(0.09)
	check(is_zero_approx(game.bite_amount), "Adjacent fruit permits the first mouth contact to release")
	game.step(0.17)
	check(game.bite_amount >= 0.99 and game.bite_target == Vector2(300, 198),
		"Adjacent pickup gets its own plunge and contact target")
	game.step(0.02)
	check(game.score == 2, "Adjacent fruit keeps normal growth timing")


func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate() as InputEventKey
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func check(condition: bool, failure: String) -> void:
	if not condition:
		failures.append(failure)
