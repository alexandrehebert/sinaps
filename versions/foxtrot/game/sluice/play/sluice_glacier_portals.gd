extends Node2D
## Raised ice apertures use the floor transit pair's gameplay clock.

const ART := preload("res://game/sluice/art/biomes/snow-court-glacier-portals.png")
const APERTURES := preload("res://game/sluice/art/biomes/snow-court-glacier-apertures.png")
const PAINT := preload("res://game/sluice/play/sluice_glacier_portal.gdshader")
const CEL := Vector2i(164, 208)
const THRESHOLD := Vector2(82, 194)
const COLORS := [Color("#42cbff"), Color("#ffad48")]

var frames: Array[Sprite2D] = []
var _phase := 0.0
var _frost := 0.0


func place(blue: Vector2, amber: Vector2) -> void:
	for center: Vector2 in [blue, amber]:
		var index := frames.size()
		var sprite := Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.texture = ART
		sprite.region_enabled = true
		sprite.region_rect = Rect2(Vector2(index * CEL.x, 0), Vector2(CEL))
		sprite.centered = false
		sprite.offset = -THRESHOLD
		sprite.position = center
		var paint := ShaderMaterial.new()
		paint.shader = PAINT
		paint.set_shader_parameter(&"apertures", APERTURES)
		paint.set_shader_parameter(&"tint", COLORS[index])
		sprite.material = paint
		add_child(sprite)
		frames.append(sprite)
	update_apertures(Vector2.ZERO)


func update_apertures(apertures: Vector2) -> void:
	frames[0].material.set_shader_parameter(&"opening", lerpf(0.85, 1.0, apertures.x))
	frames[1].material.set_shader_parameter(&"opening", apertures.y)


func animate(delta: float, contacts: Vector2, approach: Vector2, outflow_is_blue: bool) -> void:
	_phase = fposmod(_phase + delta * (-1.0 if outflow_is_blue else 1.0), TAU)
	_frost = fposmod(_frost + delta, TAU)
	var energy := contacts.max(approach)
	for index in frames.size():
		var paint := frames[index].material as ShaderMaterial
		paint.set_shader_parameter(&"flow", _phase + index * 0.9)
		paint.set_shader_parameter(&"glint", _frost)
		paint.set_shader_parameter(&"contact", energy[index])


func reset_flow() -> void:
	_phase = 0.0
	_frost = 0.0
	animate(0.0, Vector2.ZERO, Vector2.ZERO, false)
