extends "res://game/sluice/play/sluice_map_ambience.gd"
## Forest weather follows the board and the gameplay clock.

const LEAF_ORIGINS := [Vector2(-305, 56), Vector2(-104, -125), Vector2(530, 189),
	Vector2(-161, 529), Vector2(310, 437)]
const LEAF_TRAVEL := [Vector2(540, 109), Vector2(416, 88), Vector2(230, -72),
	Vector2(555, -97), Vector2(320, 42)]


@onready var _canopy: Sprite2D = $Canopy
@onready var _west_fog: Sprite2D = $WestFog
@onready var _east_fog: Sprite2D = $EastFog
@onready var _south_fog: Sprite2D = $SouthFog
@onready var _foreground_fog: Sprite2D = $ForegroundFog
@onready var _foreground_material: ShaderMaterial = _foreground_fog.material
@onready var _airborne := $Airborne.get_children()


func _update_weather(head: Vector2) -> void:
	_canopy.position = (Vector2(-162.0, -90.0) + Vector2(124.0, 23.0)
		* sin(TAU * _elapsed / 26.0)).round()
	_update_airborne()

	_fog_bank(_west_fog, Vector2(-402.0, -65.0), 18.0, 2.1, 72.0)
	_fog_bank(_east_fog, Vector2(157.0, 83.0), 21.0, 4.4, 56.0)
	_fog_bank(_south_fog, Vector2(-23.0, 367.0), 24.0, 7.1, 92.0)
	var progress := fposmod(_elapsed + 4.1, 15.2) / 15.2
	_foreground_fog.position = (Vector2(-520.0, 455.0)
		+ Vector2(610.0 * progress, -145.0 * progress + 10.0 * sin(TAU * progress))).round()
	_foreground_fog.modulate.a = 0.92 * pow(sin(PI * progress), 1.4)
	var face := head - Vector2(0.0, 28.0) - position - _foreground_fog.position
	_foreground_material.set_shader_parameter(&"face_in_wisp", face)


func _fog_bank(bank: Sprite2D, origin: Vector2, period: float, offset: float, travel: float) -> void:
	var phase := TAU * (_elapsed + offset) / period
	bank.position = (origin + Vector2(travel * sin(phase), 6.0 * cos(phase))).round()
	bank.modulate.a = 0.72 + 0.14 * cos(phase)


func _update_airborne() -> void:
	for index in _airborne.size():
		var leaf := _airborne[index] as Sprite2D
		var progress := fposmod(_elapsed + 1.7 * index, 7.6 + 0.6 * index) / (4.7 + 0.25 * index)
		leaf.visible = progress < 1.0
		if leaf.visible:
			var flutter := Vector2(15.0 * sin(TAU * progress), 17.0 * sin(2.0 * TAU * progress + index))
			leaf.position = (LEAF_ORIGINS[index] + LEAF_TRAVEL[index] * progress + flutter).round()
			leaf.modulate.a = 0.87 * sin(PI * progress)
			leaf.frame = floori(_elapsed * 5.0 + index) % leaf.hframes
