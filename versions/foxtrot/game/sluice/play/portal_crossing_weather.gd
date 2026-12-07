extends "res://game/sluice/play/sluice_map_ambience.gd"
## Snow lives in board space so the existing borehole warp can catch it.

const GLINT_STRIP := preload("res://game/sluice/art/biomes/snow-ice-glint.png")
const GLINTS := [Vector2(18, 24), Vector2(136, 52), Vector2(246, 42), Vector2(377, 89),
	Vector2(480, 141), Vector2(544, 18), Vector2(662, 64), Vector2(893, 111),
	Vector2(768, 357), Vector2(351, 367)]
const LANDMARKS := [Vector2(279, 217), Vector2(589, 217), Vector2(713, 217), Vector2(713, -44)]
const WIND_PERIOD := 8.6
const SNOW_COLOR := Color(0.86, 0.94, 1.0, 1.0)

var _face := Vector2.ZERO
var _wind := 0.0
var _glints: Array[Sprite2D] = []

@onready var _gorge: Sprite2D = $GorgeHaze
@onready var _west: Sprite2D = $WestSpindrift
@onready var _crossing: Sprite2D = $CrossingSpindrift
@onready var _east: Sprite2D = $EastSpindrift
@onready var _squall: Sprite2D = $ForegroundSquall
@onready var _squall_material: ShaderMaterial = _squall.material
@onready var _near: Node2D = $NearSnow
@onready var _mobile_web := OS.has_feature("foxtrot_mobile_web")


func _ready() -> void:
	for position_on_ice in GLINTS:
		var glint := Sprite2D.new()
		glint.texture = GLINT_STRIP
		glint.hframes = 7
		glint.position = position_on_ice
		add_child(glint)
		_glints.append(glint)
	_near.draw.connect(_draw_flakes.bind(_near, true))


func _update_weather(head: Vector2) -> void:
	_face = head - Vector2(0.0, 26.0)
	_wind = 0.34 + 0.66 * pow(0.5 + 0.5 * sin(TAU * (_elapsed + 0.8) / WIND_PERIOD), 2.0)
	var swell := TAU * _elapsed / 11.0
	_gorge.position = Vector2(374.0, -21.0 + 35.0 * sin(swell)).round()
	_gorge.modulate.a = 0.66 + 0.23 * cos(swell)
	_drift(_west, Vector2(-306, -33), Vector2(480, -54), 1.65, 7.4, 0.96)
	_drift(_crossing, Vector2(12, 150), Vector2(623, -81), 0.78, 9.2, 0.82)
	_drift(_east, Vector2(263, 321), Vector2(555, -73), 3.00, 9.7, 0.93)
	_drift(_squall, Vector2(-595, 146), Vector2(918, -103), 1.32, WIND_PERIOD, 1.03)
	_squall_material.set_shader_parameter(&"face_in_squall", _face - _squall.position)
	_squall_material.set_shader_parameter(&"squall_origin", _squall.position)
	_update_glints()
	queue_redraw()
	_near.queue_redraw()


func _drift(layer: Sprite2D, origin: Vector2, travel: Vector2, offset: float,
		period: float, strength: float) -> void:
	var progress := fposmod(_elapsed + offset, period) / period
	var ripple := Vector2(0.0, 12.0 * sin(TAU * progress))
	layer.position = (origin + travel * progress + ripple).round()
	layer.modulate.a = strength * pow(sin(PI * progress), 1.5) * (0.67 + 0.33 * _wind)


func _update_glints() -> void:
	for index in _glints.size():
		var glint := _glints[index]
		var age := fposmod(_elapsed + index * 0.71, 5.3 + 0.41 * (index % 4))
		glint.visible = age < 0.56
		if glint.visible:
			glint.frame = mini(floori(age * 12.5), glint.hframes - 1)
			glint.modulate.a = 0.75 * sin(PI * age / 0.56)


func _draw() -> void:
	_draw_flakes(self, false)


func _draw_flakes(canvas: Node2D, foreground: bool) -> void:
	var count := 33 if foreground else 104
	if _mobile_web:
		count = 19 if foreground else 66
	var seed_offset := 117 if foreground else 0
	for index in count:
		var flake := index + seed_offset
		var speed := (0.155 if foreground else 0.076) + 0.017 * (flake % 9)
		var progress := fposmod(_elapsed * speed + flake * 0.618, 1.0)
		var flutter := sin(TAU * progress * 2.0 + flake)
		var point := Vector2(-148.0 + 1210.0 * progress, -168.0 + (flake * 71) % 738
			- (40.0 + 48.0 * _wind) * progress + 9.0 * flutter)
		var coverage := 1.0
		if foreground:
			coverage = lerpf(0.33, 1.0, smoothstep(13.0, 46.0, point.distance_to(_face)))
			for mark in LANDMARKS:
				coverage *= smoothstep(21.0, 60.0, point.distance_to(mark))
		var color := SNOW_COLOR
		color.a = coverage * sin(PI * progress) * (0.16 + 0.31 * _wind + 0.034 * (flake % 6))
		var width := 3 + (flake % 6) if foreground else 1 + (flake % 4)
		canvas.draw_rect(Rect2(point.round(), Vector2(width, 2 if flake % 3 == 0 else 1)), color)
