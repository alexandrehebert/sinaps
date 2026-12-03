extends Node2D
## Visual prototype: generated paint on continuous geometry, no game simulation.

const TILE := 48.0
const BODY_WIDTH := 26.0
const CORNER_RADIUS := TILE * 0.35
const ASSET_ROOT := "res://art/exports/reference-charlie-v1/"
const DETAIL_ROOT := "res://art/exports/reference-charlie-v2/"
const AssetLoader = preload("res://presentation/food_library.gd")

var path: Array[Vector2i] = []
var clock := 0.0
var animated := false
var show_guides := false
var digestion := false
var issues := PackedStringArray()
var textures: Dictionary = {}
var frame_metadata: Dictionary = {}
var geometry: Dictionary = {}
var _meshes: Array[ArrayMesh] = []


static func reference_paths() -> Array[Array]:
	return [
		[Vector2i(3, 9), Vector2i(3, 8), Vector2i(3, 7), Vector2i(3, 6), Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(5, 6), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7)],
		[Vector2i(2, 9), Vector2i(2, 8), Vector2i(2, 7), Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(5, 6), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5)],
		[Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6)],
	]


static func center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2.ONE * 0.5) * TILE


static func smooth_path(cells: Array[Vector2i]) -> PackedVector2Array:
	var result := PackedVector2Array()
	if cells.is_empty():
		return result
	result.append(center(cells[0]))
	for index in range(1, cells.size() - 1):
		var pivot := center(cells[index])
		var incoming := Vector2(cells[index] - cells[index - 1])
		var outgoing := Vector2(cells[index + 1] - cells[index])
		if incoming == outgoing:
			_append_line(result, pivot)
		else:
			var entry := pivot - incoming * CORNER_RADIUS
			var exit := pivot + outgoing * CORNER_RADIUS
			_append_line(result, entry)
			for sample in range(1, 17):
				var t := float(sample) / 16.0
				result.append(entry * (1 - t) * (1 - t) + pivot * 2 * t * (1 - t) + exit * t * t)
	if cells.size() > 1:
		_append_line(result, center(cells[-1]))
	return result


static func _append_line(points: PackedVector2Array, destination: Vector2) -> void:
	var start := points[-1]
	var steps := maxi(1, ceili(start.distance_to(destination) / 2.0))
	for sample in range(1, steps + 1):
		points.append(start.lerp(destination, float(sample) / steps))


static func build_geometry(cells: Array[Vector2i], time: float, wave: bool, bulge: bool) -> Dictionary:
	var points := smooth_path(cells)
	var base_points := points.duplicate()
	var distances := PackedFloat32Array()
	var normals := PackedVector2Array()
	var widths := PackedFloat32Array()
	var total := 0.0
	for index in points.size():
		if index > 0:
			total += points[index].distance_to(points[index - 1])
		distances.append(total)
	for index in points.size():
		var previous: Vector2 = base_points[maxi(0, index - 1)]
		var next: Vector2 = base_points[mini(points.size() - 1, index + 1)]
		var tangent := (next - previous).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		normals.append(normal)
		var remaining := total - distances[index]
		var width := BODY_WIDTH
		if bulge:
			var traveling := fmod(time * 65.0, maxf(1, total - 90)) + 25.0
			width += 5.0 * exp(-pow((remaining - traveling) / 18.0, 2))
		widths.append(width)
		if wave:
			var endpoint_envelope := clampf(distances[index] / 60, 0, 1) * clampf(remaining / 55, 0, 1)
			points[index] += normal * sin(distances[index] / 45 - time * 2.5) * 1.2 * endpoint_envelope
	return {"points": points, "distances": distances, "normals": normals, "widths": widths, "length": total}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for directory in [ASSET_ROOT, DETAIL_ROOT]:
		if not FileAccess.file_exists(directory + "manifest.json"):
			issues.append("Missing Charlie manifest: " + directory)
			continue
		var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory + "manifest.json"))
		for frame_name in manifest.get("frames", {}):
			var frame: Dictionary = manifest["frames"][frame_name]
			var key: String = str(frame_name).replace("_", "-")
			var texture := AssetLoader.read_texture(directory + str(frame["image"]))
			if texture == null:
				issues.append("Missing asset: " + key)
			else:
				textures[key] = texture
				frame_metadata[key] = frame
	set_pose(0)


func set_pose(index: int) -> void:
	path.assign(reference_paths()[posmod(index, reference_paths().size())])
	_refresh()


func _process(delta: float) -> void:
	if animated:
		clock += delta
		_refresh()


func _refresh() -> void:
	geometry = build_geometry(path, clock, animated, digestion)
	queue_redraw()


func _draw() -> void:
	if textures.size() != 4 or path.is_empty():
		return
	_meshes.clear()
	var total: float = geometry["length"]
	var tail_length := minf(textures["tail-e"].get_width(), total - 72)
	var tail_mesh := _strip(0, tail_length + 1.0, textures["tail-e"].get_width(), true, tail_length)
	var body_mesh := _strip(tail_length - 1.0, total - 13.0, textures["body-ribbon"].get_width(), false, tail_length)
	var shadow := Transform2D(0, Vector2(2, 4))
	draw_mesh(tail_mesh, textures["tail-e"], shadow, Color(0, 0, 0, 0.32))
	draw_mesh(body_mesh, textures["body-ribbon"], shadow, Color(0, 0, 0, 0.32))
	var head_anchor: Array = frame_metadata["head-e"]["anchor"]
	var neck_anchor: Array = frame_metadata["head-e"]["neck_attach_estimate"]
	var collar_anchor: Array = frame_metadata["bandana-e"]["collar_anchor_estimate"]
	var head_position := center(path[-1]) - Vector2(float(head_anchor[0]), float(head_anchor[1]))
	var collar_position := head_position + Vector2(float(neck_anchor[0]), float(neck_anchor[1]))
	var bandana_size: Vector2 = textures["bandana-e"].get_size()
	var bandana_rect := Rect2(collar_position - Vector2(float(collar_anchor[0]), float(collar_anchor[1])), bandana_size)
	draw_texture_rect(textures["head-e"], Rect2(head_position + Vector2(2, 4), Vector2.ONE * 48), false, Color(0, 0, 0, 0.3))
	draw_texture_rect(textures["bandana-e"], Rect2(bandana_rect.position + Vector2(2, 4), bandana_rect.size), false, Color(0, 0, 0, 0.3))
	draw_mesh(tail_mesh, textures["tail-e"])
	draw_mesh(body_mesh, textures["body-ribbon"])
	draw_texture_rect(textures["head-e"], Rect2(head_position, Vector2.ONE * 48), false)
	draw_texture_rect(textures["bandana-e"], bandana_rect, false)
	if show_guides:
		for cell in path:
			draw_rect(Rect2(Vector2(cell) * TILE, Vector2.ONE * TILE), Color(1, 0.89, 0.47, 0.2))
			draw_circle(center(cell), 2, Color("ffe6a0"))
		draw_polyline(geometry["points"], Color(1, 0.8, 0.4, 0.75), 1)


func _strip(start: float, end: float, texture_width: float, is_tail: bool, tail_length: float) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var points: PackedVector2Array = geometry["points"]
	var distances: PackedFloat32Array = geometry["distances"]
	var normals: PackedVector2Array = geometry["normals"]
	var widths: PackedFloat32Array = geometry["widths"]
	for index in points.size():
		if distances[index] < start or distances[index] > end:
			continue
		var half_width := widths[index] * 0.5
		var u := (distances[index] - tail_length) / texture_width
		if is_tail:
			u = clampf(1.0 - distances[index] / tail_length, 0.005, 0.995)
		for side in [-1.0, 1.0]:
			var offset: float = half_width * float(side)
			if is_tail:
				# The source tail base is centered at y=13 in a 28px image.
				offset = -13.0 if side < 0 else 15.0
			var point: Vector2 = points[index] + normals[index] * offset
			vertices.append(Vector3(point.x, point.y, 0))
			uvs.append(Vector2(u, 0.02 if side < 0 else 0.98))
	for row in maxi(0, vertices.size() / 2 - 1):
		var a := row * 2
		indices.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	if not vertices.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes.append(mesh)
	return mesh
