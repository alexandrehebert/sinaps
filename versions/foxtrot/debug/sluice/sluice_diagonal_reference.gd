extends RefCounted
## Artwork and static layers for the registered diagonal pose.

const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const ART := "res://debug/sluice/art/"

var _layers: Array[Texture2D]
var _artwork: Texture2D
var _flip := false


func _init(route: Routes.Id, texture_loader: Callable = ResourceLoader.load) -> void:
	var facings: Array = Routes.ROUTES[route].facings
	var name: String = facings[1]
	if facings[0] == "up" or facings[2] == "up":
		if facings[0] == "up":
			name = "from-" + name
		_layers = [texture_loader.call(ART + name + "-floor-shadow.png"), texture_loader.call(ART + name + "-sprite.png")]
		_artwork = texture_loader.call(ART + name + "-artwork.png")
	else:
		var source := "diagonal-right-reference.png"
		if facings[2] == "down":
			source = "diagonal-%s-down-reference.png" % facings[0]
		_layers = [texture_loader.call(ART + source)]
		_flip = route == Routes.Id.DOWN_LEFT


func draw_layers() -> Node2D:
	var root := Node2D.new()
	for texture in _layers:
		var layer := Sprite2D.new()
		layer.texture = texture
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.centered = false
		layer.flip_h = _flip
		root.add_child(layer)
	return root


func authored_image() -> Image:
	return _artwork.get_image() if _artwork != null else null


func artwork_image(floor: Image) -> Image:
	var authored := authored_image()
	if authored != null:
		return authored
	var result: Image = floor.duplicate()
	result.convert(Image.FORMAT_RGBA8)
	var layer := _layers[0].get_image()
	layer.convert(Image.FORMAT_RGBA8)
	if _flip:
		layer.flip_x()
	# The registered floor is opaque. Round each blended channel to the
	# nearest byte, matching the offline native artwork review.
	var pixels := result.get_data()
	var source := layer.get_data()
	for offset in range(0, source.size(), 4):
		var alpha := source[offset + 3]
		if alpha == 0:
			continue
		for channel in range(3):
			var index := offset + channel
			pixels[index] = roundi((source[index] * alpha + pixels[index] * (255 - alpha)) / 255.0)
	return Image.create_from_data(result.get_width(), result.get_height(), false, Image.FORMAT_RGBA8, pixels)
