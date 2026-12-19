extends SceneTree

const Framing = preload("res://presentation/framing.gd")
const Board = preload("res://presentation/board.gd")
const World = preload("res://simulation/world.gd")
const Turns = preload("res://input/turns.gd")
const VIEW := Vector2(390, 522)
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func check_markers(hint, board, title: String) -> void:
	hint.sync(VIEW)
	var expected := 0
	for cell in hint.goals:
		var target: Vector2 = board.position + (Vector2(cell)+Vector2(.5,.5))*board.scale.x
		if target != target.clamp(Vector2.ZERO,VIEW):
			expected += 1
	var shown := 0
	var edges := {}
	for i in hint.groups.size():
		var group: Dictionary = hint.groups[i]
		var marker = hint.get_child(i)
		shown += int(group.count)
		edges[group.edge] = edges.get(group.edge,0)+1
		check(edges[group.edge] <= 2, "edge limit "+title)
		check(marker.direction.is_equal_approx(marker.position.direction_to(group.target)), "bearing "+title)
		check(Rect2(Vector2.ZERO,VIEW).grow(-board.scale.x*.55).has_point(marker.position), "inset "+title)
		for j in i:
			check(marker.position.distance_to(hint.get_child(j).position) >= board.scale.x, "spacing "+title)
	check(expected == shown and hint.visible == (shown > 0), "offscreen goals "+title)
	if board.world.status == "playing":
		check(not hint.goals.is_empty(), "no objective "+title)
	else:
		check(not hint.visible, "hide at result "+title)

func run() -> void:
	var board := Board.new()
	root.add_child(board)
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
		hint.sync(VIEW)
		check(not hint.visible, "full board "+level.title)
		board.scale = Vector2.ONE * unit
		var prev := Framing.origin(VIEW,cells,unit,board)
		board.position = prev
		check_markers(hint,board,level.title)
		var initial := {"Awakening":["fruit","fruit","fruit"], "Lock & Key":["key"],
			"Crossroads":["key"], "Connection":["switch"], "Hold On":["plate"],
			"Heavy Lifting":["plate"], "Two Places":["fruit","fruit"],
			"Counterweight":["switch","plate","plate"], "Synapse":["key","switch"]}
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
	board.sync(World.new(preload("res://levels/classic.gd").arena(1)),1,false)
	hint.sync(VIEW)
	check(not hint.visible, "no exit in Classic")
	hint.free()
	board.free()
	print("Portrait camera — %d errors" % failures)
	quit(int(failures>0))
