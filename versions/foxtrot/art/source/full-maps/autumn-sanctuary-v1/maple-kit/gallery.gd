extends Node2D
## Native-scale lookup of runtime textures. Mount under a 1776 × 2540 viewport.
const ROOT := "res://debug/sluice/autumn/maple/sprites/"
const ROWS := [
	["trunk_elder", "trunk_fork", "trunk_curl", "trunk_lean"],
	["crown_amber","crown_crimson","crown_rust","crown_gold","crown_garnet"],
	["crown_copper","bracken","fern","fan","frond","sedge","tuft","bush","sapling"],
	["roof","beam","arch","post_left","post_right","panel_left","panel_right","ring_left","ring_right"],
	["terrace","dais","plinth","block","column","tablet","boulder","scarlet","tangerine","honey","curled"],
	["giant_west","giant_collar","giant_east"],
	["root_west","root_east","root_runner","root_tip","moss_west","moss_east","moss_post"],
	["shade_gate","shade_tree","shade_altar","shade_leaf","shade_prop"]
]
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var base := ColorRect.new()
	base.color = Color("#453130")
	base.size = Vector2(1776, 2540)
	add_child(base)
	_label("MAPLE SANCTUARY     /     FOREST SPRITES     •     1×", 48, 44, 26)
	for index in ROWS.size():
		var row: Array = ROWS[index]
		var y: int = [472, 799, 1090, 1380, 1630, 1980, 2160, 2400][index]
		var width := 0
		for id in row:
			width += maxi(104, load(ROOT + id + ".png").get_width())
		var gap := floori(float(1680 - width) / (row.size() - 1))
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
