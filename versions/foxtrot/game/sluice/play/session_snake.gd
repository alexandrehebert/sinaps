extends Node2D
## Renders the same snake along the entire recorded trail.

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
const BITE_OPEN_SECONDS := 0.105
const TURN_BITE_OPEN_SECONDS := 0.16
const BITE_END_SECONDS := 0.20
const BITE_DIVE_HOLD_SECONDS := 0.06
const BITE_DIVE_PIXELS := 8.0
const SHADOW := Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)
const FALLEN_ART := "res://game/sluice/art/heads/defeat/shared-tongue/"
# Each frame has a rail socket, contact footprint and muzzle in sprite pixels.
const FALLEN_POSES := [
	[preload(FALLEN_ART + "right.png"), Vector2(65, 65), Rect2(57, 78, 63, 8), Vector2(118, 77)],
	[preload(FALLEN_ART + "down.png"), Vector2(80, 52), Rect2(45, 83, 70, 9), Vector2(80, 81)],
	[preload(FALLEN_ART + "left.png"), Vector2(95, 64), Rect2(38, 77, 65, 8), Vector2(42, 77)],
	[preload("res://game/sluice/art/heads/defeat/pixel-bandana/up.png"), Vector2(80, 66), Rect2(51, 78, 59, 8), Vector2.ZERO],
]

var pose: Dictionary
var _session: Session
var _facing := ""
var _bite_time := BITE_END_SECONDS
var _ready_time := 0.0
var _defeated := false
var _head_base_texture: Texture2D
var _head_ink: ShaderMaterial
var _blink := Blink.new()
var _body_ink: ShaderMaterial
var _bandana_ink: ShaderMaterial
var _dye: ShaderMaterial
var _paint: ShaderMaterial

@onready var _body: SessionBody = $Outline/Body
@onready var _head: Sprite2D = $Outline/Head
@onready var _tongue: Tongue = $TongueOutline/Tongue
@onready var _bandana_group: CanvasGroup = $BandanaOutline
@onready var _bandana: Sprite2D = $BandanaOutline/Bandana
@onready var _outline: CanvasGroup = $Outline
@onready var _shadow: CanvasGroup = $Shadow
@onready var _body_shadow: MeshInstance2D = $Shadow/Body
@onready var _head_shadow: Polygon2D = $Shadow/Head


func setup(session: Session) -> void:
	_session = session
	_body.session = session
	# Retain enough sections to fit every bend even when the board is nearly full.
	_body.sample_count = 400
	_body.max_half_width = 18.0
	_body.vertical_half_width_reduction = 2.0
	_body.tail_taper_length = 44.0
	_body.shadow_offset = Vector2(0.0, 13.0)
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

	_head_ink = ShaderMaterial.new()
	_head_ink.shader = Art.HEAD_LAYER_SHADER
	_head_ink.set_shader_parameter("ink_skin", true)
	_head.material = _head_ink

	_dye = ShaderMaterial.new()
	_dye.shader = Art.HEAD_LAYER_SHADER
	_dye.set_shader_parameter("bandana_color", Color("e09139"))
	_bandana.material = _dye
	_shadow.self_modulate = SHADOW


func render_pose() -> void:
	var station := _session.head_station()
	var ground := _session.point_at(station)
	var forward := _session.direction_at(station)
	var upcoming := _session.upcoming_turn()
	var facing: String = FACINGS[posmod(roundi(forward.angle() / (PI * 0.25)), FACINGS.size())]
	var entry := Vector2(_session.heading)
	var exit := Vector2(upcoming)
	if upcoming != Vector2i.ZERO and is_zero_approx(entry.dot(exit)):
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
		_head.material = null if defeated else _head_ink
		_bandana_group.visible = not defeated
		# Swap adjacent layers so the resting tongue sits over the baked-in scarf.
		move_child(_tongue.get_parent(), _outline.get_index())
		var shade := SHADOW.get_luminance()
		_shadow.self_modulate = Color(shade, shade, shade, SHADOW.a) if defeated else SHADOW
	var skin_seat: Rect2 = Art.SKIN_SEATS[facing]
	var origin := (ground - Vector2(Art.SOCKETS[facing])).round()
	var profile := smoothstep(0.92, 1.0, absf(forward.x))
	# Let the tail and cloth settle over the first few pixels of travel.
	var idle_weight := 1.0 - smoothstep(0.0, 18.0, station)
	_body.wobble.idle_tail_offset = _ready_tail_offset() * idle_weight
	_paint.set_shader_parameter("profile_jaw", profile)
	# Keep the living neck seat so the head swap leaves the body mesh intact.
	pose = _body.set_travel(0.0, Rect2(origin + skin_seat.position, skin_seat.size),
		is_equal_approx(profile, 1.0))

	var contact := Rect2()
	if defeated:
		var hit_body := _session.collision == Session.Collision.TAIL
		var fallen_direction := entry if hit_body else forward
		var index := posmod(roundi(fallen_direction.angle() / (PI * 0.5)), FALLEN_POSES.size())
		var fallen: Array = FALLEN_POSES[index]
		_head.texture = fallen[0]
		_head.position = (ground - Vector2(fallen[1])).round()
		if hit_body:
			var vertices: PackedVector2Array = _body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			_head.position = FallenFit.settle(_head.position, fallen_direction, _head.texture.get_image(), vertices, pose.length)
		contact = fallen[2]
		contact.position += _head.position
		_tongue.show_resting_at(_head.position, FACINGS[index * 2], fallen[3])
	else:
		_render_living_head(origin)
		_sync_head_layers(idle_weight)
	_paint.set_shader_parameter("body_paint_length", pose.paint_length)
	_draw_shadow(ground, forward, contact)


func loss_focus_path() -> PackedVector2Array:
	var trail := PackedVector2Array()
	for point: Vector2 in pose.centerline:
		trail.append(to_global(point))
	var head_center := _head.texture.get_image().get_used_rect().get_center()
	trail.append(_head.to_global(Vector2(head_center)))
	return trail


func advance_face(delta: float) -> void:
	_bite_time = minf(_bite_time + delta, BITE_END_SECONDS)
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


func reset_face() -> void:
	_bite_time = BITE_END_SECONDS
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
	var about_to_bite := approach >= 0.64
	var mask := _head_base_texture
	if is_biting() or about_to_bite:
		var open_seconds := BITE_OPEN_SECONDS if _session.upcoming_turn() == Vector2i.ZERO else TURN_BITE_OPEN_SECONDS
		var cel := BiteArt.OPEN if about_to_bite or _bite_time < open_seconds else BiteArt.CLOSED
		mask = BiteArt.FRAMES[_facing][cel]
		_head.texture = mask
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
		var dive := maxf(approach, recovery)
		_head.position.y += roundf(BITE_DIVE_PIXELS * dive)
	_bandana_ink.set_shader_parameter("head_mask", mask)


func _sync_head_layers(idle_weight := 1.0) -> void:
	_bandana.transform = _head.transform
	_bandana_ink.set_shader_parameter("head_origin", _head.position)
	_tongue.align_to(_head.position, _facing)
	# The loose tip swings back a beat after the head. The shader keeps the wrap seated.
	var follow_through := Vector2(3.0, -4.0) * _ready_head_shake(_ready_time - 0.06)
	_dye.set_shader_parameter("cloth_flutter", _body.wobble.bandana_flutter() + follow_through * idle_weight)


func _draw_shadow(ground: Vector2, forward: Vector2, contact: Rect2) -> void:
	var profile := absf(forward.x)
	var center := ground + Vector2(forward.x * 9.0, lerpf(27.0, 21.0, profile))
	var size := Vector2(27.0, 17.0).lerp(Vector2(39.0, 14.0), profile)
	var body_shadow: PackedVector2Array = pose.shadow
	if contact.has_area():
		center = contact.get_center()
		size = contact.size * 0.5
		body_shadow = _grounded_body_shadow(body_shadow, pose.centerline)
	var footprint := PackedVector2Array()
	for index in range(20):
		footprint.append(center + Vector2.from_angle(TAU * index / 20.0) * size)
	# Draw opaque footprints first so overlap receives the shadow tint only once.
	_body_shadow.mesh = _body.make_shadow_mesh(body_shadow)
	_head_shadow.polygon = footprint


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
