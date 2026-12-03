extends RefCounted
## Builds the two strips with a common sampled section at the tail join.

const EastArt := preload("res://presentation/motion/east_study_art.gd")
const TAIL_JOIN := EastArt.TAIL_JOIN
const BODY_WIDTH := EastArt.BODY_WIDTH
const SECTION_HEIGHT := EastArt.SECTION_HEIGHT


static func build(sections: Array[Dictionary], start: float, end: float, is_tail: bool, source_anchor_y: float, body_length: float) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for section in sections:
		var along: float = section["along"]
		if along < start or along > end:
			continue
		var u := along / EastArt.TAIL_TEXTURE_WIDTH
		if not is_tail:
			# Anchor the painted skin to the tail, including its one-step growth hold.
			# Extra body is revealed at the neck rather than sliding scales past the tip.
			u = (along - TAIL_JOIN) / BODY_WIDTH
		for row in [0.0, SECTION_HEIGHT]:
			var offset: float = (float(row) - source_anchor_y) * float(section["width"])
			var point: Vector2 = section["center"] + section["normal"] * offset
			vertices.append(Vector3(point.x, point.y, 0))
			uvs.append(Vector2(u, row / SECTION_HEIGHT))
			var remaining: float = body_length - along
			var neck_blend := 1.0 - smoothstep(0.0, EastArt.NECK_BLEND_LENGTH, remaining) if not is_tail else 0.0
			# The shader reads RGB as dorsal visibility, neck blend and remaining distance.
			colors.append(Color(float(section["visibility"]), neck_blend, remaining / BODY_WIDTH, 1))
	for index in range(maxi(0, vertices.size() / 2 - 1)):
		var first := index * 2
		indices.append_array(PackedInt32Array([first, first + 1, first + 2, first + 1, first + 3, first + 2]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
