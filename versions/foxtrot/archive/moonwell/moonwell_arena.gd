extends Node2D

const FIELD := Rect2(96, 42, 288, 216)
const CELL := 24
const SCREEN := Rect2(0, 0, 480, 300)
const PLATE := "res://archive/art/runtime/moonwell-plate-v1.png"
const FRUIT := [
	"........oo...",
	".......oloo..",
	"......onlo...",
	".....ooao....",
	"...oorroyoo..",
	"..oyyrryypro.",
	".oyyyryypmpro",
	".oywyyyyyrror",
	".oywypypprrro",
	"..oyyppprrro.",
	"...orrrrroo..",
	"....ooooo....",
]
const FRUIT_COLORS := {
	"o": Color("252039"), "l": Color("83a95b"), "n": Color("527b59"),
	"a": Color("b07b43"), "r": Color("9c473e"), "y": Color("fab45b"),
	"p": Color("da704c"), "w": Color("ffe9a3"), "m": Color("e39053"),
}

var _backdrop: Texture2D
var _fruit: Texture2D
var _fruit_position := Vector2.ZERO
var _fruit_visible := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(PLATE):
		_backdrop = load(PLATE) as Texture2D
	var fruit_image := Image.create(13, 12, false, Image.FORMAT_RGBA8)
	for y in range(FRUIT.size()):
		for x in range(FRUIT[y].length()):
			var mark: String = FRUIT[y][x]
			if mark != ".":
				fruit_image.set_pixel(x, y, FRUIT_COLORS[mark])
	_fruit = ImageTexture.create_from_image(fruit_image)


func set_fruit(position: Vector2, visible: bool) -> void:
	if position == _fruit_position and visible == _fruit_visible:
		return
	_fruit_position = position
	_fruit_visible = visible
	queue_redraw()


func _draw() -> void:
	if _backdrop:
		draw_texture(_backdrop, Vector2.ZERO)
	else:
		draw_rect(SCREEN, Color("101d29"))
		draw_rect(FIELD.grow(3), Color("496368"))
		draw_rect(FIELD, Color("304e53"))
	for row in range(int(FIELD.size.y) / CELL):
		for column in range(int(FIELD.size.x) / CELL):
			var origin := FIELD.position + CELL * Vector2(column, row)
			if not _backdrop and (column + row) % 2 == 0:
				draw_rect(Rect2(origin, Vector2(CELL, CELL)), Color("355359"))
			# Faint plus marks show the gameplay grid through the painted stone.
			if column > 0 and row > 0:
				draw_rect(Rect2(origin + Vector2(-1, 0), Vector2(3, 1)), Color(0.69, 0.85, 0.77, 0.14))
				draw_rect(Rect2(origin + Vector2(0, -1), Vector2(1, 3)), Color(0.69, 0.85, 0.77, 0.14))
	if _fruit_visible and _fruit:
		var p := _fruit_position.floor()
		draw_rect(Rect2(p + Vector2(-6, 3), Vector2(12, 3)), Color(0.07, 0.08, 0.18, 0.45))
		draw_rect(Rect2(p + Vector2(-4, 2), Vector2(8, 2)), Color(0.06, 0.07, 0.13, 0.65))
		draw_texture(_fruit, p + Vector2(-6, -8))
