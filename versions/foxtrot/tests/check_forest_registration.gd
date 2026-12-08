extends SceneTree
## Compare the Forest artwork layouts with the live campaign scenes.

const Game := preload("res://game/sluice/play/sluice_game.gd")
const Flow := Game.SceneFlow
const Session := Game.Session
const LAYOUT_ROOT := "res://art/source/full-maps/forest-kit-v1/"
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
	for name: String in MAPS:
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
		var result := change_scene_to_file(MAPS[name])
		if result != OK:
			_fail("%s: cannot open scene (error %s)." % [name, result])
			continue
		await scene_changed
		var game := current_scene as Game
		if game == null:
			_fail("%s: scene does not use the game controller." % name)
			continue
		game.set_physics_process(false)
		_check_layout(name, layout, game)
		_check_walkability(name, game.session)
	if not _failed:
		print("PASS: Forest artwork anchors and walkability match the five live campaign maps.")
	quit(1 if _failed else 0)


func _check_layout(name: String, layout: Dictionary, game: Game) -> void:
	var session := game.session
	_expect_cell(name, "board", layout.get("board"), session.board_size)
	_expect_cell(name, "start", layout.get("start"), session.cells[0])
	_expect_cell(name, "exit", layout.get("exit"), session.door_cell)
	if layout.has("key"):
		_expect_cell(name, "key", layout.key, session.key_cell)
	else:
		_check(session.key_cell == Session.NO_FRUIT, "%s: unexpected gameplay key." % name)
	if layout.has("vortices"):
		var vortices: Variant = layout.vortices
		if not vortices is Array or vortices.size() != 2:
			_fail("%s: vortices must contain two cells." % name)
		else:
			_expect_cell(name, "blue vortex", vortices[0], session.blue_vortex)
			_expect_cell(name, "amber vortex", vortices[1], session.amber_vortex)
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
	_check_channel(name, layout, game)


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
