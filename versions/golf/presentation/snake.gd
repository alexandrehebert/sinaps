extends RefCounted
## Coordinates in the drawing plane are 100 units per cell, with Y down.
## Only the head and tail move along the occupied route. Retaining the
## intervening corners avoids diagonal shortcuts while turning.

const Biomes = preload("res://presentation/biomes.gd")
const MINT := Biomes.DATA.circuit.snake
const INK := Color("0b1424")
const OFFSET := Vector2(50, 50)

enum Eyes { OPEN, BLINK, CROSSED, HIDDEN }


static func center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * 100 + OFFSET


static func curves(points: PackedVector2Array) -> PackedVector2Array:
	if points.size() <= 2:
		return points
	var result := PackedVector2Array([points[0]])
	for i in range(1, points.size() - 1):
		var b := points[i]
		var incoming := points[i-1] - b
		var outgoing := points[i+1] - b
		if is_zero_approx(incoming.cross(outgoing)):
			continue
		# Even the tightest inside bend stays within the three occupied cells.
		var r := minf(42, minf(incoming.length(), outgoing.length()))
		var a := b + incoming.normalized() * r
		var c := b + outgoing.normalized() * r
		for j in 9:
			var t := j / 8.0
			result.append(a.lerp(b, t).lerp(b.lerp(c, t), t))
	result.append(points[-1])
	return result


static func _stroke(canvas: CanvasItem, path: PackedVector2Array, r: float, color: Color, tail: bool, width: float):
	r *= width
	if path.size() > 1:
		canvas.draw_polyline(path, color, r * 2.0, true)
	canvas.draw_circle(path[0], r, color, true, -1, true)
	var end := path[-1]
	if not tail:
		canvas.draw_circle(end, r, color, true, -1, true)
	elif path.size() > 1:
		# A short, rounded taper parallel to the last span.
		var tangent := path[-2].direction_to(end)
		for i in 6:
			canvas.draw_circle(end + tangent * i * 4.0 * width, r * (1 - i * 0.095), color, true, -1, true)


static func _body(canvas: CanvasItem, points: PackedVector2Array, tail: bool, style: Dictionary, shadow: Color, width := 1.0):
	if points.size() < 2 or width < 0.01:
		return
	var path := curves(points)
	var cast := path.duplicate()
	for i in cast.size():
		cast[i] += Biomes.DROP * width
	_stroke(canvas, cast, 32, shadow, tail, width)
	_stroke(canvas, path, 32, style.shade, tail, width)
	for i in path.size():
		path[i] -= Vector2(0, 5 * width)
	_stroke(canvas, path, 28, style.snake, tail, width)


static func _face(canvas: CanvasItem, p: Vector2, heading: Vector2, scale: float, eyes: Eyes, style: Dictionary, blink: float):
	if scale <= 0.01 or eyes == Eyes.HIDDEN:
		return
	canvas.draw_circle(p, 39 * scale, style.shade, true, -1, true)
	p.y -= 4 * scale
	canvas.draw_circle(p, 37 * scale, style.snake, true, -1, true)
	for side in [-1, 1]:
		if eyes == Eyes.CROSSED:
			# Keep the crosses clear of the impact ring at the nose.
			var mark: Vector2 = p + heading.orthogonal() * side * 15.5 * scale
			for slope in [-1, 1]:
				var arm := Vector2(6, 6 * slope) * scale
				canvas.draw_line(mark - arm, mark + arm, INK, 5 * scale, true)
			continue
		var eye := p + heading.rotated(side * 0.87) * 20.0 * scale
		var delta := heading.orthogonal() * (8.0 * blink * scale)
		var radius := lerpf(10.0, 2.5, blink) * scale
		canvas.draw_circle(eye-delta, radius, INK, true, -1, true)
		if blink > 0.0:
			canvas.draw_line(eye-delta, eye+delta, INK, radius*2.0, true)
			canvas.draw_circle(eye+delta, radius, INK, true, -1, true)
		if blink < 1.0:
			canvas.draw_circle(eye + Vector2(3,-3)*scale*(1.0-blink), 3.4*scale*(1.0-blink), Color.WHITE, true, -1, true)


static func paint(canvas: CanvasItem, world, previous: Dictionary, t: float, eyes: Eyes, style: Dictionary, blink: float, swallow := 0.0, dive := 0.0):
	var body: Array = world.body
	var head := center(body[0])
	var old_head := center(previous.head)
	var moving := old_head != head and t < 1
	# A lone head has no edge to store a break on. Recover its entry
	# from the matched mouth so it never sweeps across disjoint spaces.
	var entry = world.breaks.get(0)
	if moving and body.size() == 1 and world.portals.has(body[0]):
		entry = world.portals[body[0]]
	var crossing: bool = moving and entry != null
	var face := head
	var size := 1.0
	var direction := Vector2(previous.dir if t == 0.0 else world.dir)
	if moving:
		direction = Vector2(previous.dir).slerp(direction, smoothstep(0, 0.58, t))
		if crossing:
			if world.patrol_hit and world.impact == entry:
				# Contact at the source prevents the fast dive into the mouth.
				face = old_head.lerp(center(entry), t)
			elif t < 0.5:
				face = old_head.lerp(center(entry), t * 2)
				size = 1 - smoothstep(0.20, 0.5, t)
			else:
				size = smoothstep(0.5, 0.82, t)
		else:
			face = old_head.lerp(head, t)
	# A brief stretch and squint follow contact with food.
	size *= (1.0 + .16*swallow) * (1.0-smoothstep(0.0,.38,dive))
	blink = maxf(blink,.68*swallow)
	# Preblend once so overlapping strokes and taper circles cannot deepen the shadow.
	var shadow: Color = style.floor.blend(Biomes.SHADOW)
	if size > 0.01 and eyes != Eyes.HIDDEN:
		canvas.draw_circle(face + Biomes.DROP * size, 39 * size, shadow, true, -1, true)
	if body.size() == 1:
		_face(canvas, face, direction, size, eyes, style, blink)
		return
	var strip := PackedVector2Array([head if crossing else face])
	# Pull the tail along the occupied route, retaining each portal break.
	var remaining := (body.size()-1)*(1.0-dive)
	for i in range(1, ceili(remaining)+1):
		if world.breaks.has(i-1):
			_body(canvas, strip, false, style, shadow)
			var mouth := center(world.breaks[i-1])
			if i == 1 and crossing and (t < 0.5 or (world.patrol_hit and world.impact == entry)):
				mouth = face
			strip = PackedVector2Array([mouth])
		var pos := center(body[i])
		if i > remaining:
			pos = strip[-1].lerp(pos,remaining-i+1)
		if strip[-1].distance_squared_to(pos) > 0.01:
			strip.append(pos)
	var tail_width := smoothstep(0.0,.8,remaining)
	if moving and previous.tail != body[-1]:
		var last := center(previous.tail)
		if previous.tail_mouth != null:
			_body(canvas, strip, false, style, shadow)
			# Contract the entire last piece, including its rounded cap, into the mouth.
			tail_width = 1.0 - smoothstep(0.35, 1.0, t)
			strip = PackedVector2Array([center(previous.tail_mouth)])
		var trail := last.lerp(strip[-1], t)
		if trail.distance_squared_to(strip[-1]) > 0.01:
			strip.append(trail)
	_body(canvas, strip, true, style, shadow, tail_width)
	_face(canvas, face, direction, size, eyes, style, blink)
