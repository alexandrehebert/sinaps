extends RefCounted
## Shares eyelid timing and paints expressions into the registered eyes.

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
var _glance_textures: Dictionary = {}
var _lid_light := LID_LIGHT
var _lid_shade := LID_SHADE
var _lid_edge := LID_EDGE
var _blink_pace := 1.0
var _profile := ""
var _half_crease := 0.38


func set_profile(profile: String) -> void:
	_profile = profile
	var tone: Color = {
		"coral": Color("a35874"), "cyan": Color("445b69"), "ivory": Color("715b71"),
	}.get(profile, Color.TRANSPARENT)
	_lid_light = LID_LIGHT if tone.a == 0.0 else tone.darkened(0.18)
	_lid_shade = LID_SHADE if tone.a == 0.0 else tone.darkened(0.28)
	_lid_edge = LID_EDGE if tone.a == 0.0 else tone.darkened(0.57)
	_blink_pace = {"coral": 1.15, "cyan": 1.08, "ivory": 0.78}.get(profile, 1.0)
	_half_crease = {"coral": 0.47, "cyan": 0.55, "ivory": 0.80}.get(profile, 0.38)
	_textures.clear()
	_glance_textures.clear()


func reset() -> void:
	_time = -1.4
	_lids = Lid.OPEN


func advance(delta: float) -> void:
	_time += delta * _blink_pace
	if _time >= BLINK_END:
		_time = -_rng.randf_range(2.0, 3.0)
	if _time < 0.0:
		_lids = Lid.OPEN
	elif _time < HALF_CLOSE_END or _time >= CLOSED_END:
		_lids = Lid.HALF
	else:
		_lids = Lid.CLOSED


func texture_for(facing: String, base: Texture2D, glance := Vector2i.ZERO) -> Texture2D:
	if _lids != Lid.OPEN or glance == Vector2i.ZERO or base == null or not EYES.has(facing):
		return texture_with_lids(facing, base, _lids)
	var key := [facing, base, glance]
	if not _glance_textures.has(key):
		_glance_textures[key] = _paint_glance(base.get_image(), facing, glance)
	return _glance_textures[key]


func texture_with_lids(facing: String, base: Texture2D, lids: Lid) -> Texture2D:
	if base == null or lids == Lid.OPEN or not EYES.has(facing):
		return base
	var key := [facing, base]
	if not _textures.has(key):
		var source := base.get_image()
		_textures[key] = [_paint_lids(source, facing, false), _paint_lids(source, facing, true)]
	return _textures[key][0 if lids == Lid.HALF else 1]


func _paint_lids(source: Image, facing: String, closed: bool) -> Texture2D:
	var face := source.duplicate() as Image
	if closed and facing == "left-down-late" and _profile.is_empty():
		# The sockets in this drawing are much wider than its amber irises.
		_paint_closed_eye(face, Vector2i(35, 56), Vector2i(9, 7), 4)
		_paint_closed_eye(face, Vector2i(70, 57), Vector2i(13, 8), 7)
		return ImageTexture.create_from_image(face)
	var visible_eyes: Array = EYES[facing]
	var crease_fraction := _half_crease
	if closed:
		crease_fraction = 0.64 if _profile.is_empty() else 0.72
	for eye in visible_eyes.size():
		var bounds: Rect2i = visible_eyes[eye]
		var iris_rows := _iris_rows(source, bounds)
		var crease := bounds.position.y + roundi(bounds.size.y * crease_fraction)
		var inward := 1 if eye == 0 else -1
		if visible_eyes.size() == 1:
			inward = -1 if facing.begins_with("left") else 1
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
				if _profile == "cyan":
					edge = crease + clampi(roundi((x - bounds.get_center().x) * inward * 0.36), -2, 2)
				elif _profile == "ivory":
					edge -= int(inset < 5 and bounds.size.x >= 8)
				if not closed and y > edge:
					continue
				var inside := row >= 0 and row < iris_rows.size() and x >= span.x and x < span.y
				var color := _lid_light if y < edge else _lid_shade
				if inside and y == edge:
					color = _lid_edge
				elif not inside:
					if pixel.g >= _lid_light.g:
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
			var tone := _lid_light if y <= crease_row else _lid_shade
			face.set_pixel(x, y, pixel.lerp(tone, coverage))

	for x in range(-crease_width, crease_width + 1):
		var tip := int(absi(x) >= crease_width - 1)
		face.set_pixel(center.x + x, crease_row - tip, _lid_edge)


func _paint_glance(source: Image, facing: String, offset: Vector2i) -> Texture2D:
	var face := source.duplicate() as Image
	for bounds: Rect2i in EYES[facing]:
		if bounds.size.x < 8:
			continue
		var iris_rows := _iris_rows(source, bounds)
		var pupils: Array[Vector2i] = []
		for row in range(bounds.size.y):
			var iris := iris_rows[row]
			var y := bounds.position.y + row
			if iris.y <= iris.x:
				pupils.append(Vector2i.ZERO)
				continue
			var pupil := Vector2i(iris.y, iris.x)
			for x in range(iris.x + 1, iris.y - 1):
				if not _is_amber(source.get_pixel(x, y)):
					pupil.x = mini(pupil.x, x)
					pupil.y = x + 1
			pupils.append(pupil)
		for row in range(bounds.size.y):
			var iris := iris_rows[row]
			if iris.y <= iris.x:
				continue
			var y := bounds.position.y + row
			var old_pupil := pupils[row]
			var source_row := row - offset.y
			var pupil := pupils[source_row] if source_row >= 0 and source_row < pupils.size() else Vector2i.ZERO
			var width := mini(pupil.y - pupil.x, iris.y - iris.x - 2)
			var start := 0
			if width > 0:
				start = clampi(pupil.x + offset.x, iris.x + 1, iris.y - width - 1)
			# Fill the old pupil with adjacent iris paint and leave the eye rim intact.
			for x in range(old_pupil.x, old_pupil.y):
				var shoulder := old_pupil.x - 1 if x < (old_pupil.x + old_pupil.y) * 0.5 else old_pupil.y
				face.set_pixel(x, y, source.get_pixel(shoulder, y))
			for x in range(width):
				face.set_pixel(start + x, y, source.get_pixel(pupil.x + x, bounds.position.y + source_row))
	return ImageTexture.create_from_image(face)


func _iris_rows(source: Image, bounds: Rect2i) -> Array[Vector2i]:
	var spans: Array[Vector2i] = []
	for y in range(bounds.position.y, bounds.end.y):
		var span := Vector2i(bounds.end.x, bounds.position.x)
		for x in range(bounds.position.x, bounds.end.x):
			if _is_amber(source.get_pixel(x, y)):
				span.x = mini(span.x, x)
				span.y = x + 1
		# The dark pupil lies between the amber iris pixels in each row.
		spans.append(span)
	return spans


static func _is_amber(pixel: Color) -> bool:
	return pixel.a > 0.8 and pixel.r >= 0.56 and pixel.r - pixel.g > 0.098 and pixel.g > pixel.b and pixel.b < 0.49
