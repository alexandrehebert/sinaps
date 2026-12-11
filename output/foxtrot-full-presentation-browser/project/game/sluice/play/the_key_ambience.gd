extends "res://game/sluice/play/sluice_map_ambience.gd"

const CLOUD_PERIOD := 30.0
const GUST_LENGTH := 3.25
const WIND_PERIOD := 12.8
const GUST_STARTS := [Vector2(-342.0, 272.0), Vector2(528.0, 382.0), Vector2(-180.0, 556.0)]
const GUST_TRAVEL := [Vector2(167.0, -122.0), Vector2(177.0, -143.0), Vector2(340.0, -65.0)]
const GUST_DELAYS := [0.25, 3.15, 6.0]
const DEVIL_DELAY := 6.45
const DEVIL_LENGTH := 2.35
const DEVIL_PERIOD := 19.0
const STORM_PERIOD := 14.5
const STORM_LENGTH := 10.6
const GRIT_COLOR := Color(0.98, 0.81, 0.56, 1.0)

var _face_in_veil := Vector2.ZERO

@onready var _cloud: Sprite2D = $CloudShadow
@onready var _gusts: Array[Sprite2D] = [$WestGust, $EastGust, $SouthGust]
@onready var _dust_devil: Sprite2D = $DustDevil
@onready var _upper_bank: Sprite2D = $UpperBank
@onready var _lower_bank: Sprite2D = $LowerBank
@onready var _veil: Sprite2D = $StormVeil
@onready var _veil_material: ShaderMaterial = _veil.material
@onready var _close_grit: Node2D = $StormVeil/CloseGrit
@onready var _scrub: Array[Sprite2D] = [
	$"../Scenery/WestScrub", $"../Scenery/NorthEastScrub",
	$"../Scenery/EastScrub", $"../Scenery/SouthWestScrub",
]


func _ready() -> void:
	_close_grit.draw.connect(_draw_close_grit)


func _update_weather(head: Vector2) -> void:
	var cloud_progress := fposmod(_elapsed, CLOUD_PERIOD) / CLOUD_PERIOD
	_cloud.position = Vector2(-780.0, 122.0).lerp(Vector2(800.0, -256.0), cloud_progress).round()
	# Let the shadow enter and leave the court before wrapping its travel.
	_cloud.modulate.a = smoothstep(0.0, 0.16, cloud_progress) * (1.0 - smoothstep(0.77, 1.0, cloud_progress))
	for index in _gusts.size():
		_update_gust(index)
	_update_scrub()
	_update_devil()
	_update_storm(head)
	queue_redraw()


func _gust_progress(index: int) -> float:
	return fposmod(_elapsed - GUST_DELAYS[index], WIND_PERIOD) / GUST_LENGTH


func _update_gust(index: int) -> void:
	var gust := _gusts[index]
	var progress := _gust_progress(index)
	gust.visible = progress < 1.0
	if gust.visible:
		var curl := Vector2(0.0, 9.0 * sin(TAU * progress))
		gust.position = (GUST_STARTS[index] + GUST_TRAVEL[index] * progress + curl).round()
		gust.modulate.a = 0.98 * pow(sin(PI * progress), 1.3)


func _update_scrub() -> void:
	# A light breeze moves the tips between squalls. The stronger push reaches
	# the nearby clumps in sequence and leaves their roots and shadows in place.
	var delays := [0.65, 2.65, 3.5, 6.45]
	for index in _scrub.size():
		var flutter := 0.08 + 0.08 * sin(TAU * _elapsed / 3.8 + index * 0.91)
		var pass_time := minf(fposmod(_elapsed - delays[index], WIND_PERIOD) / 2.65, 1.0)
		var push := sin(PI * pass_time) * (0.74 + 0.14 * sin(pass_time * TAU * 2.0))
		_scrub[index].frame = roundi((flutter + push) * (_scrub[index].hframes - 1))


func _update_devil() -> void:
	var seconds := fposmod(_elapsed - DEVIL_DELAY, DEVIL_PERIOD)
	var progress := seconds / DEVIL_LENGTH
	_dust_devil.visible = progress < 1.0
	if _dust_devil.visible:
		_dust_devil.position = (Vector2(388.0, 495.0) + Vector2(162.0, -8.0) * progress).round()
		_dust_devil.modulate.a = pow(sin(PI * progress), 1.3)
		_dust_devil.frame = int(seconds * 19.0) % _dust_devil.hframes


func _storm_progress(delay: float = 0.0) -> float:
	return fposmod(_elapsed + 1.45 - delay, STORM_PERIOD) / STORM_LENGTH


func _update_storm(head: Vector2) -> void:
	_sweep(_upper_bank, Vector2(-996.0, -115.0), Vector2(1550.0, -76.0), _storm_progress(), 0.98)
	_sweep(_lower_bank, Vector2(-1070.0, 140.0), Vector2(1710.0, -63.0), _storm_progress(0.95), 0.95)
	_sweep(_veil, Vector2(-1000.0, 171.0), Vector2(1690.0, -70.0), _storm_progress(0.60), 0.96)
	if _veil.visible:
		_face_in_veil = head - Vector2(0.0, 26.0) - _veil.position
		_veil_material.set_shader_parameter(&"face_in_veil", _face_in_veil)
		_veil_material.set_shader_parameter(&"veil_origin", _veil.position)
		_close_grit.queue_redraw()


func _sweep(layer: Sprite2D, origin: Vector2, travel: Vector2, progress: float, opacity: float) -> void:
	layer.visible = progress < 1.0
	if layer.visible:
		var weight := smoothstep(0.02, 0.34, progress) * (1.0 - smoothstep(0.70, 1.0, progress))
		layer.position = (origin + travel * progress + Vector2(0.0, 22.0 * sin(TAU * progress))).round()
		layer.modulate.a = opacity * weight


func _draw() -> void:
	for index in _gusts.size():
		var gust := _gusts[index]
		if not gust.visible:
			continue
		var age := _gust_progress(index)
		for grain in 24:
			var phase := fposmod(age * (2.1 + 0.24 * (grain % 4)) + grain * 0.381, 1.0)
			var x := 14.0 + phase * 326.0
			var y := 71.0 - 31.0 * phase + (grain * 29 % 39) - 20.0
			y -= (7.0 + grain % 10) * sin(PI * phase)
			var color := GRIT_COLOR
			color.a = gust.modulate.a * sin(PI * phase) * (0.22 + 0.05 * (grain % 5))
			draw_rect(Rect2(gust.position + Vector2(x, y).round(), Vector2(2 + grain % 4, 2)), color)
	if _upper_bank.visible:
		_draw_storm_grit()


func _draw_storm_grit() -> void:
	var strength := _upper_bank.modulate.a
	for grain in 86:
		var travel := fposmod(_elapsed * (0.21 + 0.027 * (grain % 8)) + grain * 0.618, 1.0)
		var stratum := ((grain * 59) % 443) - 168.0
		var point := Vector2(-285.0 + 1140.0 * travel, 254.0 + stratum - 108.0 * travel)
		point.y += (5.0 + grain % 8) * sin(TAU * travel + grain)
		var color := GRIT_COLOR
		color.a = strength * sin(PI * travel) * (0.17 + 0.043 * (grain % 7))
		draw_rect(Rect2(point.round(), Vector2(3 + grain % 8, 1 + grain % 2)), color)


func _draw_close_grit() -> void:
	for grain in 31:
		var travel := fposmod(_elapsed * (0.26 + 0.027 * (grain % 6)) + grain * 0.618, 1.0)
		var x := lerpf(60.0, 1010.0, travel)
		var y := 244.0 - 102.0 * travel + (grain * 53) % 86 - 43.0 + 10.0 * sin(11.0 * travel + grain)
		var point := Vector2(x, y)
		var face := smoothstep(10.0, 48.0, point.distance_to(_face_in_veil))
		var key := smoothstep(18.0, 63.0, (point + _veil.position).distance_to(Vector2(341.0, 341.0)))
		var color := GRIT_COLOR
		color.a = sin(PI * travel) * (0.23 + 0.07 * (grain % 5)) * key * lerpf(0.22, 1.0, face)
		_close_grit.draw_rect(Rect2(point.round(), Vector2(4 + grain % 8, 1 + grain % 2)), color)
