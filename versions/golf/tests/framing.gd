extends SceneTree

const Framing = preload("res://presentation/framing.gd")
const Board = preload("res://presentation/board.gd")
const World = preload("res://simulation/world.gd")
const Turns = preload("res://input/turns.gd")
const VIEW := Vector2(390, 570)
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func check_markers(hint, board, title: String) -> void:
	hint.sync(VIEW)
	# Each edge shows the first two kinds in goal priority order.
	var expected := {}
	for cell in hint.goals:
		var target: Vector2 = board.position + (Vector2(cell)+Vector2(.5,.5))*board.scale.x
		var delta := target - target.clamp(Vector2.ZERO,VIEW)
		if delta == Vector2.ZERO:
			continue
		var edge := Vector2(signf(delta.x),0) if absf(delta.x) >= absf(delta.y) else Vector2(0,signf(delta.y))
		var kinds: Dictionary = expected.get_or_add(edge,{})
		var kind: String = hint.goals[cell]
		if kinds.has(kind) or kinds.size() < 2:
			kinds[kind] = kinds.get(kind,0)+1
	var shown := {}
	var edges := {}
	for i in hint.groups.size():
		var group: Dictionary = hint.groups[i]
		var marker = hint.get_child(i)
		shown.get_or_add(group.edge,{})[group.kind] = group.count
		edges[group.edge] = edges.get(group.edge,0)+1
		check(edges[group.edge] <= 2, "edge limit "+title)
		check(marker.direction.is_equal_approx(marker.position.direction_to(group.target)), "bearing "+title)
		check(Rect2(Vector2.ZERO,VIEW).grow(-board.scale.x*.55).has_point(marker.position), "inset "+title)
		for j in i:
			check(marker.position.distance_to(hint.get_child(j).position) >= board.scale.x, "spacing "+title)
	check(expected == shown and hint.visible == (not shown.is_empty()), "offscreen goals "+title)
	if board.world.status == "playing":
		check(not hint.goals.is_empty(), "no objective "+title)
	else:
		check(not hint.visible, "hide at result "+title)

func run() -> void:
	var board := Board.new()
	root.add_child(board)
	var horizon := preload("res://presentation/horizon.gd").new()
	root.add_child(horizon)
	var area := Rect2(Vector2(0,78),VIEW)
	var screen := Vector2(390,844)
	var hint := preload("res://ui/objective_hints.gd").new()
	hint.board = board
	root.add_child(hint)
	var unit := Framing.cell_size(VIEW, Vector2(13,9), true, true)
	check(unit > 45, "portrait zoom")
	board.scale = Vector2.ONE * unit
	for cells in [Vector2(6,4),Vector2(24,18)]:
		check(Framing.cell_size(VIEW,cells,true,true) == unit, "same scale across room sizes")
		var fit := Framing.cell_size(VIEW,cells,true,false)
		check(Rect2(Vector2.ZERO,VIEW).has_point(cells*fit), "reduced motion overview")
	for level in preload("res://levels/catalog.gd").all():
		var w = World.new(level)
		var cells := Vector2(w.width,w.height)
		board.sync(w,1,false)
		var fit := Framing.cell_size(VIEW,cells,true,false)
		board.scale = Vector2.ONE * fit
		board.position = Framing.origin(VIEW,cells,fit,board)
		horizon.sync(board,screen,area,true)
		check(horizon.visible and board.extended, "portrait overview "+level.title)
		hint.sync(VIEW)
		check(not hint.visible, "full board "+level.title)
		board.scale = Vector2.ONE * unit
		var prev := Framing.origin(VIEW,cells,unit,board)
		board.position = prev
		horizon.sync(board,screen,area,true)
		check(board.extended and is_equal_approx(horizon.shader.get_shader_parameter("unit"), unit), "portrait zoom scenery "+level.title)
		check_markers(hint,board,level.title)
		var initial := {
			"Flywheel":["lever"],
			"Rockfall":["key"],
			"Afterglow":["key"],
			"Snowbridge":["key"],
			"Cold Snap":["key", "switch"],
			"Skater":["plate"],
			"Frost":["key"],
			"Whirlpool":["key"],
			"Drifter":["plate"],
			"Estuary":["switch"],
			"Riptide":["key"],
			"Deadline":["timer"],
			"Voltage":["switch"],
			"Footbridge":["key"],
			"Anchor":["plate"],
			"Departure":["key", "switch"],
			"Latch":["key", "switch"],
			"Contact":["switch"],
			"Cache":["key"],
			"Detour":["key"],
			"Orchard":["fruit", "fruit", "fruit"],
			"Appetite":["fruit", "fruit", "fruit"],
			"Awakening":["fruit","fruit","fruit"],
			"Lock & Key":["key"],
			"Crossroads":["key"],
			"Connection":["timer","switch"],
			"Hold On":["plate"],
			"Heavy Lifting":["plate"],
			"Clearing":["fruit","fruit","fruit"],
			"Hollow":["key"],
			"Canopy":["switch"],
			"Roots":["plate"],
			"Treetops":["fruit","fruit","fruit"],
			"Two Places":["fruit","fruit"],
			"Heartwood":["key","switch","plate"],
			"Pulse":["switch"],
			"Relay":["key"],
			"Loopback":["key","switch"],
			"Parallel":["plate","plate"],
			"Capacitor":["fruit","fruit","switch"],
			"Counterweight":["switch","plate","plate"],
			"Overdrive":["key","switch","plate"],
			"Synapse":["key","switch"],
			"Lagoon":["key"],
			"Current":["switch"],
			"Coral":["switch","plate"],
			"Atoll":["key","switch"],
			"Undertow":["fruit","switch"],
			"Tidepool":["switch","plate","plate"],
			"Breaker":["key","switch"],
			"Maelstrom":["switch","plate","plate"],
			"Snowfall":["key"],
			"Fissure":["switch"],
			"Iceberg":["plate","plate"],
			"Drift":["fruit","fruit","switch"],
			"Aurora":["key","switch","plate"],
			"Crevasse":["key"],
			"Summit":["switch","plate","plate"],
			"Whiteout":["key","switch","plate"],
			"Cinder Run":["key"],
			"Quarter Turn":["lever"],
			"Blowhole":["plate"],
			"Basalt":["lever","switch"],
			"Firebreak":["key","timer","switch","plate"],
			"Magma Flow":["key","lever","timer","switch","plate"],
			"Caldera":["key","lever","lever","timer","switch","plate"],
			"Inferno":["key","lever","lever","timer","switch","plate"]
		}
		check(hint.goals.values() == initial.get(level.title,["exit"]), "initial objectives "+level.title)
		if level.title == "Awakening":
			check(hint.groups.size()==1 and hint.groups[0].count==2,"two hidden fruits grouped")
		if level.title == "Synapse":
			check(hint.groups.size()==2,"switch and key")
		for letter in level.solution:
			w.step(Turns.decode(letter))
			board.sync(w,0,false)
			check(prev.is_equal_approx(Framing.origin(VIEW,cells,unit,board)), "continuous tick "+level.title)
			for frame in range(1,21):
				board.sync(w,frame/20.0,false)
				var pos := Framing.origin(VIEW,cells,unit,board)
				check(pos.distance_to(prev) < VIEW.x*.1, "bounded camera step "+level.title)
				board.position = pos
				check_markers(hint,board,level.title)
				if level.title == "Two Places" and w.tick >= 16 and w.status == "playing":
					check(hint.goals.values() == ["exit"], "plate behind gate")
				prev = pos
			horizon.sync(board,screen,area,true)
			check(board.position == prev and horizon.shader.get_shader_parameter("origin") == prev, "scenery tracks camera "+level.title)
			var head := prev + (Vector2(w.body[0])+Vector2(.5,.5))*unit
			check(Rect2(Vector2.ZERO,VIEW).grow(-unit*.4).has_point(head),"head visible "+level.title)
	# Deliberately crowd three types onto the right edge, with optional food.
	var crowded = World.new({"rows":["H.......fkSPDE"],"dir":Vector2i.RIGHT})
	board.sync(crowded,1,false)
	board.position = Vector2(0,VIEW.y*.5)
	hint.sync(VIEW)
	check(hint.goals.values() == ["key","switch","plate"], "skip optional fruit")
	check(hint.groups.size()==2, "limit three objectives on one edge")
	var plate = World.new({"rows":["H.......PDE"],"dir":Vector2i.RIGHT})
	board.sync(plate,1,false)
	hint.sync(VIEW)
	check(hint.groups.size()==1 and hint.get_child(0).glyph==board.PLATE, "offscreen pressure plate")
	var wall = World.new({"rows":["...ooH#.....E"],"dir":Vector2i.RIGHT})
	board.sync(wall,1,false)
	var before := Framing.origin(VIEW,Vector2(13,1),unit,board)
	wall.step()
	board.sync(wall,1,false)
	check(wall.status == "lost" and Framing.origin(VIEW,Vector2(13,1),unit,board) == before, "wall stop")
	var center := (Vector2(wall.exit_cell) + Vector2(.5,.5))*unit
	board.position = -center - Vector2.ONE*unit
	hint.sync(VIEW)
	check(not hint.visible, "hide on loss")
	var sample = World.new({"rows":["H...E"],"dir":Vector2i.RIGHT})
	board.sync(sample,1,false)
	center = (Vector2(sample.exit_cell) + Vector2(.5,.5))*unit
	for edge in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.ONE]:
		board.position = VIEW*.5 + edge*(VIEW*.5 + Vector2.ONE*unit) - center
		hint.sync(VIEW)
		check(hint.visible and hint.get_child(0).direction.is_equal_approx(edge.normalized()), "edge "+str(edge))
	board.position = Vector2(-unit*.24,VIEW.y*.5) - center
	hint.sync(VIEW)
	check(is_equal_approx(hint.get_child(0).modulate.a,.5), "fade on approach")
	var classic = World.new(preload("res://levels/classic.gd").arena(1))
	board.sync(classic,1,false)
	var arena := Vector2(12,10)
	for view in [VIEW,Vector2(812,276)]:
		var fit := Framing.cell_size(view,arena,view == VIEW,false,true)
		var zoom := Framing.cell_size(view,arena,view == VIEW,true,true)
		check(zoom > fit, "Classic follow zoom")
		board.scale = Vector2.ONE * fit
		board.position = Framing.origin(view,arena,fit,board)
		hint.sync(view)
		check(not hint.visible and hint.goals.values() == ["fruit"], "Classic full map")
		board.scale = Vector2.ONE * zoom
		board.position = Framing.origin(view,arena,zoom,board)
		hint.sync(view)
		if view == VIEW:
			check(hint.visible and hint.groups[0].edge == Vector2.RIGHT, "Classic fruit to right")
	for step in 7:
		classic.step()
		board.sync(classic,1,false)
		board.scale = Vector2.ONE * unit
		board.position = Framing.origin(VIEW,arena,unit,board)
		check_markers(hint,board,"Classic follow")
	check(is_equal_approx(board.position.x+12.5*unit,VIEW.x), "Classic wall margin")
	horizon.sync(board,screen,area,false)
	check(not board.extended and not horizon.visible, "Classic follow uses framed terrain")
	horizon.free()
	hint.free()
	board.free()
	print("Portrait camera — %d errors" % failures)
	quit(int(failures>0))
