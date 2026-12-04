extends Node2D
## Renders the same snake along the entire recorded trail.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const Tongue := preload("res://game/sluice/presentation/sluice_tongue.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const SessionBody := preload("res://game/sluice/play/session_body.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const FACINGS := ["right", "down-right", "down", "down-left", "left", "up-left", "up", "up-right"]
const SHADOW := Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)
const EYE_PAPER := Color("d8d8d8")
const EYE_INK := Color("202020")

var pose: Dictionary
var _session: Session
var _facing := ""
var _defeated := false
var _defeated_heads: Dictionary[String, Texture2D] = {}
var _head_base_texture: Texture2D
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

	_body_ink = ShaderMaterial.new()
	_body_ink.shader = Art.INK_SHADER
	_body_ink.set_shader_parameter("source_body_ink", true)
	_outline.material = _body_ink
	_bandana_ink = Art.bandana_outline(_body_ink)
	_bandana_group.material = _bandana_ink

	var head_ink := ShaderMaterial.new()
	head_ink.shader = Art.HEAD_LAYER_SHADER
	head_ink.set_shader_parameter("ink_skin", true)
	_head.material = head_ink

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
	var facing_changed := facing != _facing
	if facing_changed:
		Art.set_head_layers(_head, _bandana, _dye, facing)
		_head_base_texture = _head.texture
		_bandana_ink.set_shader_parameter("head_mask", _head_base_texture)
		_facing = facing
	var defeated := _session.phase == Session.Phase.LOST
	if defeated != _defeated:
		_defeated = defeated
		_body_ink.set_shader_parameter("grayscale", defeated)
		_bandana_ink.set_shader_parameter("grayscale", defeated)
		var shade := SHADOW.get_luminance()
		_shadow.self_modulate = Color(shade, shade, shade, SHADOW.a) if defeated else SHADOW
		facing_changed = true
	if facing_changed:
		_head.texture = _defeated_head() if defeated else _blink.texture_for(facing, _head_base_texture)
	var skin_seat: Rect2 = Art.SKIN_SEATS[facing]
	var origin := (ground - Vector2(Art.SOCKETS[facing])).round()
	_head.position = origin
	_bandana.transform = _head.transform
	_bandana_ink.set_shader_parameter("head_origin", origin)
	_tongue.align_to(_head.position, facing)

	var profile := smoothstep(0.92, 1.0, absf(forward.x))
	_paint.set_shader_parameter("profile_jaw", profile)
	pose = _body.set_travel(0.0, Rect2(origin + skin_seat.position, skin_seat.size),
		is_equal_approx(profile, 1.0))
	_dye.set_shader_parameter("cloth_flutter", _body.wobble.bandana_flutter())
	_paint.set_shader_parameter("body_paint_length", pose.paint_length)
	_draw_shadow(ground, forward)


func loss_focus_path() -> PackedVector2Array:
	var trail := PackedVector2Array()
	for point: Vector2 in pose.centerline:
		trail.append(to_global(point))
	var head_center := _head.texture.get_image().get_used_rect().get_center()
	trail.append(_head.to_global(Vector2(head_center)))
	return trail


func advance_face(delta: float) -> void:
	_blink.advance(delta)
	_tongue.advance(delta)
	_head.texture = _blink.texture_for(_facing, _head_base_texture)


func reset_face() -> void:
	_blink.reset()
	_tongue.reset()
	_head.texture = _head_base_texture


func _defeated_head() -> Texture2D:
	# Rear-facing drawings have no exposed eyes.
	if not Blink.EYES.has(_facing):
		return _head_base_texture
	if not _defeated_heads.has(_facing):
		var face := _head_base_texture.get_image()
		for bounds: Rect2i in Blink.EYES[_facing]:
			var center := bounds.get_center()
			var radius := Vector2(bounds.size) * 0.5
			var reach := mini(bounds.size.x, bounds.size.y) / 2.0 - 1.0
			for y in range(bounds.position.y, bounds.end.y):
				for x in range(bounds.position.x, bounds.end.x):
					var pixel := face.get_pixel(x, y)
					if pixel.a < 0.8:
						continue
					var offset := Vector2(Vector2i(x, y) - center).abs()
					if (offset / radius).length_squared() > 1.0:
						continue
					var cross := maxf(offset.x, offset.y) <= reach and absf(offset.x - offset.y) <= 1.0
					var paint := EYE_INK if cross else EYE_PAPER
					paint.a = pixel.a
					face.set_pixel(x, y, paint)
		_defeated_heads[_facing] = ImageTexture.create_from_image(face)
	return _defeated_heads[_facing]


func _draw_shadow(ground: Vector2, forward: Vector2) -> void:
	var profile := absf(forward.x)
	var center := ground + Vector2(forward.x * 9.0, lerpf(27.0, 21.0, profile))
	var size := Vector2(27.0, 17.0).lerp(Vector2(39.0, 14.0), profile)
	var footprint := PackedVector2Array()
	for index in range(20):
		footprint.append(center + Vector2.from_angle(TAU * index / 20.0) * size)
	# Draw opaque footprints first so overlap receives the shadow tint only once.
	_body_shadow.mesh = _body.make_shadow_mesh(pose.shadow)
	_head_shadow.polygon = footprint
