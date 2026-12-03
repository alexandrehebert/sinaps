extends SceneTree

const FPS := 60.0
const BOARD := Rect2i(0, 0, 12, 9)
var game: Node
var failures := PackedStringArray()


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var scene := load("res://main.tscn") as PackedScene
	if scene == null or not scene.can_instantiate():
		printerr("Could not load Foxtrot main scene.")
		quit(1)
		return
	game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	var starting_length: int = game.body.size()
	var pose_diversity := {}
	var last_head: Vector2 = game.visual_head
	var last_score := 0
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
		var angle := (game.visual_heading as Vector2).angle()
		pose_diversity[posmod(roundi(angle / (TAU / 8.0)), 8)] = true
		last_head = game.visual_head
		last_score = game.score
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
	if failures.is_empty():
		print("PASS: 720 replay poses, ", pose_diversity.size(), " heading sectors, ", last_score,
			" replay meals, normal keyboard input, pause, cloth, growth, wall and self-collision.")
	else:
		for failure in failures:
			printerr("FAIL: ", failure)
	quit(0 if failures.is_empty() else 1)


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
