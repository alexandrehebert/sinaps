extends RefCounted
## Neutral B yaw drawings at the gallery's native pixel pitch. Angles run clockwise.

const PIVOT := Vector2i(20, 16)
const SIZE := Vector2i(40, 32)
const INK := Color("26341b")
const DARK := Color("315420")
const GREEN := Color("507a24")
const LIGHT := Color("71972f")
const GOLD := Color("a9a431")
const SPOT := Color("c1ae37")
const JAW_SHADE := Color("aca97f")
const JAW := Color("f2edce")
const EDGE := Color("faf5e1")
const EYE := Color("292c18")
const IRIS := Color("e8aa45")

static func frames() -> Array[ImageTexture]:
	var east := _east()
	var southeast := _southeast()
	var northeast := _northeast()
	return [_texture(east), _texture(southeast), _texture(_south()), _texture(southeast, true),
		_texture(east, true), _texture(northeast, true), _texture(_north()), _texture(northeast)]

static func _texture(image: Image, mirrored := false) -> ImageTexture:
	if mirrored:
		image = image.duplicate()
		image.flip_x()
	return ImageTexture.create_from_image(image)

static func _canvas() -> Image:
	return Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)

static func _paint(image: Image, coords: Array, pigment: Color) -> void:
	var polygon := PackedVector2Array()
	for point in coords:
		polygon.append(Vector2(point[0], point[1]) + Vector2(PIVOT))
	for y in range(SIZE.y):
		for x in range(SIZE.x):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), polygon):
				image.set_pixel(x, y, pigment)

static func _dot(image: Image, x: int, y: int, pigment: Color, width := 1) -> void:
	image.fill_rect(Rect2i(Vector2i(x, y) + PIVOT, Vector2i(width, 1)), pigment)

static func _eye(image: Image, x: int, y: int, lean := 0) -> void:
	_paint(image, [[x-5,y-2],[x-2,y-3],[x+2,y-3+lean],[x+5,y-1+lean],
		[x+3,y+1],[x+1,y+2],[x-2,y+2],[x-4,y+1]], EYE)
	_dot(image, x - 2, y, IRIS, 4)
	_dot(image, x - 1, y + 1, IRIS, 3)
	_dot(image, x + 1, y, EYE)
	_dot(image, x - 1, y - 1, EDGE)
	_dot(image, x - 4, y - 3, GOLD, 4)
	_dot(image, x, y - 3 + lean, GOLD, 3)

static func _east() -> Image:
	var image := _canvas()
	_paint(image, [[-5,2],[-7,-3],[-6,-7],[-3,-11],[1,-14],[8,-15],[13,-14],
		[17,-11],[20,-7],[20,-3],[17,0],[12,2],[6,2],[1,4],[-4,4]], INK)
	_paint(image, [[-5,2],[-6,-3],[-5,-7],[-2,-11],[2,-13],[8,-14],[13,-13],
		[16,-10],[19,-7],[19,-3],[16,-1],[11,1],[6,1],[0,3]], DARK)
	_paint(image, [[-5,-5],[-3,-9],[1,-12],[7,-13],[12,-12],[15,-9],[19,-6],
		[18,-4],[13,-4],[8,-2],[3,-2],[-1,-4]], GREEN)
	_paint(image, [[-3,-8],[1,-11],[7,-12],[12,-11],[16,-8],[13,-7],
		[9,-9],[2,-8],[-1,-6]], LIGHT)
	_paint(image, [[-5,-1],[-2,-3],[3,-3],[6,-2],[12,-3],[17,-4],[19,-5],[19,-3],
		[16,0],[11,1],[6,1],[1,3],[-3,2]], JAW_SHADE)
	_paint(image, [[-3,-1],[0,-2],[5,-1],[10,-2],[16,-3],[19,-4],[18,-2],
		[15,0],[8,0],[4,1],[0,2],[-3,1]], JAW)
	_dot(image, 1, 0, EDGE, 5)
	_dot(image, 12, -2, INK, 6)
	_dot(image, 17, -6, DARK, 2)
	_dot(image, -3, -7, LIGHT, 2)
	_dot(image, 0, -10, SPOT, 2)
	_eye(image, 7, -7)
	return image

static func _southeast() -> Image:
	var image := _canvas()
	_paint(image, [[-7,-3],[-7,-8],[-3,-13],[3,-15],[8,-14],[12,-11],[15,-7],
		[18,-3],[18,2],[14,5],[8,5],[2,3],[-3,2],[-6,0]], INK)
	_paint(image, [[-6,-3],[-6,-8],[-2,-12],[3,-14],[8,-13],[11,-10],[14,-6],
		[17,-2],[17,2],[14,4],[8,4],[2,2],[-3,1]], DARK)
	_paint(image, [[-5,-7],[-2,-11],[3,-13],[8,-12],[11,-9],[13,-5],[17,-1],
		[14,1],[9,0],[4,-2],[-2,-3],[-5,-4]], GREEN)
	_paint(image, [[-4,-8],[-1,-11],[4,-12],[8,-11],[11,-8],[11,-6],[7,-8],
		[4,-9],[-1,-8]], LIGHT)
	_paint(image, [[-5,-3],[-2,-3],[3,-2],[8,0],[12,1],[17,-1],[17,2],[14,4],
		[9,4],[4,3],[-1,1],[-4,0]], JAW_SHADE)
	_paint(image, [[-4,-2],[1,-2],[5,0],[10,2],[15,1],[17,0],[16,2],[13,3],[9,3],
		[3,2],[-2,0]], JAW)
	_dot(image, 13, 1, INK, 3)
	_dot(image, 14, -2, DARK, 2)
	_dot(image, -1, -10, SPOT, 2)
	_eye(image, 5, -6, 1)
	return image

static func _south() -> Image:
	var image := _canvas()
	_paint(image, [[-10,-6],[-7,-11],[-3,-14],[3,-14],[7,-11],[10,-6],[11,0],
		[9,4],[6,7],[2,9],[-2,9],[-6,7],[-9,4],[-11,0]], INK)
	_paint(image, [[-10,-3],[-8,-8],[-5,-11],[-2,-13],[2,-13],[5,-11],[8,-8],
		[10,-3],[10,1],[7,5],[4,7],[-4,7],[-7,5],[-10,1]], DARK)
	_paint(image, [[-8,-6],[-5,-10],[0,-12],[5,-10],[8,-6],[9,-2],[6,0],
		[2,-1],[0,-4],[-2,-1],[-6,0],[-9,-2]], GREEN)
	_paint(image, [[-6,-8],[-3,-10],[3,-10],[6,-8],[4,-6],[0,-5],[-4,-6]], LIGHT)
	_paint(image, [[-10,-1],[-8,1],[-6,3],[-3,4],[3,4],[6,3],[8,1],[10,-1],
		[9,3],[6,6],[2,8],[-2,8],[-6,6],[-9,3]], JAW_SHADE)
	_paint(image, [[-8,2],[-5,4],[0,5],[5,4],[8,2],[7,4],[4,7],[-4,7],[-7,4]], JAW)
	_dot(image, -3, 5, INK)
	_dot(image, 2, 5, INK)
	_dot(image, -2, 7, EDGE, 4)
	for side: int in [-1, 1]:
		var eye_x := 5 * side
		_paint(image, [[eye_x-3,-4],[eye_x-2,-6],[eye_x+2,-6],[eye_x+3,-4],
			[eye_x+2,-2],[eye_x-2,-2]], EYE)
		_dot(image, eye_x - 2, -4, IRIS, 4)
		_dot(image, eye_x, -4, EYE)
		_dot(image, eye_x - 1, -5, EDGE)
		_dot(image, eye_x - 2, -7, GOLD, 4)
	return image

static func _north() -> Image:
	var image := _canvas()
	_paint(image, [[-7,3],[-10,-1],[-11,-6],[-9,-12],[-6,-15],[6,-15],
		[9,-12],[11,-6],[10,-1],[7,3],[4,5],[-4,5]], INK)
	_paint(image, [[-7,2],[-9,-1],[-10,-6],[-8,-12],[-5,-14],[5,-14],[8,-12],
		[10,-6],[9,-1],[7,2],[4,5],[-4,5]], DARK)
	_paint(image, [[-8,-2],[-9,-7],[-7,-11],[-4,-13],[4,-13],[7,-11],[9,-7],
		[8,-2],[4,1],[-4,1]], GREEN)
	_paint(image, [[-5,-5],[-7,-8],[-4,-11],[3,-11],[6,-9],[7,-6],[4,-5],
		[1,-5],[-2,-3]], LIGHT)
	_paint(image, [[-3,-12],[3,-12],[5,-10],[1,-9],[-2,-10]], GOLD)
	_dot(image, -7, -8, SPOT)
	_dot(image, 6, -8, GOLD, 2)
	return image

static func _northeast() -> Image:
	var image := _canvas()
	_paint(image, [[-7,1],[-8,-5],[-6,-10],[-2,-13],[4,-15],[10,-15],[14,-13],
		[16,-9],[15,-5],[12,-1],[8,2],[1,5],[-4,5]], INK)
	_paint(image, [[-7,1],[-7,-4],[-5,-9],[-1,-12],[4,-14],[10,-14],[13,-12],
		[15,-9],[14,-5],[11,-1],[7,1],[1,4],[-4,4]], DARK)
	_paint(image, [[-5,-2],[-6,-6],[-3,-10],[1,-12],[6,-13],[11,-13],[14,-10],
		[13,-6],[9,-4],[6,0],[0,2],[-4,1]], GREEN)
	_paint(image, [[-4,-7],[-1,-10],[6,-12],[11,-12],[13,-10],[11,-8],
		[6,-9],[2,-7],[-2,-5]], LIGHT)
	_paint(image, [[8,-1],[12,-4],[14,-8],[15,-9],[14,-5],[11,-1],[8,1]], JAW_SHADE)
	_dot(image, 12, -5, JAW)
	_dot(image, 11, -8, EYE, 2)
	_dot(image, 12, -9, IRIS)
	_dot(image, 0, -10, GOLD, 3)
	_dot(image, -3, -5, GOLD, 2)
	return image
