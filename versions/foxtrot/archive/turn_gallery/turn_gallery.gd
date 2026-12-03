extends Node2D
## Isolated rehearsal stage for all eight legal quarter turns.

const Path = preload("res://archive/turn_gallery/turn_gallery_path.gd")
const FLOOR: Texture2D = preload("res://archive/art/runtime/sluice-b-floor-v1.png")
const TILE_RECT := Rect2i(96, 42, 288, 216)
const CLIP_SECONDS := 3.4
const HOLD_START := 0.34
const HOLD_END := 0.42
const TURNS: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 0),
	Vector2i(0, 3), Vector2i(3, 2), Vector2i(2, 1), Vector2i(1, 0),
]
const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const DIRECTION_NAMES := ["East", "South", "West", "North"]
@onready var snake = $SnakeRenderer
@onready var title: Label = $Heading
var frame_pose: Dictionary
var show_grid := false
var dressed := true
var paused := false
var _turn_index := 0
var _time := 0.0
var _tiles: Array[AtlasTexture] = []

func _ready() -> void:
	get_window().content_scale_size = Vector2i(480, 300)
	var tile := int(Path.CELL)
	for index in range(FLOOR.get_width() / tile):
		var region := AtlasTexture.new()
		region.atlas = FLOOR
		region.region = Rect2(index * tile, 0, tile, tile)
		region.filter_clip = true
		_tiles.append(region)
	seek(0, 0.0)

func _process(delta: float) -> void:
	if not paused:
		var elapsed := _time + delta
		var next := floori(elapsed / CLIP_SECONDS)
		seek(posmod(_turn_index + next, TURNS.size()), fposmod(elapsed, CLIP_SECONDS))

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_SPACE:
			paused = not paused
		KEY_LEFT:
			seek(posmod(_turn_index - 1, TURNS.size()), 0.0)
		KEY_RIGHT:
			seek(posmod(_turn_index + 1, TURNS.size()), 0.0)
		KEY_R:
			seek(_turn_index, 0.0)
		KEY_B:
			dressed = not dressed
			seek(_turn_index, _time)
		KEY_G:
			show_grid = not show_grid
			queue_redraw()
		_:
			return
	get_viewport().set_input_as_handled()

func seek(index: int, seconds: float) -> void:
	_turn_index = index
	_time = clampf(seconds, 0.0, CLIP_SECONDS)
	var turn := TURNS[index]
	var progress := clampf(inverse_lerp(HOLD_START, CLIP_SECONDS - HOLD_END, _time), 0.0, 1.0)
	frame_pose = Path.pose(DIRECTIONS[turn.x], DIRECTIONS[turn.y], progress)
	snake.update_pose(frame_pose.points, frame_pose.heading, frame_pose.travel, dressed)
	title.text = "%02d / %02d   %s → %s" % [index + 1, TURNS.size(),
		DIRECTION_NAMES[turn.x], DIRECTION_NAMES[turn.y]]
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 300), Color("362522"))
	if _tiles.is_empty():
		return
	# Fill beyond the 12 × 9 board so the raised head and its shadow have room.
	for row in range(-1, 10):
		for column in range(-4, 16):
			var point := Vector2(TILE_RECT.position) + Vector2(column, row) * Path.CELL
			var sample := posmod(column * 13 + row * 7 + column * row * 3, _tiles.size())
			draw_texture(_tiles[sample], point, Color(0.94, 0.88, 0.86) if row % 2 == 0 else Color.WHITE)
			draw_rect(Rect2(point, Vector2(Path.CELL, 1)), Color(0.38, 0.20, 0.15, 0.52))
			draw_rect(Rect2(point, Vector2(1, Path.CELL)), Color(0.47, 0.28, 0.19, 0.43))
	if show_grid and not frame_pose.is_empty():
		for cell: Vector2i in frame_pose.cells:
			var corner := Path.cell_center(cell) - Vector2.ONE * Path.CELL / 2.0
			draw_rect(Rect2(corner + Vector2.ONE, Vector2.ONE * (Path.CELL - 2.0)),
				Color(0.99, 0.88, 0.49, 0.88), false, 1.0)
	draw_rect(Rect2(0, 0, 480, 26), Color("322322"))
	draw_rect(Rect2(0, 276, 480, 24), Color("322322"))
	draw_rect(Rect2(0, 26, 480, 1), Color("714b32"))
	draw_rect(Rect2(0, 276, 480, 1), Color("714b32"))
