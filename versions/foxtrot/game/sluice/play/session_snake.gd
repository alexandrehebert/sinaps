extends Node2D
## Renders the same snake along the entire recorded trail.

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const BiteArt := preload("res://game/sluice/play/sluice_bite_art.gd")
const FallenFit := preload("res://game/sluice/play/sluice_fallen_fit.gd")
const Tongue := preload("res://game/sluice/presentation/sluice_tongue.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const SessionBody := preload("res://game/sluice/play/session_body.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const FACINGS := ["right", "down-right", "down", "down-left", "left", "up-left", "up", "up-right"]
const READY_IDLE_CYCLE := 4.1
const BITE_OPENING_PROGRESS := 0.72
const BITE_OPEN_PROGRESS := 0.92
const BITE_OPEN_SECONDS := 0.105
const TURN_BITE_OPEN_SECONDS := 0.16
const BITE_END_SECONDS := 0.20
const CHEW_RELAX_SECONDS := BITE_END_SECONDS + 0.15
const EAT_END_SECONDS := CHEW_RELAX_SECONDS + 0.15
const BITE_DIVE_HOLD_SECONDS := 0.06
const BITE_DIVE_PIXELS := 8.0
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const FALLEN_ART := "res://game/sluice/art/heads/defeat/shadowed-eyes/"
# Each frame has a rail socket and a contact footprint in sprite pixels.
const FALLEN_POSES := [
	[preload(FALLEN_ART + "right.png"), Vector2(65, 65), Rect2(57, 78, 63, 8)],
	[preload(FALLEN_ART + "down.png"), Vector2(80, 52), Rect2(45, 83, 70, 9)],
	[preload(FALLEN_ART + "left.png"), Vector2(95, 64), Rect2(38, 77, 65, 8)],
	[preload("res://game/sluice/art/heads/defeat/pixel-bandana/up.png"), Vector2(80, 66), Rect2(51, 78, 59, 8)],
]

var pose: Dictionary
var _session: Session
var _facing := ""
var _bite_time := EAT_END_SECONDS
var _ready_time := 0.0
var _defeated := false
var _head_base_texture: Texture2D
var _head_ink: ShaderMaterial
var _blink := Blink.new()
var _body_ink: ShaderMaterial
var _bandana_ink: ShaderMaterial
var _shadow_ink: ShaderMaterial
var _tongue_ink: ShaderMaterial
var _dye: ShaderMaterial
var _paint: ShaderMaterial
var _prop_cover_materials: Array[ShaderMaterial]

@onready var _body: SessionBody = $Outline/Body
@onready var _head: Sprite2D = $Outline/Head
@onready var _tongue: Tongue = $TongueOutline/Tongue
@onready var _bandana_group: CanvasGroup = $BandanaOutline
@onready var _bandana: Sprite2D = $BandanaOutline/Bandana
@onready var _outline: CanvasGroup = $Outline
@onready var _shadow: CanvasGroup = $"../SnakeShadow"
@onready var _body_shadow: MeshInstance2D = $"../SnakeShadow/Body"
@onready var _head_shadow: Polygon2D = $"../SnakeShadow/Head"


func setup(session: Session, bandana_index: int) -> void:
	_session = session
	_body.session = session
	# Retain enough sections to fit every bend even when the board is nearly full.
	var board_area := session.board_size.x * session.board_size.y
	var compact_area := Session.BOARD_SIZE.x * Session.BOARD_SIZE.y
	_body.sample_count = roundi(400.0 * board_area / compact_area)
	_body.max_half_width = 18.0
	_body.vertical_half_width_reduction = 2.0
	_body.tail_taper_length = 44.0
	_body.shadow_offset = GroundShadow.DIRECTION * GroundShadow.SNAKE_DROP
	_body.horizontal_shadow_outset = 2.0
	_body.use_full_body_paint = true
	_body.repeat_body_paint = true
	_body.configure(null, Art.BODY_SHADER)
	_paint = _body._skin.material as ShaderMaterial
	_paint.set_shader_parameter("source_back_paint", Art.BODY_BACK)
	_paint.set_shader_parameter("source_cream", Art.BODY_CREAM)
	_paint.set_shader_parameter("use_local_body_orientation", true)
	_paint.set_shader_parameter("repeat_body_paint", true)
	_paint.set_shader_parameter("body_paint_reference_length", (Session.START_CELLS.size() - 1) * Session.CELL_SIZE)

	_body_ink = ShaderMaterial.new()
	_body_ink.shader = Art.INK_SHADER
	_body_ink.set_shader_parameter("source_body_ink", true)
	_outline.material = _body_ink
	_bandana_ink = Art.bandana_outline(_body_ink)
	_bandana_group.material = _bandana_ink
	_shadow_ink = ShaderMaterial.new()
	_shadow_ink.shader = Art.INK_SHADER
	_shadow_ink.set_shader_parameter("draw_outline", false)
	_shadow.material = _shadow_ink
	var tongue_group := _tongue.get_parent() as CanvasGroup
	_tongue_ink = tongue_group.material.duplicate() as ShaderMaterial
	tongue_group.material = _tongue_ink

	_head_ink = ShaderMaterial.new()
	_head_ink.shader = Art.HEAD_LAYER_SHADER
	_head_ink.set_shader_parameter("ink_skin", true)
	_head.material = _head_ink

	_dye = ShaderMaterial.new()
	_dye.shader = Art.HEAD_LAYER_SHADER
	_dye.set_shader_parameter("bandana_color", Bandanas.COLORS[bandana_index])
	Bandanas.apply_motif(_dye, bandana_index)
	_bandana.material = _dye
	_shadow.self_modulate = GroundShadow.TINT
	_body_ink.set_shader_parameter("clip_prop_rim", true)
	for material in [_bandana_ink, _tongue_ink]:
		material.set_shader_parameter("clip_props_at_head", true)
	_prop_cover_materials = [_paint, _head_ink, _body_ink, _bandana_ink, _tongue_ink]


func set_prop_cover(prop: String, sprite: Sprite2D, bounds: Rect2, ground_y: float) -> void:
	for material in _prop_cover_materials:
		if sprite.region_enabled:
			var region := sprite.region_rect
			material.set_shader_parameter(prop + "_region", Vector4(region.position.x, region.position.y,
				region.size.x, region.size.y))
		material.set_shader_parameter(prop + "_ground_y", ground_y)
		material.set_shader_parameter(prop + "_bounds", Vector4(bounds.position.x, bounds.position.y,
			bounds.size.x, bounds.size.y))
		material.set_shader_parameter(prop + "_shape", sprite.texture)


func set_upright_cover(blue: Sprite2D, amber: Sprite2D) -> void:
	for material in [_paint, _head_ink, _dye, _tongue_ink, _shadow_ink, _body_ink, _bandana_ink]:
		material.set_shader_parameter("portal_blue_shape", blue.texture)
		material.set_shader_parameter("portal_blue_rect", _portal_rect(blue))
	update_upright_exit_cover(amber)
	_shadow_ink.set_shader_parameter("portal_cover_group", true)


func update_upright_exit_cover(amber: Sprite2D, can_occlude := true, next: Texture2D = null,
		blend := Vector4(0.0, 1.0, 1.0, 1.0)) -> void:
	var bounds := _portal_rect(amber) if can_occlude else Vector4.ZERO
	for material in [_paint, _head_ink, _dye, _tongue_ink, _shadow_ink]:
		material.set_shader_parameter("portal_orange_shape", amber.texture)
		material.set_shader_parameter("portal_orange_next", next if next != null else amber.texture)
		material.set_shader_parameter("portal_orange_blend", blend)
		material.set_shader_parameter("portal_orange_rect", bounds)


func _portal_rect(sprite: Sprite2D) -> Vector4:
	var origin := sprite.position + sprite.offset * sprite.scale
	var size := sprite.texture.get_size() * sprite.scale
	return Vector4(origin.x, origin.y, size.x, size.y)


func render_pose() -> void:
	var station := _session.head_station()
	var ground := _session.point_at(station)
	var ground_y := ground.y
	var forward := _session.direction_at(station)
	var side_intake := _session.upright_side_intake()
	var upcoming := _session.upcoming_turn()
	var facing: String = FACINGS[posmod(roundi(forward.angle() / (PI * 0.25)), FACINGS.size())]
	var entry := Vector2(_session.heading)
	var exit := Vector2(upcoming)
	if side_intake > 0.0:
		# Bend the entering profile in place until it disappears into the portal.
		facing = "right" if _session.heading.x > 0 else "left"
	elif upcoming != Vector2i.ZERO and is_zero_approx(entry.dot(exit)):
		var entry_facing: String = FACINGS[posmod(roundi(entry.angle() / (PI * 0.25)), FACINGS.size())]
		var exit_facing: String = FACINGS[posmod(roundi(exit.angle() / (PI * 0.25)), FACINGS.size())]
		var turn := absf(entry.angle_to(forward))
		var cel := clampi(roundi(turn / (PI / 8.0)), Routes.Cel.EARLY, Routes.Cel.EXIT)
		if cel in [Routes.Cel.EARLY, Routes.Cel.LATE]:
			facing = Routes.inbetween_facing(entry_facing, exit_facing, cel as Routes.Cel)
	if facing != _facing:
		Art.set_head_layers(_head, _bandana, _dye, facing)
		_head_base_texture = _head.texture
		_facing = facing
	var defeated := _session.phase == Session.Phase.LOST
	if defeated != _defeated:
		_defeated = defeated
		_body_ink.set_shader_parameter("grayscale", defeated)
		_head_ink.set_shader_parameter("raw_skin", defeated)
		_bandana_group.visible = not defeated
		if defeated:
			_tongue.hide()
		var tint := GroundShadow.TINT
		var shade := tint.get_luminance()
		_shadow.self_modulate = Color(shade, shade, shade, tint.a) if defeated else tint
	var skin_seat: Rect2 = Art.SKIN_SEATS[facing]
	var sink := _session.portal_sink_at(station) if not defeated else 0.0
	var opacity := Session.portal_opacity(sink)
	var pull := _session.portal_approach_pull()
	var travel_axis := forward.abs()
	var approach_scale := Vector2.ONE + pull * (travel_axis * 0.75 - Vector2.ONE * 0.25)
	var stretch := Vector2(1.0 - 0.28 * sink, 1.0 - 0.45 * sink) * approach_scale
	ground += forward * SessionBody.PORTAL_LEAD * pull + _body.portal_tether_offset(station)
	var threshold := _session.upright_head_threshold()
	var portal_bend := Vector3.ZERO
	if not defeated and side_intake >= 0.0:
		var across := absf(ground.x - Session.cell_center(_session.blue_pool).x)
		var stretch_weight := 1.0 - smoothstep(12.0, 87.0, across)
		var into_arch := smoothstep(0.10, 0.73, side_intake)
		var intake_scale := Vector2(1.25, 0.93).lerp(Vector2(0.76, 1.28), into_arch)
		stretch = Vector2.ONE.lerp(intake_scale, stretch_weight)
		var bend_weight := stretch_weight * (1.0 - smoothstep(0.42, 0.92, side_intake))
		portal_bend = Vector3(Art.SOCKETS[facing].x, signf(forward.x), 39.0 * bend_weight)
		opacity *= 1.0 - smoothstep(0.30, 0.93, side_intake)
	elif not defeated and is_finite(threshold):
		var blue_x := Session.cell_center(_session.blue_pool).x
		var amber_x := Session.cell_center(_session.amber_pool).x
		var across := minf(absf(ground.x - blue_x), absf(ground.x - amber_x))
		var upright_pull := Session.upright_pull(ground.y - threshold)
		upright_pull *= 1.0 - smoothstep(14.0, 61.0, across)
		var transit_scale := Vector2(1.29, 0.71).lerp(Vector2(0.71, 1.29), forward.y * forward.y)
		stretch = Vector2.ONE.lerp(transit_scale, upright_pull)
	_head.scale = stretch
	_head_ink.set_shader_parameter(&"portal_opacity", opacity)
	_dye.set_shader_parameter(&"portal_opacity", opacity)
	for material in [_head_ink, _dye, _bandana_ink]:
		material.set_shader_parameter(&"portal_bend", portal_bend)
	var translucent := _session.upright_portals or _session.portal_crossing_pending()
	_body_ink.set_shader_parameter(&"soft_portal_edges", translucent)
	_bandana_ink.set_shader_parameter(&"soft_portal_edges", translucent)
	# The muzzle dips toward the current while the cloth follows the neck socket.
	var origin := (ground - Vector2(Art.SOCKETS[facing]) * stretch + Vector2.DOWN * 8.0 * sink).round()
	var profile := smoothstep(0.92, 1.0, absf(forward.x))
	# Let the tail and cloth settle over the first few pixels of travel.
	var idle_weight := 1.0 - smoothstep(0.0, 18.0, station)
	_body.wobble.idle_tail_offset = _ready_tail_offset() * idle_weight
	_paint.set_shader_parameter("profile_jaw", profile)
	# Keep the living neck seat so the head swap leaves the body mesh intact.
	pose = _body.set_travel(0.0, Rect2(origin + skin_seat.position * stretch, skin_seat.size * stretch),
		is_equal_approx(profile, 1.0))

	var contact := Rect2()
	if defeated:
		var hit_body := _session.collision == Session.Collision.TAIL
		var fallen: Array = FALLEN_POSES[posmod(roundi(forward.angle() / (PI * 0.5)), FALLEN_POSES.size())]
		_head.texture = fallen[0]
		_head.position = (ground - Vector2(fallen[1])).round()
		if hit_body:
			var vertices: PackedVector2Array = _body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			_head.position = FallenFit.settle(_head.position, forward, _head.texture.get_image(), vertices, pose.length)
		contact = fallen[2]
		contact.position += _head.position
		_update_head_shader_placement()
	else:
		_render_living_head(origin)
		_sync_head_layers(idle_weight)
	for material in [_head_ink, _bandana_ink, _tongue_ink]:
		material.set_shader_parameter("head_ground_y", ground_y)
	if _session.upright_portals:
		_update_upright_pose(station, ground, threshold, side_intake)
	if pull > 0.0 or sink > 0.0 or is_finite(threshold) or side_intake >= 0.0:
		_tongue.hide()
	_paint.set_shader_parameter("body_paint_length", pose.paint_length)
	_draw_shadow(ground, forward, contact, opacity)


func _update_upright_pose(station: float, ground: Vector2, threshold: float, side_intake: float) -> void:
	var entering := is_finite(threshold)
	var entering_from_side := side_intake >= 0.0
	var mouth := Vector2.ZERO
	if entering and not entering_from_side:
		mouth = (Vector2(ground.x, threshold) - _head.position) / _head.scale
	var clip := maxf(0.0, mouth.y - Session.UPRIGHT_MOUTH_DEPTH / _head.scale.y)
	var behind := not (entering or entering_from_side) and _body._behind_portal(station, ground)
	for material in [_head_ink, _dye]:
		material.set_shader_parameter("portal_clip_top", clip)
		material.set_shader_parameter("portal_mouth", mouth)
		material.set_shader_parameter("behind_portal", behind)
	_tongue_ink.set_shader_parameter("portal_cover_group", behind)
	var fade := Vector4.ZERO
	if _session.portal_crossing_pending():
		var blue := Session.cell_center(_session.blue_pool)
		var amber := Session.cell_center(_session.amber_pool)
		fade = Vector4(blue.x, amber.x, blue.y, Session.UPRIGHT_MOUTH_DEPTH)
	for material in [_body_ink, _bandana_ink, _shadow_ink]:
		material.set_shader_parameter("portal_fade", fade)
	for material in [_body_ink, _bandana_ink]:
		material.set_shader_parameter("side_intake_mask", smoothstep(0.05, 0.30, side_intake))


func loss_focus_path() -> PackedVector2Array:
	var trail := PackedVector2Array()
	for index in range(pose.centerline.size()):
		if index in pose.cuts:
			trail.append(Vector2.INF)
		trail.append(to_global(pose.centerline[index]))
	var head_center := _head.texture.get_image().get_used_rect().get_center()
	trail.append(_head.to_global(Vector2(head_center)))
	return trail


func advance_face(delta: float) -> void:
	_bite_time = minf(_bite_time + delta, EAT_END_SECONDS)
	_blink.advance(delta)
	_tongue.advance(delta)
	if _session.phase == Session.Phase.READY:
		_ready_time = fposmod(_ready_time + delta, READY_IDLE_CYCLE)
		if not is_equal_approx(_ready_tail_offset(), _body.wobble.idle_tail_offset):
			render_pose()
		else:
			var ground := _session.point_at(_session.head_station())
			_render_living_head((ground - Vector2(Art.SOCKETS[_facing])).round())
			_sync_head_layers()


func start_bite() -> void:
	_bite_time = 0.0
	_tongue.reset()


func is_biting() -> bool:
	return _bite_time < BITE_END_SECONDS


func is_eating() -> bool:
	return _bite_time < EAT_END_SECONDS


func reset_face() -> void:
	_bite_time = EAT_END_SECONDS
	_ready_time = 0.0
	_blink.reset()
	_tongue.reset()
	_head.texture = _head_base_texture


func _ready_tail_offset() -> float:
	# A small follow-through after the head starts to shake.
	var progress := clampf(inverse_lerp(1.01, 1.77, _ready_time), 0.0, 1.0)
	return 8.0 * sin(TAU * progress) * sin(PI * progress)


static func _ready_head_shake(time: float) -> float:
	var progress := clampf(inverse_lerp(0.98, 1.50, time), 0.0, 1.0)
	return sin(2.0 * TAU * progress) * (1.0 - progress)


func _render_living_head(origin: Vector2) -> void:
	_head.position = origin
	var waiting := _session.phase == Session.Phase.READY
	var approach := _session.forage_approach()
	var mask := _head_base_texture
	if is_eating() or approach >= BITE_OPENING_PROGRESS:
		var cel := BiteArt.OPENING
		if approach >= BITE_OPEN_PROGRESS:
			cel = BiteArt.OPEN
		elif is_biting():
			var open_seconds := BITE_OPEN_SECONDS if _session.upcoming_turn() == Vector2i.ZERO else TURN_BITE_OPEN_SECONDS
			cel = BiteArt.OPEN if _bite_time < open_seconds else BiteArt.CLOSED
		elif approach < BITE_OPENING_PROGRESS:
			cel = BiteArt.CHEW if _bite_time < CHEW_RELAX_SECONDS else BiteArt.CHEW_RELAXED
		mask = BiteArt.FRAMES[_facing][cel]
		_head.texture = mask
		if _tongue.visible:
			_tongue.reset()
	elif waiting and _ready_time >= 0.72 and _ready_time < 1.28:
		_head.texture = _blink.texture_with_lids(_facing, mask, Blink.Lid.HALF)
	else:
		_head.texture = _blink.texture_for(_facing, mask)
	if waiting:
		# Lean forward, then give two small shakes. The neck stays on its rail.
		var lean := smoothstep(0.60, 0.82, _ready_time) * (1.0 - smoothstep(0.92, 1.08, _ready_time))
		var shake := _ready_head_shake(_ready_time)
		_head.position += Vector2(2.0 * lean - shake, -lean + 3.0 * shake).round()
	else:
		# Follow the committed food approach, then hold low at the chomp
		# and lift back to the rail while the jaw closes.
		var recovery := 1.0 - smoothstep(BITE_DIVE_HOLD_SECONDS, BITE_END_SECONDS, _bite_time)
		var dive := maxf(smoothstep(0.80, 1.0, approach), recovery)
		_head.position.y += roundf(BITE_DIVE_PIXELS * dive)
	_bandana_ink.set_shader_parameter("head_mask", mask)


func _sync_head_layers(idle_weight := 1.0) -> void:
	_update_head_shader_placement()
	_bandana.transform = _head.transform
	_bandana_ink.set_shader_parameter("head_origin", _head.position)
	_bandana_ink.set_shader_parameter("head_scale", _head.scale)
	_tongue.align_to(_head.position, _facing)
	# The loose tip swings back a beat after the head. The shader keeps the wrap seated.
	var follow_through := Vector2(3.0, -4.0) * _ready_head_shake(_ready_time - 0.06)
	_dye.set_shader_parameter("cloth_flutter", _body.wobble.bandana_flutter() + follow_through * idle_weight)


func _update_head_shader_placement() -> void:
	var placement := Vector4(_head.position.x, _head.position.y, _head.scale.x, _head.scale.y)
	for material in [_head_ink, _dye]:
		material.set_shader_parameter("portal_sprite_transform", placement)


func _draw_shadow(ground: Vector2, forward: Vector2, contact: Rect2, opacity: float) -> void:
	var profile := absf(forward.x)
	var muzzle := Vector2.RIGHT * forward.x * 9.0
	var drop := GroundShadow.DIRECTION * lerpf(27.0, 21.0, profile)
	var center := ground + (muzzle + drop) * _head.scale
	var size := Vector2(27.0, 17.0).lerp(Vector2(39.0, 14.0), profile) * _head.scale
	var body_shadow: PackedVector2Array = pose.shadow
	if contact.has_area():
		center = contact.get_center()
		size = contact.size * 0.5
		body_shadow = _grounded_body_shadow(body_shadow, pose.centerline)
	var footprint := PackedVector2Array()
	for index in range(20):
		var point := center + Vector2.from_angle(TAU * index / 20.0) * size
		footprint.append(point)
	# Composite the footprints before tinting the combined shadow.
	_body_shadow.mesh = _body.make_shadow_mesh(body_shadow, pose.indices)
	_head_shadow.polygon = footprint
	_head_shadow.color = Color(1.0, 1.0, 1.0, opacity)


func _grounded_body_shadow(outline: PackedVector2Array, centerline: PackedVector2Array) -> PackedVector2Array:
	var grounded := outline.duplicate()
	for index in range(centerline.size()):
		var opposite := outline.size() - 1 - index
		var shadow_center := (outline[index] + outline[opposite]) * 0.5
		var contact := centerline[index].lerp(shadow_center, 0.4)
		var half_width := (outline[index] - shadow_center) * 0.9
		grounded[index] = contact + half_width
		grounded[opposite] = contact - half_width
	return grounded
