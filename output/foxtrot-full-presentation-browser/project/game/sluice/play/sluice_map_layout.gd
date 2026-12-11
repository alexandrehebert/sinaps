extends RefCounted
## Board geometry and authored markers, independent of mutable run state.
## The session owns the mutable run, including remaining forage and plate state.

const Forage := preload("res://game/sluice/play/sluice_forage_catalog.gd")
const NO_CELL := Vector2i(-1, -1)
const VORTEX_SIZE := Vector2i(36, 7)
const VORTEX_CHASM := Vector2i(16, 20)
const VORTEX_BLUE := Vector2i(13, 3)
const VORTEX_AMBER := Vector2i(22, 3)
const VORTEX_KEY := Vector2i(27, 5)
const VORTEX_DOOR := Vector2i(33, 1)
const VORTEX_ROCKS := [Rect2i(28, 0, 8, 1), Rect2i(29, 1, 4, 1)]
const KEY_SIZE := Vector2i(9, 8)
const FIRST_BITES_SIZE := Vector2i(13, 9)
const PORTAL_SIZE := Vector2i(15, 7)
const PORTAL_CHASM := Vector2i(6, 8)
const FIRST_BITES_FOOD := [Forage.Item.BERRIES, Forage.Item.CRABAPPLE, Forage.Item.PEAR]
const NUMBERED_FOOD := [Forage.Item.BERRIES, Forage.Item.CRABAPPLE, Forage.Item.PEAR,
	Forage.Item.FIG, Forage.Item.CHERRIES]
const START_CELLS: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 5), Vector2i(1, 5), Vector2i(0, 5)]
const TURNED_START_OFFSETS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(-2, 0), Vector2i(-2, 1)]
const FIRST_FRUIT := Vector2i(5, 5)

enum ExitObjective { KEY, FORAGE, PLATES }

var size := Vector2i.ZERO
var chasm := Vector2i.ZERO
var start_cell := NO_CELL
var door_cell := NO_CELL
var key_cell := NO_CELL
var blue_cell := NO_CELL
var amber_cell := NO_CELL
var pressure_plates: Array[Vector2i] = []
var forage: Dictionary[Vector2i, int] = {}
var initial_cells: Array[Vector2i] = START_CELLS.duplicate()
var initial_fruit := FIRST_FRUIT
var initial_bend_start := 0.0
var opening_look := false
var randomized_forage := false
var random_fruit_enabled := true
var exit_requires_forage := false
var fruit_growth := 1
var single_map_fruit := false
var forage_habitat := Forage.Habitat.FOREST
var _rows: PackedStringArray
var _arena_spans: Array = []
var _blocked_rects: Array[Rect2i] = []


func _init(rows: PackedStringArray) -> void:
	_rows = rows
	if _rows.is_empty():
		return
	size = Vector2i(_rows[0].length(), _rows.size())
	start_cell = _first_cell("S")
	set_straight_start(start_cell - START_CELLS[0])
	door_cell = _first_cell("E")
	key_cell = _first_cell("K")
	blue_cell = _first_cell("B")
	amber_cell = _first_cell("A")
	for y in _rows.size():
		for x in _rows[y].length():
			if _rows[y][x] == "P":
				pressure_plates.append(Vector2i(x, y))
	# The order matters when the session picks from equally eligible food cells.
	for index in NUMBERED_FOOD.size():
		var cell := _first_cell(str(index + 1))
		if cell != NO_CELL:
			forage[cell] = NUMBERED_FOOD[index]


func has_rows() -> bool:
	return not _rows.is_empty()


func configure_vortex_riff() -> void:
	size = VORTEX_SIZE
	chasm = VORTEX_CHASM
	blue_cell = VORTEX_BLUE
	amber_cell = VORTEX_AMBER
	key_cell = VORTEX_KEY
	door_cell = VORTEX_DOOR
	start_cell = Vector2i(2, blue_cell.y)
	initial_fruit = Vector2i(5, 3)
	_blocked_rects.assign(VORTEX_ROCKS)
	set_turned_start(start_cell)


func configure_intro(kind: String) -> void:
	match kind:
		"forage":
			size = FIRST_BITES_SIZE
			@warning_ignore("integer_division")
			door_cell = Vector2i(size.x / 2, -1)
			start_cell = Vector2i(2, size.y - 1)
			randomized_forage = true
			random_fruit_enabled = false
			exit_requires_forage = true
			set_turned_start(start_cell, true)
		"key":
			size = KEY_SIZE
			@warning_ignore("integer_division")
			door_cell = Vector2i(size.x / 2, -1)
			key_cell = Vector2i(5, 5)
			start_cell = Vector2i(2, key_cell.y)
			random_fruit_enabled = false
			set_turned_start(start_cell)
		"portal":
			size = PORTAL_SIZE
			chasm = PORTAL_CHASM
			blue_cell = Vector2i(4, 3)
			amber_cell = Vector2i(9, 3)
			key_cell = Vector2i(11, 3)
			@warning_ignore("integer_division")
			door_cell = Vector2i((chasm.y + size.x) / 2, -1)
			start_cell = Vector2i(2, blue_cell.y)
			random_fruit_enabled = false
			set_turned_start(start_cell)


func set_straight_start(offset: Vector2i) -> void:
	initial_cells.assign(START_CELLS)
	for index in initial_cells.size():
		initial_cells[index] += offset
	initial_fruit = FIRST_FRUIT + offset
	initial_bend_start = 0.0
	opening_look = false


func set_turned_start(head: Vector2i, first_bites := false) -> void:
	initial_cells.assign(TURNED_START_OFFSETS)
	for index in initial_cells.size():
		initial_cells[index] += head
	if first_bites:
		initial_cells[-1] = initial_cells[-2] + Vector2i.UP
	initial_bend_start = 0.1 if first_bites else 0.0
	opening_look = true


func sample_randomized_forage(rng: RandomNumberGenerator) -> Dictionary[Vector2i, int]:
	var result: Dictionary[Vector2i, int] = {}
	# The outer fruits share one half of the clearing; the middle uses the other.
	var outer_fruit_north := rng.randi_range(0, 1) == 0
	for index in FIRST_BITES_FOOD.size():
		var north := outer_fruit_north != (index == 1)
		var column := 3 + index * 3
		var cell := Vector2i(rng.randi_range(column, column + 1),
			rng.randi_range(1, 3) if north else rng.randi_range(5, 6))
		result[cell] = FIRST_BITES_FOOD[index]
	return result


func exit_objective() -> ExitObjective:
	if not pressure_plates.is_empty():
		return ExitObjective.PLATES
	return ExitObjective.FORAGE if exit_requires_forage else ExitObjective.KEY


func configure_builtin(board_size: Vector2i, chasm_range: Vector2i,
		arena_spans: Array, blocked_rects: Array[Rect2i]) -> void:
	size = board_size
	chasm = chasm_range
	_arena_spans = arena_spans.duplicate()
	_blocked_rects.assign(blocked_rects)


func is_walkable(cell: Vector2i) -> bool:
	if has_rows():
		return Rect2i(Vector2i.ZERO, size).has_point(cell) and _rows[cell.y][cell.x] not in ["#", "E"]
	if not _arena_spans.is_empty():
		var offset := (Vector2(cell * 2 + Vector2i.ONE - size)).abs()
		for span: Vector2 in _arena_spans:
			if offset.x < span.x and offset.y < span.y:
				return true
		return false
	for rect: Rect2i in _blocked_rects:
		if rect.has_point(cell):
			return false
	return Rect2i(Vector2i.ZERO, size).has_point(cell) \
		and (cell.x < chasm.x or cell.x >= chasm.y)


func _first_cell(marker: String) -> Vector2i:
	for y in _rows.size():
		var x := _rows[y].find(marker)
		if x >= 0:
			return Vector2i(x, y)
	return NO_CELL
