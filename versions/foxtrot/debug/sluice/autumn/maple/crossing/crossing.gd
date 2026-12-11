extends "res://debug/sluice/autumn/maple/forest_layer.gd"

const Session := preload("res://game/sluice/play/sluice_session.gd")
const SOIL := preload("res://debug/sluice/autumn/maple/sprites/soil.png")
const ORIGIN := Vector2(255,260)
const VIEW := Vector2i(1440,954)
@onready var gate := $Grounded/Gate

func bind_board(session: Session) -> void:
	gate.position = Vector2(Session.cell_center(session.door_cell).x, 0)
	$GateMaple.position = gate.position
	var crest := gate.get_node("Crest") as Sprite2D
	crest.texture = preload("res://debug/sluice/autumn/maple/sprites/roof.png")
	crest.position = Vector2(-164,-280)
	$River.position.x = (session.chasm.x + session.chasm.y) * Session.CELL_SIZE * 0.5

func advance(seconds: float, opening: float) -> void:
	apply_wind(seconds)
	gate.set_opening(opening)
	$River/Current.material.set_shader_parameter(&"seconds", maxf(0.0, seconds))
	$River/Falls/Upper.material.set_shader_parameter(&"seconds", maxf(0.0, seconds))
	$River/Falls/Lower.material.set_shader_parameter(&"seconds", maxf(0.0, seconds))
	$River/Falls/Spray.sample_time(maxf(0.0, seconds))

# Sample both banks once for the depth shade. Surface motion follows the paint.
func _ready() -> void:
	super._ready()
	var surface := $River/Current as Polygon2D
	var outline := surface.polygon
	var bounds := Rect2(outline[0], Vector2.ZERO)
	for point in outline:
		bounds = bounds.expand(point)
	var profile := Image.create_empty(256, 1, false, Image.FORMAT_RGBA8)
	for i in 256:
		var y := bounds.position.y + clampf(i / 255.0, 0.00001, 0.99999) * bounds.size.y
		var left := INF
		var right := -INF
		for j in outline.size():
			var a := outline[j]
			var b := outline[(j + 1) % outline.size()]
			if (a.y > y) != (b.y > y):
				var x := lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
				left = minf(left, x)
				right = maxf(right, x)
		var width := right - left
		profile.set_pixel(i, 0, Color((left + 256.0) / 512.0, width / 255.0, 0.0, 1.0))
	var mat := surface.material as ShaderMaterial
	mat.set_shader_parameter(&"banks", ImageTexture.create_from_image(profile))
	mat.set_shader_parameter(&"channel_range", Vector2(bounds.position.y, bounds.size.y))
	var stone := $River/RiverStone101 as Sprite2D
	mat.set_shader_parameter(&"stone_center", stone.position)
	mat.set_shader_parameter(&"stone_radius", stone.get_rect().size * stone.scale * 0.51)
	# Outlet at the foot of the independently painted lower curtain.
	var lower := $River/Falls/Lower as Sprite2D
	var outlet := lower.texture.get_size() * Vector2(0.44, 0.89)
	mat.set_shader_parameter(&"landing", surface.to_local(lower.to_global(outlet)))
