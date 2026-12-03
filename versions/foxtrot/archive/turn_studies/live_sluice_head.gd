extends Sprite2D
## Source-pixel cels for the head and its sewn bandana, registered at the neck.

const YawLandmarks = preload("res://archive/turn_studies/sluice_yaw_landmarks.gd")

const PANEL_EDGE := 495
const PANEL_INSET := Vector2i(16, 38)
const CEL_SIZE := Vector2i(144, 152)
const NECK := Vector2i(54, 83)
const FRAMES_PER_INTERVAL := 15
const EXTRA_VIEWS: Texture2D = preload("res://archive/art/runtime/sluice-b-extra-head-views-v1.png")
const COLUMNS := 7
const SOURCE_POSES := [0, 2, 3]
const SOURCE_SOCKETS := [Vector2i(310, 265), Vector2i(341, 265), Vector2i(362, 316)]

# All coordinates refer to the original 1× review window. The cuts leave the
# along-path body and the painted contact shadow to their own render layers.
const HEAD_OUTLINES := [
	[Vector2(300, 224), Vector2(305, 210), Vector2(316, 199), Vector2(328, 192),
		Vector2(352, 191), Vector2(365, 196), Vector2(376, 207), Vector2(386, 216),
		Vector2(386, 228), Vector2(375, 239), Vector2(347, 241), Vector2(341, 239),
		Vector2(338, 254), Vector2(332, 267), Vector2(323, 279), Vector2(316, 273),
		Vector2(306, 260), Vector2(301, 250), Vector2(297, 247), Vector2(285, 253),
		Vector2(276, 252), Vector2(273, 243), Vector2(282, 234), Vector2(285, 232),
		Vector2(278, 228), Vector2(277, 215), Vector2(286, 211), Vector2(295, 215)],
	[Vector2(333, 226), Vector2(342, 214), Vector2(353, 207), Vector2(378, 207),
		Vector2(389, 212), Vector2(399, 219), Vector2(405, 236), Vector2(412, 252),
		Vector2(412, 260), Vector2(403, 271), Vector2(395, 275), Vector2(382, 273),
		Vector2(362, 269), Vector2(350, 288), Vector2(345, 291), Vector2(338, 282),
		Vector2(332, 269), Vector2(326, 253), Vector2(324, 246), Vector2(315, 252),
		Vector2(304, 253), Vector2(302, 243), Vector2(313, 234), Vector2(311, 231),
		Vector2(308, 229), Vector2(307, 214), Vector2(317, 211), Vector2(325, 216)],
	[Vector2(346, 304), Vector2(375, 304), Vector2(385, 317), Vector2(391, 330),
		Vector2(393, 349), Vector2(388, 360), Vector2(375, 374), Vector2(356, 374),
		Vector2(347, 367), Vector2(337, 380), Vector2(331, 377), Vector2(329, 365),
		Vector2(328, 337), Vector2(321, 333), Vector2(315, 326), Vector2(317, 316),
		Vector2(321, 314), Vector2(317, 305), Vector2(321, 296), Vector2(330, 295),
		Vector2(341, 300), Vector2(345, 304)],
]

# Cels share landmarks for the head silhouette, eye, snout, knot, and flap.
# All poses share the same feature order so the cloth follows the jaw.
const SOURCE_PINS := [
	[Vector2(332,193), Vector2(353,194), Vector2(373,208), Vector2(382,224),
		Vector2(365,238), Vector2(341,240), Vector2(315,233), Vector2(306,219),
		Vector2(348,216), Vector2(361,218), Vector2(283,216), Vector2(295,228),
		Vector2(278,246), Vector2(299,240), Vector2(319,263), Vector2(322,275),
		Vector2(334,255), Vector2(302,250)],
	[Vector2(354,211), Vector2(377,210), Vector2(396,222), Vector2(409,254),
		Vector2(393,272), Vector2(369,267), Vector2(345,253), Vector2(334,236),
		Vector2(373,241), Vector2(390,246), Vector2(313,216), Vector2(325,228),
		Vector2(308,246), Vector2(329,240), Vector2(343,271), Vector2(347,287),
		Vector2(356,269), Vector2(331,255)],
	[Vector2(347,317), Vector2(367,313), Vector2(382,326), Vector2(389,348),
		Vector2(371,369), Vector2(354,368), Vector2(343,352), Vector2(340,334),
		Vector2(350,342), Vector2(377,342), Vector2(323,301), Vector2(338,311),
		Vector2(320,325), Vector2(337,326), Vector2(334,356), Vector2(335,375),
		Vector2(343,362), Vector2(331,341)],
]

# Registered coordinates for the independently painted 22.5° and 67.5° views.
const EXTRA_PINS := [
	[Vector2(70,19), Vector2(91,19), Vector2(112,39), Vector2(124,63),
		Vector2(111,73), Vector2(82,71), Vector2(58,65), Vector2(44,46),
		Vector2(89,49), Vector2(103,54), Vector2(24,42), Vector2(40,55),
		Vector2(22,69), Vector2(43,61), Vector2(58,85), Vector2(64,99),
		Vector2(77,82), Vector2(45,73)],
	[Vector2(56,51), Vector2(75,50), Vector2(95,63), Vector2(102,93),
		Vector2(86,101), Vector2(64,99), Vector2(45,94), Vector2(36,76),
		Vector2(66,79), Vector2(99,80), Vector2(17,74), Vector2(32,85),
		Vector2(16,96), Vector2(36,89), Vector2(51,112), Vector2(54,124),
		Vector2(69,103), Vector2(40,101)],
]

const STEEP_PINS := [
	Vector2(57,49), Vector2(74,49), Vector2(93,65), Vector2(95,95),
	Vector2(83,103), Vector2(63,103), Vector2(43,94), Vector2(31,74),
	Vector2(54,81), Vector2(93,81), Vector2(17,73), Vector2(32,86),
	Vector2(17,98), Vector2(34,90), Vector2(49,110), Vector2(59,125),
	Vector2(75,106), Vector2(38,101),
]

# Shared feature order on the five views from the single redrawn sheet.
const TURN_SHEET_PINS := [
	[Vector2(76,23), Vector2(100,24), Vector2(116,32), Vector2(130,50),
		Vector2(123,63), Vector2(104,66), Vector2(74,66), Vector2(58,48),
		Vector2(95,44), Vector2(115,48), Vector2(38,43), Vector2(52,52),
		Vector2(36,66), Vector2(54,59), Vector2(67,81), Vector2(69,96),
		Vector2(81,76), Vector2(55,77)],
	[Vector2(70,23), Vector2(91,23), Vector2(107,31), Vector2(122,52),
		Vector2(113,65), Vector2(97,68), Vector2(67,66), Vector2(50,48),
		Vector2(87,46), Vector2(110,50), Vector2(32,42), Vector2(46,52),
		Vector2(30,66), Vector2(48,59), Vector2(60,81), Vector2(63,96),
		Vector2(77,75), Vector2(48,78)],
	[Vector2(62,22), Vector2(85,24), Vector2(100,34), Vector2(107,64),
		Vector2(97,76), Vector2(78,73), Vector2(57,63), Vector2(42,47),
		Vector2(75,52), Vector2(96,60), Vector2(24,41), Vector2(38,52),
		Vector2(22,65), Vector2(40,58), Vector2(52,81), Vector2(55,95),
		Vector2(68,77), Vector2(41,78)],
	[Vector2(51,23), Vector2(72,23), Vector2(87,34), Vector2(90,65),
		Vector2(79,75), Vector2(58,71), Vector2(41,60), Vector2(31,46),
		Vector2(61,51), Vector2(90,53), Vector2(14,40), Vector2(29,51),
		Vector2(12,65), Vector2(31,59), Vector2(44,82), Vector2(47,97),
		Vector2(61,77), Vector2(31,77)],
	[Vector2(43,23), Vector2(65,23), Vector2(76,34), Vector2(76,64),
		Vector2(64,75), Vector2(46,76), Vector2(32,67), Vector2(24,48),
		Vector2(38,53), Vector2(70,53), Vector2(6,40), Vector2(22,51),
		Vector2(6,65), Vector2(24,58), Vector2(42,85), Vector2(49,99),
		Vector2(61,79), Vector2(26,78)],
]

@export var turn_sheet: Texture2D
@export var steep_view: Texture2D
@export var fine_yaw := false
@export var preserve_morph_detail := false
@export var registered_pins: Array[PackedVector2Array] = []
@export var yaw_landmarks: YawLandmarks
@export_range(0, 30) var yaw_steps_override := 0
@export var hold_authored_cels := false
# One-based pose numbers. Keep the endpoint art available for both turns.
@export var omit_held_poses: PackedInt32Array

var _frame_count := 0
var _shown_frame := -1
var _held_frames := PackedInt32Array()

func configure(pose_atlas: Texture2D, _floor_atlas: Texture2D = null) -> void:
	var source := pose_atlas.get_image()
	var extras := EXTRA_VIEWS.get_image()
	var cels: Array[Image] = []
	var pins: Array[PackedVector2Array] = []
	var contours: Array[PackedFloat32Array] = []
	if turn_sheet != null:
		var painted_turn := turn_sheet.get_image()
		var painted_pins := _turn_sheet_pins()
		for index in range(painted_pins.size()):
			cels.append(painted_turn.get_region(Rect2i(Vector2i(index * CEL_SIZE.x, 0), CEL_SIZE)))
			pins.append(_with_frame_corners(PackedVector2Array(painted_pins[index])))
	else:
		for index in range(SOURCE_POSES.size()):
			cels.append(_extract_cel(source, index))
			pins.append(_registered_pins(index))
			if index == 1 and steep_view != null:
				cels.append(steep_view.get_image())
				pins.append(_with_frame_corners(PackedVector2Array(STEEP_PINS)))
			elif index < EXTRA_PINS.size():
				cels.append(extras.get_region(Rect2i(Vector2i(index * CEL_SIZE.x, 0), CEL_SIZE)))
				pins.append(_with_frame_corners(PackedVector2Array(EXTRA_PINS[index])))
	var steps := _yaw_steps()
	_frame_count = (cels.size() - 1) * steps + 1
	var rows := ceili(float(_frame_count) / COLUMNS)
	var sheet := Image.create_empty(CEL_SIZE.x * COLUMNS, CEL_SIZE.y * rows, false, Image.FORMAT_RGBA8)
	if hold_authored_cels:
		set_omitted_held_poses(omit_held_poses)
		for index in range(cels.size()):
			_copy_frame(sheet, cels[index], index)
	else:
		for cel in cels:
			contours.append(_signed_contour(cel))
		for index in range(cels.size() - 1):
			_copy_frame(sheet, cels[index], index * steps)
			var before := pins[index]
			var after := pins[index + 1]
			var midpoint := _interpolate_pins(before, after, 0.5)
			var triangles := Geometry2D.triangulate_delaunay(midpoint)
			for frame in range(1, steps):
				var fraction := float(frame) / steps
				var cel := _reproject(cels[index], cels[index + 1], contours[index], contours[index + 1],
					before, after, triangles, fraction)
				_copy_frame(sheet, cel, index * steps + frame)
		_copy_frame(sheet, cels[-1], _frame_count - 1)
	texture = ImageTexture.create_from_image(sheet)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	offset = -Vector2(_cel_socket())
	region_enabled = true
	region_filter_clip_enabled = true
	_shown_frame = -1
	put_pose(Vector2.ZERO, 0.0)

func _turn_sheet_pins() -> Array:
	if yaw_landmarks != null:
		return yaw_landmarks.poses
	return registered_pins if not registered_pins.is_empty() else TURN_SHEET_PINS

func _yaw_steps() -> int:
	if hold_authored_cels:
		return 1
	if yaw_steps_override > 0:
		return yaw_steps_override
	return FRAMES_PER_INTERVAL * 2 if fine_yaw else FRAMES_PER_INTERVAL

func _cel_socket() -> Vector2i:
	return NECK

func set_omitted_held_poses(omitted: PackedInt32Array) -> void:
	omit_held_poses = omitted
	_held_frames.clear()
	for index in range(_frame_count):
		if index == 0 or index == _frame_count - 1 or not omitted.has(index + 1):
			_held_frames.append(index)

func put_pose(ground: Vector2, yaw: float) -> void:
	position = ground
	if _frame_count == 0:
		return
	var fractional_frame := clampf(yaw / (PI / 2.0), 0.0, 1.0) * (_frame_count - 1)
	var frame := roundi(fractional_frame)
	if hold_authored_cels and not _held_frames.has(frame):
		var nearest_distance := INF
		for candidate in _held_frames:
			var distance := absf(float(candidate) - fractional_frame)
			if distance <= nearest_distance:
				nearest_distance = distance
				frame = candidate
	if frame != _shown_frame:
		_shown_frame = frame
		region_rect = Rect2(Vector2(_frame_origin(frame)), Vector2(CEL_SIZE))

func _extract_cel(source: Image, index: int) -> Image:
	var cel := Image.create_empty(CEL_SIZE.x, CEL_SIZE.y, false, Image.FORMAT_RGBA8)
	var pose: int = SOURCE_POSES[index]
	var anchor: Vector2i = SOURCE_SOCKETS[index]
	var panel := Vector2i(posmod(pose, 3), floori(float(pose) / 3)) * PANEL_EDGE
	var outline := PackedVector2Array(HEAD_OUTLINES[index])
	for y in range(CEL_SIZE.y):
		for x in range(CEL_SIZE.x):
			var point := Vector2i(x, y) - NECK + anchor
			if not Geometry2D.is_point_in_polygon(Vector2(point) + Vector2(0.5, 0.5), outline):
				continue
			var paint := source.get_pixelv(point - PANEL_INSET + panel)
			if paint.a > 0.5 and _is_subject(paint):
				cel.set_pixel(x, y, paint)
	return cel

func _is_subject(color: Color) -> bool:
	# The floor and its brown shadow have substantially more blue in their
	# orange ramp than the saffron cloth, and a much redder ramp than skin.
	return color.r < 0.29 or color.g > color.r * 0.76 or color.b < color.g * 0.49

func _registered_pins(index: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var anchor: Vector2i = SOURCE_SOCKETS[index]
	for point: Vector2 in SOURCE_PINS[index]:
		points.append(point - Vector2(anchor) + Vector2(NECK))
	return _with_frame_corners(points)

func _with_frame_corners(points: PackedVector2Array) -> PackedVector2Array:
	points.append_array(PackedVector2Array([Vector2.ZERO, Vector2(CEL_SIZE.x, 0),
		Vector2(CEL_SIZE), Vector2(0, CEL_SIZE.y)]))
	return points

func _interpolate_pins(before: PackedVector2Array, after: PackedVector2Array,
		fraction: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(before.size()):
		points.append(before[index].lerp(after[index], fraction))
	return points

func _signed_contour(cel: Image) -> PackedFloat32Array:
	# Transport the edge as a single hard contour. The distance fields make
	# the narrower front silhouette take shape over several turns of yaw.
	var to_paint := _distance_field(cel, true)
	var to_air := _distance_field(cel, false)
	for pixel in range(to_air.size()):
		to_air[pixel] -= to_paint[pixel]
	return to_air

func _distance_field(cel: Image, to_paint: bool) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	result.resize(CEL_SIZE.x * CEL_SIZE.y)
	for y in range(CEL_SIZE.y):
		for x in range(CEL_SIZE.x):
			var pixel := y * CEL_SIZE.x + x
			result[pixel] = 0.0 if (cel.get_pixel(x, y).a > 0.5) == to_paint else 144.0
			if x > 0:
				result[pixel] = minf(result[pixel], result[pixel - 1] + 1.0)
			if y > 0:
				result[pixel] = minf(result[pixel], result[pixel - CEL_SIZE.x] + 1.0)
	for y in range(CEL_SIZE.y - 1, -1, -1):
		for x in range(CEL_SIZE.x - 1, -1, -1):
			var pixel := y * CEL_SIZE.x + x
			if x + 1 < CEL_SIZE.x:
				result[pixel] = minf(result[pixel], result[pixel + 1] + 1.0)
			if y + 1 < CEL_SIZE.y:
				result[pixel] = minf(result[pixel], result[pixel + CEL_SIZE.x] + 1.0)
	return result

func _reproject(first: Image, second: Image, first_contour: PackedFloat32Array,
		second_contour: PackedFloat32Array, before: PackedVector2Array, after: PackedVector2Array,
		triangles: PackedInt32Array, fraction: float) -> Image:
	var cel := Image.create_empty(CEL_SIZE.x, CEL_SIZE.y, false, Image.FORMAT_RGBA8)
	var points := _interpolate_pins(before, after, fraction)
	var paint_phase := fraction if fine_yaw else smoothstep(0.32, 0.68, fraction)
	var bounds := Rect2i(Vector2i.ZERO, CEL_SIZE)
	for triangle in range(0, triangles.size(), 3):
		var a := triangles[triangle]
		var b := triangles[triangle + 1]
		var c := triangles[triangle + 2]
		var origin := points[a]
		var along := points[b] - origin
		var down := points[c] - origin
		var area := along.cross(down)
		if absf(area) < 0.01:
			continue
		var lower := origin.min(points[b]).min(points[c]).floor().max(Vector2.ZERO)
		var upper := origin.max(points[b]).max(points[c]).ceil().min(Vector2(CEL_SIZE))
		var first_along := before[b] - before[a]
		var first_down := before[c] - before[a]
		var second_along := after[b] - after[a]
		var second_down := after[c] - after[a]
		for y in range(int(lower.y), int(upper.y)):
			for x in range(int(lower.x), int(upper.x)):
				var offset_to_pixel := Vector2(x + 0.5, y + 0.5) - origin
				var along_weight := offset_to_pixel.cross(down) / area
				var down_weight := along.cross(offset_to_pixel) / area
				if along_weight < -0.00001 or down_weight < -0.00001 						or along_weight + down_weight > 1.00001:
					continue
				var old_point := before[a] + first_along * along_weight + first_down * down_weight
				var new_point := after[a] + second_along * along_weight + second_down * down_weight
				var old := Vector2i(old_point.floor())
				var new := Vector2i(new_point.floor())
				if not bounds.has_point(old) or not bounds.has_point(new):
					continue
				var edge := lerpf(first_contour[old.y * CEL_SIZE.x + old.x],
					second_contour[new.y * CEL_SIZE.x + new.x], fraction)
				if fine_yaw:
					edge = lerpf(_sample_contour(first_contour, old_point),
						_sample_contour(second_contour, new_point), fraction)
				if edge <= 0.0:
					continue
				var a_paint := first.get_pixelv(old)
				var b_paint := second.get_pixelv(new)
				if fine_yaw:
					a_paint = _sample_paint(first, old_point, a_paint)
					b_paint = _sample_paint(second, new_point, b_paint)
				if a_paint.a < 0.5:
					cel.set_pixel(x, y, b_paint)
				elif b_paint.a < 0.5:
					cel.set_pixel(x, y, a_paint)
				else:
					# Only shared interior pixels blend, after reprojection
					# has registered the eye and the sewn cloth features.
					var phase := paint_phase
					if preserve_morph_detail and y >= 38 and y <= 73:
						# Agreeing paint ramps can transition gradually. Keep
						# a single source at high-contrast features like the eye.
						var contrast := maxf(absf(a_paint.r - b_paint.r),
							maxf(absf(a_paint.g - b_paint.g), absf(a_paint.b - b_paint.b)))
						var face_weight := smoothstep(37.0, 44.0, y) * (1.0 - smoothstep(66.0, 74.0, y))
						phase = lerpf(phase, roundf(fraction), face_weight * smoothstep(0.14, 0.35, contrast))
					cel.set_pixel(x, y, a_paint.lerp(b_paint, phase))
	return cel

func _sample_contour(field: PackedFloat32Array, point: Vector2) -> float:
	var center := (point - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(CEL_SIZE - Vector2i(2, 2)))
	var pixel := Vector2i(center.floor())
	var part := center - Vector2(pixel)
	var index := pixel.y * CEL_SIZE.x + pixel.x
	var top := lerpf(field[index], field[index + 1], part.x)
	var bottom := lerpf(field[index + CEL_SIZE.x], field[index + CEL_SIZE.x + 1], part.x)
	return lerpf(top, bottom, part.y)

func _sample_paint(source: Image, point: Vector2, nearest: Color) -> Color:
	if nearest.a < 0.5:
		return nearest
	var center := (point - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(CEL_SIZE - Vector2i(2, 2)))
	var pixel := Vector2i(center.floor())
	var part := center - Vector2(pixel)
	var top_left := source.get_pixelv(pixel)
	var top_right := source.get_pixelv(pixel + Vector2i.RIGHT)
	var bottom_left := source.get_pixelv(pixel + Vector2i.DOWN)
	var bottom_right := source.get_pixelv(pixel + Vector2i.ONE)
	# Keep the silhouette hard and avoid blending transparent RGB into the ink.
	if minf(minf(top_left.a, top_right.a), minf(bottom_left.a, bottom_right.a)) < 0.5:
		return nearest
	return top_left.lerp(top_right, part.x).lerp(bottom_left.lerp(bottom_right, part.x), part.y)

func _frame_origin(frame: int) -> Vector2i:
	return Vector2i(posmod(frame, COLUMNS), floori(float(frame) / COLUMNS)) * CEL_SIZE

func _copy_frame(sheet: Image, cel: Image, frame: int) -> void:
	sheet.blit_rect(cel, Rect2i(Vector2i.ZERO, CEL_SIZE), _frame_origin(frame))
