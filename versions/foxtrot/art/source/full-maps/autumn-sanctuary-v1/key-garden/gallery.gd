extends Node2D
## Native-scale lookup of runtime textures. Mount under a 1420 × 940 viewport.
const ROOT := "res://debug/sluice/autumn/maple/key_garden/sprites/"
const ROWS := [
	["maple", "arch", "crest", "lamp_base", "lamp_cap"],
	["wall", "masonry", "pillar", "stones", "panel_left", "panel_right", "seal_left", "seal_right"]
]
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var base := ColorRect.new()
	base.color = Color("#453130")
	base.size = Vector2(1420, 940)
	add_child(base)
	_label("THE KEY     /     LANTERN GARDEN     •     1×", 48, 44, 26)
	for index in ROWS.size():
		var row: Array = ROWS[index]
		var y: int = [578, 852][index]
		var width := 0
		for id in row:
			width += maxi(104, load(ROOT + id + ".png").get_width())
		var gap := floori(float(1324 - width) / (row.size() - 1))
		var x := 48
		for id in row:
			var part := Sprite2D.new()
			part.texture = load(ROOT + id + ".png")
			part.centered = false
			part.position = Vector2(x, y - part.texture.get_height())
			add_child(part)
			_label(id, x, y + 14, 16)
			x += maxi(104, part.texture.get_width()) + gap

func _label(title: String, x: int, y: int, size_px: int) -> void:
	var label := Label.new()
	label.text = title
	label.position = Vector2(x,y)
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", Color("#ffdfa0"))
	add_child(label)
