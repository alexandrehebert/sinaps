extends SceneTree
## Compare the Forest artwork layouts with the live campaign scenes.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
const LAYOUT_ROOT := "res://art/source/full-maps/forest-kit-v1/"
const KIT_RES := "res://game/sluice/art/biomes/forest-kit-v1/"
const MAPS := {
	"first-bites": Flow.PLAYER_SCENE,
	"the-key": Flow.KEY_LEVEL,
	"portal-crossing": Flow.PORTAL_LEVEL,
	"vortex-riff": Flow.VORTEX_RIFF,
	"threefold-gate": Flow.THREEFOLD_GATE,
}
const WALKABLE_ROWS := {
	"first-bites": [
		".............", ".............", ".............",
		".............", ".............", ".............",
		".............", ".............", ".............",
	],
	"the-key": [
		".........", ".........", ".........", ".........",
		".........", ".........", ".........", ".........",
	],
	"portal-crossing": [
		"......##.......", "......##.......", "......##.......",
		"......##.......", "......##.......", "......##.......",
		"......##.......",
	],
	"vortex-riff": [
		"................####........########",
		"................####.........####...",
		"................####................",
		"................####................",
		"................####................",
		"................####................",
		"................####................",
	],
	"threefold-gate": [
		"###############", "###############", "###.........###",
		"##...........##", "#.............#", "#.............#",
		"#.............#", "#.............#", "..............#",
		"#.............#", "###.........###",
	],
}

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var kit: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_ROOT + "kit.json"))
	if not kit is Dictionary or kit.get("cell_pitch") != Session.CELL_SIZE or not kit.get("maps") is Dictionary:
		_fail("The Forest kit must declare its campaign map consumers at the gameplay cell pitch.")
		quit(1)
		return
	_check(kit.maps.size() == Flow.FOREST_LEVELS.size(), "The Forest kit covers all active campaign levels.")
	# Root scenes opt into Debug scenery. Register the campaign kit in its
	# embedded presentation and check root replacements in portal traversal.
	var host := Node.new()
	root.add_child(host)
	for name: String in MAPS:
		_check("res://" + str(kit.maps.get(name, "")) == MAPS[name],
			"%s: registered kit consumer differs from the live scene." % name)
		var path := LAYOUT_ROOT + name + ".json"
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			_fail("%s: cannot read layout (error %s)." % [name, FileAccess.get_open_error()])
			continue
		var parser := JSON.new()
		if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary:
			_fail("%s: invalid layout JSON: %s." % [name, parser.get_error_message()])
			continue
		var layout: Dictionary = parser.data
		var scene := load(MAPS[name]) as PackedScene
		if scene == null:
			_fail("%s: cannot open scene." % name)
			continue
		var game := scene.instantiate() as Game
		if game == null:
			_fail("%s: scene does not use the game controller." % name)
			continue
		host.add_child(game)
		game.set_physics_process(false)
		_check_layout(name, layout, game)
		_check_walkability(name, game.session)
		_check_scenery(name, layout, game)
		game.free()
	host.free()
	if not _failed:
		print("PASS: Forest artwork anchors and walkability match the five live campaign maps.")
	quit(1 if _failed else 0)


func _check_layout(name: String, layout: Dictionary, game: Game) -> void:
	var session := game.session
	var to_board := game._board.get_global_transform().affine_inverse()
	_expect_cell(name, "board", layout.get("board"), session.board_size)
	_expect_cell(name, "start", layout.get("start"), session.cells[0])
	_expect_cell(name, "exit", layout.get("exit"), session.door_cell)
	if layout.has("key"):
		_expect_cell(name, "key", layout.key, session.key_cell)
		var key := game.get_node("Board/CourtExit/Key") as Sprite2D
		_check((to_board * key.global_position).is_equal_approx(Session.cell_center(session.key_cell)),
			"%s: the key sprite uses the gameplay cell center." % name)
	else:
		_check(session.key_cell == Session.NO_FRUIT, "%s: unexpected gameplay key." % name)
	if layout.has("vortices"):
		var vortices: Variant = layout.vortices
		if not vortices is Array or vortices.size() != 2:
			_fail("%s: vortices must contain two cells." % name)
		else:
			_expect_cell(name, "blue vortex", vortices[0], session.blue_vortex)
			_expect_cell(name, "amber vortex", vortices[1], session.amber_vortex)
			_check((to_board * game._portals.blue.global_position).is_equal_approx(Session.cell_center(session.blue_vortex))
				and (to_board * game._portals.amber.global_position).is_equal_approx(Session.cell_center(session.amber_vortex)),
				"%s: painted vortexes use the gameplay cell centers." % name)
	else:
		_check(not session.has_floor_vortices, "%s: unexpected gameplay vortices." % name)
	if layout.has("fruit"):
		_expect_cell(name, "opening fruit", layout.fruit, session.fruit)
	else:
		_check(session.fruit == Session.NO_FRUIT, "%s: opening fruit is missing from the layout." % name)
	if layout.has("plates"):
		var plates: Variant = layout.plates
		if not plates is Array or plates.size() != session.pressure_plates.size():
			_fail("%s: pressure plate counts differ." % name)
		else:
			for index in plates.size():
				_expect_cell(name, "plate %d" % (index + 1), plates[index], session.pressure_plates[index])
	else:
		_check(session.pressure_plates.is_empty(), "%s: plates are missing from the layout." % name)
	if layout.has("gate_panel"):
		if game._painted_exit == null:
			_fail("%s: painted exit is missing." % name)
		else:
			_check(game._painted_exit.position == Vector2(Vector2i(game._painted_exit.position)),
				"%s: gate panel must use whole native pixels." % name)
			_expect_cell(name, "gate panel pixels", layout.gate_panel, Vector2i(game._painted_exit.position))
	else:
		_check(game._painted_exit == null, "%s: gate panel is missing from the layout." % name)
	var door := game.get_node("Board/CourtExit/Door") as Node2D
	_check((to_board * door.global_position).is_equal_approx(session.door_ground()),
		"%s: door position differs from the gameplay sill." % name)
	_check_channel(name, layout, game)


func _check_scenery(name: String, layout: Dictionary, game: Game) -> void:
	_check(game.repeatable_floor != null and game.repeatable_floor.resource_path == KIT_RES + "floor.png"
		and game._floor.texture == game.repeatable_floor
		and game._floor_material.get_shader_parameter(&"use_repeatable_floor") == true,
		"%s: repeatable terrain must resolve from the map scene." % name)
	var scenery := game.get_node_or_null("Board/ForestScenery") as Node2D
	var front := game.get_node_or_null("Board/ForestScenery/Foreground") as Node2D
	if scenery == null or front == null:
		_fail("%s: missing the back or front Forest layer." % name)
		return
	_check(scenery.get_index() < game.snake.get_index() and scenery.z_index == game.snake.z_index
		and front.z_index == 1 and front.z_as_relative,
		"%s: forest back and front must draw below and above the actor respectively." % name)
	var back := scenery.get_children().filter(
		func(child: Node) -> bool: return child is Sprite2D and child.material == scenery.material)
	var to_board := game._board.get_global_transform().affine_inverse()
	_check_placements(name, layout.get("scenery", []), back, to_board)
	_check_placements(name, layout.get("foreground", []), front.get_children(), to_board)


func _check_placements(name: String, placements: Array, sprites: Array, to_board: Transform2D) -> void:
	if sprites.size() != placements.size():
		_fail("%s: plant layer count differs from its layout." % name)
		return
	for index in placements.size():
		var entry: Array = placements[index]
		var plant := sprites[index] as Sprite2D
		var mirror := entry.size() == 4 and bool(entry[3])
		if plant == null or plant.texture == null:
			_fail("%s: %s is missing its plant sprite." % [name, entry])
			continue
		var in_board := to_board * plant.get_global_transform()
		_check(plant.texture.resource_path == KIT_RES + "%s.png" % entry[0]
			and in_board.origin.is_equal_approx(Vector2(entry[1], entry[2]))
			and in_board.x.is_equal_approx(Vector2.LEFT if mirror else Vector2.RIGHT)
			and in_board.y.is_equal_approx(Vector2.DOWN),
			"%s: %s changed its texture, planting pivot or native proportions." % [name, entry])


func _check_channel(name: String, layout: Dictionary, game: Game) -> void:
	var landmarks: Dictionary = layout.get("landmarks", {})
	if not landmarks.has("channel"):
		_check(game._floor_material.get_shader_parameter(&"has_floor_channel") != true,
			"%s: floor channel is missing from the layout." % name)
		return
	var material := game._floor_material
	var texture: Texture2D = material.get_shader_parameter(&"ground_painting")
	_check(material.get_shader_parameter(&"has_floor_channel") == true
		and texture != null
		and texture.resource_path == "res://game/sluice/art/biomes/forest-kit-v1/%s-channel.png" % name,
		"%s: the floor must use its baked channel texture." % name)


func _check_walkability(name: String, session: Session) -> void:
	var rows: Array = WALKABLE_ROWS[name]
	if rows.size() != session.board_size.y:
		_fail("%s: walkability baseline height differs from the board." % name)
		return
	for y in rows.size():
		var row: String = rows[y]
		if row.length() != session.board_size.x:
			_fail("%s: walkability baseline width differs on row %d." % [name, y])
			continue
		for x in row.length():
			var cell := Vector2i(x, y)
			_check(session.is_walkable(cell) == (row[x] == "."),
				"%s: walkability changed at %s." % [name, cell])
	for x in range(-1, session.board_size.x + 1):
		for y in [-1, session.board_size.y]:
			_check(not session.is_walkable(Vector2i(x, y)),
				"%s: cell (%d, %d) outside the board must not be walkable." % [name, x, y])
	for y in session.board_size.y:
		for x in [-1, session.board_size.x]:
			_check(not session.is_walkable(Vector2i(x, y)),
				"%s: cell (%d, %d) outside the board must not be walkable." % [name, x, y])


func _expect_cell(name: String, label: String, value: Variant, expected: Vector2i) -> void:
	var actual: Variant = _coordinates(value)
	if actual == null:
		_fail("%s: %s must have two integer coordinates." % [name, label])
		return
	_check(actual == expected, "%s: %s artwork %s differs from gameplay %s." % [name, label, actual, expected])


func _coordinates(value: Variant) -> Variant:
	if not value is Array or value.size() != 2:
		return null
	for component in value:
		if typeof(component) not in [TYPE_INT, TYPE_FLOAT] or float(component) != float(int(component)):
			return null
	return Vector2i(int(value[0]), int(value[1]))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _fail(message: String) -> void:
	push_error(message)
	_failed = true
