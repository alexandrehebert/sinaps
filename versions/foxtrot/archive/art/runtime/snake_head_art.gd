extends RefCounted
## Paint the five distinct head views on one 36×28 native-pixel frame.
## Opposite profiles share the skin anatomy. The garment uses its own fixed neck sides.

const PIVOT := Vector2i(18, 14)
const FRAME_SIZE := Vector2i(36, 28)
const SKIN_DARK := Color("235956")
const SKIN := Color("39806b")
const SKIN_LIGHT := Color("64ad7e")
const SKIN_RIM := Color("a8ca77")
const JAW_DARK := Color("bd9669")
const JAW := Color("edcb92")
const MOUTH := Color("314940")
const EYE_DARK := Color("1b292c")
const EYE_AMBER := Color("d9822d")
const EYE_GOLD := Color("ffcb56")
const EYE_GLINT := Color("fff3bc")

# Yaw order is east, southeast, south, southwest, west, northwest, north, northeast.
static func frames() -> Array[ImageTexture]:
	var east := _east()
	var southeast := _southeast()
	var northeast := _northeast()
	return [ImageTexture.create_from_image(east), ImageTexture.create_from_image(southeast),
		ImageTexture.create_from_image(_south()), _opposite(southeast), _opposite(east),
		_opposite(northeast), ImageTexture.create_from_image(_north()),
		ImageTexture.create_from_image(northeast)]

static func _canvas() -> Image:
	return Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)

static func _opposite(source: Image) -> ImageTexture:
	var copy: Image = source.duplicate()
	copy.flip_x()
	return ImageTexture.create_from_image(copy)

static func _paint(image: Image, points: Array, color: Color) -> void:
	var polygon := PackedVector2Array(points.map(func(x: Array) -> Vector2: return Vector2(x[0], x[1])))
	for y in range(-PIVOT.y, FRAME_SIZE.y - PIVOT.y):
		for x in range(-PIVOT.x, FRAME_SIZE.x - PIVOT.x):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), polygon):
				image.set_pixel(x + PIVOT.x, y + PIVOT.y, color)

static func _block(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	image.fill_rect(Rect2i(Vector2i(x, y) + PIVOT, Vector2i(w, h)), color)

static func _scales(image: Image, marks: Array) -> void:
	for mark: Array in marks:
		_block(image, mark[0], mark[1], mark[2], 1, SKIN_LIGHT)
		if mark[2] >= 3:
			_block(image, mark[0] + 1, mark[1] - 1, mark[2] - 2, 1, SKIN_RIM)

static func _eye(image: Image, x: int, y: int, direction: int = 1) -> void:
	_paint(image, [[x - 4,y], [x - 2,y - 3], [x + 2,y - 3], [x + 4,y - 1],
		[x + 4,y + 2], [x + 2,y + 4], [x - 2,y + 4], [x - 4,y + 2]], EYE_DARK)
	_paint(image, [[x - 3,y], [x - 1,y - 2], [x + 2,y - 2], [x + 3,y],
		[x + 2,y + 3], [x - 1,y + 3], [x - 3,y + 1]], EYE_AMBER)
	_block(image, x - 2, y, 4, 2, EYE_GOLD)
	_block(image, x + direction, y - 1, 1, 4, EYE_DARK)
	_block(image, x - 1, y - 1, 1, 1, EYE_GLINT)

static func _east() -> Image:
	var image := _canvas()
	_paint(image, [[-12,-3],[-9,-7],[-5,-9],[1,-9],[6,-7],[9,-5],[14,-4],[16,-2],
		[16,3],[13,5],[8,6],[3,8],[-5,8],[-11,6],[-12,3]], SKIN_DARK)
	_paint(image, [[-12,-2],[-8,-6],[-4,-8],[1,-8],[6,-6],[9,-4],[14,-3],[15,-2],
		[15,2],[12,3],[6,3],[2,5],[-7,5],[-12,3]], SKIN)
	_paint(image, [[-8,-5],[-4,-7],[1,-7],[6,-5],[9,-3],[14,-3],[15,-1],
		[10,0],[6,-1],[2,-4],[-2,-4],[-5,-2],[-8,-2]], SKIN_LIGHT)
	_paint(image, [[-12,4],[-8,5],[-3,5],[0,4],[6,3],[11,4],[15,2],
		[15,4],[10,6],[4,7],[0,8],[-7,8],[-12,6]], JAW_DARK)
	_paint(image, [[-11,5],[-6,6],[-1,5],[4,4],[8,4],[12,4],[15,3],
		[13,5],[7,6],[3,7],[-5,7],[-11,6]], JAW)
	_eye(image, 3, -1)
	_scales(image, [[-8,-4,3],[-5,-6,2],[-10,0,2],[-7,1,3],[-4,-1,2],[9,-2,2]])
	_block(image, 13, -1, 2, 1, MOUTH)
	_block(image, 9, 3, 5, 1, MOUTH)
	return image

static func _southeast() -> Image:
	var image := _canvas()
	_paint(image, [[-12,-3],[-10,-7],[-5,-9],[1,-9],[6,-7],[10,-4],[12,1],[14,3],
		[14,7],[11,10],[6,11],[1,10],[-3,8],[-7,7],[-11,3]], SKIN_DARK)
	_paint(image, [[-11,-3],[-9,-6],[-5,-8],[1,-8],[6,-6],[9,-3],[11,2],[13,4],
		[13,7],[8,8],[3,8],[-3,6],[-8,4],[-11,1]], SKIN)
	_paint(image, [[-8,-5],[-3,-7],[1,-7],[5,-5],[9,-2],[11,2],[12,3],
		[11,5],[8,4],[4,0],[1,-2],[-3,-3],[-7,-2]], SKIN_LIGHT)
	_paint(image, [[-9,4],[-5,4],[-1,7],[4,8],[9,8],[13,6],[13,8],
		[11,10],[6,11],[1,10],[-4,8],[-8,7]], JAW_DARK)
	_paint(image, [[-8,5],[-4,5],[0,8],[4,9],[10,8],[13,7],[11,9],
		[5,10],[0,9],[-4,7],[-8,6]], JAW)
	_eye(image, 1, 1)
	_scales(image, [[-6,-5,3],[-7,-1,3],[-4,-2,2],[6,-3,2],[8,2,2]])
	_block(image, 11, 4, 1, 1, MOUTH)
	_block(image, 8, 7, 4, 1, MOUTH)
	return image

static func _south() -> Image:
	var image := _canvas()
	_paint(image, [[-10,-5],[-7,-9],[-3,-10],[3,-10],[8,-8],[11,-4],[12,2],
		[11,7],[8,10],[3,12],[-3,12],[-8,10],[-11,7],[-12,2]], SKIN_DARK)
	_paint(image, [[-10,-4],[-7,-8],[-2,-9],[3,-9],[8,-7],[10,-4],[11,2],
		[10,6],[7,8],[3,9],[-3,9],[-7,8],[-10,6],[-11,2]], SKIN)
	_paint(image, [[-7,-5],[-4,-8],[4,-8],[8,-5],[7,-3],[3,-3],[2,4],
		[-2,4],[-3,-3],[-7,-3]], SKIN_LIGHT)
	_paint(image, [[-11,6],[-8,7],[-5,7],[-3,8],[3,8],[5,7],[8,7],[11,6],
		[9,10],[4,12],[-4,12],[-9,10]], JAW_DARK)
	_paint(image, [[-9,8],[-5,8],[-3,9],[3,9],[5,8],[9,8],[7,10],
		[3,11],[-3,11],[-7,10]], JAW)
	_eye(image, -6, 0, 1)
	_eye(image, 6, 0, -1)
	_scales(image, [[-3,-6,3],[2,-5,2],[-2,-2,2],[-1,3,2]])
	_block(image, -4, 5, 2, 1, MOUTH)
	_block(image, 2, 5, 2, 1, MOUTH)
	_block(image, -3, 8, 6, 1, MOUTH)
	return image

static func _north() -> Image:
	var image := _canvas()
	_paint(image, [[-10,4],[-11,0],[-10,-4],[-7,-7],[-7,-10],[-4,-12],[4,-12],
		[7,-10],[7,-7],[10,-4],[11,0],[10,4],[7,7],[-7,7]], SKIN_DARK)
	_paint(image, [[-10,2],[-9,-3],[-6,-6],[-6,-9],[-4,-11],[4,-11],[6,-9],
		[6,-6],[9,-3],[10,2],[7,6],[-7,6]], SKIN)
	_paint(image, [[-7,-4],[-5,-7],[-4,-10],[3,-10],[5,-8],[5,-6],[8,-4],
		[8,0],[4,2],[-4,2],[-8,0]], SKIN_LIGHT)
	_paint(image, [[-5,-4],[-1,-6],[3,-5],[4,-2],[2,1],[-3,1],[-5,-1]], SKIN)
	_scales(image, [[-3,-9,3],[2,-8,2],[-5,-4,2],[-1,-3,3],[-6,0,2],[3,0,3],[-2,3,3]])
	_block(image, -8, -7, 1, 2, EYE_DARK)
	_block(image, 7, -7, 1, 2, EYE_DARK)
	return image

static func _northeast() -> Image:
	var image := _canvas()
	_paint(image, [[-11,2],[-10,-3],[-7,-6],[-2,-7],[3,-10],[8,-12],[13,-12],
		[15,-10],[15,-6],[13,-3],[9,-1],[7,3],[3,6],[-4,8],[-9,6]], SKIN_DARK)
	_paint(image, [[-10,2],[-8,-2],[-5,-5],[-1,-6],[4,-9],[9,-11],[13,-11],
		[14,-9],[14,-6],[12,-4],[8,-2],[6,3],[2,5],[-4,7],[-8,5]], SKIN)
	_paint(image, [[-8,-2],[-4,-5],[0,-5],[5,-9],[9,-10],[13,-10],[13,-8],
		[9,-7],[5,-4],[3,-1],[-1,1],[-6,1]], SKIN_LIGHT)
	_paint(image, [[-10,4],[-6,5],[-1,4],[3,3],[7,0],[10,-1],[13,-4],[12,-2],
		[8,2],[5,5],[0,7],[-5,8],[-9,6]], JAW_DARK)
	_paint(image, [[-8,5],[-4,6],[0,5],[5,3],[8,1],[6,4],[2,6],[-5,7]], JAW)
	_eye(image, 4, -3)
	_scales(image, [[-6,-1,3],[-4,-3,2],[-2,1,2],[7,-8,3],[11,-8,2]])
	_block(image, 12, -7, 1, 1, MOUTH)
	return image
