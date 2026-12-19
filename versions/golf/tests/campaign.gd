extends SceneTree

const Catalog = preload("res://levels/catalog.gd")
const Session = preload("res://app/session.gd")
const World = preload("res://simulation/world.gd")
const Turns = preload("res://input/turns.gd")
var errors := 0


func check_progression() -> void:
	var profile = preload("res://app/profile.gd").new()
	profile.values.complete = ["Awakening", "Patrol", "Synapse"]
	profile.values.positions = {"default": 9, "forest": 1, "circuit": 2}
	var expected := {"default":"Lock & Key", "forest":"Hollow", "circuit":"Capacitor", "reef":"Lagoon", "glacier":"Snowfall"}
	var previous_complexity := 0
	var previous_steps := 0
	for id in Catalog.CAMPAIGNS:
		var maps := Catalog.all(id)
		check(maps.size() == 8, id+" campaign length")
		check(maps[profile.level_index(id,maps)].title == expected[id], id+" legacy position")
		profile.values.positions[id] = maps.back().title
		check(profile.level_index(id,maps) == maps.size()-1,id+" saved title")
		# Count distinct mechanics used, grouping the two ends of each ring pair.
		var complexity := 0
		var steps := 0
		for level in maps:
			steps += level.solution.length()
			var cells := "".join(level.rows)
			for symbol in "fkACSPbT":
				complexity += int(symbol in cells)
			complexity += int(level.has("patrol"))
		check(complexity > previous_complexity,id+" should combine more mechanics")
		previous_complexity = complexity
		check(steps > previous_steps,id+" should have longer routes on average")
		previous_steps = steps

func _initialize() -> void:
	check_progression()
	var levels := Catalog.all()
	var names := {}
	for level in levels:
		var issues = World.validate(level)
		check(issues.is_empty(), str(issues))
		check(not names.has(level.title), "Duplicate level " + level.title)
		names[level.title] = level
		if issues.is_empty():
			replay(level, level.solution)
	if errors == 0:
		replay(names.Crossroads, "R...DL.U", "Hit your body")
		replay(names["Borrowed Time"], "R...", "Spikes")
		replay(names.Patrol, "R..", "Patrol")
		signature(names["Two Places"])
	print("Campaign — %d boards, %d errors" % [levels.size(), errors])
	quit(int(errors > 0))


func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		printerr("FAIL ", message)


func replay(level: Dictionary, route: String, expected_loss := "") -> void:
	check(not route.is_empty() and route[0] in Turns.LETTERS, level.title + " missing start")
	var session := Session.new(level)
	var w: World = session.world
	var seen := {}
	session.playback = route
	session.started = true
	for frame in range(60 * route.length()):
		if not session.advance(1.0 / 60.0):
			continue
		var letter := route[w.tick - 1]
		check(letter == "." or Turns.decode(letter) == w.dir, "%s rejected %s on tick %d" % [level.title, letter, w.tick])
		for event in w.events:
			seen[event.type] = seen.get(event.type, 0) + 1
		if w.arrows.has(w.body[0]):
			seen.arrow = seen.get("arrow", 0) + 1
		if w.bridges.has(w.body[0]):
			seen.bridge = seen.get("bridge", 0) + 1
		if w.doors.has(w.body[0]):
			seen.gate = seen.get("gate", 0) + 1
		if w.traps.has(w.body[0]):
			seen.trap = seen.get("trap", 0) + 1
		if w.status != "playing" or session.paused:
			break
	var note := "%s tick %d head %s impact %s %s %s" % [level.title, w.tick, w.body[0], w.impact, w.status, w.reason]
	if not expected_loss.is_empty():
		check(w.status == "lost" and w.reason == expected_loss and w.tick == route.length(), note)
		return
	print(note)
	check(w.tick == route.length() and w.status == "won", note)
	check(level.get("exit_dir") == w.dir, level.title + " exit arrow must match final heading " + str(w.dir))
	var interactions = {"f":"eat", "k":"key", "S":"switch", "P":"plate", "A":"portal", "b":"push", "D":"gate", "T":"trap", "!":"shield", "~":"bridge"}
	check(seen.get("arrow",0) >= w.arrows.size(), note + " missed one-way tile")
	for symbol in interactions:
		var event: String = interactions[symbol]
		check(seen.get(event, 0) >= "\n".join(level.rows).count(symbol), note + " missing " + event)
	for cell in w.plates:
		if not w.boulders.is_empty():
			check(w.boulders.has(cell), note + " stone off plate")


func signature(level: Dictionary) -> void:
	var w := World.new(level)
	var plate: Vector2i = w.plates.keys()[0]
	var door: Vector2i = w.doors.keys()[0]
	check(distance(w, w.body[0], w.exit_cell, w.doors) == -1, "Gate bypass")
	check(distance(w, w.body[0], door, w.portals) == -1, "Portal bypass")
	var minimum := distance(w, plate, door, {})
	check(w.boulders.is_empty() and minimum == 5 and w.body.size() + w.food.size() == minimum, "Plate spacing")
	replay(level, "U.R.....", "Closed gate")
	replay(level, "U...LD.R......", "Closed gate")
	replay(level, "R.U...L.D.R..UR.DR", "Closed gate")


# Ignore self collisions and heading so even an impossible shortcut counts.
func distance(w: World, source: Vector2i, target: Vector2i, blocked: Dictionary) -> int:
	var queue := [source]
	var steps := {source: 0}
	while not queue.is_empty():
		var p: Vector2i = queue.pop_front()
		if p == target:
			return steps[p]
		for d in Turns.LETTERS.values():
			var cell: Vector2i = p + d
			if not Rect2i(0, 0, w.width, w.height).has_point(cell) or cell in w.walls or cell in blocked:
				continue
			cell = w.portals.get(cell, cell)
			if not steps.has(cell):
				steps[cell] = steps[p] + 1
				queue.append(cell)
	return -1
