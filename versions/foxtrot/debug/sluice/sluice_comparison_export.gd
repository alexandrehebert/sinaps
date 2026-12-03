extends RefCounted
## Composes native-sized comparison images for PNG export.

const Layout := preload("res://game/sluice/sluice_turn_layout.gd")
const NATIVE := Layout.PANEL_SIZE.x
const DIFF_BG := Color(0.075, 0.088, 0.105)
const DIFF_FG := Color(1.0, 0.62, 0.37)


static func playback(live: Image, guide: Image) -> Image:
	live.convert(Image.FORMAT_RGBA8)
	if guide != null:
		guide.convert(Image.FORMAT_RGBA8)
		live.blend_rect(guide, Rect2i(Vector2i.ZERO, Layout.PANEL_SIZE), Vector2i.ZERO)
	return live


static func comparison(artwork: Image, reconstruction: Image, live: Image, guide: Image, gain: float) -> Image:
	artwork.convert(Image.FORMAT_RGBA8)
	reconstruction.convert(Image.FORMAT_RGBA8)
	live.convert(Image.FORMAT_RGBA8)
	if guide != null:
		guide.convert(Image.FORMAT_RGBA8)
	var panes := [artwork, reconstruction, live, _render_diff(artwork, live, gain)]
	var image := Image.create_empty(NATIVE * 2, NATIVE * 2, false, Image.FORMAT_RGBA8)
	var region := Rect2i(Vector2i.ZERO, Layout.PANEL_SIZE)
	for index in range(panes.size()):
		var origin := Vector2i((index % 2) * NATIVE, (index / 2) * NATIVE)
		image.blit_rect(panes[index], region, origin)
		if guide != null:
			image.blend_rect(guide, region, origin)
	return image


static func _render_diff(artwork: Image, live: Image, gain: float) -> Image:
	var before := artwork.get_data()
	var after := live.get_data()
	var palette: Array[Color] = []
	for delta in range(256):
		palette.append(DIFF_BG.lerp(DIFF_FG, minf(1.0, gain * delta / 255.0)))
	for index in range(0, after.size(), 4):
		var delta := maxi(absi(before[index] - after[index]),
			maxi(absi(before[index + 1] - after[index + 1]), absi(before[index + 2] - after[index + 2])))
		var color: Color = palette[delta]
		after[index] = color.r8
		after[index + 1] = color.g8
		after[index + 2] = color.b8
	return Image.create_from_data(NATIVE, NATIVE, false, Image.FORMAT_RGBA8, after)
