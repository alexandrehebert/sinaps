extends Node2D
## Renders the same snake along the entire recorded trail.

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const Tongue := preload("res://game/sluice/presentation/sluice_tongue.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const SessionBody := preload("res://game/sluice/play/session_body.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const FACINGS := ["right", "down-right", "down", "down-left", "left", "up-left", "up", "up-right"]

var pose: Dictionary
var _session: Session
var _facing := ""
var _head_base_texture: Texture2D
var _blink := Blink.new()
var _bandana_ink: ShaderMaterial
var _dye: ShaderMaterial
var _paint: ShaderMaterial

@onready var _body: SessionBody = $Outline/Body
@onready var _head: Sprite2D = $Outline/Head
@onready var _tongue: Tongue = $TongueOutline/Tongue
@onready var _bandana_group: CanvasGroup = $BandanaOutline
@onready var _bandana: Sprite2D = $BandanaOutline/Bandana
@onready var _outline: CanvasGroup = $Outline
@onready var _shadow: Polygon2D = $Shadow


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

	var outline := ShaderMaterial.new()
	outline.shader = Art.INK_SHADER
	outline.set_shader_parameter("source_body_ink", true)
	_outline.material = outline
	_bandana_ink = Art.bandana_outline(outline)
	_bandana_group.material = _bandana_ink

	var head_ink := ShaderMaterial.new()
	head_ink.shader = Art.HEAD_LAYER_SHADER
	head_ink.set_shader_parameter("ink_skin", true)
	_head.material = head_ink

	_dye = ShaderMaterial.new()
	_dye.shader = Art.HEAD_LAYER_SHADER
	_dye.set_shader_parameter("bandana_color", Color("e09139"))
	_bandana.material = _dye
	_shadow.color = Color(76.0 / 255, 38.0 / 255, 33.0 / 255, 0.60)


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
		_bandana_ink.set_shader_parameter("head_mask", _head_base_texture)
		_facing = facing
		_head.texture = _blink.texture_for(facing, _head_base_texture)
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


func advance_face(delta: float) -> void:
	_blink.advance(delta)
	_tongue.advance(delta)
	_head.texture = _blink.texture_for(_facing, _head_base_texture)


func reset_face() -> void:
	_blink.reset()
	_tongue.reset()
	_head.texture = _head_base_texture


func _draw_shadow(ground: Vector2, forward: Vector2) -> void:
	var profile := absf(forward.x)
	var center := ground + Vector2(forward.x * 9.0, lerpf(27.0, 21.0, profile))
	var size := Vector2(27.0, 17.0).lerp(Vector2(39.0, 14.0), profile)
	var footprint := PackedVector2Array()
	for index in range(20):
		footprint.append(center + Vector2.from_angle(TAU * index / 20.0) * size)
	var points := PackedVector2Array()
	var regions: Array[PackedInt32Array] = []
	for polygon in Geometry2D.merge_polygons(pose.shadow, footprint):
		var region := PackedInt32Array()
		for point in polygon:
			region.append(points.size())
			points.append(point)
		regions.append(region)
	_shadow.polygon = points
	_shadow.polygons = regions
