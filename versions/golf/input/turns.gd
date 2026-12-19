extends RefCounted

const LETTERS = { "U": Vector2i.UP, "D": Vector2i.DOWN, "L": Vector2i.LEFT, "R": Vector2i.RIGHT }
var pending: Array[Vector2i] = []

static func decode(letter: String) -> Vector2i:
	return LETTERS.get(letter, Vector2i.ZERO)

func offer(intent: Vector2i, facing: Vector2i) -> bool:
	var last := facing if pending.is_empty() else pending.back() as Vector2i
	if pending.size() >= 2 or intent.length_squared() != 1 or intent == last or intent == -last:
		return false
	pending.append(intent)
	return true

func take() -> Vector2i:
	return Vector2i.ZERO if pending.is_empty() else pending.pop_front()
