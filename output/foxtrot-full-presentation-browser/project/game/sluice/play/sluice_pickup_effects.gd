extends Node2D
## Native-pixel bite splashes and score feedback on the same clock as Game.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const SPLASHES := preload("res://game/sluice/art/forage/sluice-forage-splashes.png")
const STAMP_SIZE := Vector2(16, 16)
const SPLASH_SECONDS := 0.25
const SCORE_SECONDS := 0.12
const EDGE_MARGIN := Vector2(12, 12)
# Each atlas row matches the forage item index. These vectors give the
# larger stamps a leading fan and carry the smaller pieces out to either side.
const STAMP_TRAVEL: Array[Vector2] = [
	Vector2(15, -3), Vector2(22, -17), Vector2(19, 15),
	Vector2(4, -28), Vector2(-7, -21), Vector2(-6, 24),
]
const STAMP_COLUMNS: Array[int] = [0, 1, 2, 3, 2, 3]

class Burst:
	var center: Vector2
	var angle: float
	var item: int
	var age := 0.0

	func _init(at: Vector2, heading: Vector2, forage_item: int) -> void:
		center = at
		angle = heading.angle()
		item = forage_item


var _bursts: Array[Burst] = []
var _score: Label
var _session: Session
var vortex_visuals: VortexDeformation.State
var _score_color: Color
var _score_time := 0.0

@onready var _clip: Control = get_parent()


func setup(score: Label, session: Session) -> void:
	_score = score
	_session = session
	_score_color = score.get_theme_color(&"font_color")


func play(at: Vector2, heading: Vector2, item: int) -> void:
	var mouth := at + heading * 33.0 + Vector2(0.0, -3.0)
	var center := mouth.clamp(EDGE_MARGIN, _clip.size - EDGE_MARGIN)
	_bursts.append(Burst.new(center, heading, item))
	_score_time = SCORE_SECONDS
	_update_score_color()
	queue_redraw()


func advance(delta: float) -> void:
	if not _bursts.is_empty():
		for burst in _bursts:
			burst.age += delta
		while not _bursts.is_empty() and _bursts[0].age >= SPLASH_SECONDS:
			_bursts.pop_front()
		queue_redraw()
	if _score_time > 0.0:
		_score_time = maxf(0.0, _score_time - delta)
		_update_score_color()


func reset() -> void:
	_bursts.clear()
	_score_time = 0.0
	_update_score_color()
	queue_redraw()


func _update_score_color() -> void:
	var amount := _score_time / SCORE_SECONDS
	_score.add_theme_color_override(&"font_color", _score_color.lerp(Color("fff8ce"), amount))


func _draw() -> void:
	for burst in _bursts:
		var progress := burst.age / SPLASH_SECONDS
		var travel := 0.26 + 0.74 * (1.0 - pow(1.0 - progress, 3.0))
		var fall := Vector2(0.0, 10.0 * progress * progress)
		var tint := Color(1.0, 1.0, 1.0, 1.0 - smoothstep(0.50, 1.0, progress))
		# Draw the largest piece last while the silhouettes still overlap.
		for index in range(STAMP_TRAVEL.size() - 1, -1, -1):
			var offset := STAMP_TRAVEL[index].rotated(burst.angle) * travel + fall
			var center := (burst.center + offset).round()
			draw_set_transform_matrix(VortexDeformation.stretch_about(_session, vortex_visuals, center))
			var top_left := center - STAMP_SIZE * 0.5
			var source := Rect2(Vector2(STAMP_COLUMNS[index], burst.item) * STAMP_SIZE, STAMP_SIZE)
			draw_texture_rect_region(SPLASHES, Rect2(top_left, STAMP_SIZE), source, tint)
