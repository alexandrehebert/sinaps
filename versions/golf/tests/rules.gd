extends SceneTree
## Small boards isolate ordering decisions. Campaign proofs live separately.

const World = preload("res://simulation/world.gd")
const Turns = preload("res://input/turns.gd")
var failures := 0
var checks := 0


func _initialize() -> void:
	_validation()
	_movement()
	_portals()
	_mechanisms()
	_hazards()
	_crossings()
	_biome_rules()
	_basalt_crossings()
	print("Rules: %d checks, %d failed" % [checks, failures])
	quit(int(failures > 0))


func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", detail)


func _run(rows: Array, commands := "", extras := {}):
	var level := {"rows": rows, "dir": Vector2i.RIGHT}
	level.merge(extras, true)
	var world := World.new(level)
	for letter in commands:
		world.step(Turns.decode(letter))
	return world


func _validation() -> void:
	for rows in [[], ["HE", "H"], ["H?"], ["H.EE"], ["H.."], ["HoE"], ["o.H.E"],
			["ooH..", ".o..E"], ["H.AE"], ["HAABE"], ["HCE"], ["HDE"], ["HPE"]]:
		var errors := World.validate({"title": "Bad", "rows": rows, "dir": Vector2i.RIGHT})
		_check(not errors.is_empty() and "Bad" in errors[0], "invalid rows %s" % [rows])
	for patrol in [[Vector2i.ZERO], [Vector2i.RIGHT, Vector2i.ZERO, Vector2i(2, 0)],
			[Vector2i.ZERO, Vector2i.RIGHT], [Vector2i(4, 0), Vector2i(5, 0)],
			[Vector2i.RIGHT, Vector2i.RIGHT], [Vector2i.RIGHT, "bad"]]:
		var errors := World.validate({"rows": ["H..E"], "dir": Vector2i.RIGHT, "patrol": patrol})
		_check(not errors.is_empty(), "invalid patrol %s" % [patrol])
	_check(not World.validate({"rows": ["H.E"], "dir": Vector2i.ONE}).is_empty(), "diagonal spawn")
	_check(not World.validate({"rows": ["H.E"], "dir": Vector2i.RIGHT, "require_food": true}).is_empty(),
			"missing food objective")


func _movement() -> void:
	var w = _run(["ooHf.E"], "L")
	_check(w.body.size() == 4 and w.body.back() == Vector2i.ZERO, "growth holds tail, reverse ignored")
	_check(w.events == [{"type": "eat", "cell": Vector2i(3, 0)}], "eat event")
	w.step(Vector2i.ONE)
	_check(w.events.is_empty() and w.body.back() == Vector2i.RIGHT, "release tail, reject diagonal")
	w.step()
	w.step()
	_check(w.status == "won" and w.tick == 3, "win once")
	w = _run(["oo.", "oHE"])
	_check(w._retained(Vector2i(1, 0), true), "tail blocks a growth tick")
	w.step(Vector2i.UP)
	_check(w.status == "playing" and w.body[0] == Vector2i(1, 0), "vacated tail is safe")
	w = _run(["ooo", "oHE"], "U")
	_check(w.reason == "Hit your body" and w.body[0] == Vector2i(1, 1), "body collision freezes pose")
	_check(_run(["H#E"], ".").reason == "Wall", "wall")
	_check(_run(["H.E"], "U").impact == Vector2i.UP, "outside edge")
	_check(_run(["HEk"], ".").reason == "Collect the key", "locked exit")
	w = _run(["HkkE"], ".")
	_check(not w.exit_open() and w.events[0].type == "key", "one key left")
	w.step()
	_check(w.exit_open(), "final key opens exit")
	_check(_run(["HEf"], ".", {"require_food": true}).status == "lost", "required food")


func _portals() -> void:
	var w = _run(["oooooHA#BfC#F......E"], ".")
	_check(w.body[0] == Vector2i(8, 0) and w.breaks == {0: Vector2i(6, 0)}, "teleport on entry")
	w.step()
	_check(w.body.size() == 7 and w.breaks == {1: Vector2i(6, 0)}, "growth during transit")
	w.step()
	_check(w.breaks == {2: Vector2i(6, 0), 0: Vector2i(10, 0)}, "two simultaneous breaks")
	for i in 4:
		w.step()
	_check(w.breaks == {4: Vector2i(10, 0)}, "tail clears first mouth")
	w.step()
	w.step()
	_check(w.breaks.is_empty() and w.status == "playing", "tail clears both mouths")
	w = _run(["......E.", "ooHA#B.."], ".U")
	_check(w.body[0] == Vector2i(5, 0) and w.dir == Vector2i.UP, "first turn after emerging")
	w = _run(["ooHA#B.E", "........"], "..DLU")
	_check(w.body[0] == Vector2i(3, 0) and w.breaks == {0: Vector2i(5, 0)}, "reciprocal return")
	w = _run(["oooooHA#B.E", "..........."], "..DLU")
	_check(w.status == "lost" and w.impact == Vector2i(8, 0), "occupied entry")
	w = _run(["ooooooHA.BE", "..........."], ".DL.U")
	_check(w.status == "lost" and w.impact == Vector2i(9, 0), "occupied destination")
	w = _run(["oHA.BE", "......"], ".", {"patrol": [Vector2i(2, 1), Vector2i(2, 0)]})
	_check(w.reason == "Patrol" and w.impact == Vector2i(2, 0), "patrol hits portal approach")
	var crossing := [Vector2i(3, 2), Vector2i(3, 1), Vector2i(3, 0), Vector2i(3, 1)]
	w = _run(["ooHA#B.E", "........", "........"], "..", {"patrol": crossing})
	_check(w.reason == "Patrol" and w.tick == 2 and w.impact == Vector2i(3, 0),
			"patrol hits following segment in the source mouth")


func _mechanisms() -> void:
	var w = _run(["oHS..DE"], "....")
	_check(w.switched and w.door_open and w.pressed(Vector2i(2, 0)), "permanent latch")
	w = World.new(w.level)
	_check(not w.switched and not w.door_open and w.tick == 0, "clean restart")
	w = _run(["ooHP..D...E"], "...")
	_check(w.door_open and w.pressed(Vector2i(3, 0)), "tail holds plate")
	w.step()
	_check(w.status == "playing" and not w.door_open and w.doors.has(w.body[0]),
			"entry on release tick, then pending closure")
	for i in 3:
		w.step()
	_check(w.status == "playing" and not w.body.has(Vector2i(6, 0)), "occupied gate clears safely")
	_check(_run(["oHP..D.E"], "....").reason == "Closed gate", "short snake loses plate early")
	w = _run(["oooHP...D.E", "..........."], "......DLU")
	_check(w.reason == "Closed gate" and w.body.back() == w.impact,
			"no fresh entry into an unpowered gate while tail leaves")
	w = _run(["ooHSPPDE"], "..")
	_check(w.switched and not w.door_open, "all controls required")
	w.step()
	_check(w.door_open, "all controls active")
	w = _run(["ooHbP.DE", "........"], ".D")
	_check(w.door_open and w.boulders.has(Vector2i(4, 0)), "rock holds plate")
	w = _run(["HbP..DE"], "..")
	_check(w.door_open and w.events.size() == 1, "no false edge on rock-to-head handoff")
	w.step()
	_check(not w.door_open and w.reason == "", "rock and head both leave plate")
	for row in ["Hb#E", "HbbE", "HbAE.B", "HbE", "HbkE", "HbfE", "HbTE", "HbSDE"]:
		w = _run([row], ".")
		_check(w.reason == "Blocked boulder" and w.boulders.has(Vector2i.RIGHT), "blocked " + row)


func _hazards() -> void:
	var w = _run(["H......TE"])
	for phase in ["safe", "safe", "warning", "warning", "active", "active", "safe"]:
		_check(w.trap_phase() == phase, "trap tick %d" % w.tick)
		_check(w.trap_countdown() == [4,3,2,1,2,1,4][w.tick], "spike countdown")
		var expected := [{"type":"spikes", "cell":Vector2i(7,0)}] if w.tick == 4 else []
		_check(w.events == expected, "activation cue at tick %d" % w.tick)
		w.step()
	w = _run(["ooH.T.E"], "....")
	_check(w.reason == "Spikes" and w.impact == w.body.back() and w.body[0] == w.exit_cell,
			"tail death overrides exit")
	w = _run(["oH.T.E"], "....")
	_check(w.status == "won", "tail released as trap activated")
	for row in ["ooH...TE","ooH....TE"]:
		w = _run([row], ".".repeat(row.find("T") - 3))
		var before = w.body.duplicate()
		w.step()
		_check((w.events.front().type == "spikes") == (w.tick == 4), "cue on first blocked spike tick only")
		_check(w.reason == "Spikes" and w.boundary_hit and w.body == before and w.impact == before[0] + Vector2i.RIGHT,
				"both active ticks block the head without moving the tail")
	w = _run(["H.E"], ".", {"patrol": [Vector2i.RIGHT, Vector2i.ZERO]})
	_check(w.reason == "Patrol crossing", "swap without shared final cell")
	w = _run(["H.E"], ".", {"patrol": [Vector2i(2, 0), Vector2i.RIGHT]})
	_check(w.reason == "Patrol", "same destination")
	w = _run(["ooH.E", "....."], ".", {"patrol": [Vector2i(1, 1), Vector2i.RIGHT]})
	_check(w.reason == "Patrol" and w.impact == w.body.back(), "new tail hit")
	w = _run(["ooH.E", "....."], ".", {"patrol": [Vector2i.DOWN, Vector2i.ZERO]})
	_check(w.status == "playing", "patrol may enter released tail")


func _crossings() -> void:
	_check(not World.validate({"rows":["H!E"],"dir":Vector2i.RIGHT}).is_empty(), "shield without spikes")
	var w = _run(["H>E"], "R.")
	_check(w.status == "won", "enter with the arrow")
	_check(_run(["H<E"], "R").reason == "Wrong way", "against arrow")
	_check(_run(["H^E"], "R").reason == "Wrong way", "sideways entry")
	w = _run(["ooH~f..E"], "R...")
	_check(w.collapsed.is_empty(), "growth keeps the bridge under the tail")
	w.step()
	_check(w.collapsed.has(Vector2i(3,0)), "bridge drops on tail release")
	w = _run(["H~.E","...."], "RDLUR")
	_check(w.reason == "Broken bridge", "cannot reuse bridge")
	_check(World.new(w.level).collapsed.is_empty(), "bridges restored on restart")
	w = _run(["ooH!T..E"], "R....", {"require_food":true})
	_check(w.status == "won" and w.body.size() == 4 and w.disarmed, "shield feeds and disarms")
	_check(w.trap_countdown() == 0 and w.trap_phase() == "disabled", "no false countdown")
	w = _run(["ooH.T.!E"], "R...")
	_check(w.status == "playing" and w.disarmed, "shield saves tail on strike tick")
	_check(not w.events.any(func(event): return event.type == "spikes"), "cancel strike cue")
	_check(not World.new(w.level).disarmed, "spikes restored on restart")
	for obstacle in ["~",">"]:
		_check(_run(["Hb"+obstacle+"E"], "R").reason == "Blocked boulder", "no stone on crossing")


func _biome_rules() -> void:
	var w = _run(["Ht.DE"], "R..", {"timer_moves":2})
	_check(w.body.front() == Vector2i(3,0) and not w.door_open, "last timed move enters gate")
	w.step()
	_check(w.status == "won", "closing gate lets occupants leave")
	w = _run(["Ht..DE"], "R...", {"timer_moves":2})
	_check(w.reason == "Closed gate", "expired timer locks gate")
	w = _run(["Ht.DE","....."], "RDRUL", {"timer_moves":2})
	_check(w.remaining == 2 and w.door_open, "return to clock restarts timer")
	w = _run(["ooooH--E"], "R.")
	_check(w.body.size() == 2 and w.berries.is_empty(), "berries trim two down to minimum length")
	w = _run(["...Y..","ooH..E"], "R")
	_check(w.reason == "Electric barrier", "beam catches head")
	w = _run(["..Y...","H.b..E","......"])
	_check(not w.beam.has(Vector2i(2,2)), "stone blocks electricity")
	w = _run(["..Y...","HS...E"], "R.")
	_check(w.switched and w.beam.is_empty() and w.status == "playing", "latched beam stays off")
	w = _run(["........Y..","ooH.......E"], "R.......", {"pulse":true})
	_check(w.reason == "Electric barrier" and w.impact == w.body.back(), "beam returns on tail")
	w = _run(["Hd..",".r.E"], "RUL")
	_check(w.body.front() == Vector2i(2,1), "channel turns snake around bend")
	w = _run(["Hbd..","..r.E"], "R")
	_check(w.boulders.has(Vector2i(3,1)) and w.slide.size() == 4, "channel carries stone around bend")
	w = _run(["HbiiPDE"], "R")
	_check(w.door_open and w.boulders.has(Vector2i(4,0)), "ice slides stone onto plate")
	w = _run([".@+.","HhDE"], "R..")
	_check(w.status == "won" and w.notches.has(w.handles.values()[0]), "side push rotates and powers gate")
	w = _run(["Hh@+DE"], "R")
	_check(w.status == "lost" and not w.door_open, "radial push cannot spin a lever")
	w = _run(["HLE"], "R")
	_check(w.reason == "Lava", "lava blocks entry")
	w = _run(["ooH...V..E"], "R.....")
	_check(w.reason == "Eruption" and w.impact == w.body.back(), "vent erupts under tail")
	w = _run(["...O...","ooH...E"], "R..", {"rock_offset":1})
	_check(w.reason == "Rockfall" and w.impact == w.body.back(), "rolling rock hits tail")
	w = _run([".O.",".H.","..E"], "U", {"rock_offset":3})
	_check(w.reason == "Rockfall", "head cannot swap cells with rock")


func _basalt_crossings() -> void:
	var rows := ["ooHbL..E","....L...","........"]
	var w = _run(rows,"R")
	var tile := Vector2i(4,0)
	_check(w.boulders.is_empty() and w.basalt.get(tile) == Vector2i.RIGHT, "one stone makes one crossing")
	_check(not w.lava.has(tile) and w.lava.has(tile+Vector2i.DOWN), "cool only the impact cell")
	_check(w.events == [{"type":"push","cell":tile},{"type":"cool","cell":tile}], "cool after the push")
	w.step()
	_check(w.body.front() == tile and w.cooling == w.ABSENT, "immediate crossing without a second effect")
	w.step(Vector2i.DOWN)
	_check(w.reason == "Lava", "neighbouring lava is lethal")
	w = _run(rows)
	_check(w.basalt.is_empty() and w.lava.has(tile) and w.boulders.size() == 1, "retry restores lava and stone")
	w = _run(["HbL..E","......"],"R..DLU")
	_check(w.status == "playing" and w.body.front() == Vector2i(2,0), "re-enter basalt from a different side")
	w = _run(["HbiL.E"],"R....")
	_check(w.status == "won" and w.basalt.has(Vector2i(3,0)), "sliding stone cools lava")
	w = _run(["+@L","HhD","..E"],"R")
	_check(w.reason == "Rotary lever" and w.basalt.is_empty(), "a lever cannot cool lava")
