extends SceneTree
## Drive the real session clock and board across both sides of a fatal tick.
const Session = preload("res://app/session.gd")
const Board = preload("res://presentation/board.gd")
var board := Board.new()
var failures := 0
var runs := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func collision(rows: Array, route: String, cause: String, marker: Vector2, extras := {}, stop := 0.0) -> void:
	var level := {"rows":rows, "dir":Vector2i.RIGHT}
	level.merge(extras,true)
	for reduced in [false,true]:
		for fps in [30,60,120]:
			var run := Session.new(level)
			var w = run.world
			run.playback = route
			run.started = true
			board.sync(w,1.0,reduced)
			check(board.eye_state() != Board.Snake.Eyes.CROSSED,"fresh eyes after retry")
			var label := "%s %s @%d" % [rows[0],cause,fps]
			var dt: float = 1.0/fps
			for frame in fps * route.length():
				var prior := board.t
				var pose = w.body.duplicate()
				run.advance(dt)
				board.sync(w,run.fraction(),reduced)
				if w.status != "playing":
					if w.boundary_hit or cause == "Hit your body":
						check(w.body == pose,label+" no displacement")
					check(prior >= 1.0-dt/run.PERIOD-.0001,label+" previous step finished")
					check(board.t <= dt/run.PERIOD+.0001,label+" first loss frame")
					break
			check(w.reason == cause and w.tick == route.length(),label+" intended loss")
			for frame in ceili(run.PERIOD*fps)+2:
				var prior := board.t
				check(not run.advance(dt), label+" terminal tick")
				board.sync(w,run.fraction(),reduced)
				check((board.eye_state() == Board.Snake.Eyes.CROSSED) == (board.t >= board.contact_fraction),label+" crossed eyes at contact")
				check(board.t >= prior and board.t-prior <= dt/run.PERIOD+.0001,label+" motion")
			check(is_equal_approx(board.t,stop),label+" stopped pose")
			check(board.impact_position().is_equal_approx(marker),label+" marker "+str(board.impact_position()))
			var bursts := board.effects.filter(func(e): return e.type == "loss")
			if reduced:
				check(bursts.is_empty(),label+" reduced motion")
			else:
				check(bursts.size()==1 and bursts[0].pos.is_equal_approx(marker),label+" burst")
			for time in [4.7,4.81,9.54]:
				board.clock = time
				check(board.eye_state() == Board.Snake.Eyes.CROSSED,label+" no blinking after loss")
			runs += 1

func run() -> void:
	root.add_child(board)
	collision(["ooHLE"],"R","Lava",Vector2(300,50))
	collision(["ooHh@+DE"],"R","Rotary lever",Vector2(300,50))
	collision(["...O...","ooH...E"],"R..","Rockfall",Vector2(350,150),{"rock_offset":1},1.0)
	collision(["ooH...V..E"],"R.....","Eruption",Vector2(650,50),{},1.0)
	collision(["...Y..","ooH..E"],"R","Electric barrier",Vector2(350,150),{},1.0)
	collision(["EooH"],"R","Wall",Vector2(400,50))
	collision(["ooH.E"],"U","Wall",Vector2(250,0))
	collision(["ooH.E"],"D","Wall",Vector2(250,100))
	collision(["ooH.#E"],"R.","Wall",Vector2(400,50))
	collision(["ooH.<E"],"R.","Wrong way",Vector2(400,50))
	collision(["H~.E","...."],"RDLUR","Broken bridge",Vector2(100,50))
	collision(["ooH.DEkP"],"R.","Closed gate",Vector2(400,50))
	collision(["oooHP...D.E","..........."],"R.....DLU","Closed gate",Vector2(850,100))
	collision(["ooH.Ek"],"R.","Collect the key",Vector2(400,50))
	collision(["ooH.Ef"],"R.","Collect the food",Vector2(400,50),{"require_food":true})
	for obstacle in ["#E","bE","AE.B","E","kE","fE","TE","SDE"]:
		collision(["ooH.b"+obstacle],"R.","Blocked boulder",Vector2(400,50))
	collision(["ooo","oHE"],"U","Hit your body",Vector2(150,100))
	collision(["oooooHA#B.E","..........."],"R.DLU","Hit your body",Vector2(850,100))
	collision(["ooooooHA.BE","..........."],"RDL.U","Hit your body",Vector2(950,50))
	collision(["ooH....TE"],"R....","Spikes",Vector2(700,50))
	collision(["ooH...TE"],"R...","Spikes",Vector2(600,50))
	collision(["ooH.T.E"],"R...","Spikes",Vector2(450,50))
	collision(["ooooH.T..E"],"R...","Spikes",Vector2(650,50))
	collision(["ooH..E"],"R","Patrol",Vector2(350,50),{"patrol":[Vector2i(4,0),Vector2i(3,0)]},.5)
	collision(["H.E"],"R","Patrol crossing",Vector2(100,50),{"patrol":[Vector2i.RIGHT,Vector2i.ZERO]})
	collision(["oHA.BE","......"],"R","Patrol",Vector2(250,50)+Vector2(-50,50)*sqrt(.5),
			{"patrol":[Vector2i(2,1),Vector2i(2,0)]},1.0-sqrt(.5))
	collision(["ooH.E","....."],"R","Patrol",Vector2(150,100),{"patrol":[Vector2i(1,1),Vector2i(1,0)]})
	collision(["ooHA#B.E","........","........"],"R.","Patrol",Vector2(350,100),
			{"patrol":[Vector2i(3,2),Vector2i(3,1),Vector2i(3,0),Vector2i(3,1)]})
	collision(["ooHA#B.E","........"],"R","Patrol",Vector2(550,100),
			{"patrol":[Vector2i(5,1),Vector2i(5,0)]})
	print("Collision playback — %d runs, %d errors" % [runs, failures])
	quit(int(failures>0))
