extends Sprite2D
## Reproject the original cels around tracked body, jaw, cloth and shadow points.

const WARP = preload("res://archive/exact_pose/exact_turn_motion.gdshader")
const EDGE := 495
const INSET := Vector2(16, 38)
const LANDMARKS := [
	[Vector2(107,136),Vector2(107,207),Vector2(107,237),Vector2(114,253),Vector2(145,265),
		Vector2(199,265),Vector2(253,265),Vector2(297,260),Vector2(312,243),Vector2(308,218),
		Vector2(337,194),Vector2(348,216),Vector2(382,224),Vector2(355,239),
		Vector2(288,224),Vector2(319,274),Vector2(345,284)],
	[Vector2(107,202),Vector2(105,230),Vector2(108,246),Vector2(126,261),Vector2(161,265),
		Vector2(218,265),Vector2(270,265),Vector2(327,262),Vector2(341,246),Vector2(336,224),
		Vector2(367,200),Vector2(378,225),Vector2(414,231),Vector2(387,247),
		Vector2(318,225),Vector2(351,280),Vector2(378,285)],
	[Vector2(107,202),Vector2(105,230),Vector2(108,246),Vector2(126,261),Vector2(162,265),
		Vector2(220,265),Vector2(272,265),Vector2(326,262),Vector2(343,251),Vector2(336,232),
		Vector2(367,209),Vector2(374,241),Vector2(410,258),Vector2(385,270),
		Vector2(318,225),Vector2(347,285),Vector2(378,289)],
	[Vector2(154,226),Vector2(155,242),Vector2(170,255),Vector2(195,264),Vector2(230,265),
		Vector2(283,265),Vector2(332,265),Vector2(359,278),Vector2(362,316),Vector2(342,330),
		Vector2(363,314),Vector2(349,343),Vector2(374,361),Vector2(363,370),
		Vector2(330,311),Vector2(337,376),Vector2(361,386)],
	[Vector2(218,227),Vector2(221,243),Vector2(236,257),Vector2(255,265),Vector2(289,265),
		Vector2(340,265),Vector2(363,293),Vector2(362,344),Vector2(362,380),Vector2(342,394),
		Vector2(363,378),Vector2(349,407),Vector2(374,425),Vector2(363,434),
		Vector2(330,375),Vector2(337,440),Vector2(361,450)],
	[Vector2(239,235),Vector2(246,250),Vector2(260,260),Vector2(281,265),Vector2(316,265),
		Vector2(358,276),Vector2(363,328),Vector2(362,408),Vector2(362,444),Vector2(342,458),
		Vector2(363,442),Vector2(349,471),Vector2(374,489),Vector2(363,498),
		Vector2(330,439),Vector2(337,504),Vector2(361,514)],
]

# The sewn cloth, skull and its contact shadow travel as one layer.
const HEAD_CUTS := [
	[Vector2(273,190),Vector2(400,185),Vector2(397,294),Vector2(298,295),
		Vector2(305,270),Vector2(300,252),Vector2(274,249)],
	[Vector2(302,196),Vector2(430,190),Vector2(424,294),Vector2(327,295),
		Vector2(335,272),Vector2(330,252),Vector2(302,249)],
	[Vector2(302,205),Vector2(431,197),Vector2(425,304),Vector2(328,301),
		Vector2(337,274),Vector2(330,252),Vector2(302,250)],
	[Vector2(312,293),Vector2(343,291),Vector2(346,310),Vector2(394,308),
		Vector2(404,353),Vector2(396,403),Vector2(328,409),Vector2(305,362)],
	[Vector2(312,357),Vector2(343,355),Vector2(346,374),Vector2(394,372),
		Vector2(404,417),Vector2(396,467),Vector2(328,473),Vector2(305,426)],
	[Vector2(312,421),Vector2(343,419),Vector2(346,438),Vector2(394,436),
		Vector2(404,481),Vector2(396,531),Vector2(328,537),Vector2(305,490)],
]

var _body_paint: Array[ImageTexture] = []
var _head_paint: Array[ImageTexture] = []
var _rig: Array[PackedVector2Array] = []
var _shader := ShaderMaterial.new()
var _pair := -1

func configure(floor_atlas: Texture2D, pose_atlas: Texture2D) -> void:
	var cels: Array[Image] = []
	var floor_image := floor_atlas.get_image()
	var pose_image := pose_atlas.get_image()
	for index in range(LANDMARKS.size()):
		var slot := Vector2i(index % 3, floori(index / 3.0))
		var rect := Rect2i(slot * EDGE, Vector2i(EDGE, EDGE))
		cels.append(pose_image.get_region(rect))
		var points := PackedVector2Array()
		for landmark: Vector2 in LANDMARKS[index]:
			points.append(landmark - INSET)
		_rig.append(points)
	var board := _make_board(floor_image.get_region(Rect2i(0, 0, EDGE, EDGE)))
	for index in range(cels.size()):
		var cel := _trim_margin(cels[index], board)
		var head := Image.create_empty(EDGE, EDGE, false, Image.FORMAT_RGBA8)
		var cut := PackedVector2Array(HEAD_CUTS[index])
		for y in range(EDGE):
			for x in range(EDGE):
				var color := cel.get_pixel(x, y)
				if color.a > 0.0 and Geometry2D.is_point_in_polygon(Vector2(x, y) + INSET, cut):
					head.set_pixel(x, y, color)
					cel.set_pixel(x, y, Color.TRANSPARENT)
		_body_paint.append(ImageTexture.create_from_image(cel))
		_head_paint.append(ImageTexture.create_from_image(head))
	texture = ImageTexture.create_from_image(board)
	_shader.shader = WARP
	_shader.set_shader_parameter("exact_floor", floor_atlas)
	material = _shader

func tween_pair(index: int, weight: float) -> void:
	if index != _pair:
		_pair = index
		_shader.set_shader_parameter("floor_slot", Vector2(index % 3, floori(index / 3.0)))
		_shader.set_shader_parameter("before_body", _body_paint[index])
		_shader.set_shader_parameter("after_body", _body_paint[index + 1])
		_shader.set_shader_parameter("before_head", _head_paint[index])
		_shader.set_shader_parameter("after_head", _head_paint[index + 1])
		_shader.set_shader_parameter("before_pins", _rig[index])
		_shader.set_shader_parameter("after_pins", _rig[index + 1])
	_shader.set_shader_parameter("phase", weight)

func _make_board(first_floor: Image) -> Image:
	var board: Image = first_floor.duplicate()
	# Patch only the open matte using clear flagstones three tiles down in
	# the same panel. Other poses can contain shadows at those coordinates.
	const CLEAR_ROWS_OFFSET := 189
	for y in range(EDGE - CLEAR_ROWS_OFFSET):
		for x in range(EDGE):
			if board.get_pixel(x, y).a < 0.5:
				board.set_pixel(x, y, first_floor.get_pixel(x, y + CLEAR_ROWS_OFFSET))
	return board

func _trim_margin(cel: Image, board: Image) -> Image:
	var paint: Image = cel.duplicate()
	for y in range(EDGE):
		for x in range(EDGE):
			var pixel := paint.get_pixel(x, y)
			if pixel.a < 0.5:
				continue
			var ground := board.get_pixel(x, y)
			var difference := maxf(absf(pixel.r - ground.r),
				maxf(absf(pixel.g - ground.g), absf(pixel.b - ground.b)))
			var warm_floor := pixel.r > 0.66 and pixel.g < pixel.r * 0.66 and pixel.b > pixel.g * 0.49
			var dark_edge := pixel.get_luminance() < 0.27
			if warm_floor or (difference < 0.075 and not dark_edge):
				paint.set_pixel(x, y, Color.TRANSPARENT)
	return paint
