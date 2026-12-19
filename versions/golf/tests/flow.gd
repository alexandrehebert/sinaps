extends SceneTree

const Game = preload("res://app/main.tscn")
const MOVES := {"U":KEY_UP, "D":KEY_DOWN, "L":KEY_LEFT, "R":KEY_RIGHT}
var game
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String):
	if not value:
		printerr("FAIL ",label)
		failures += 1

func press(code: int, echo := false) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.echo = echo
	event.keycode = code
	game._input(event)

func finger(id: int, point: Vector2, cancel := false):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = point
	e.pressed = not cancel
	e.canceled = cancel
	game._input(e)

func move(id: int, point: Vector2):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = point
	game._input(e)

func patrol_contact(path: Array, stop: float, marker: Vector2) -> void:
	game.load_level(0, {"title":"Contact", "hint":"", "rows":["ooH..E","......"],
			"dir":Vector2i.RIGHT, "patrol":path})
	press(KEY_RIGHT)
	game._process(.015)
	var w = game.session.world
	check(w.patrol_hit and w.status == "lost","patrol loss")
	check(game.board.t <= .054,"no teleport on first frame")
	check(game.board.effects.is_empty() == (stop > 0.0),"burst waits for collision")
	for frame in 24:
		var before: float = game.board.t
		game._process(.015)
		check(game.board.t >= before and game.board.t - before <= .054,"smooth patrol approach")
	check(is_equal_approx(game.board.t,stop) and w.tick == 1,"hold first contact")
	check(game.board.impact_position().is_equal_approx(marker),"marker between actors")
	check(game.board.effects.size()==1 and game.board.effects[0].pos.is_equal_approx(marker),"single impact burst")


func check_languages() -> void:
	var languages = game.Languages
	check(languages.resolve("fr-CA") == "fr" and languages.resolve("pt_PT") == "pt_BR","regional languages")
	check(languages.resolve("xx") == "en","unsupported language")
	var attempt = game.session
	var progress: Array = game.profile.values.complete.duplicate()
	var original: String = attempt.world.level.title
	press(KEY_L)
	game.language_index = 0
	press(KEY_DOWN)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(game.language == "fr" and game.hud.tr("Awakening") == "Éveil","French selection")
	for locale in languages.NAMES:
		game.action("locale/"+locale)
		var catalog = load("res://localization/"+locale+".po")
		check(game.hud.tr("Paused") == catalog.get_message("Paused"),"translation "+locale)
		check(game.session == attempt and attempt.paused and attempt.world.level.title == original,"stable player state")
	check(progress == game.profile.values.complete,"stable progress")
	game.action("locale/")
	press(KEY_ESCAPE)

func check_modes() -> void:
	game.load_level(6)
	var cleared: Array = game.profile.values.complete.duplicate()
	game.profile.values.best_length = 0
	press(KEY_M)
	check(game.menu == "modes" and game.session.paused,"mode picker pauses play")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(game.session.world.classic and not game.session.started,"classic ready")
	press(KEY_RIGHT)
	for frame in 11:
		game._process(.09)
	var w = game.session.world
	check(w.body.size() == 4 and game.profile.values.best_length == 4,"new Classic best")
	check(game.board.fruit_marks.keys() == w.food.keys(),"respawned fruit artwork")
	game.action("modes")
	game._process(.1)
	game.action("classic")
	check(w == game.session.world and not game.session.paused,"current mode resumes")
	for frame in 20:
		game._process(.09)
	check(w.status == "lost", "classic wall")
	check(game.hud.result.elapsed == game.hud.result.DELAY, "Classic result ready")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.menu.is_empty(), "loss survives focus change")
	press(KEY_ENTER)
	check(game.session.world.classic and game.session.world.body.size() == 3,"restart Classic")
	check(game.profile.values.best_length >= 4,"keep best length")
	var small = game.Classic.arena(17)
	small.rows = ["ooHf."]
	game.load_level(game.index,small)
	press(KEY_RIGHT)
	for frame in 14:
		game._process(.09)
	check(game.session.world.status == "won" and game.hud.result.elapsed == game.hud.result.DELAY,"Classic board full")
	press(KEY_SPACE)
	check(game.session.world.classic and not game.session.started,"play again after Classic win")
	game.action("modes")
	game.action("campaign")
	check(not game.session.world.classic and game.index == 6,"restore campaign level")
	check(game.profile.values.complete == cleared,"separate campaign progression")

func run():
	game = Game.instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.profile.values.motion = true
	check(game.at_home and not game.session and not game.window_area.visible,"launch at home")
	press(KEY_L)
	press(KEY_ESCAPE)
	press(KEY_R)
	check(game.menu == "home" and not game.session,"no accidental launch")
	game.select_classic = false
	press(KEY_ENTER)
	check(not game.at_home and not game.session.started,"wait for input after selection")
	var original = game.session
	press(KEY_P)
	game.action("home")
	game._process(.1)
	check(game.at_home and original.paused,"home pauses active map")
	game.action("campaign")
	check(game.session == original and not original.paused,"resume from home")
	check_languages()
	check_modes()
	patrol_contact([Vector2i(4,0),Vector2i(3,0)], .5, Vector2(350,50))
	patrol_contact([Vector2i(3,1),Vector2i(3,0)], 1.0-sqrt(.5), Vector2(350,50)+Vector2(-50,50)*sqrt(.5))
	patrol_contact([Vector2i(3,0),Vector2i(2,0)], 0.0, Vector2(300,50))
	patrol_contact([Vector2i(1,1),Vector2i(1,0)], 0.0, Vector2(150,100))
	game.load_level(0)
	await process_frame
	press(KEY_RIGHT)
	game._process(.03)
	var part: Vector2 = game.hud.grip_offset
	check(part.x > 0 and part.x < game.hud.RADIUS*.52 and part.y == 0,"grip moves on press")
	check(game.session.world.tick == 1,"steering starts before grip settles")
	press(KEY_UP)
	game._process(.02)
	check(game.hud.grip_offset.x > 0 and game.hud.grip_offset.y < 0,"retarget mid-slide")
	game._process(.1)
	check(game.hud.grip_offset.is_equal_approx(Vector2.UP*game.hud.RADIUS*.52),"grip reaches arrow")
	for code in [KEY_RIGHT,KEY_UP]:
		var release := InputEventKey.new()
		release.keycode = code
		game._input(release)
	game._process(.03)
	check(game.hud.grip_offset.y < 0 and game.hud.grip_offset.y > -game.hud.RADIUS*.52,"grip recenters gradually")
	game._process(.1)
	check(game.hud.grip_offset == Vector2.ZERO,"grip centered")
	game.profile.values.motion = false
	press(KEY_LEFT)
	game._process(.01)
	check(game.hud.grip_offset.is_equal_approx(Vector2.LEFT*game.hud.RADIUS*.52),"reduced motion skips slide")
	game.profile.values.motion = true
	game.load_level(0)
	press(KEY_UP,true)
	check(not game.session.started,"keyboard repeat")
	finger(4,Vector2(300,300))
	move(5,Vector2(350,300))
	check(not game.session.started,"foreign finger")
	move(4,Vector2(380,300))
	finger(4,Vector2.ZERO,true)
	move(4,Vector2(380,200))
	check(game.session.started and game.session.turns.pending.is_empty(),"touch forward and cancellation")
	press(KEY_W)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game._process(5)
	check(game.menu=="pause" and game.session.turns.pending.is_empty() and game.session.world.tick==0,"focus loss")
	press(KEY_ESCAPE)
	for i in 34:
		game._process(.095)
	check(game.session.world.status=="lost","wall loss")
	game._process(.1)
	game._process(.1)
	check(game.hud.result.elapsed == game.hud.result.DELAY, "Campaign result ready")
	game.action("levels")
	game.action("close")
	check(game.menu.is_empty() and game.session.world.status == "lost","level picker back to loss")
	press(KEY_ESCAPE)
	check(game.at_home,"escape goes home on loss")
	game.action("campaign")
	check(game.session.world.status == "playing" and game.hud.result.elapsed == 0,"home clears loss")
	press(KEY_R)
	check(not game.session.started and game.session.world.tick==0 and game.session.tape=="","restart")
	press(KEY_F2)
	press(KEY_SLASH)
	check(game.session.world.body.size()==4,"debug length")
	press(KEY_PERIOD)
	check(game.session.world.tick==1 and game.session.paused,"debug single-step")
	var temp := "user://test-%d.json" % OS.get_process_id()
	game.inspector.recording = temp
	press(KEY_F6)
	press(KEY_R)
	press(KEY_F7)
	for i in 4:
		game._process(.09)
	check(game.session.world.body.size()==4 and game.session.world.tick==1 and game.session.paused,"resume saved replay")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
	press(KEY_F2)
	var baseline := []
	for motion in [true,false]:
		game.profile.values.motion = motion
		game.profile.values.sound = motion
		var trace := []
		for i in game.levels.size():
			check(game.index == i,"campaign order")
			var level = game.levels[i]
			for letter in level.solution:
				if letter != ".":
					press(MOVES[letter])
				var tick: int = game.session.world.tick
				for f in 6:
					game._process(.071251)
					if game.session.world.tick > tick:
						break
				var w = game.session.world
				trace.append([w.tick,w.body.duplicate(),w.status,w.breaks.duplicate(),w.door_open,w.events.duplicate()])
			check(game.session.world.status=="won","win "+level.title)
			check(game.board.t < .26 and game.board.pending_win == motion,"begin exit step "+level.title)
			var arrival_tick: int = game.session.world.tick
			for f in 4:
				var before: float = game.board.t
				game._process(.071251)
				check(game.board.t > before and game.board.t-before < .251,"continuous exit "+level.title)
			check(game.board.t == 1.0 and not game.board.pending_win,"arrive at arrow "+level.title)
			check(game.hud.result.elapsed < game.hud.result.DELAY,"show exit before result")
			for delay in 5:
				game._process(.1)
			check(game.hud.result.elapsed == game.hud.result.DELAY,"win overlay ready")
			game.action("levels")
			game.action("close")
			check(game.menu.is_empty() and game.session.world.status=="won","back to win overlay")
			check(game.session.world.tick == arrival_tick,"no extra winning tick")
			press(KEY_ENTER)
		check(game.index==0,"campaign wrap")
		if motion:
			baseline = trace
		else:
			check(baseline == trace,"presentation independence")
	press(KEY_F2)
	press(KEY_F8)
	for i in 40:
		game._process(.095)
	check(game.session.world.status=="won" and game.session.modified,"developer replay")
	check(game.board.t == 1.0,"replay finishes the exit glide")
	print("Player scene — %d levels twice, %d ticks per run, %d errors" % [game.levels.size(),baseline.size(),failures])
	check(game.cues.clips.has("spikes") and not game.cues.clips.has("warning"), "only spike activation sounds")
	for cue in game.cues.NOTES:
		check(game.cues.clips[cue].get_length()>0, "audio "+cue)
	game.queue_free()
	await process_frame
	quit(int(failures>0))
