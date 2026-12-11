extends Node2D
## The same length of skin travels around two tangent elbows, in panel pixels.

const BODY_SHADER := preload("res://game/sluice/presentation/materials/snake_body_scales.gdshader")
const FULL_ART_SHADER := preload("res://game/sluice/presentation/materials/sluice_full_body_art.gdshader")
const Wobble := preload("res://game/sluice/presentation/body/snake_wobble.gd")
const SOURCE_STRIP := Rect2i(161, 214, 80, 30)
const LEFT_X := 91.0
const RIGHT_X := 347.0
const LANE_Y := 227.0
const RADIUS := 22.0
const ARC := PI * RADIUS / 2.0
const LEFT_ARC_START := LANE_Y - RADIUS
const LEFT_ARC_END := LEFT_ARC_START + ARC
const RIGHT_ARC_START := LEFT_ARC_END + RIGHT_X - LEFT_X - 2.0 * RADIUS
const RIGHT_ARC_END := RIGHT_ARC_START + ARC
const START_DISTANCE := LEFT_ARC_END + 300.0 - LEFT_X - RADIUS
const END_DISTANCE := RIGHT_ARC_END + 405.0 - LANE_Y - RADIUS
const BODY_LENGTH := 312.0
const NECK_BLEND_LENGTH := 42.0
const NECK_RISE := 17.0
const NECK_REACH := 10.0
const NECK_ARC_ANGLE := PI * 52.0 / 180.0
const SAMPLE_COUNT := 80
const MAX_HALF_WIDTH := 14.0
const SHADOW_DROP := 8.0
const SURFACE_WIDTH_PER_PIXEL := 0.013

@export var fit_bends := false
@export_range(0.0, 4.0, 0.25) var outline_pixels := 0.0
@export var scale_strip: Texture2D
@export var match_profile_neck := false
@export var use_full_body_paint := false
@export_range(1.0, 40.0, 0.5) var max_half_width := MAX_HALF_WIDTH
@export var tail_taper_length := 34.0
@export var vertical_half_width_reduction := 0.0
@export var shadow_offset := Vector2(0.0, SHADOW_DROP)
@export var horizontal_shadow_outset := 0.0
@export var neck_blend_length := NECK_BLEND_LENGTH
@export var neck_rise := NECK_RISE

var sample_count := SAMPLE_COUNT
var repeat_body_paint := false
var wobble := Wobble.new()
var _skin: MeshInstance2D
var _indices := PackedInt32Array()

func configure(pose_atlas: Texture2D, full_paint_shader: Shader = FULL_ART_SHADER) -> void:
	if _skin != null:
		return
	var skin_material := ShaderMaterial.new()
	if use_full_body_paint:
		skin_material.shader = full_paint_shader
	else:
		var skin_texture := scale_strip
		if skin_texture == null:
			skin_texture = ImageTexture.create_from_image(pose_atlas.get_image().get_region(SOURCE_STRIP))
		skin_material.shader = BODY_SHADER
		skin_material.set_shader_parameter("scales", skin_texture)
		skin_material.set_shader_parameter("fit_bends", fit_bends)
		skin_material.set_shader_parameter("outline_pixels", outline_pixels)
	_skin = MeshInstance2D.new()
	_skin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_skin.material = skin_material
	add_child(_skin)


func _refresh_indices() -> void:
	if _indices.size() == sample_count * 6:
		return
	_indices.clear()
	for index in range(sample_count):
		var vertex := index * 2
		_indices.append_array(PackedInt32Array(
			[vertex, vertex + 1, vertex + 2, vertex + 1, vertex + 3, vertex + 2]))

func set_full_body_paint(texture: Texture2D) -> void:
	(_skin.material as ShaderMaterial).set_shader_parameter("paint", texture)

func set_full_body_flanks(east: Texture2D, west: Texture2D) -> void:
	var material := _skin.material as ShaderMaterial
	material.set_shader_parameter("east_flank", east)
	material.set_shader_parameter("west_flank", west)

func _travel_distance(progress: float) -> float:
	return lerpf(START_DISTANCE, END_DISTANCE, clampf(progress, 0.0, 1.0))

func _neck_profile(_forward: Vector2) -> float:
	return 0.0

func _neck_seating(_station: float, _forward: Vector2) -> Vector2:
	return Vector2.ZERO

func _texture_bend_angle(_station: float) -> float:
	return 0.0

func _neck_edge_offsets(_behind: float, _head: Vector2, _head_direction: Vector2,
		_section_direction: Vector2, _edges_y: Vector2) -> Vector2:
	return Vector2.ZERO

func _section_pull(_anchor: Vector2) -> Vector2:
	return Vector2.ZERO


static func _pull_edge(edge: Vector2, center: Vector2, pull: Vector2, axis: Vector2) -> Vector2:
	return edge + pull * maxf(0.0, (edge - center).dot(axis))


func _outer_edge(_cursor: float, _section: float, edge: Vector2) -> Vector2:
	return edge

func _body_length() -> float:
	return BODY_LENGTH


func _body_outset(_station: float, _behind_head: float) -> Vector2:
	return Vector2.ZERO


func _rail_break_between(_from: float, _to: float) -> bool:
	return false


func _rail_floor_y(_station: float) -> float:
	return -INF


func surface_lift_at(_point: Vector2) -> float:
	return 0.0


func _rail_width_scale(_station: float) -> float:
	return 1.0


func _rail_opacity(_station: float) -> float:
	return 1.0


func _behind_portal(_station: float, _point: Vector2) -> bool:
	return false


func set_travel(progress: float, neck_seat := Rect2(), profile_join := false,
		approach_edges := PackedVector2Array()) -> Dictionary:
	_refresh_indices()
	var length := _body_length()
	var cursor := _travel_distance(progress)
	var tail_cursor := cursor - length
	var head_center := _rail_point(cursor)
	var forward := _rail_tangent(cursor)
	var profile := _neck_profile(forward)
	var seating := _neck_seating(cursor, forward)
	var west_profile := smoothstep(0.998, 1.0, -forward.x) if fit_bends and not match_profile_neck else 0.0
	var arc_sine := sin(NECK_ARC_ANGLE)
	var arc_depth := 1.0 - cos(NECK_ARC_ANGLE)
	var vertices := PackedVector2Array()
	var vertices_uv := PackedVector2Array()
	var orientations := PackedColorArray()
	var ground_depths := PackedFloat32Array()
	var shadow_left := PackedVector2Array()
	var shadow_right := PackedVector2Array()
	var centerline := PackedVector2Array()
	var cuts := PackedInt32Array()
	var floor_limits := PackedFloat32Array()
	var paint_length := 0.0
	var previous_rail_center := Vector2.ZERO
	var previous_station := tail_cursor
	for index in range(sample_count + 1):
		var from_tail := length * float(index) / sample_count
		var station := tail_cursor + from_tail
		var rail_center := _rail_point(station)
		var width_scale := _rail_width_scale(station)
		var cut := index > 0 and _rail_break_between(previous_station, station)
		previous_station = station
		if cut:
			cuts.append(index)
		var floor_y := _rail_floor_y(station)
		floor_limits.append(floor_y)
		var direction := _rail_tangent(station)
		var surface_lift := surface_lift_at(rail_center)
		var center := rail_center + Vector2.UP * surface_lift
		center += wobble.section_offset(direction, length - from_tail, from_tail) * width_scale
		var normal := Vector2(-direction.y, direction.x)
		var taper := smoothstep(0.0, tail_taper_length, from_tail)
		var outset := _body_outset(station, length - from_tail) * taper * width_scale
		var neck := smoothstep(length - 25.0, length, from_tail)
		var vertical := absf(direction.y)
		var section_half_width := max_half_width - vertical_half_width_reduction * smoothstep(0.45, 0.98, vertical)
		var body_half_width := lerpf(0.85, section_half_width, taper)
		var half_width := body_half_width - neck * 3.0
		var skin_center := center
		var skin_half_width := half_width
		var upper_rounding := Vector2.ZERO
		if length - from_tail < neck_blend_length:
			var neck_phase := clampf(1.0 - (length - from_tail) / neck_blend_length, 0.0, 1.0)
			var arc_x := neck_phase * arc_sine
			var arc_y := sqrt(1.0 - arc_x * arc_x)
			# The circular rise meets the rail horizontally and climbs into the jaw.
			var lift := neck_rise * (1.0 - arc_y) / arc_depth
			var reach := NECK_REACH * smoothstep(0.0, 1.0, neck_phase)
			skin_center += (Vector2.UP * lift + forward * reach) * profile * width_scale
			var seat_phase := clampf(inverse_lerp(0.34, 1.0, neck_phase), 0.0, 1.0)
			skin_center += seating * smoothstep(0.0, 1.0, seat_phase) * width_scale
			skin_half_width -= absf(seating.x) * 0.4 * smoothstep(0.62, 1.0, neck_phase)
			if west_profile > 0.0:
				# Widen the rising flank across its own slope, then taper it under the cloth.
				var lift_rate := neck_rise * arc_x * arc_sine * profile / (arc_depth * arc_y)
				lift_rate -= seating.y * 6.0 * seat_phase * (1.0 - seat_phase) / 0.66
				var reach_rate := NECK_REACH * 6.0 * neck_phase * (1.0 - neck_phase) * profile
				var slope := lift_rate / (neck_blend_length + reach_rate)
				var full_width := body_half_width * sqrt(1.0 + slope * slope)
				var exposed := 1.0 - smoothstep(0.72, 1.0, neck_phase)
				skin_half_width = lerpf(skin_half_width, full_width, west_profile * exposed)
				upper_rounding = Vector2.UP * 8.0 * west_profile * smoothstep(0.43, 0.96, neck_phase)
		# A north–south rise reads as a fuller section over the tread, centered on the rail.
		var raised_width := 1.0 + vertical * surface_lift * SURFACE_WIDTH_PER_PIXEL
		var cross_section := normal * skin_half_width * width_scale * raised_width
		var west_facing := 1.0 if direction.x < 0.0 else 0.0
		var orientation := Color(vertical, west_facing, float(_behind_portal(station, rail_center)), _rail_opacity(station))
		if use_full_body_paint:
			if repeat_body_paint and index > 0:
				# Follow the rail length so the scale pattern stays seated as the body sways.
				var spacing := previous_rail_center.distance_to(rail_center) if not cut else length / sample_count
				paint_length += spacing
			var paint_u := paint_length if repeat_body_paint else from_tail / length
			vertices_uv.append(Vector2(paint_u, 0.0))
			vertices_uv.append(Vector2(paint_u, 1.0))
		else:
			# The outer flank travels farther around a bend than the inner flank.
			var flank_distance := half_width * _texture_bend_angle(station)
			vertices_uv.append(Vector2((from_tail + flank_distance) / SOURCE_STRIP.size.x, 0.0))
			vertices_uv.append(Vector2((from_tail - flank_distance) / SOURCE_STRIP.size.x, 1.0))
		centerline.append(center)
		previous_rail_center = rail_center
		var first_edge := skin_center - cross_section - normal * outset.x
		var second_edge := skin_center + cross_section + normal * outset.y + upper_rounding * width_scale
		var edge_offsets := _neck_edge_offsets(length - from_tail, head_center, forward,
			direction, Vector2(first_edge.y, second_edge.y))
		first_edge.y += edge_offsets.x
		second_edge.y += edge_offsets.y
		var pull := _section_pull(rail_center)
		first_edge = _outer_edge(cursor, station, first_edge)
		var shadow_center := center + shadow_offset * taper * width_scale
		var shadow_width := normal * (half_width + horizontal_shadow_outset * taper * absf(direction.x)) * width_scale
		var left := shadow_center - shadow_width - normal * outset.x
		var right := shadow_center + shadow_width + normal * outset.y
		if pull != Vector2.ZERO:
			var pull_axis := pull.normalized()
			first_edge = _pull_edge(first_edge, skin_center, pull, pull_axis)
			second_edge = _pull_edge(second_edge, skin_center, pull, pull_axis)
			left = _pull_edge(left, shadow_center, pull, pull_axis)
			right = _pull_edge(right, shadow_center, pull, pull_axis)
		vertices.append(first_edge)
		vertices.append(second_edge)
		orientations.append(orientation)
		orientations.append(orientation)
		ground_depths.append(rail_center.y)
		ground_depths.append(rail_center.y)
		left.y = maxf(left.y, floor_y)
		right.y = maxf(right.y, floor_y)
		shadow_left.append(left)
		shadow_right.append(right)

	if neck_seat.has_area():
		var profile_weight := smoothstep(0.92, 1.0, absf(forward.x)) if profile_join else 0.0
		var round_weight := profile_weight * smoothstep(0.92, 1.0, absf(_rail_tangent(cursor - 38.0).x))
		_seat_neck(vertices, neck_seat, profile_weight, round_weight)
	if approach_edges.size() == vertices.size():
		var bend_weight := smoothstep(0.0, 0.26, forward.y) * (1.0 - smoothstep(0.84, 1.0, forward.y))
		if bend_weight > 0.0:
			_round_descent_collar(vertices, bend_weight)
		_limit_descent_collar(vertices, approach_edges)
	var visible_indices := _indices
	if not cuts.is_empty():
		visible_indices = _indices.duplicate()
		for cut_index in range(cuts.size() - 1, -1, -1):
			var triangle_start := (cuts[cut_index] - 1) * 6
			visible_indices = visible_indices.slice(0, triangle_start) + visible_indices.slice(triangle_start + 6)
	for section in range(floor_limits.size()):
		var floor_y := floor_limits[section]
		if is_finite(floor_y):
			for edge in range(section * 2, section * 2 + 2):
				vertices[edge].y = maxf(vertices[edge].y, floor_y)
	if _skin != null:
		var attributes := []
		attributes.resize(Mesh.ARRAY_MAX)
		attributes[Mesh.ARRAY_VERTEX] = vertices
		attributes[Mesh.ARRAY_TEX_UV] = vertices_uv
		attributes[Mesh.ARRAY_COLOR] = orientations
		attributes[Mesh.ARRAY_INDEX] = visible_indices
		attributes[Mesh.ARRAY_CUSTOM0] = ground_depths
		var flags := Mesh.ARRAY_FLAG_USE_2D_VERTICES | (Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, attributes, [], {}, flags)
		_skin.mesh = mesh
	shadow_right.reverse()
	shadow_left.append_array(shadow_right)

	return {
		"ground": centerline[-1],
		"forward": forward,
		"tail": centerline[0],
		"length": length,
		"travel": cursor - START_DISTANCE,
		"centerline": centerline,
		"cuts": cuts,
		"indices": visible_indices,
		"paint_length": paint_length,
		"shadow": shadow_left,
	}


func _round_descent_collar(vertices: PackedVector2Array, bend_weight: float) -> void:
	var spacing := _body_length() / sample_count
	var end := vertices.size() - 2
	var original := vertices.duplicate()
	# Round the fitted centerline over a few sections on each side. Keep the
	# fitted cap in place and blend back into the straight flank.
	for section in range(1, ceili(63.0 / spacing)):
		var edge := end - section * 2
		var sample_span := mini(section, 4)
		var offset := Vector2.ZERO
		var total := 0.0
		for sample in range(-sample_span, sample_span + 1):
			var neighbor := edge + sample * 2
			var weight := float(sample_span + 1 - absi(sample))
			offset += (original[neighbor] + original[neighbor + 1] - original[edge] - original[edge + 1]) * weight
			total += weight
		var blend := bend_weight * (1.0 - smoothstep(43.0, 63.0, section * spacing))
		var shift := offset * (0.5 * blend / total)
		vertices[edge] += shift
		vertices[edge + 1] += shift


func _limit_descent_collar(vertices: PackedVector2Array, approach_edges: PackedVector2Array) -> void:
	# Spread the height correction across neighboring sections so it joins
	# the flank gradually. Translate each pair together to keep its width.
	# The final cap stays seated inside the head.
	var drops := PackedFloat32Array()
	drops.resize(vertices.size() / 2 - 1)
	for section in range(drops.size()):
		var edge := section * 2
		drops[section] = maxf(0.0, maxf(approach_edges[edge].y - vertices[edge].y,
			approach_edges[edge + 1].y - vertices[edge + 1].y))
	for section in range(drops.size()):
		var drop := drops[section]
		for neighbor in range(maxi(0, section - 5), mini(drops.size(), section + 6)):
			var distance := float(neighbor - section)
			drop = maxf(drop, drops[neighbor] - 0.50 * distance * distance)
		var edge := section * 2
		vertices[edge].y += drop
		vertices[edge + 1].y += drop


func _seat_neck(vertices: PackedVector2Array, seat: Rect2, profile_weight: float,
		round_weight: float) -> void:
	# Blend the last cross-sections toward the skin under the jaw. Leave the
	# rail, UV stations, flank farther back, and ground shadow in place.
	var end := vertices.size() - 2
	var cap := (vertices[end] + vertices[end + 1]) * 0.5
	var correction := cap.clamp(seat.position, seat.end) - cap
	# Settle the shift before the tight shoulder so neighboring sections
	# can enter the head without crossing.
	var reach := clampf(42.0 + 1.35 * correction.length(), 48.0, 95.0)
	var section_spacing := _body_length() / sample_count
	# During the door exit the remaining trail can be shorter than the collar.
	var last_section := mini(sample_count, ceili(reach / section_spacing)) if section_spacing > 0.0 else 0
	for section in range(last_section, -1, -1):
		var behind := float(section) * section_spacing
		var weight := 1.0 - smoothstep(14.0, reach, behind)
		var edge := end - section * 2
		# Keep the straight flank level longer so only the collar rises
		# into the jaw. Both body edges receive the same displacement.
		var lift_weight := 1.0 - smoothstep(6.0, 49.0, behind)
		# Keep the visible arc climbing until it disappears behind the jaw.
		# The settled profile can use an ascending tangent at the overlap.
		var round_lift := pow(clampf(1.0 - behind / 49.0, 0.0, 1.0), 1.65)
		lift_weight = lerpf(lift_weight, round_lift, round_weight * 0.4)
		var rise := lerpf(weight, lift_weight, profile_weight)
		var offset := correction * Vector2(weight, rise)
		vertices[edge] += offset
		vertices[edge + 1] += offset

	if round_weight > 0.0 and section_spacing > 0.0:
		_round_profile_neck(vertices, round_weight, section_spacing)

	# The exposed cross-sections retain their measured width. Only the final
	# cap is narrow enough to sit completely inside the bare head.
	var middle := (vertices[end] + vertices[end + 1]) * 0.5
	var cap_half_width := ((vertices[end + 1] - vertices[end]) * 0.5).limit_length(6.0)
	vertices[end] = middle - cap_half_width
	vertices[end + 1] = middle + cap_half_width


func _round_profile_neck(vertices: PackedVector2Array, profile_weight: float, spacing: float) -> void:
	# Turn the cross-sections with the rise so the two contours round off
	# together. Rotate around each midpoint to retain the painted width.
	var end := vertices.size() - 2
	for section in range(mini(sample_count, ceili(52.0 / spacing)), -1, -1):
		var edge := end - section * 2
		var rear := maxi(0, edge - 4)
		var front := mini(edge + 4, end)
		var tangent := vertices[front] + vertices[front + 1] - vertices[rear] - vertices[rear + 1]
		if tangent.length_squared() < 0.001:
			continue
		var middle := (vertices[edge] + vertices[edge + 1]) * 0.5
		var width := (vertices[edge + 1] - vertices[edge]) * 0.5
		var normal := tangent.orthogonal()
		if width.dot(normal) < 0.0:
			normal = -normal
		var behind := float(section) * spacing
		var blend := profile_weight * (0.65 * (1.0 - smoothstep(28.0, 52.0, behind))
			+ 0.35 * (1.0 - smoothstep(10.0, 24.0, behind)))
		width = width.rotated(width.angle_to(normal) * blend)
		vertices[edge] = middle - width
		vertices[edge + 1] = middle + width


func _rail_point(distance: float) -> Vector2:
	if distance < LEFT_ARC_START:
		return Vector2(LEFT_X, distance)
	if distance <= LEFT_ARC_END:
		var phase := (distance - LEFT_ARC_START) / RADIUS
		return Vector2(LEFT_X + RADIUS * (1.0 - cos(phase)), LEFT_ARC_START + RADIUS * sin(phase))
	if distance < RIGHT_ARC_START:
		return Vector2(LEFT_X + RADIUS + distance - LEFT_ARC_END, LANE_Y)
	if distance <= RIGHT_ARC_END:
		var phase := (distance - RIGHT_ARC_START) / RADIUS
		return Vector2(RIGHT_X - RADIUS + RADIUS * sin(phase), LANE_Y + RADIUS * (1.0 - cos(phase)))
	return Vector2(RIGHT_X, LANE_Y + RADIUS + distance - RIGHT_ARC_END)

func _rail_tangent(distance: float) -> Vector2:
	if distance <= LEFT_ARC_START or distance >= RIGHT_ARC_END:
		return Vector2.DOWN
	if distance < LEFT_ARC_END:
		var phase := (distance - LEFT_ARC_START) / RADIUS
		return Vector2(sin(phase), cos(phase))
	if distance <= RIGHT_ARC_START:
		return Vector2.RIGHT
	var phase := (distance - RIGHT_ARC_START) / RADIUS
	return Vector2(cos(phase), sin(phase))
