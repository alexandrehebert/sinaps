extends SceneTree

const Session = preload("res://app/session.gd")
const Steering = preload("res://input/steering.gd")
var errors := 0

func check(value: bool, context: String):
	if not value:
		printerr("FAIL ",context)
		errors += 1

func _initialize() -> void:
	var level = preload("res://levels/catalog.gd").all()[0]
	var run = Session.new(level)
	run.steer(Vector2i.LEFT)
	check(not run.started,"reject initial reversal")
	for d in [Vector2i.UP,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.DOWN]:
		run.steer(d)
	check(run.turns.pending == [Vector2i.UP,Vector2i.LEFT],"queue only first two legal turns")
	run.advance(.016)
	check(run.world.dir == Vector2i.UP,"consume one turn")
	run.pause(true)
	run.steer(Vector2i.RIGHT)
	for i in 20:
		run.advance(.05)
	check(run.world.tick == 1 and run.turns.pending.is_empty(),"pause and flush")
	run.pause(false)
	run.advance(10.0)
	check(run.world.tick == 1,"resume without catch-up")
	var stick := Steering.new()
	var center := Vector2(80,180)
	var start := center + Vector2(30,0)
	stick.begin(0,start,center,54.0)
	stick.begin(1,Vector2.ONE)
	stick.release(1)
	check(stick.owner == 0 and stick.anchor == center,"first finger owns snapped ring")
	check(stick.drag(1,Vector2(100,0)) == Vector2i.ZERO,"ignore unrelated drag")
	check(stick.drag(0,start+Vector2(6,7)) == Vector2i.ZERO,"dead zone around press")
	check(stick.drag(0,start+Vector2(0,-10)) == Vector2i.UP,"steer relative to press")
	check(stick.drag(0,start+Vector2(0,-150)) == Vector2i.ZERO,"held direction emits once")
	check(is_equal_approx(stick.grip(54).length(),54*.62),"clamp grip travel")
	check(stick.drag(0,start+Vector2(30,-31)) == Vector2i.ZERO,"fixed press origin")
	check(stick.drag(0,start+Vector2(32,-31)) == Vector2i.RIGHT,"roll to another axis")
	check(stick.drag(0,start) == Vector2i.ZERO and stick.direction == Vector2i.ZERO,"recenter")
	check(stick.drag(0,start+Vector2(11,0)) == Vector2i.RIGHT,"neutral re-arms direction")
	stick.release(0)
	check(stick.drag(0,Vector2(100,0)) == Vector2i.ZERO,"ignore cancelled drag")
	check(stick.direction == Vector2i.ZERO and stick.grip(54) == Vector2.ZERO,"reset grip")
	stick.begin(Steering.MOUSE_POINTER,start,Vector2.INF,108.0)
	check(stick.anchor == start,"free placement without hint")
	check(stick.drag(Steering.MOUSE_POINTER,start+Vector2(0,18)) == Vector2i.ZERO,"scaled dead zone")
	check(stick.drag(Steering.MOUSE_POINTER,start+Vector2(-20,20)) == Vector2i.DOWN,"ties vertical")
	stick.reset()
	check(stick.owner == -1,"reset pointer on focus loss")
	stick.press_key(KEY_RIGHT)
	stick.release_key(KEY_RIGHT)
	check(stick.key_direction == Vector2i.RIGHT,"quick tap remains visible")
	check(stick.advance_feedback(.12) and stick.key_direction == Vector2i.ZERO,"tap returns to center")
	stick.press_key(KEY_LEFT)
	stick.press_key(KEY_W)
	stick.advance_feedback(.3)
	check(stick.key_direction == Vector2i.UP,"latest held key wins")
	stick.release_key(KEY_W)
	check(stick.key_direction == Vector2i.LEFT,"restore previous held key")
	stick.begin(2,center)
	stick.release(2)
	check(stick.key_direction == Vector2i.LEFT,"pointer release preserves held key")
	stick.reset()
	check(stick.key_direction == Vector2i.ZERO,"focus loss clears key feedback")
	for fps in [20,60,120]:
		run = Session.new(level)
		run.playback = level.solution
		run.started = true
		for frame in fps*4:
			run.advance(1.0/fps)
		check(run.world.status=="won" and run.world.tick==level.solution.length(),"playback %d" % fps)
	print("Session checks — %d errors" % errors)
	quit(int(errors>0))
