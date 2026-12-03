extends RefCounted
## Static paint and shadow recipes for the approved Twilight Forest review.

const SHADOW_PADDING := Vector2i(6, 6)
const HEADINGS := {"e": Vector2.RIGHT, "w": Vector2.LEFT, "n": Vector2.UP, "s": Vector2.DOWN}
const WALL_DIRECTIONS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
# Measured distances from the ground anchor where the cast rises from body to face.
const NECK_TRANSITION := {"e": Vector2(-56, -20), "w": Vector2(-41, -14), "n": Vector2(-36, -13), "s": Vector2(-34, -12)}
const CONTOUR_TINT := Color("211426")
const CONTOUR_ALPHA_CUTOFF := 0.55
const CONTOUR_SIDE_OPACITY := 0.60
const CONTOUR_LOWER_OPACITY := 0.84
const FLOOR_SHADOW_TINT := Color("160f22")
const SOUTH_BODY_CAST := Vector2(0, 3)
const SOUTH_HEAD_CAST := Vector2(0, 13)
const CHARLIE_FALLOFF := [1.0, 0.88, 0.73, 0.57, 0.40, 0.31, 0.25, 0.20, 0.15]
const FOOD_CONTACT := [0.64, 0.83, 0.78, 0.65, 0.48, 0.36, 0.29, 0.24, 0.18, 0.13]
const FOOD_CONTACT_TIP := [0.54, 0.71, 0.56, 0.40, 0.30, 0.16]
const WALL_CONTACT := [0.82, 0.82, 0.82, 0.65, 0.65, 0.65, 0.65,
	0.46, 0.46, 0.46, 0.30, 0.30, 0.16, 0.16]
const CANOPY_CAST := 10
const SHADOW_PIXEL := 3
const SHADOW_LEVELS := [0.0, 0.16, 0.30, 0.46, 0.65, 0.82]


static func cluster_actor_pixels(source: Image) -> Image:
	var result := source.duplicate() as Image
	for y in range(0, source.get_height(), 2):
		for x in range(0, source.get_width(), 2):
			var area := Rect2i(x, y, 2, 2).intersection(Rect2i(Vector2i.ZERO, source.get_size()))
			var sample := source.get_pixel(x, y)
			var darkest := 1.0
			var lightest := 0.0
			var solid := true
			for py in range(area.position.y, area.end.y):
				for px in range(area.position.x, area.end.x):
					var color := source.get_pixel(px, py)
					solid = solid and color.a == 1.0
					var value := color.get_luminance()
					darkest = minf(darkest, value)
					lightest = maxf(lightest, value)
			# Sample painted colors directly. Preserve contours and contrast in the small details.
			if not solid or lightest - darkest > 0.24:
				continue
			result.fill_rect(area, sample)
	return result


static func contrast_paint(source: Image, strength := 0.23, lift := 0.0) -> Image:
	var result := source.duplicate() as Image
	var painted := source.get_used_rect()
	for y in range(painted.position.y, painted.end.y):
		for x in range(painted.position.x, painted.end.x):
			var color := source.get_pixel(x, y)
			if color.a == 0.0:
				continue
			var shift := clampf((color.get_luminance() - 0.46) * strength + lift, -0.06, 0.07)
			result.set_pixel(x, y, Color(clampf(color.r + shift, 0.0, 1.0),
				clampf(color.g + shift, 0.0, 1.0), clampf(color.b + shift, 0.0, 1.0), color.a))
	return result


static func silhouette_ink(source: Image, reinforce_lower_edge := true) -> Image:
	var canvas := Rect2i(Vector2i.ZERO, source.get_size())
	var ink := Image.create_empty(canvas.size.x, canvas.size.y, false, Image.FORMAT_RGBA8)
	var region := source.get_used_rect().grow(1).intersection(canvas)
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			var point := Vector2i(x, y)
			if source.get_pixelv(point).a >= CONTOUR_ALPHA_CUTOFF:
				continue
			var opacity := 0.0
			for offset: Vector2i in WALL_DIRECTIONS:
				if not reinforce_lower_edge and offset.y < 0:
					continue
				var neighbor := point + offset
				if canvas.has_point(neighbor) and source.get_pixelv(neighbor).a >= CONTOUR_ALPHA_CUTOFF:
					# The lower edge carries the heaviest stroke.
					opacity = maxf(opacity, CONTOUR_LOWER_OPACITY if offset.y < 0 else CONTOUR_SIDE_OPACITY)
			if opacity > 0.0:
				ink.set_pixelv(point, Color(CONTOUR_TINT, opacity))
	return ink


static func charlie_ground_shadow(source: Image, anchor: Vector2, heading: String) -> Image:
	var size := source.get_size() + Vector2i(SOUTH_HEAD_CAST) + SHADOW_PADDING * 2 + Vector2i(0, CHARLIE_FALLOFF.size())
	var shadow := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var painted := source.get_used_rect()
	var axis: Vector2 = HEADINGS[heading]
	var transition: Vector2 = NECK_TRANSITION[heading]
	for y in range(painted.position.y, painted.end.y):
		for x in range(painted.position.x, painted.end.x):
			var pixel := Vector2i(x, y)
			if source.get_pixelv(pixel).a < 0.60:
				continue
			var position := Vector2(pixel)
			var along := (position - anchor).dot(axis)
			var height := smoothstep(transition.x, transition.y, along)
			# Broad changes in the contact edge interrupt the straight tracing of the belly.
			var phase := along + (position.y - anchor.y) * 0.52
			var ripple := sin(phase * 0.13) * 0.7 + sin(phase * 0.26 + 0.9) * 0.3
			var offset := SOUTH_BODY_CAST.lerp(SOUTH_HEAD_CAST, height) + Vector2(0, ripple * 2.2 * (1.0 - height))
			# Keep a dense core under the jaw. The tip and the edges of the cast fade before the core.
			var compressed := anchor + (position - anchor) * Vector2(0.85, 0.65)
			var point := Vector2i((position.lerp(compressed, height) + offset).round()) + SHADOW_PADDING
			var muzzle := smoothstep(-6.0, 16.0, along)
			var distance_to_jaw := absf(position.y - anchor.y - 4.0)
			var jaw_edge := smoothstep(2.0, 10.0, distance_to_jaw)
			var head_core := lerpf(0.55, 0.38, muzzle) * lerpf(1.0, 0.64, jaw_edge)
			var core := lerpf(0.67 + ripple * 0.065, head_core, height)
			for depth in CHARLIE_FALLOFF.size():
				var opacity: float = core * CHARLIE_FALLOFF[depth]
				var row := point + Vector2i(0, depth)
				_ink_shadow(shadow, row, opacity)
				# A shallow shoulder on either side keeps the projected shape visible beside the sprite.
				if depth >= 1 and depth <= 5:
					_ink_shadow_span(shadow, row, opacity * 0.66, 4)
	return shadow


static func food_ground_shadow(source: Image, bounds: Rect2) -> Image:
	var size := source.get_size() + SHADOW_PADDING * 2 + Vector2i(0, FOOD_CONTACT.size())
	var shadow := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var origin := Vector2i(bounds.position.floor())
	var body := Rect2i(origin, Vector2i(bounds.end.ceil()) - origin).intersection(source.get_used_rect())
	var center_x := bounds.get_center().x
	for x in range(body.position.x, body.end.x):
		for y in range(body.end.y - 1, body.position.y - 1, -1):
			if source.get_pixel(x, y).a < 0.60:
				continue
			# A continuous span follows each column of the foot, tapering at the sides.
			var edge_distance := absf(x - center_x) / (bounds.size.x * 0.5)
			var profile := FOOD_CONTACT if edge_distance < 0.83 + 0.07 * sin(x * 0.49) else FOOD_CONTACT_TIP
			var point := Vector2i(x, y) + SHADOW_PADDING + Vector2i.DOWN
			for depth in profile.size():
				var row := point + Vector2i(0, depth)
				_ink_shadow_span(shadow, row, profile[depth] * 0.70, 5)
				_ink_shadow(shadow, row, profile[depth])
			break
	return shadow


static func wall_ground_shadow(source: Image) -> Image:
	var size := source.get_size() + SHADOW_PADDING * 2 + Vector2i(0, WALL_CONTACT.size())
	var shadow := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var painted := source.get_used_rect()
	for x in range(painted.position.x, painted.end.x):
		for y in range(painted.end.y - 1, painted.position.y - 1, -1):
			if source.get_pixel(x, y).a < 0.65:
				continue
			var foot := Vector2i(x, y + 1) + SHADOW_PADDING
			# Break the outer edge into short irregular runs within the same maximum reach.
			var fringe := roundi(1.5 + sin(x * 0.18) + 0.5 * sin(x * 0.41))
			# Start a full block behind the stones so the first visible row is already in contact.
			for depth in range(-SHADOW_PIXEL, WALL_CONTACT.size() - fringe):
				var point := foot + Vector2i(0, depth)
				var opacity: float = WALL_CONTACT[maxi(0, depth)]
				_ink_shadow(shadow, point + Vector2i.LEFT, opacity * 0.36)
				_ink_shadow(shadow, point + Vector2i.RIGHT, opacity * 0.36)
				_ink_shadow(shadow, point, opacity)
			break
	return shadow


static func canopy_ground_shadow(source: Image) -> Image:
	var size := source.get_size() + SHADOW_PADDING * 2 + Vector2i(0, CANOPY_CAST)
	var shadow := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var leaves := source.get_used_rect()
	for y in range(leaves.position.y, leaves.end.y):
		for x in range(leaves.position.x, leaves.end.x):
			if source.get_pixel(x, y).a < 0.52:
				continue
			var point := Vector2i(x, y + CANOPY_CAST) + SHADOW_PADDING
			_ink_shadow(shadow, point + Vector2i.LEFT, 0.30)
			_ink_shadow(shadow, point + Vector2i.RIGHT, 0.30)
			_ink_shadow(shadow, point + Vector2i(0, 2), 0.25)
			_ink_shadow(shadow, point + Vector2i(0, 3), 0.20)
			_ink_shadow(shadow, point + Vector2i(0, 4), 0.14)
			_ink_shadow(shadow, point + Vector2i.DOWN, 0.30)
			_ink_shadow(shadow, point, 0.46)
	return shadow


static func shadow_texture(mask: Image) -> ImageTexture:
	var size := (mask.get_size() + Vector2i.ONE * (SHADOW_PIXEL - 1)) / SHADOW_PIXEL * SHADOW_PIXEL
	var result := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var content := mask.get_used_rect()
	# Each block has one palette step. Coverage gives the edge a staircase without enlarging every thin trace.
	for y in range(content.position.y - content.position.y % SHADOW_PIXEL, content.end.y, SHADOW_PIXEL):
		for x in range(content.position.x - content.position.x % SHADOW_PIXEL, content.end.x, SHADOW_PIXEL):
			var area := Rect2i(x, y, SHADOW_PIXEL, SHADOW_PIXEL)
			var strongest := 0.0
			var coverage := 0.0
			for sy in range(y, mini(area.end.y, mask.get_height())):
				for sx in range(x, mini(area.end.x, mask.get_width())):
					var alpha := mask.get_pixel(sx, sy).a
					strongest = maxf(strongest, alpha)
					coverage += alpha
			var strength := lerpf(coverage / (SHADOW_PIXEL * SHADOW_PIXEL), strongest, 0.24)
			for level in range(SHADOW_LEVELS.size() - 1, 0, -1):
				var opacity: float = SHADOW_LEVELS[level]
				if strength >= (opacity + SHADOW_LEVELS[level - 1]) * 0.5:
					result.fill_rect(area, Color(FLOOR_SHADOW_TINT, opacity))
					break
	return ImageTexture.create_from_image(result)


static func _ink_shadow(shadow: Image, point: Vector2i, opacity: float) -> void:
	if opacity > shadow.get_pixelv(point).a:
		shadow.set_pixelv(point, Color(FLOOR_SHADOW_TINT, opacity))


static func _ink_shadow_span(shadow: Image, center: Vector2i, opacity: float, reach: int) -> void:
	for side in range(1, reach + 1):
		var weight := lerpf(1.0, 0.52, float(side - 1) / (reach - 1))
		var offset := Vector2i(side, 0)
		_ink_shadow(shadow, center - offset, opacity * weight)
		_ink_shadow(shadow, center + offset, opacity * weight)
