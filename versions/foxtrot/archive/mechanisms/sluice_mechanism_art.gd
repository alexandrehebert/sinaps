extends "res://game/sluice/play/sluice_game.gd"
## Inspect registered art at the continuous player's native pixel pitch.

const ATLAS := preload("res://archive/art/runtime/debug/mechanisms-v1/mechanisms.png")
const INDEX_PATH := "res://archive/art/runtime/debug/mechanisms-v1/manifest.json"
const PAGES := [
	"Mechanisms on the board", "Traps · idle, warning, active, retreat",
	"Buttons and gates · released and engaged", "Crossings, boulder and water lock",
	"Sluice props", "Portals and exit · dormant", "Portals and exit · charging",
	"Portals and exit · open", "Portals and exit · alternate open frame",
]
const SHEET_CELLS := [
	Vector2i(0, 1), Vector2i(2, 1), Vector2i(4, 1), Vector2i(6, 1),
	Vector2i(0, 3), Vector2i(2, 3), Vector2i(4, 3), Vector2i(6, 3),
	Vector2i(0, 5), Vector2i(2, 5), Vector2i(4, 5), Vector2i(6, 5),
]
const PORTAL_CELLS := [Vector2i(1, 2), Vector2i(5, 2), Vector2i(3, 5)]
const BUTTON_CELLS := [
	Vector2i(0, 1), Vector2i(2, 1), Vector2i(4, 1), Vector2i(6, 1),
	Vector2i(1, 4), Vector2i(5, 4),
]
const CROSSING_CELLS := [
	Vector2i(1, 3), Vector2i(3, 3), Vector2i(5, 2), Vector2i(6, 4),
	Vector2i(2, 6), Vector2i(5, 6),
]
const SHOWCASE := {
	"teal-waygate-3": Vector2i(1, 2),
	"ember-waygate-3": Vector2i(6, 2),
	"spikes-warning": Vector2i(2, 3),
	"steam-active": Vector2i(0, 3),
	"gate-open": Vector2i(5, 4),
	"bridge-deployed": Vector2i(6, 7),
	"toggle-on": Vector2i(4, 6),
	"plate-raised": Vector2i(2, 7),
	"lantern": Vector2i(7, 4),
	"groove-boulder": Vector2i(1, 6),
}

var page := 0
var _frames: Array
var _by_id := {}
var _mechanisms := Node2D.new()
var _mechanism_ink := ShaderMaterial.new()


func _ready() -> void:
	super._ready()
	set_physics_process(false)
	session.fruit = Session.NO_FRUIT
	_refresh_forage()
	_mechanism_ink.shader = Art.INK_SHADER
	_mechanism_ink.set_shader_parameter("source_body_ink", true)
	var bounds := _board.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, _board.size)
	# CanvasGroup can draw its rim past the Control's child clip.
	_mechanism_ink.set_shader_parameter("clip_rect", Vector4(bounds.position.x, bounds.position.y, bounds.end.x, bounds.end.y))
	_board.add_child(_mechanisms)
	_board.move_child(_mechanisms, snake.get_index())
	_frames = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH)).frames
	for entry: Dictionary in _frames:
		_by_id[entry.id] = entry
	$Title.text = "Foxtrot · Mechanism art"
	_score.add_theme_font_size_override("font_size", 14)
	select_page(0)


func select_page(request: int) -> void:
	page = posmod(request, PAGES.size())
	_status.text = "%s   ·   ← →   ·   F1 Debug" % PAGES[page]
	_score.text = "%d / %d" % [page + 1, PAGES.size()]
	snake.visible = page == 0
	_show_mechanisms()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_LEFT:
			select_page(page - 1)
		KEY_RIGHT:
			select_page(page + 1)
		KEY_HOME:
			select_page(0)
		KEY_F1:
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())
			return
		_:
			return
	get_viewport().set_input_as_handled()


func _show_mechanisms() -> void:
	for mechanism in _mechanisms.get_children():
		_mechanisms.remove_child(mechanism)
		mechanism.queue_free()
	match page:
		0:
			for id: String in SHOWCASE:
				_add_mechanism(_by_id[id], SHOWCASE[id])
		1:
			_add_range(0, SHEET_CELLS)
		2:
			_add_range(24, BUTTON_CELLS)
		3:
			_add_range(30, CROSSING_CELLS)
		4:
			_add_range(36, SHEET_CELLS)
		_:
			for family in range(PORTAL_CELLS.size()):
				_add_mechanism(_frames[12 + family * 4 + page - 5], PORTAL_CELLS[family])


func _add_range(first: int, cells: Array) -> void:
	for index in range(cells.size()):
		_add_mechanism(_frames[first + index], cells[index])


func _add_mechanism(entry: Dictionary, cell: Vector2i) -> void:
	# Each prop keeps its own rim when neighboring art overlaps on the board.
	var outline := CanvasGroup.new()
	outline.material = _mechanism_ink
	outline.fit_margin = 3.0
	outline.clear_margin = 4.0
	var sprite := Sprite2D.new()
	sprite.texture = ATLAS
	sprite.region_enabled = true
	sprite.region_rect = Rect2(entry.region[0], entry.region[1], entry.region[2], entry.region[3])
	sprite.centered = false
	sprite.position = Session.cell_center(cell).round() - Vector2(entry.anchor[0], entry.anchor[1])
	outline.add_child(sprite)
	_mechanisms.add_child(outline)
