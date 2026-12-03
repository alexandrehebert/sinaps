extends RefCounted
## One ventrolateral material point and its diametrically opposed knot.
## Projection has a fixed lateral sign and a dominant ventral component.
const NECK_DISTANCE:=30.0
const HALF_SPAN:=4.5
const REFERENCE_WIDTH:=13.0
const DENSITY:=3.0
const TRIANGLE_PIVOT:=Vector2(9.95,2.8)
const KNOT_PIVOT:=Vector2(12.55,15.75)

static func separation(tangent: Vector2,width: float) -> Vector2:
	var normal:=Vector2(-tangent.y,tangent.x)
	return width*(Vector2(normal.x,normal.y*0.20)*0.75+Vector2.DOWN*0.60)

static func transform(part: String,tangent: Vector2,width: float) -> Transform2D:
	var normal:=Vector2(-tangent.y,tangent.x)
	var delta:=separation(tangent,width)
	var gain:=width/REFERENCE_WIDTH
	var x_axis: Vector2
	var y_axis: Vector2
	var pivot: Vector2
	var root:=Vector2.ZERO
	match part:
		"triangle":
			x_axis=normal*0.65*gain
			y_axis=-tangent*0.72*gain
			pivot=TRIANGLE_PIVOT
			root=delta
		"knot":
			var inward:=delta.normalized()
			x_axis=Vector2(inward.y,-inward.x)*0.48*gain
			y_axis=inward*0.48*gain
			pivot=KNOT_PIVOT
			root=-delta
		_: # The narrow wrap remains on the same actual body cross sections.
			x_axis=tangent*(HALF_SPAN*2.0/8.0)
			y_axis=normal*(width*2.0/27.0)
			pivot=Vector2(4,13.5)
	return Transform2D(x_axis,y_axis,root-x_axis*pivot.x-y_axis*pivot.y)

static func matrix(value: Transform2D) -> Array:
	return [value.x.x,value.x.y,value.y.x,value.y.y,value.origin.x,value.origin.y]

static func from_matrix(value: Array) -> Transform2D:
	return Transform2D(Vector2(value[0],value[1]),Vector2(value[2],value[3]),Vector2(value[4],value[5]))
