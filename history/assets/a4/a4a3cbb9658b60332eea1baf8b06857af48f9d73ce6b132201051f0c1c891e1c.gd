extends RefCounted
## Continuous material coordinates for the new assembled cloth paint.
const NECK_DISTANCE:=30.0
const HALF_SPAN:=4.5
const REFERENCE_WIDTH:=13.0
const DENSITY:=3.0
const TRIANGLE_PIVOT:=Vector2(27,0)
const KNOT_PIVOT:=Vector2(18,14)

static func separation(tangent: Vector2,width: float) -> Vector2:
	var normal:=Vector2(-tangent.y,tangent.x)
	return width*(Vector2(normal.x,normal.y*0.20)*0.75+Vector2.DOWN*0.60)

static func transform(part: String,tangent: Vector2,width: float) -> Transform2D:
	var delta:=separation(tangent,width)
	var gain:=width/REFERENCE_WIDTH
	var outward:=delta.normalized()
	var across:=Vector2(outward.y,-outward.x)
	var x_axis: Vector2
	var y_axis: Vector2
	var pivot: Vector2
	var root:=Vector2.ZERO
	match part:
		"triangle":
			x_axis=across*(14.0/42.0)*gain
			y_axis=outward*(width*1.16-delta.length()*0.25)/33.0
			pivot=TRIANGLE_PIVOT
			# The broad top fold begins inside the painted wrap, not at an
			# isolated point outside it. The triangle extends onto the flank.
			root=delta*0.25
		"knot":
			x_axis=across/3.0*gain
			y_axis=outward/3.0*gain
			pivot=KNOT_PIVOT
			root=-delta
		_: # The narrow wrap remains on the same actual body cross sections.
			x_axis=tangent*(HALF_SPAN*2.0/27.0)
			y_axis=Vector2(-tangent.y,tangent.x)*(width*2.0/78.0)
			pivot=Vector2(13.5,39)
	return Transform2D(x_axis,y_axis,root-x_axis*pivot.x-y_axis*pivot.y)

static func matrix(value: Transform2D) -> Array:
	return [value.x.x,value.x.y,value.y.x,value.y.y,value.origin.x,value.origin.y]

static func from_matrix(value: Array) -> Transform2D:
	return Transform2D(Vector2(value[0],value[1]),Vector2(value[2],value[3]),Vector2(value[4],value[5]))
