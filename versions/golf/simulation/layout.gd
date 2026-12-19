extends RefCounted
## Parse a Golf board once. The world takes ownership of the parsed cell sets.

const PAIRS := ["AB", "CF"]
const SYMBOLS := "#.HoEfkABCFSPDbT<>^v~!t-XYruldiLVO@h+"
const FLOW := {"r":Vector2i.RIGHT, "u":Vector2i.UP, "l":Vector2i.LEFT, "d":Vector2i.DOWN}
const ARROWS := {"<": Vector2i.LEFT, ">": Vector2i.RIGHT, "^": Vector2i.UP, "v": Vector2i.DOWN}
const CARDINAL := [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]

var width := 0
var height := 0
var cells := {}
var portals := {}
var chain: Array[Vector2i] = []
var errors: Array[String] = []
var _title: String


func _init(level: Dictionary) -> void:
	_title = str(level.get("title", "Unnamed level"))
	var rows = level.get("rows")
	if not rows is Array or rows.is_empty() or not rows[0] is String or rows[0].is_empty():
		_error("expected nonempty rows of ASCII cells")
		return
	width = rows[0].length()
	height = rows.size()
	for symbol in SYMBOLS:
		cells[symbol] = {}
	for y in height:
		if not rows[y] is String or rows[y].length() != width:
			_error("row %d must have width %d" % [y, width])
			continue
		for x in width:
			var symbol: String = rows[y][x]
			var cell := Vector2i(x, y)
			if not cells.has(symbol):
				_error("unknown symbol '%s' at %s" % [symbol, cell])
			else:
				cells[symbol][cell] = true

	if not level.get("classic", false) is bool:
		_error("classic must be a boolean")
	elif level.get("classic", false):
		if not level.get("seed", 0) is int:
			_error("Classic seed must be an integer")
		if cells.f.size() != 1:
			_error("Classic needs exactly one fruit")
		for symbol in SYMBOLS:
			if not symbol in ".Hof" and not cells[symbol].is_empty():
				_error("Classic cannot contain %s" % symbol)
		if level.get("patrol", []) != [] or level.get("require_food", false):
			_error("Classic cannot have a patrol or exit objective")
	elif cells.E.size() != 1:
		_error("expected exactly one exit E, found %s" % [cells.E.keys()])
	for pair in PAIRS:
		var source: Dictionary = cells[pair[0]]
		var target: Dictionary = cells[pair[1]]
		if source.size() != target.size() or source.size() > 1:
			_error("expected a single %s pair, found %s and %s" % [pair, source.keys(), target.keys()])
		elif not source.is_empty():
			var a: Vector2i = source.keys()[0]
			var b: Vector2i = target.keys()[0]
			portals[a] = b
			portals[b] = a
	var beam_switch: bool = not cells.S.is_empty() and (not cells.X.is_empty() or not cells.Y.is_empty())
	var gate_controls: bool = not cells.P.is_empty() or not cells.t.is_empty() or not cells["@"].is_empty()
	if cells.D.is_empty():
		if gate_controls or (not cells.S.is_empty() and not beam_switch):
			_error("controls need a gate or emitter")
	elif not gate_controls and cells.S.is_empty():
		_error("gate needs controls")
	if not level.get("pulse",false) is bool or not level.get("rock_offset",0) is int:
		_error("expected boolean pulse and integer rock offset")
	if not cells.t.is_empty() and (not level.get("timer_moves",8) is int or level.get("timer_moves",8) < 1):
		_error("timer needs a positive move count")
	var pivots: Dictionary = cells["@"]
	if pivots.size() != cells.h.size() or pivots.size() != cells["+"].size():
		_error("each wheel needs a handle and a target")
	for pivot in pivots:
		for symbol in ["h","+"]:
			var count := 0
			for offset in CARDINAL:
				count += int(cells[symbol].has(pivot + offset))
			if count != 1:
				_error("wheel needs one adjacent " + symbol)
	for source in cells.O:
		if source.y != 0:
			_error("rockfall starts at the top edge")
	if not cells["!"].is_empty() and cells.T.is_empty():
		_error("shield fruit needs spikes")
	if not level.get("require_food", false) is bool:
		_error("require_food must be a boolean")
	elif level.get("require_food", false) and cells.f.is_empty() and cells["!"].is_empty():
		_error("require_food needs at least one food f")

	_read_spawn(level.get("dir"))
	_check_patrol(level.get("patrol", []))


func _read_spawn(facing) -> void:
	if not facing is Vector2i or not facing in CARDINAL:
		_error("expected a cardinal Vector2i dir")
		return
	if cells.H.size() != 1:
		_error("expected exactly one head H, found %s" % [cells.H.keys()])
		return

	chain.append(cells.H.keys()[0])
	var rest: Dictionary = cells.o.duplicate()
	while not rest.is_empty():
		var tip: Vector2i = chain.back()
		var found := false
		for offset in CARDINAL:
			if tip == chain[0] and offset != -facing:
				continue
			var next: Vector2i = tip + offset
			if rest.has(next):
				if found:
					_error("ambiguous body after %s" % tip)
					return
				chain.append(next)
				rest.erase(next)
				found = true
		if not found:
			_error("disconnected body or wrong dir after %s, remaining %s" % [tip, rest.keys()])
			return


func _check_patrol(path) -> void:
	if not path is Array or path.size() == 1:
		_error("expected patrol to be empty or a cyclic array of at least two cells")
		return
	var moved := false
	for i in path.size():
		var p = path[i]
		if not p is Vector2i:
			_error("patrol step %d must be a Vector2i" % i)
			return
		if not Rect2i(0, 0, width, height).has_point(p) or cells["#"].has(p) \
				or cells.D.has(p) or cells.b.has(p) or cells.S.has(p) or cells.P.has(p) or cells["~"].has(p):
			_error("patrol step %d blocked at %s" % [i, p])
		if i == 0 and p in chain:
			_error("patrol starts on snake at %s" % p)
		# Include the last-to-first edge, allowing repeated cells to slow a patrol.
		if path[i - 1] is Vector2i and path[i - 1] != p:
			moved = true
			if not (p - path[i - 1]) in CARDINAL:
				_error("patrol jumps at step %d to %s" % [i, p])
	if not path.is_empty() and not moved:
		_error("patrol never moves")


func _error(detail: String) -> void:
	errors.append("%s — %s" % [_title, detail])
