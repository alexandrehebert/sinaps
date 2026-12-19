extends SceneTree
## Exercise draw callbacks between ticks. This can catch script errors without
## a GPU, but cannot detect incorrect pixels or provide performance evidence.
const World = preload("res://simulation/world.gd")
const Biomes = preload("res://presentation/biomes.gd")
const Turns = preload("res://input/turns.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var board = preload("res://presentation/board.gd").new()
	root.add_child(board)
	var motion = preload("res://presentation/motion.gd")
	if motion.fade(1.0) != 0.0 or motion.settle(0.0) != 0.0 or motion.settle(1.0) != 1.0:
		printerr("FAIL motion endpoints")
		quit(1)
		return
	var channel = World.new({"rows":["Hbd..","..r.E"],"dir":Vector2i.RIGHT})
	board.sync(channel,1,false)
	channel.step()
	board.sync(channel,1.0/3.0,false)
	if not board._stone_position().is_equal_approx(Vector2(250,100)):
		printerr("FAIL current accelerates stone through bend")
		quit(1)
		return
	board.sync(channel,.85,false)
	if not board._stone_position().is_equal_approx(Vector2(350,150)):
		printerr("FAIL stone settles at channel exit")
		quit(1)
		return
	for glyph in ["f","k"]:
		var item = World.new({"rows":["ooH"+glyph+".E"],"dir":Vector2i.RIGHT})
		board.sync(item,1,false)
		item.step()
		board.sync(item,.18,false)
		if board.pickup < 0 or board.collected:
			printerr("FAIL pickup before contact ",glyph)
			quit(1)
			return
		for fraction in [.50,.72,1.0]:
			board.sync(item,fraction,false)
		if board.effects.size() != 1 or board.effects[0].type != ("eat" if glyph == "f" else "key"):
			printerr("FAIL single pickup burst ",glyph)
			quit(1)
			return
		board.sync(item,1,true)
		if board.pickup >= 0 or not board.effects.is_empty():
			printerr("FAIL reduced pickup ",glyph)
			quit(1)
			return
	# Check the same mask used by the pool shader, including edge cells and holes.
	var pool = World.new({"rows":["LL.L","H.LE"],"dir":Vector2i.RIGHT})
	board.sync(pool,1,false)
	var mask = board.pools.texture.get_image()
	for y in mask.get_height():
		for x in mask.get_width():
			if (mask.get_pixel(x,y).r > .5) != pool.lava.has(Vector2i(x-1,y-1)):
				printerr("FAIL molten pool mask")
				quit(1)
				return
	board.clock = 2.0
	board.sync(pool,1,true)
	if not board.pools.visible or board.molten.get_shader_parameter("seconds") != 0.0:
		printerr("FAIL static pools with reduced motion")
		quit(1)
		return
	for reduced in [true,false]:
		var crossing = World.new({"rows":["HbLLE"],"dir":Vector2i.RIGHT})
		board.sync(crossing,1,reduced)
		crossing.step()
		board.sync(crossing,.2,reduced)
		if (board.pools.texture.get_image().get_pixel(3,1).r < .5) != reduced:
			printerr("FAIL lava should remain until the stone lands, unless motion is reduced")
			quit(1)
			return
		board.sync(crossing,.9,reduced)
		mask = board.pools.texture.get_image()
		if mask.get_pixel(3,1).r > .5 or mask.get_pixel(4,1).r < .5:
			printerr("FAIL cooled tile does not match pool mask")
			quit(1)
			return
	var regions := {}
	for id in Biomes.DATA:
		var sample = World.new({"biome":id,"rows":["H!T>~E"],"dir":Vector2i.RIGHT})
		board.sync(sample,1,false)
		if board.biome.fruits.size() != 12 or board.biome.walls.size() != 3:
			printerr("FAIL biome variety ", id)
			quit(1)
			return
		for slot in board.biome.devices.keys() + board.biome.fruits + board.biome.walls:
			var region: Rect2 = board._region(slot)
			if regions.has(region) or not Rect2(Vector2.ZERO,board.Marks.get_size()).encloses(region):
				printerr("FAIL duplicate or missing glyph ",id," ",slot)
				quit(1)
				return
			regions[region] = true
		if board.fruit_marks[Vector2i.RIGHT] != Biomes.SHIELD:
			printerr("FAIL shield rotation ",id)
			quit(1)
			return
		sample.step()
		board.sync(sample,1,true)
		await process_frame
	var first = preload("res://levels/catalog.gd").all()[0]
	var seen := {}
	for attempt in 4:
		var opening = World.new(first)
		board.sync(opening,1,false)
		var assigned: Dictionary = board.fruit_marks.duplicate()
		if assigned.size() != 3 or not first.require_food:
			printerr("FAIL opening fruit count")
			quit(1)
			return
		for glyph in assigned.values():
			seen[glyph] = true
		for letter in first.solution:
			opening.step(Turns.decode(letter))
			board.sync(opening,1,false)
			if board.fruit_marks != assigned or opening.exit_open() != opening.food.is_empty():
				printerr("FAIL fruit changed or exit unlocked early")
				quit(1)
				return
	if seen.size() != board.biome.fruits.size():
		printerr("FAIL fruit rotation")
		quit(1)
		return
	var original: Dictionary = board.biome
	var forest = preload("res://levels/catalog.gd").all("forest")[0]
	var berries := {}
	for attempt in 4:
		var puzzle = World.new(forest)
		board.sync(puzzle, 1, attempt == 1)
		if board.biome.snake == original.snake or board.biome.floor == original.floor or board.biome.walls == original.walls:
			printerr("FAIL forest terrain")
			quit(1)
			return
		for glyph in board.fruit_marks.values():
			if glyph in original.fruits or glyph not in board.biome.fruits:
				printerr("FAIL forest food")
				quit(1)
				return
			berries[glyph] = true
		await process_frame
	board.sync(World.new(first), 1, false)
	if berries.size() != Biomes.DATA.forest.fruits.size() or board.biome != original:
		printerr("FAIL berry rotation or default biome restoration")
		quit(1)
		return
	for reduced in [false,true]:
		var cycle = World.new({"rows":["ooH............E","...T....T......."],"dir":Vector2i.RIGHT})
		board.sync(cycle,1,reduced)
		for tick in range(1,12):
			cycle.step()
			for fraction in [0.0,0.5,1.0]:
				board.sync(cycle,fraction,reduced)
				var expected_count := 2 if tick % 6 == 4 and fraction == 0.0 and not reduced else 0
				if board.effects.size() != expected_count or board.effects.any(func(fx): return fx.type != "spikes"):
					printerr("FAIL trap pulse at tick ",tick," fraction ",fraction)
					quit(1)
					return
				board.effects.clear()
	for row in ["ooH...TE", "ooH.T.E"]:
		var trap = World.new({"rows":[row],"dir":Vector2i.RIGHT})
		board.sync(trap,1,false)
		for tick in 4:
			trap.step()
			board.sync(trap,1,false)
		var expected := Vector2(600,50) if row == "ooH...TE" else Vector2(450,50)
		if board.impact_position() != expected or board.effects.back().pos != expected:
			printerr("FAIL spike impact position ",row)
			quit(1)
			return
	for row in ["oHP.DE", "oHbP.DE"]:
		var circuit = World.new({"rows":[row],"dir":Vector2i.RIGHT})
		var plate := Vector2i(row.find("P"),0)
		board.sync(circuit,1,false)
		circuit.step()
		for part in [0.0, 0.4, 1.0]:
			board.sync(circuit,part,false)
			if not is_equal_approx(board.plate_depth(plate), smoothstep(0.12,0.68,part)):
				printerr("FAIL plate travel ",row)
				quit(1)
				return
		board.sync(circuit,0,true)
		if board.plate_depth(plate) != 1.0:
			printerr("FAIL reduced motion plate state")
			quit(1)
			return
		if row.contains("b"):
			if board.seated_fraction(plate) != 1.0:
				printerr("FAIL reduced motion puck seating")
				quit(1)
				return
			for part in [0.0, 0.75, 0.875, 1.0]:
				board.sync(circuit, part, false)
				if not is_equal_approx(board.seated_fraction(plate), smoothstep(.75, 1.0, part)):
					printerr("FAIL puck arrival ", part)
					quit(1)
					return
				await process_frame
			circuit.step()
			for part in [0.0, 0.125, 0.25, 1.0]:
				board.sync(circuit, part, false)
				if not is_equal_approx(board.seated_fraction(plate + Vector2i.RIGHT), 1.0 - smoothstep(0.0, .25, part)):
					printerr("FAIL puck departure ", part)
					quit(1)
					return
				await process_frame
	# Current particles only recycle when invisible. Internal tile seams
	# must stay at full opacity in either direction.
	for span in [100.0, 200.0, 300.0]:
		for distance in [0.0, span]:
			if board.flow_alpha(distance,span) != 0.0:
				printerr("FAIL visible current reset")
				quit(1)
				return
		for distance in range(50,int(span),50):
			if board.flow_alpha(distance,span) != 1.0:
				printerr("FAIL current faded inside run")
				quit(1)
				return
	board.reduced = false
	var last_blink: float = board.blink_amount(4.5)
	for frame in range(1,25):
		var blink: float = board.blink_amount(4.5+frame/60.0)
		if absf(blink-last_blink) > .27:
			printerr("FAIL abrupt blink at frame ",frame)
			quit(1)
			return
		last_blink = blink
	board.reduced = true
	if board.blink_amount(4.67) != 0.0:
		printerr("FAIL reduced motion blink")
		quit(1)
		return
	board.reduced = false
	# Check continuous rim rotation through a full revolution.
	for index in board.PORTAL_PAIRS.length():
		var prev := board.rim_angle(index, 0.0)
		var velocity := board.rim_angle(index, 1.0)
		for frame in range(1, 481):
			var angle := board.rim_angle(index, frame / 60.0)
			if not is_equal_approx(angle - prev, velocity / 60.0) or velocity == 0.0:
				printerr("FAIL portal rotation at frame ", frame)
				quit(1)
				return
			prev = angle
	var crossing = World.new({"rows":["ooH..A#B....E"],"dir":Vector2i.RIGHT})
	var mouth := Vector2i(5,0)
	board.sync(crossing,1,false)
	var openings := [board.aperture(mouth)]
	for i in 7:
		crossing.step()
		for part in [0.0, 0.5, 1.0]:
			board.sync(crossing,part,false)
			var amount := board.aperture(mouth)
			if amount != board.aperture(crossing.portals[mouth]) or (part == 0.0 and not is_equal_approx(amount, openings.back())):
				printerr("FAIL aperture continuity at tick ", crossing.tick)
				quit(1)
				return
			openings.append(amount)
	if openings[0] != 0.0 or not (0 < openings[3] and openings[3] < openings[6]) or openings.slice(6,17).min() != 1.0 or openings[-1] != 0.0:
		printerr("FAIL aperture approach, transit or release ", openings)
		quit(1)
		return
	var samples := 0
	var layouts := preload("res://levels/catalog.gd").all()
	for id in Biomes.DATA:
		for pair in ["AB","CF"]:
			layouts.append({"biome":id,"rows":["H%s#%s.E" % [pair[0],pair[1]]],"dir":Vector2i.RIGHT,"solution":"R.."})
	for level in layouts:
		var w = World.new(level)
		board.sync(w,1,false)
		if level.has("title") and not w.walls.is_empty():
			if not board.wall_texture:
				printerr("FAIL missing terrain ", level.title)
				quit(1)
				return
			var pixels: Image = board.wall_texture.get_image()
			var extended: Image = load(board.wall_texture.resource_path.replace("/terrain/", "/horizon/")).get_image()
			var unit := Vector2(extended.get_size()) / Vector2(w.width+12,w.height+12)
			for y in w.height:
				for x in w.width:
					var wide_center := Vector2i(Vector2(x+6.5,y+6.5)*unit)
					if (extended.get_pixelv(wide_center).a > .5) != w.walls.has(Vector2i(x,y)):
						printerr("FAIL extended terrain footprint ", level.title, " ", x, ",", y)
						quit(1)
						return
					var center := Vector2(x + 0.5, y + 0.5) * Vector2(pixels.get_size()) / Vector2(w.width, w.height)
					if (pixels.get_pixelv(Vector2i(center)).a > 0.5) != w.walls.has(Vector2i(x,y)):
						printerr("FAIL terrain footprint ", level.title, " ", x, ",", y)
						quit(1)
						return
			# Exposed edges leave room for neighboring devices. Shared edges
			# stay solid. Ignore the translucent shadow beneath the bottom lip.
			var cell_size := Vector2(pixels.get_size()) / Vector2(w.width, w.height)
			for cell in w.walls:
				for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var offset := Vector2(direction) * Vector2(.45, .47)
					var sample := (Vector2(cell) + Vector2(.5, .47) + offset) * cell_size
					var solid := pixels.get_pixelv(Vector2i(sample)).a > .7
					if solid != w.walls.has(cell + direction):
						printerr("FAIL wall spacing ", level.title, " ", cell, " ", direction)
						quit(1)
						return
		await process_frame
		for c in level.solution:
			w.step(Turns.decode(c))
			if w.doors.has(w.body[0]) and board.gate_axis(w.body[0]).cross(Vector2(w.dir)) != 0.0:
				printerr("FAIL gate rails cross the route in ",level.title)
				quit(1)
				return
			for t in [0.04,0.49,0.68,1.0]:
				# Exercise the accessibility overlays during movement and at rest.
				board.colorblind = t == 0.68 or t == 1.0
				board.sync(w,t,false)
				await process_frame
				samples += 1
			board.colorblind = false
		if w.status != "won":
			printerr("FAIL draw route ",level.rows)
			quit(1)
			return
		for progress in [.1,.45,.95,1.0]:
			board.dive = progress
			board.queue_redraw()
			await process_frame
	print("Board interpolation — %d samples" % samples)
	quit()
