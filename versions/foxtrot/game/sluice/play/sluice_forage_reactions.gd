extends Node2D
## Non-scoring forage reactions on the floor and above the snake.

const Session := preload("res://game/sluice/play/sluice_session.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const ATLAS := preload("res://game/sluice/art/forage/sluice-forage-reactions.png")
const CEL := Vector2(96, 96)
const FRAMES := 8
const PIXEL_FRAMES := 8
const FLEE_SECONDS := 0.48
const CRUSH_SECONDS := 0.32
const PIXEL_START_SECONDS := 0.58
const CRUMB_SECONDS := 1.35


class Reaction:
	var center: Vector2
	var item: int
	var insect: bool
	var travel: Vector2
	var age := 0.0

	func _init(at: Vector2, forage_item: int, is_insect: bool, displacement: Vector2) -> void:
		center = at
		item = forage_item
		insect = is_insect
		travel = displacement


var session: Session
var vortex_visuals: VortexDeformation.State
var _reactions: Array[Reaction] = []

@onready var _airborne: Node2D = $Airborne


func _ready() -> void:
	_airborne.draw.connect(_draw_airborne)


func play(cell: Vector2i, center: Vector2, heading: Vector2i, item: int) -> void:
	var insect := Session.Forage.is_insect(item)
	var travel := _escape_travel(cell, heading) if insect else Vector2.ZERO
	_reactions.append(Reaction.new(center, item, insect, travel))
	queue_redraw()
	_airborne.queue_redraw()


func _escape_travel(cell: Vector2i, heading: Vector2i) -> Vector2:
	var side := Vector2i.UP if heading.x != 0 else Vector2i.RIGHT
	for offset: Vector2i in [side, -side, heading + side, heading - side, heading]:
		if session.allows_forage(cell + offset):
			return Vector2(offset).normalized() * Session.CELL_SIZE * 1.3
	return Vector2.ZERO


func advance(delta: float) -> void:
	if _reactions.is_empty():
		return
	for index in range(_reactions.size() - 1, -1, -1):
		var reaction := _reactions[index]
		reaction.age += delta
		if reaction.age >= (FLEE_SECONDS if reaction.insect else CRUMB_SECONDS):
			_reactions.remove_at(index)
	queue_redraw()
	_airborne.queue_redraw()


func reset() -> void:
	_reactions.clear()
	queue_redraw()
	_airborne.queue_redraw()


func _frame(reaction: Reaction) -> int:
	if not reaction.insect and reaction.age >= PIXEL_START_SECONDS:
		var progress := inverse_lerp(PIXEL_START_SECONDS, CRUMB_SECONDS, reaction.age)
		return FRAMES + mini(floori(progress * PIXEL_FRAMES), PIXEL_FRAMES - 1)
	var duration := FLEE_SECONDS if reaction.insect else CRUSH_SECONDS
	return mini(floori(reaction.age / duration * FRAMES), FRAMES - 1)


func _draw() -> void:
	for reaction in _reactions:
		if not reaction.insect:
			_draw_cel(self, reaction, reaction.center)


func _draw_airborne() -> void:
	for reaction in _reactions:
		if reaction.insect:
			var center := reaction.center
			center += reaction.travel * smoothstep(0.02, FLEE_SECONDS * 0.7, reaction.age)
			var alpha := 1.0 - smoothstep(FLEE_SECONDS * 0.65, FLEE_SECONDS, reaction.age)
			_draw_cel(_airborne, reaction, center, alpha)


func _draw_cel(layer: Node2D, reaction: Reaction, center: Vector2, alpha := 1.0) -> void:
	var facing := Vector2(-1, 1) if reaction.travel.x < 0.0 else Vector2.ONE
	var stretch := VortexDeformation.stretch(session, vortex_visuals, center)
	stretch.origin = center.round()
	layer.draw_set_transform_matrix(stretch.scaled_local(facing))
	var source := Rect2(Vector2(_frame(reaction), reaction.item) * CEL, CEL)
	layer.draw_texture_rect_region(ATLAS, Rect2(-CEL * 0.5, CEL), source, Color(1, 1, 1, alpha))
