extends Sprite2D
## Attach to a crown or rooted frond only. The weather clock is owned by the map.
enum Motion { CROWN, FROND }
@export var motion := Motion.CROWN
@export var reach := 3.0
var _phase := 0.0
var _rest := Vector2.ZERO

func _ready() -> void:
	_rest = position
	_phase = global_position.dot(Vector2(0.006, 0.002))

func sample_wind(seconds: float) -> void:
	var bend := 0.0
	if seconds >= 0.0:
		var wave := seconds * 2.25 - _phase
		var gust := pow(maxf(0.0, cos(seconds * 0.95 - _phase * 0.68 - 0.5)), 6.0)
		bend = reach * (0.53 * sin(wave) + 0.18 * sin(wave * 1.73) + 0.82 * gust)
	if motion == Motion.FROND:
		rotation = bend / texture.get_height()
	else:
		position = _rest + Vector2(roundf(bend), 0)

