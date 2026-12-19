extends SceneTree

const World = preload("res://simulation/world.gd")
const Session = preload("res://app/session.gd")
var errors := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		errors += 1

func arena(rows: Array, value := 17) -> Dictionary:
	return {"classic":true, "seed":value, "rows":rows, "dir":Vector2i.RIGHT}

func check_speeds() -> void:
	var initial := {"default":1.0, "forest":1.15, "circuit":1.30, "reef":1.45, "glacier":1.60, "volcano": 1.75}
	for biome in initial:
		var base: float = initial[biome]
		var trial := Session.new(arena(["ooHf...."]))
		trial.classic_biome = biome
		check(is_equal_approx(trial.pace(),base),biome+" initial speed")
		trial.steer(Vector2i.RIGHT)
		trial.advance(.01)
		var start := trial.fraction()
		trial.advance(.05)
		check(is_equal_approx(trial.fraction()-start,.05*(base+.02)/Session.PERIOD),biome+" clock")
		var capped := Session.new(arena(["o".repeat(39)+"Hf"]))
		capped.classic_biome = biome
		check(is_equal_approx(capped.pace(),base+.60),biome+" speed cap")

func _initialize() -> void:
	check_speeds()
	for row in ["ooH.", "ooHff", "ooHfE", "ooH#f"]:
		check(not World.validate(arena([row])).is_empty(), "invalid arena " + row)
	var campaign := Session.new({"rows":["ooooHfE"],"dir":Vector2i.RIGHT})
	check(not campaign.world.classic and campaign.pace() == 1.0, "campaign pace")
	var run := Session.new(arena(["ooHf....", "........"]))
	check(run.world.classic and run.world.exit_cell == World.ABSENT and not run.world.exit_open(), "no exit")
	check(run.pace() == 1.0, "initial pace")
	run.steer(Vector2i.RIGHT)
	run.advance(.01)
	check(run.world.body.size() == 4 and is_equal_approx(run.pace(),1.02), "growth and pace")
	var before := run.fraction()
	run.advance(.05)
	check(is_equal_approx(run.fraction()-before,.05*1.02/Session.PERIOD), "faster interpolation")
	var long_run := Session.new(arena(["o".repeat(39)+"Hf"]))
	check(is_equal_approx(long_run.pace(),1.6), "pace limit")
	for value in 64:
		var board := arena(["ooHf....","........"],value)
		var w := World.new(board)
		var replay := World.new(board)
		w.step()
		replay.step()
		check(w.food.size() == 1 and w.food == replay.food, "seeded respawn")
		for cell in w.food:
			check(not w.body.has(cell), "free fruit")
	var full := World.new(arena(["ooHf."]))
	full.step()
	check(full.food.has(Vector2i(4,0)), "last free cell")
	full.step()
	check(full.status == "won" and full.body.size() == 5 and full.food.is_empty(), "full board")
	check(full.events.back().type == "win" and full.events.back().cell == full.body[0], "win position")
	var wall := World.new(arena(["ooHf."]))
	wall.step(Vector2i.UP)
	check(wall.reason == "Wall" and wall.body.front() == Vector2i(2,0), "wall")
	var loop := World.new(arena(["ooooH.", "f....."]))
	loop.step(Vector2i.DOWN)
	loop.step(Vector2i.LEFT)
	loop.step(Vector2i.UP)
	check(loop.reason == "Hit your body", "self collision")
	fill_arena()
	print("Classic — %d errors" % errors)
	quit(int(errors > 0))

# Follow a cycle covering every cell of the shipped arena. Each fruit must
# appear ahead of the tail and be reachable within one lap.
func fill_arena() -> void:
	var w := World.new(preload("res://levels/classic.gd").arena(42))
	var path: Array[Vector2i] = []
	for y in w.height:
		path.append(Vector2i(0,y))
	for y in range(w.height-1,-1,-1):
		for x in range(1,w.width):
			path.append(Vector2i(x if y%2 else w.width-x,y))
	var cursor := path.find(w.body.front())
	for tick in path.size()*path.size():
		cursor = (cursor+1)%path.size()
		w.step(path[cursor]-w.body.front())
		if w.status != "playing":
			break
	check(w.status == "won" and w.body.size() == 120 and w.food.is_empty(), "fill the entire Classic board")
