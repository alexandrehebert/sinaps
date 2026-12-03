extends "res://archive/turn_studies/live_sluice_head.gd"
## Match crown, eye, snout, jaw and cloth features across the new yaw keys.

const SOUTH_WEST_SOCKET := Vector2i(82, 83)
const KNOT_RECT := Rect2i(28, 39, 24, 37)
const SOUTH_WEST_PINS := [
	[Vector2(75,24), Vector2(92,25), Vector2(103,34), Vector2(108,53),
		Vector2(99,68), Vector2(87,77), Vector2(70,76), Vector2(58,65),
		Vector2(52,46), Vector2(65,53), Vector2(98,53), Vector2(81,67),
		Vector2(91,81), Vector2(77,98), Vector2(59,80), Vector2(82,83)],
	[Vector2(69,24), Vector2(87,24), Vector2(100,35), Vector2(104,52),
		Vector2(97,69), Vector2(80,79), Vector2(63,77), Vector2(49,63),
		Vector2(47,45), Vector2(57,57), Vector2(89,55), Vector2(66,69),
		Vector2(92,81), Vector2(77,97), Vector2(63,80), Vector2(82,83)],
	[Vector2(59,24), Vector2(80,25), Vector2(93,36), Vector2(96,52),
		Vector2(85,69), Vector2(64,77), Vector2(48,76), Vector2(38,69),
		Vector2(42,46), Vector2(44,58), Vector2(70,56), Vector2(48,69),
		Vector2(82,83), Vector2(70,94), Vector2(58,81), Vector2(80,79)],
	[Vector2(57,24), Vector2(78,24), Vector2(93,36), Vector2(97,50),
		Vector2(88,63), Vector2(67,71), Vector2(46,71), Vector2(34,64),
		Vector2(47,43), Vector2(43,55), Vector2(66,51), Vector2(39,62),
		Vector2(83,82), Vector2(74,91), Vector2(64,76), Vector2(82,76)],
	[Vector2(53,24), Vector2(72,24), Vector2(87,34), Vector2(92,49),
		Vector2(86,62), Vector2(66,71), Vector2(39,70), Vector2(22,63),
		Vector2(36,44), Vector2(33,52), Vector2(58,49), Vector2(29,60),
		Vector2(82,82), Vector2(71,94), Vector2(64,77), Vector2(83,75)],
]

var _knot: Image
@export var knot_cover_degrees := 0.0

func configure(pose_atlas: Texture2D, floor_atlas: Texture2D = null) -> void:
	var knot_slot := _turn_sheet_pins().size()
	# A held atlas baked by the factory can already contain the opening knot.
	_knot = null
	if turn_sheet.get_width() >= CEL_SIZE.x * (knot_slot + 1):
		var knot_region := Rect2i(KNOT_RECT.position + Vector2i(CEL_SIZE.x * knot_slot, 0), KNOT_RECT.size)
		_knot = turn_sheet.get_image().get_region(knot_region)
	super.configure(pose_atlas, floor_atlas)

func put_pose(ground: Vector2, yaw: float) -> void:
	super.put_pose(ground, angle_difference(PI / 2.0, yaw))

func _turn_sheet_pins() -> Array:
	if yaw_landmarks != null:
		return yaw_landmarks.poses
	return registered_pins if not registered_pins.is_empty() else SOUTH_WEST_PINS

func _cel_socket() -> Vector2i:
	return SOUTH_WEST_SOCKET

func _copy_frame(sheet: Image, cel: Image, frame: int) -> void:
	var steps := _yaw_steps()
	if knot_cover_degrees > 0.0 and not hold_authored_cels:
		steps = maxi(1, roundi((_frame_count - 1) * knot_cover_degrees / 90.0))
	if _knot == null or frame >= steps:
		super._copy_frame(sheet, cel, frame)
		return
	# The near edge of the knot tucks behind the opaque head as it yaws.
	# The same pixels move inward and foreshorten without crossing the face.
	var phase := float(frame) / steps
	var width := roundi(lerpf(KNOT_RECT.size.x, 10.0, phase))
	var knot := _knot.duplicate() as Image
	knot.resize(width, KNOT_RECT.size.y, Image.INTERPOLATE_NEAREST)
	var composed := Image.create_empty(CEL_SIZE.x, CEL_SIZE.y, false, Image.FORMAT_RGBA8)
	var position := KNOT_RECT.position + Vector2i(roundi(phase * 29.0), -roundi(phase * 6.0))
	composed.blit_rect(knot, Rect2i(Vector2i.ZERO, knot.get_size()), position)
	composed.blend_rect(cel, Rect2i(Vector2i.ZERO, CEL_SIZE), Vector2i.ZERO)
	super._copy_frame(sheet, composed, frame)
