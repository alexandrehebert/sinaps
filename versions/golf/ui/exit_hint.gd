extends Node2D
## One pooled marker. Only the exit arrow rotates with its pointer.

var board
var direction := Vector2.RIGHT
var unlocked := false
var glyph: int
var tint: Color
var count: int

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func display(source, group: Dictionary, unit: float) -> void:
	board = source
	position = group.point
	scale = Vector2.ONE * unit * .0064
	modulate.a = group.fade
	direction = position.direction_to(group.target)
	unlocked = group.kind == "exit"
	count = group.count
	match group.kind:
		"exit":
			glyph = board.EXIT
			tint = board.MINT
		"key":
			glyph = board.KEY
			tint = board.Biomes.KEY_COLOR
		"timer":
			glyph = board.Biomes.TIMER
			tint = board.GOLDEN
		"lever":
			glyph = board.Biomes.KNOB
			tint = board.GOLDEN
		"switch":
			glyph = board.SWITCH
			tint = board.LILAC
		"plate":
			glyph = board.PLATE
			tint = board.LILAC
		"fruit":
			glyph = board.fruit_marks[group.cell]
			tint = board.LILAC
	show()
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 57, board.biome.background, true, -1, true)
	draw_set_transform(Vector2.ZERO, direction.angle())
	draw_colored_polygon(PackedVector2Array([Vector2(48,-28),Vector2(88,0),Vector2(48,28)]),board.biome.background)
	draw_colored_polygon(PackedVector2Array([Vector2(55,-17),Vector2(79,0),Vector2(55,17)]),tint)
	if not unlocked:
		draw_set_transform(Vector2.ZERO)
	# The shadow below the tile puts the colored frame's center at (50, 47).
	var face := Rect2(-Vector2(50, 47) * .88, Vector2.ONE * 88) if unlocked else Rect2(-48,-48,96,96)
	draw_texture_rect_region(board.Marks, face, board._region(glyph))
	if count > 1:
		var dot := Vector2(-40 if direction.x >= 0 else 40, -40 if direction.y >= 0 else 40)
		draw_circle(dot,26,board.biome.background,true,-1,true)
		draw_circle(dot,21,tint,true,-1,true)
		draw_string(ThemeDB.fallback_font,dot+Vector2(-21,12),str(count),HORIZONTAL_ALIGNMENT_CENTER,42,34,board.biome.background)
