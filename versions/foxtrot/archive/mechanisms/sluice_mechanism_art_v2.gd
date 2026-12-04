extends "res://game/sluice/play/sluice_game.gd"
## Stage both mechanism states on the compact board with the live player art.

const ATLAS := preload("res://archive/art/runtime/debug/mechanisms-v2/mechanisms.png")
const FRAME_SIZE := Vector2i(136, 144)
const ANCHOR := Vector2(68, 94)
const PLACEMENTS := [
	Vector2(5, 2), # Exit threshold.
	Vector2(1, 3), # Spike grate.
	Vector2(3, 3), # Briar.
	Vector2(6, 3), # Steam vent.
	Vector2(4, 7), # Pressure plate.
	Vector2(6, 5), # Diamond gate.
	Vector2(1, 6.5), # Bridge over the seam.
	Vector2(4, 5), # Key pickup.
]
const FIRST_VIEW_COLUMNS := [0, 1, 0, 1, 0, 0, 1, 0]

var _alternate := false
var _props: Array[Sprite2D] = []


func _ready() -> void:
	super._ready()
	set_physics_process(false)
	_portals.hide()
	_floor_material.set_shader_parameter(&"floor_vortices", false)
	session.fruit = Vector2i(7, 1)
	_forage_time = ENTRANCE_SECONDS
	_refresh_forage()
	for cell: Vector2 in PLACEMENTS:
		var sprite := Sprite2D.new()
		sprite.texture = ATLAS
		sprite.region_enabled = true
		sprite.region_filter_clip_enabled = true
		sprite.centered = false
		sprite.position = ((cell + Vector2(0.5, 0.5)) * Session.CELL_SIZE).round() - ANCHOR
		_board.add_child(sprite)
		_board.move_child(sprite, snake.get_index())
		_props.append(sprite)
	$Title.text = "Foxtrot · Sluice"
	_show_state()


func _refresh_status() -> void:
	_score.text = "Exit open" if _alternate else "Find the key"
	_status.text = "Space Compare    ·    F1 Debug"


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_LEFT, KEY_RIGHT, KEY_SPACE:
			_alternate = not _alternate
			_show_state()
		KEY_F1:
			get_viewport().set_input_as_handled()
			SceneFlow.return_to_debug(get_tree())
			return
		_:
			return
	get_viewport().set_input_as_handled()


func _show_state() -> void:
	for row in _props.size():
		var column: int = FIRST_VIEW_COLUMNS[row]
		if _alternate:
			column = 1 - column
		_props[row].region_rect = Rect2(Vector2i(column, row) * FRAME_SIZE, FRAME_SIZE)
	_refresh_status()
