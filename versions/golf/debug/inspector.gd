extends Node2D

const World = preload("res://simulation/world.gd")
var game
var overlay := true
var note := ""
var speeds := [0.25, 0.5, 1.0, 2.0]
var rate := 2
var recording := "user://replay.json"

func handle(code: int) -> bool:
	var run = game.session
	match code:
		KEY_SPACE:
			run.pause(not run.paused)
		KEY_PERIOD:
			if run.world.status != "playing":
				return true
			run.paused = true
			run.elapsed = run.PERIOD
			run.step()
			game.after_step()
		KEY_TAB:
			overlay = not overlay
		KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
			game.load_level(posmod(game.index + (1 if code == KEY_BRACKETRIGHT else -1), game.levels.size()))
		KEY_MINUS, KEY_EQUAL:
			rate = clampi(rate + (1 if code == KEY_EQUAL else -1), 0, speeds.size()-1)
			run.speed = speeds[rate]
			run.modified = true
		KEY_COMMA, KEY_SLASH:
			change_length(-1 if code == KEY_COMMA else 1)
		KEY_F6:
			var data := {"level":run.world.level.title, "rows":run.world.level.rows, "speed":run.speed, "inputs":run.tape}
			var file := FileAccess.open(recording,FileAccess.WRITE)
			if file:
				file.store_string(JSON.stringify(data))
				note = "Saved %d ticks" % run.tape.length()
			else:
				note = "Storage unavailable"
		KEY_F7:
			if FileAccess.file_exists(recording):
				var data = JSON.parse_string(FileAccess.get_file_as_string(recording))
				if data is Dictionary:
					for i in game.levels.size():
						if game.levels[i].title == data.get("level"):
							var def = game.levels[i].duplicate(true)
							def.rows = data.get("rows",[])
							if World.validate(def).is_empty() and data.get("inputs") is String:
								game.load_level(i,def)
								play(data.inputs)
								rate = speeds.find(data.get("speed",1.0))
								if rate == -1:
									rate = 2
								game.session.speed = speeds[rate]
								return true
			note = "No valid recording"
		KEY_F8:
			game.load_level(game.index)
			play(game.levels[game.index].solution)
		_:
			return false
	return true

func play(tape: String) -> void:
	game.session.playback = tape
	game.session.modified = true
	game.session.started = not tape.is_empty()

func change_length(delta: int) -> void:
	var def = game.session.world.level.duplicate(true)
	var start = World.new(def)
	var tail: Vector2i = start.body.back()
	if delta < 0 and start.body.size() > 1:
		def.rows[tail.y][tail.x] = "."
	elif delta > 0:
		var chosen := false
		for offset in [-start.dir, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var cell: Vector2i = tail + offset
			if Rect2i(0,0,start.width,start.height).has_point(cell) and def.rows[cell.y][cell.x] == ".":
				def.rows[cell.y][cell.x] = "o"
				if World.validate(def).is_empty():
					chosen = true
					break
				def.rows[cell.y][cell.x] = "."
		if not chosen:
			note = "No free tail cell"
			return
	game.load_level(game.index,def)

func details(hud, rect: Rect2, run) -> void:
	var text := "T%d  ×%s   %s   %s  %s" % [run.world.tick,run.speed, "HOLD" if run.paused else "LIVE",run.turns.pending,note]
	hud.label(text,rect,14,hud.accent_color)
	if not hud.compact:
		hud.label(run.tape.right(48),Rect2(rect.position+Vector2(0,29),rect.size),13,hud.soft)

func _draw() -> void:
	if not overlay or not game.developer:
		return
	var w = game.session.world
	var half := Vector2(.5,.5)
	for cell in w.body:
		draw_rect(Rect2(Vector2(cell),Vector2.ONE),Color.WHITE,false,.04)
	for cell in w.plates.keys()+w.switches.keys():
		for door in w.doors:
			draw_dashed_line(Vector2(cell)+half,Vector2(door)+half,Color.GREEN_YELLOW if w.pressed(cell) else Color.ORANGE,.04,.18)
	for i in w.breaks:
		draw_circle(Vector2(w.breaks[i])+half,.45,Color.WHITE,false,.04)
		draw_circle(Vector2(w.body[i])+half,.45,Color.WHITE,false,.04)
	if w.status == "lost":
		draw_circle(Vector2(w.impact)+half,.48,Color.RED,false,.09)
