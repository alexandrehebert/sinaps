extends RefCounted

const VIEW_SIZE := Vector2i(600, 730)
const CREAM := Color("fae7b7")
const GOLD := Color("c69554")


static func fit_window(window: Window) -> void:
	window.content_scale_size = VIEW_SIZE
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL


static func style_action(button: Button) -> void:
	button.add_theme_stylebox_override("normal", style(Color("803e42"), GOLD, 2))
	button.add_theme_stylebox_override("hover", style(Color("994c4c"), CREAM, 2))
	button.add_theme_stylebox_override("pressed", style(Color("693336"), GOLD, 2))
	button.add_theme_stylebox_override("focus", focus_style())


static func focus_style() -> StyleBoxFlat:
	var style := style(Color.TRANSPARENT, CREAM, 2)
	style.draw_center = false
	style.set_expand_margin_all(3)
	return style


static func style(fill: Color, edge: Color, border: int, top_padding := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(9)
	style.content_margin_top = top_padding
	return style
