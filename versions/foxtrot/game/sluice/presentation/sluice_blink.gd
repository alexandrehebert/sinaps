extends RefCounted
## Shares the eyelid timing and native eye cels between Debug and Game.

enum Lid { OPEN, HALF, CLOSED }

const HALF_CLOSE_END := 0.050
const CLOSED_END := 0.117
const BLINK_END := 0.184
const LID_LIGHT := Color("5e6844")
const LID_SHADE := Color("515b3e")
const LID_EDGE := Color("2d3628")

# Native iris bounds for each drawing with visible eyes. The far eye can be
# only two pixels wide at the profile edge.
const EYES := {
	"down-left": [Rect2i(8, 46, 10, 11), Rect2i(37, 49, 15, 9)],
	"down-right": [Rect2i(99, 48, 14, 9), Rect2i(136, 46, 9, 9)],
	"down": [Rect2i(27, 62, 15, 9), Rect2i(66, 62, 16, 9)],
	"left": [Rect2i(33, 46, 15, 9)],
	"right": [Rect2i(100, 43, 15, 9)],
	"left-down-early": [Rect2i(23, 45, 2, 5), Rect2i(44, 46, 16, 9)],
	"left-down-late": [Rect2i(30, 52, 10, 8), Rect2i(63, 53, 15, 9)],
	"right-down-early": [Rect2i(100, 46, 16, 9), Rect2i(135, 45, 2, 5)],
	"right-down-late": [Rect2i(82, 53, 15, 9), Rect2i(120, 52, 10, 8)],
	"left-up-early": [Rect2i(53, 58, 8, 9)],
	"right-up-early": [Rect2i(119, 57, 9, 9)],
}

var _rng := RandomNumberGenerator.new()
var _time := -1.4
var _lids := Lid.OPEN
var _textures: Dictionary = {}


func reset() -> void:
	_time = -1.4
	_lids = Lid.OPEN


func advance(delta: float) -> void:
	_time += delta
	if _time >= BLINK_END:
		_time = -_rng.randf_range(2.0, 3.0)
	if _time < 0.0:
		_lids = Lid.OPEN
	elif _time < HALF_CLOSE_END or _time >= CLOSED_END:
		_lids = Lid.HALF
	else:
		_lids = Lid.CLOSED


func texture_for(facing: String, base: Texture2D) -> Texture2D:
	return texture_with_lids(facing, base, _lids)


func texture_with_lids(facing: String, base: Texture2D, lids: Lid) -> Texture2D:
	if base == null or lids == Lid.OPEN or not EYES.has(facing):
		return base
	if not _textures.has(facing):
		var source := base.get_image()
		_textures[facing] = [_paint_lids(source, facing, false), _paint_lids(source, facing, true)]
	return _textures[facing][0 if lids == Lid.HALF else 1]


func _paint_lids(source: Image, facing: String, closed: bool) -> Texture2D:
	var face := source.duplicate() as Image
	if closed and facing == "left-down-late":
		# The sockets in this drawing are much wider than its amber irises.
		_paint_closed_eye(face, Vector2i(35, 56), Vector2i(9, 7), 4)
		_paint_closed_eye(face, Vector2i(70, 57), Vector2i(13, 8), 7)
		return ImageTexture.create_from_image(face)
	for bounds: Rect2i in EYES[facing]:
		var iris_rows := _iris_rows(source, bounds)
		var crease := bounds.position.y + roundi(bounds.size.y * (0.64 if closed else 0.38))
		var rim := 2 if bounds.size.x >= 8 else 1
		for y in range(bounds.position.y - rim, bounds.end.y + rim):
			var row := y - bounds.position.y
			var span := iris_rows[clampi(row, 0, iris_rows.size() - 1)]
			# Extend over the dark eye rim so the closed lid reads as one
			# crease. New skin pixels soften into the edge of the socket.
			for x in range(maxi(0, span.x - rim), mini(face.get_width(), span.y + rim)):
				var pixel := source.get_pixel(x, y)
				if pixel.a < 0.8:
					continue
				var inset := mini(x - bounds.position.x, bounds.end.x - 1 - x)
				var edge := crease - int(inset < 3 and bounds.size.x >= 8)
				if not closed and y > edge:
					continue
				var inside := row >= 0 and row < iris_rows.size() and x >= span.x and x < span.y
				var color := LID_LIGHT if y < edge else LID_SHADE
				if inside and y == edge:
					color = LID_EDGE
				elif not inside:
					if pixel.g >= LID_LIGHT.g:
						continue
					color = pixel.lerp(color, 0.65)
				color.a = pixel.a
				face.set_pixel(x, y, color)
	return ImageTexture.create_from_image(face)


func _paint_closed_eye(face: Image, center: Vector2i, radius: Vector2i, crease_width: int) -> void:
	var crease_row := center.y + 2
	for y in range(center.y - radius.y, center.y + radius.y + 1):
		for x in range(center.x - radius.x, center.x + radius.x + 1):
			var pixel := face.get_pixel(x, y)
			if pixel.a < 0.8 or (pixel.g > 0.64 and pixel.b > 0.5):
				continue
			var normal := Vector2(Vector2i(x, y) - center) / Vector2(radius)
			var coverage := 1.0 - smoothstep(0.62, 1.0, normal.length_squared())
			var tone := LID_LIGHT if y <= crease_row else LID_SHADE
			face.set_pixel(x, y, pixel.lerp(tone, coverage))

	for x in range(-crease_width, crease_width + 1):
		var tip := int(absi(x) >= crease_width - 1)
		face.set_pixel(center.x + x, crease_row - tip, LID_EDGE)


func _iris_rows(source: Image, bounds: Rect2i) -> Array[Vector2i]:
	var spans: Array[Vector2i] = []
	for y in range(bounds.position.y, bounds.end.y):
		var span := Vector2i(bounds.end.x, bounds.position.x)
		for x in range(bounds.position.x, bounds.end.x):
			var pixel := source.get_pixel(x, y)
			if pixel.a > 0.8 and pixel.r >= 0.56 and pixel.r - pixel.g > 0.098 and pixel.b < 0.49:
				span.x = mini(span.x, x)
				span.y = x + 1
		# The dark pupil lies between the amber iris pixels in each row.
		spans.append(span)
	return spans
