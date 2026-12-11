extends Polygon2D
## Board-space cast shadows use the same tint and light direction.

const TINT := Color(35.0 / 255, 30.0 / 255, 24.0 / 255)
const DIRECTION := Vector2.DOWN
const SNAKE_DROP := 13.0
const PROP_DROP := 4.0
const CONTACT_OPACITY := 0.44
const CAST_OPACITY := 0.30
const EDGE_OPACITY := 0.14


func _ready() -> void:
	color = Color(TINT, CONTACT_OPACITY)
	position += DIRECTION * PROP_DROP


static func add_ellipse(parent: Node2D, center: Vector2, radii: Vector2) -> void:
	var size := Vector2i(radii.ceil())
	var mask := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in range(size.y):
		for x in range(size.x):
			var pixel := (Vector2(x, y) * 2.0 + Vector2.ONE - radii) / radii
			if pixel.length_squared() <= 1.0:
				var band := EDGE_OPACITY
				if (pixel + Vector2(0.0, 0.16)).length_squared() <= 0.72:
					band = CAST_OPACITY
				if (pixel + Vector2(0.0, 0.28)).length_squared() <= 0.39:
					band = CONTACT_OPACITY
				mask.set_pixel(x, y, Color(TINT, band))
	var shadow := Sprite2D.new()
	shadow.name = "GroundShadow"
	shadow.texture = ImageTexture.create_from_image(mask)
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.scale = Vector2.ONE * 2.0
	shadow.position = center + DIRECTION * PROP_DROP
	shadow.show_behind_parent = true
	parent.add_child(shadow)
