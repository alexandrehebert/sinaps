extends "res://archive/snake/snake_bandana_b.gd"
## Project the approved flap and knot paint onto their fixed throat attachments.
## The contact hem and the near/far clipping follow the fitted neck rails.

const PAINT = preload("res://archive/art/runtime/sluice-b-sequential-cloth-v1.png")
const PAINT_CELL := 64
const PAINT_ANCHOR := Vector2(32.0, 24.0)
const PAINT_SIZE := Vector2(128.0, 64.0)
const SOURCE_TO_NATIVE := 24.0 / 63.0
const QUAD := [Vector2.ZERO, Vector2(64, 0), Vector2(64, 64), Vector2(0, 64)]

func _draw_triangle(layer: Node2D) -> void:
	var scale := SOURCE_TO_NATIVE * _size
	var axial := absf(_forward.y)
	# Gravity stays screen-down. At end-on angles the outside edge still lies
	# outboard of its attachment, allowing the panel to peek around the jaw.
	var drape := Vector2.DOWN * 0.8 + _right * (0.20 + 0.30 * axial)
	drape -= _right * (_lag * 0.07)
	_draw_painted_piece(layer, 0, triangle_root, _forward * scale, drape * scale,
		_right, _triangle_depth)

func _draw_knot(layer: Node2D) -> void:
	var scale := SOURCE_TO_NATIVE * _size
	_draw_painted_piece(layer, 1, knot_root, _forward * scale, _right * scale,
		-_right, -_triangle_depth)

func _draw_painted_piece(layer: Node2D, index: int, root: Vector2, across: Vector2,
		down: Vector2, outward: Vector2, depth: float) -> void:
	var area := across.cross(down)
	if absf(area) < 0.002:
		return
	var vertices := PackedVector2Array()
	for corner: Vector2 in QUAD:
		var offset := corner - PAINT_ANCHOR
		vertices.append(root + across * offset.x + down * offset.y)
	if layer == near_layer:
		vertices = _clip_to_front(vertices, root, outward, depth)
	if vertices.size() < 3:
		return
	var uv := PackedVector2Array()
	var tile := Vector2(index * PAINT_CELL, 0.0)
	for vertex in vertices:
		var projected := vertex - root
		var texel := Vector2(projected.cross(down), across.cross(projected)) / area
		uv.append((texel + PAINT_ANCHOR + tile) / PAINT_SIZE)
	layer.draw_polygon(vertices, PackedColorArray([Color.WHITE]), uv, PAINT)
