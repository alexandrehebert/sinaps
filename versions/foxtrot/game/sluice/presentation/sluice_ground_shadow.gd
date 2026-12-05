extends Polygon2D
## Board-space cast shadows use the same tint and light direction.

const TINT := Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)
const DIRECTION := Vector2.DOWN
const SNAKE_DROP := 13.0
const PROP_DROP := 4.0


static func project_height(contact: float, slope: float) -> Transform2D:
	# A point at the contact line stays on the ground. Taller points cast
	# farther in the same direction as the snake's ground shadow.
	return Transform2D(Vector2.RIGHT, -DIRECTION * slope, DIRECTION * contact * (1.0 + slope))


func _ready() -> void:
	color = TINT
	position += DIRECTION * PROP_DROP


static func add_ellipse(parent: Node2D, center: Vector2, radii: Vector2) -> void:
	var shadow := Polygon2D.new()
	shadow.name = "GroundShadow"
	shadow.color = TINT
	shadow.position = center + DIRECTION * PROP_DROP
	shadow.show_behind_parent = true
	var points := PackedVector2Array()
	for index in range(32):
		points.append(Vector2.from_angle(TAU * index / 32.0) * radii)
	shadow.polygon = points
	parent.add_child(shadow)
