extends Node2D
## Renders the same snake along the entire recorded trail.

const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const Blink := preload("res://game/sluice/presentation/sluice_blink.gd")
const BiteArt := preload("res://game/sluice/play/sluice_bite_art.gd")
const KeyArt := preload("res://game/sluice/play/sluice_key_art.gd")
const FallenFit := preload("res://game/sluice/play/sluice_fallen_fit.gd")
const Tongue := preload("res://game/sluice/presentation/sluice_tongue.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const SessionBody := preload("res://game/sluice/play/session_body.gd")
const VortexRailPose := preload("res://game/sluice/presentation/body/sluice_vortex_rail_pose.gd")
const Routes := preload("res://game/sluice/sluice_turn_routes.gd")
const FACINGS := ["right", "down-right", "down", "down-left", "left", "up-left", "up", "up-right"]
const READY_IDLE_CYCLE := 4.1
const GLANCE_REACH_TILES := 1.65
const GLANCE_PIXELS := Vector2(3.0, 2.0)
const GLANCE_TURN_STRENGTH := 0.55
const GLANCE_DIP_PIXELS := 3.0
const BITE_OPENING_PROGRESS := 0.72
const BITE_OPEN_PROGRESS := 0.92
const BITE_OPEN_SECONDS := 0.105
const TURN_BITE_OPEN_SECONDS := 0.16
const BITE_END_SECONDS := 0.20
const CHEW_RELAX_SECONDS := BITE_END_SECONDS + 0.15
const EAT_END_SECONDS := CHEW_RELAX_SECONDS + 0.15
const BITE_DIVE_HOLD_SECONDS := 0.06
const BITE_DIVE_PIXELS := 8.0
const SURFACE_PITCH_REACH := 8.0
const SURFACE_PITCH_PER_PIXEL := 0.018
const KEY_LIFT_SECONDS := 0.16
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const FALLEN_ART := "res://game/sluice/art/heads/defeat/shadowed-eyes/"
const FALLEN_FACINGS := ["right", "down", "left", "up"]
# Each frame has a rail socket and a contact footprint in sprite pixels.
const FALLEN_POSES := [
	[preload(FALLEN_ART + "right.png"), Vector2(65, 65), Rect2(57, 78, 63, 8)],
	[preload(FALLEN_ART + "down.png"), Vector2(80, 52), Rect2(45, 83, 70, 9)],
	[preload(FALLEN_ART + "left.png"), Vector2(95, 64), Rect2(38, 77, 65, 8)],
	[preload("res://game/sluice/art/heads/defeat/pixel-bandana/up.png"), Vector2(80, 66), Rect2(51, 78, 59, 8)],
]

var pose: Dictionary
var _session: Session
var _vortex_visuals: VortexDeformation.State
var _profile := ""
var _idle_motion := 1.0
var _textures: Dictionary[String, Texture2D]
var _facing := ""
var _bite_time := EAT_END_SECONDS
var _key_lift_time := KEY_LIFT_SECONDS
var _ready_time := 0.0
var _defeated := false
var _head_base_texture: Texture2D
var _head_ink: ShaderMaterial
var _key: Sprite2D
var _key_ink: ShaderMaterial
var _keyhole_plane := Vector3.ZERO
var _blink := Blink.new()
var _body_ink: ShaderMaterial
var _bandana_ink: ShaderMaterial
var _shadow_ink: ShaderMaterial
var _tongue_ink: ShaderMaterial
var _dye: ShaderMaterial
var _paint: ShaderMaterial
var _pixel_shadow: ShaderMaterial
var _head_shadow_ink: ShaderMaterial
var _prop_cover_materials: Array[ShaderMaterial]
var _has_depth_scenery := false

@onready var _body: SessionBody = $Outline/Body
@onready var _head: Sprite2D = $Outline/Head
@onready var _tongue: Tongue = $TongueOutline/Tongue
@onready var _bandana_group: CanvasGroup = $BandanaOutline
@onready var _bandana: Sprite2D = $BandanaOutline/Bandana
@onready var _outline: CanvasGroup = $Outline
@onready var _shadow: CanvasGroup = $"../SnakeShadow"
@onready var _body_shadow: MeshInstance2D = $"../SnakeShadow/Body"
@onready var _head_shadow: Polygon2D = $"../SnakeShadow/Head"


func setup(session: Session, bandana_index: int, low_power: bool,
		vortex_visuals: VortexDeformation.State) -> void:
	_session = session
	_vortex_visuals = vortex_visuals
	_profile = Bandanas.ART_PROFILES[bandana_index]
	_idle_motion = {"coral": 1.2, "cyan": 0.65, "ivory": 0.45}.get(_profile, 1.0)
	_textures.clear()
	_blink.set_profile(_profile)
	_body.session = session
	_body.vortex_visuals = vortex_visuals
	_body.low_power = low_power
	_body.max_half_width = 18.0
	_body.vertical_half_width_reduction = 2.0
	_body.tail_taper_length = 44.0
	_body.shadow_offset = GroundShadow.DIRECTION * GroundShadow.SNAKE_DROP
	_body.horizontal_shadow_outset = 2.0
	_body.use_full_body_paint = true
	_body.repeat_body_paint = true
	_body.configure(null, Art.BODY_SHADER)
	_paint = _body._skin.material as ShaderMaterial
	var back := Art.BODY_BACK if _profile.is_empty() else _load_texture(Art.profile_path(_profile, "back.png"))
	_paint.set_shader_parameter("source_back_paint", back)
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
	_pixel_shadow = ShaderMaterial.new()
	_pixel_shadow.shader = preload("res://game/sluice/play/sluice_vortex_shadow.gdshader")
	_body_shadow.material = _pixel_shadow
	_head_shadow_ink = _pixel_shadow.duplicate() as ShaderMaterial
	_head_shadow.material = _head_shadow_ink
	var tongue_group := _tongue.get_parent() as CanvasGroup
	_tongue_ink = tongue_group.material.duplicate() as ShaderMaterial
	tongue_group.material = _tongue_ink

	_head_ink = ShaderMaterial.new()
	_head_ink.shader = Art.HEAD_LAYER_SHADER
	_head_ink.set_shader_parameter("ink_skin", true)
	_head.material = _head_ink
	_key = Sprite2D.new()
	_key.name = "HeldKey"
	_key.centered = false
	_key.hide()
	_key_ink = ShaderMaterial.new()
	_key_ink.shader = Art.HEAD_LAYER_SHADER
	_key_ink.set_shader_parameter("raw_skin", true)
	_key.material = _key_ink
	add_child(_key)

	_dye = ShaderMaterial.new()
	_dye.shader = Art.HEAD_LAYER_SHADER
	_dye.set_shader_parameter("bandana_color", Bandanas.COLORS[bandana_index])
	Bandanas.apply_motif(_dye, bandana_index)
	_bandana.material = _dye
	_shadow.self_modulate = GroundShadow.TINT
	_body_ink.set_shader_parameter("clip_prop_rim", true)
	for material in [_bandana_ink, _tongue_ink]:
		material.set_shader_parameter("clip_props_at_head", true)
	_prop_cover_materials = [_paint, _head_ink, _body_ink, _bandana_ink, _tongue_ink, _key_ink]
	if session.has_floor_vortices:
		var blue := Session.cell_center(session.blue_vortex)
		var amber := Session.cell_center(session.amber_vortex)
		var centers := Vector4(blue.x, blue.y, amber.x, amber.y)
		_shadow_ink.set_shader_parameter(&"forage_portal_centers", centers)
		_shadow_ink.set_shader_parameter(&"vortex_shadow_cell_size", Session.CELL_SIZE)
		for material in _prop_cover_materials:
			material.set_shader_parameter("forage_portal_centers", centers)
			material.set_shader_parameter("forage_portal_half_cell", Session.CELL_SIZE * 0.5)


func set_vortex_shadow_aperture(aperture: float, entry_aperture := 1.0) -> void:
	_shadow_ink.set_shader_parameter(&"vortex_shadow_exit_aperture", aperture)
	_shadow_ink.set_shader_parameter(&"vortex_shadow_entry_aperture", entry_aperture)


func set_vortex_shadow_enabled(enabled: bool) -> void:
	_shadow_ink.set_shader_parameter(&"vortex_shadow_cell_size", Session.CELL_SIZE if enabled else 0.0)


func set_prop_cover(prop: String, sprite: Sprite2D, bounds: Rect2, ground_y: float,
		cover: Texture2D, sampling: Transform2D) -> void:
	var shape := cover if cover != null else sprite.texture
	for material in _prop_cover_materials:
		if sprite.region_enabled:
			var region := sprite.region_rect
			material.set_shader_parameter(prop + "_region", Vector4(region.position.x, region.position.y,
				region.size.x, region.size.y))
		material.set_shader_parameter(prop + "_ground_y", ground_y)
		material.set_shader_parameter(prop + "_bounds", Vector4(bounds.position.x, bounds.position.y,
			bounds.size.x, bounds.size.y))
		material.set_shader_parameter(prop + "_uv_basis",
			Vector4(sampling.x.x, sampling.x.y, sampling.y.x, sampling.y.y))
		material.set_shader_parameter(prop + "_uv_origin", sampling.origin)
		if prop != "key" and prop != "door_frame":
			material.set_shader_parameter(prop + "_shape", shape)


func set_fixed_prop_masks(key: Texture2D, frame: Texture2D, scenery: Sprite2D = null,
		portal_frames: Array[Sprite2D] = []) -> void:
	# Share a sampler so the body paint and cloth stay within Compatibility's texture slots.
	_has_depth_scenery = scenery != null
	var key_image := key.get_image()
	var frame_image := frame.get_image()
	key_image.convert(Image.FORMAT_RGBA8)
	frame_image.convert(Image.FORMAT_RGBA8)
	var key_size := key_image.get_size()
	var frame_size := frame_image.get_size()
	var scenery_image := scenery.texture.get_image() if scenery != null else null
	var scenery_size := scenery_image.get_size() if scenery_image != null else Vector2i.ZERO
	var scenery_start := key_size.x + frame_size.x
	var portals_start := scenery_start + scenery_size.x
	var portal_image := portal_frames[0].texture.get_image() if not portal_frames.is_empty() else null
	var portal_size := portal_image.get_size() if portal_image != null else Vector2i.ZERO
	var atlas_size := Vector2i(portals_start + portal_size.x,
		maxi(maxi(key_size.y, frame_size.y), maxi(scenery_size.y, portal_size.y)))
	var atlas := Image.create_empty(atlas_size.x, atlas_size.y, false, Image.FORMAT_RGBA8)
	atlas.blit_rect(key_image, Rect2i(Vector2i.ZERO, key_size), Vector2i.ZERO)
	atlas.blit_rect(frame_image, Rect2i(Vector2i.ZERO, frame_size), Vector2i(key_size.x, 0))
	if scenery_image != null:
		scenery_image.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(scenery_image, Rect2i(Vector2i.ZERO, scenery_size), Vector2i(scenery_start, 0))
	if portal_image != null:
		portal_image.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(portal_image, Rect2i(Vector2i.ZERO, portal_size), Vector2i(portals_start, 0))
	var portal_bounds := PackedVector4Array([Vector4.ZERO, Vector4.ZERO])
	var portal_regions := PackedVector4Array([Vector4.ZERO, Vector4.ZERO])
	var portal_ground_y := Vector2.ZERO
	for index in portal_frames.size():
		var portal := portal_frames[index]
		var bounds := portal.get_rect()
		bounds.position += portal.position
		portal_bounds[index] = Vector4(bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y)
		portal_ground_y[index] = portal.position.y
		var region := portal.region_rect
		var uv := (Vector2(portals_start, 0) + region.position) / Vector2(atlas_size)
		var uv_size := region.size / Vector2(atlas_size)
		portal_regions[index] = Vector4(uv.x, uv.y, uv_size.x, uv_size.y)
	var texture := ImageTexture.create_from_image(atlas)
	var key_uv := Vector2(key_size) / Vector2(atlas_size)
	var frame_uv := Vector2(frame_size) / Vector2(atlas_size)
	_dye.set_shader_parameter("fixed_prop_shapes", texture)
	_dye.set_shader_parameter("glacier_portal_bounds", portal_bounds)
	_dye.set_shader_parameter("glacier_portal_regions", portal_regions)
	_dye.set_shader_parameter("glacier_portal_ground_y", portal_ground_y)
	for material in _prop_cover_materials:
		material.set_shader_parameter("fixed_prop_shapes", texture)
		material.set_shader_parameter("key_shape_region", Vector4(0.0, 0.0, key_uv.x, key_uv.y))
		material.set_shader_parameter("door_frame_shape_region", Vector4(key_uv.x, 0.0, frame_uv.x, frame_uv.y))
		material.set_shader_parameter("glacier_portal_bounds", portal_bounds)
		material.set_shader_parameter("glacier_portal_regions", portal_regions)
		material.set_shader_parameter("glacier_portal_ground_y", portal_ground_y)
		if scenery != null:
			var scenery_uv := Vector2(scenery_size) / Vector2(atlas_size)
			var bounds := scenery.get_rect()
			bounds.position += scenery.position
			material.set_shader_parameter("scenery_shape_region",
				Vector4(float(scenery_start) / atlas_size.x, 0.0, scenery_uv.x, scenery_uv.y))
			material.set_shader_parameter("scenery_bounds",
				Vector4(bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y))
			material.set_shader_parameter("scenery_ground_y", float(scenery.get_meta(&"ground_y")))
		else:
			# The new atlas no longer owns the old scenery slot.
			material.set_shader_parameter("scenery_bounds", Vector4.ZERO)


func set_placed_forage_cover(atlas: Texture2D, cel_size: Vector2, placements: PackedVector3Array) -> void:
	for material in _prop_cover_materials:
		material.set_shader_parameter("forage_shape", atlas)
		material.set_shader_parameter("placed_forage_cel_size", cel_size)
		material.set_shader_parameter("placed_forage", placements)
		material.set_shader_parameter("placed_forage_count", placements.size())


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


func set_keyhole(at: Transform2D) -> void:
	var outward := Vector2(-at.x.y, at.x.x).normalized()
	_keyhole_plane = Vector3(outward.x, outward.y, outward.dot(at.origin))


func render_pose() -> void:
	visible = not (_session.phase == Session.Phase.WON and _session.door_open)
	_shadow.visible = visible
	if not visible:
		return
	var station := _session.head_station()
	var defeated := _session.phase == Session.Phase.LOST
	var follow_spiral := _session.has_floor_vortices and not defeated
	var ground := _session.point_at(station)
	var ground_y := ground.y
	if follow_spiral:
		ground = VortexRailPose.point_at(_session, station, _vortex_visuals.raised)
	var forward := VortexRailPose.direction_at(_session, station, _vortex_visuals.raised) \
		if follow_spiral else _session.direction_at(station)
	var side_intake := PortalPose.upright_side_intake(_session)
	var threshold := PortalPose.upright_head_threshold(_session)
	var sink := _session.portal_sink_at(station) if not defeated else 0.0
	var pull := PortalPose.visual_pull(_session)
	var target := PortalPose.head_target(_session) if follow_spiral else Session.NO_FRUIT
	var intake := PortalPose.head_intake(_session, target) if target != Session.NO_FRUIT else 0.0
	var twirling := follow_spiral and PortalPose.head_twirl(_session)
	var being_swallowed := twirling and target != Session.NO_FRUIT
	var exiting := _session.phase == Session.Phase.EXITING
	var exit_distance := INF
	if follow_spiral and not exiting and not being_swallowed:
		var distance := _session.portal_distance_at(station)
		if distance >= 0.0:
			exit_distance = distance / Session.CELL_SIZE
	var reassembly := smoothstep(0.07, 0.88, exit_distance)
	if exit_distance < PortalPose.RETURN_REACH / Session.CELL_SIZE:
		forward = _session.direction_at(station)
	var face_forward := PortalPose.entry_direction(_session) if being_swallowed else forward
	var in_current := pull > 0.0 or twirling or sink > 0.0 or is_finite(threshold) or side_intake >= 0.0
	var glance := Vector2.ZERO if in_current else _forage_glance(ground, forward)
	ground += _body.portal_tether_offset(station)
	var alignment := RunPose.door_alignment(_session)
	var surface_ground := ground + Vector2.UP * _body.surface_lift_at(ground)
	var head_rail := surface_ground
	if alignment > 0.0:
		head_rail = ground.lerp(RunPose.door_approach_point(_session), alignment)
		face_forward = forward.lerp(Vector2.UP, alignment).normalized()
		ground_y = head_rail.y
	var head_ground := head_rail + _turn_key_offset(face_forward)
	# Passing beside a pool can stretch the face without letting the rim cut through it.
	var rim_weight := smoothstep(0.0, 0.08, intake)
	var doorway_stretch := RunPose.door_entry_stretch(_session, ground_y)
	var exit_depth := 0.0
	var exit_stretch := RunPose.door_stretch_at(_session, station)
	var recess_scale := 1.0
	if exiting:
		# Keep the head socket on the same stretched rail as the body.
		var draw_shift := RunPose.DOOR_PULL_PIXELS * exit_stretch
		head_rail.y -= draw_shift
		head_ground.y -= draw_shift
		ground_y -= draw_shift
		var progress := _session.door_exit_progress()
		var hop := sin(PI * smoothstep(0.0, 0.38, progress))
		head_ground.y -= 5.0 * hop
		# Let the head recede under the arch while the rail pulls it forward.
		recess_scale = lerpf(1.0, 0.37, smoothstep(0.08, 0.32, progress))
		exit_depth = RunPose.door_depth_at(_session, station + 11.0)
	var glance_strength := glance.length()
	var glance_dip := 0.0
	var upcoming := _session.upcoming_turn()
	var opening_look := RunPose.opening_look_weight(_session)
	var look := face_forward.lerp(Vector2(1.0, 1.0).normalized(), opening_look)
	var facing_index := posmod(roundi(look.angle() / (PI * 0.25)), FACINGS.size())
	var facing: String = FACINGS[facing_index]
	var entry := Vector2(_session.heading)
	var exit := Vector2(upcoming)
	if side_intake > 0.0:
		# Bend the entering profile in place until it disappears into the portal.
		facing = "right" if _session.heading.x > 0 else "left"
	elif opening_look == 0.0 and not twirling and upcoming != Vector2i.ZERO and is_zero_approx(entry.dot(exit)):
		var entry_facing: String = FACINGS[posmod(roundi(entry.angle() / (PI * 0.25)), FACINGS.size())]
		var exit_facing: String = FACINGS[posmod(roundi(exit.angle() / (PI * 0.25)), FACINGS.size())]
		var turn := absf(entry.angle_to(face_forward))
		var cel := clampi(roundi(turn / (PI / 8.0)), Routes.Cel.EARLY, Routes.Cel.EXIT)
		if cel in [Routes.Cel.EARLY, Routes.Cel.LATE]:
			facing = Routes.inbetween_facing(entry_facing, exit_facing, cel as Routes.Cel)
		elif cel == Routes.Cel.EXIT:
			facing = exit_facing
	elif opening_look == 0.0 and upcoming == Vector2i.ZERO and forward.is_equal_approx(entry) \
			and glance_strength >= GLANCE_TURN_STRENGTH:
		# Borrow the first painted yaw cel toward the fruit while the rail stays straight.
		var side := 1 if forward.cross(glance) > 0.0 else -1
		var side_facing: String = FACINGS[posmod(facing_index + 2 * side, FACINGS.size())]
		facing = Routes.inbetween_facing(facing, side_facing, Routes.Cel.EARLY)
		glance_dip = GLANCE_DIP_PIXELS * smoothstep(GLANCE_TURN_STRENGTH, 1.0, glance_strength)
	if facing != _facing:
		Art.set_head_layers(_head, _bandana, _dye, facing, _load_texture, _profile)
		_head_base_texture = _head.texture
		_facing = facing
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
	var opacity := PortalPose.opacity(sink)
	var scale := Vector2.ONE * lerpf(1.0, 0.22, sqrt(sink))
	scale *= lerpf(0.72, 1.0, smoothstep(0.24, 0.70, exit_distance))
	if being_swallowed:
		# Draw the exposed face in toward the neck socket as it reaches the rim.
		scale *= lerpf(1.0, 0.33, smoothstep(0.38, 0.64, intake))
	scale *= Vector2.ONE.lerp(Vector2(0.77, 1.17), doorway_stretch)
	scale *= Vector2(lerpf(1.0, 0.36, exit_stretch), recess_scale)
	opacity *= RunPose.door_opacity_at(_session, station)
	var portal_bend := Vector3.ZERO
	if not defeated and side_intake >= 0.0:
		var across := absf(ground.x - Session.cell_center(_session.blue_pool).x)
		var stretch_weight := 1.0 - smoothstep(12.0, 87.0, across)
		var into_arch := smoothstep(0.10, 0.73, side_intake)
		var intake_scale := Vector2(1.25, 0.93).lerp(Vector2(0.76, 1.28), into_arch)
		scale = Vector2.ONE.lerp(intake_scale, stretch_weight)
		var bend_weight := stretch_weight * (1.0 - smoothstep(0.42, 0.92, side_intake))
		portal_bend = Vector3(Art.SOCKETS[facing].x, signf(forward.x), 39.0 * bend_weight)
		opacity *= 1.0 - smoothstep(0.30, 0.93, side_intake)
	elif not defeated and is_finite(threshold):
		var blue_x := Session.cell_center(_session.blue_pool).x
		var amber_x := Session.cell_center(_session.amber_pool).x
		var across := minf(absf(ground.x - blue_x), absf(ground.x - amber_x))
		var upright_pull := PortalPose.upright_pull(ground.y - threshold)
		upright_pull *= 1.0 - smoothstep(14.0, 61.0, across)
		var transit_scale := Vector2(1.29, 0.71).lerp(Vector2(0.71, 1.29), forward.y * forward.y)
		scale = Vector2.ONE.lerp(transit_scale, upright_pull)
	var socket := Vector2(Art.SOCKETS[facing])
	var dip := Vector2.DOWN * (glance_dip if not twirling else 0.0)
	# Stretch into a climb and settle on descent around the same neck socket.
	var pitch_reach := forward * SURFACE_PITCH_REACH
	var climb := _body.surface_lift_at(ground + pitch_reach) - _body.surface_lift_at(ground - pitch_reach)
	scale.y *= 1.0 + climb * SURFACE_PITCH_PER_PIXEL * absf(forward.y)
	# Unwind around the neck socket while the head continues out along the rail.
	var exit_roll := deg_to_rad(-35.0) * (1.0 - smoothstep(0.16, 0.86, exit_distance))
	var head_pose := Transform2D(exit_roll, scale, 0.0, Vector2.ZERO)
	var anchor_offset := head_pose.basis_xform(socket) - dip
	var origin := (head_ground - anchor_offset).round()
	var neck_pose := head_pose
	neck_pose.origin = origin if twirling else (head_rail - anchor_offset).round()
	var neck_seat := neck_pose * skin_seat
	var intake_dissolve := smoothstep(0.38, 0.70, intake)
	opacity *= 1.0 - intake_dissolve
	_head.transform = head_pose
	var breaking_up := not exiting and _session.crossing_pending(false)
	for material in [_paint, _pixel_shadow]:
		material.set_shader_parameter(&"vortex_pixels", breaking_up)
	var head_breakup := breaking_up or intake_dissolve > 0.0
	for material in [_head_ink, _dye, _head_shadow_ink, _key_ink]:
		material.set_shader_parameter(&"vortex_pixels", head_breakup)
	for material in [_head_ink, _dye, _body_ink, _bandana_ink, _key_ink]:
		material.set_shader_parameter(&"vortex_reassembly", reassembly)
	_head_ink.set_shader_parameter(&"portal_opacity", opacity)
	_dye.set_shader_parameter(&"portal_opacity", opacity)
	_head_ink.set_shader_parameter(&"doorway_depth", exit_depth)
	_dye.set_shader_parameter(&"doorway_depth", exit_depth)
	var doorway_fade := Vector2(RunPose.DOOR_DARK_START, RunPose.DOOR_DARK_END) if exiting else Vector2.ZERO
	_paint.set_shader_parameter(&"doorway_fade_range", doorway_fade)
	for material in [_head_ink, _dye, _bandana_ink]:
		material.set_shader_parameter(&"portal_bend", portal_bend)
	var translucent := exiting or doorway_stretch > 0.0 or _session.upright_portals \
		or _session.portal_crossing_pending() or intake_dissolve > 0.0
	_body_ink.set_shader_parameter(&"soft_portal_edges", translucent)
	_bandana_ink.set_shader_parameter(&"soft_portal_edges", translucent)
	var contacts := PortalPose.contacts(_session) if follow_spiral else Vector2.ZERO
	var vortex_ink_fade := Vector2(smoothstep(0.02, 0.22, contacts.x), smoothstep(0.02, 0.22, contacts.y))
	for material in [_body_ink, _bandana_ink]:
		material.set_shader_parameter(&"vortex_ink_fade", vortex_ink_fade)
	var profile := smoothstep(0.92, 1.0, absf(forward.x))
	# Let the tail and cloth settle over the first few pixels of travel.
	var idle_weight := 1.0 - smoothstep(0.0, 18.0, station)
	_body.wobble.idle_tail_offset = _ready_tail_offset() * idle_weight
	_paint.set_shader_parameter("profile_jaw", profile)
	# The body follows the current after the head has gone through the center.
	pose = _body.set_travel(0.0, neck_seat, is_equal_approx(profile, 1.0))

	var contact := Rect2()
	if defeated:
		var hit_body := _session.collision == Session.Collision.TAIL
		var fallen_index := posmod(roundi(forward.angle() / (PI * 0.5)), FALLEN_POSES.size())
		var fallen: Array = FALLEN_POSES[fallen_index]
		var fallen_path := "defeat/%s.png" % FALLEN_FACINGS[fallen_index]
		_head.texture = fallen[0] if _profile.is_empty() else _load_texture(Art.profile_path(_profile, fallen_path))
		_head.position = (surface_ground - Vector2(fallen[1])).round()
		if hit_body:
			var vertices: PackedVector2Array = _body._skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			_head.position = FallenFit.settle(_head.position, forward, _head.texture.get_image(), vertices, pose.length)
		contact = fallen[2]
		contact.position += _head.position
		_update_head_shader_placement()
	else:
		_render_living_head(origin, Vector2i((glance * GLANCE_PIXELS).round()))
		_sync_head_layers(idle_weight)
	var pivot := _head.transform * skin_seat.get_center()
	var pool := VortexDeformation.nearest_center(_session, ground)
	var flank_pull := Vector2.ZERO
	if follow_spiral and not exiting:
		if target != Session.NO_FRUIT:
			pool = Session.cell_center(target)
		var toward := (pool - pivot).normalized()
		if toward == Vector2.ZERO:
			toward = face_forward
		var strength := VortexDeformation.flank_pull(_session, _vortex_visuals, ground).length()
		if target != Session.NO_FRUIT:
			strength = maxf(strength * 1.55, 1.05 * smoothstep(0.0, 0.30, intake))
		var outward_stretch := 1.0 - smoothstep(0.28, 0.80, exit_distance)
		flank_pull = (toward * strength).lerp(face_forward * 1.15, outward_stretch) * (1.0 - alignment)
	for material in [_head_ink, _dye, _body_ink, _bandana_ink, _key_ink, _head_shadow_ink]:
		material.set_shader_parameter(&"vortex_head_pull", Vector4(pivot.x, pivot.y, flank_pull.x, flank_pull.y))
		material.set_shader_parameter(&"vortex_head_opening", Vector3(pool.x, pool.y, intake))
		material.set_shader_parameter(&"vortex_rim_weight", rim_weight)
	var insertion := _session.door_use_progress()
	_key.visible = _session.has_key and not defeated and insertion < Session.DOOR_HOP_CONTACT
	if _key.visible:
		var frame: Array = KeyArt.FRAMES[_facing]
		_key.texture = frame[0]
		_key.transform = _head.transform
		_key.position = (_head.transform * Vector2(frame[1])).round()
		var inserted := insertion > 0.0 and _facing == "up"
		_key_ink.set_shader_parameter("keyhole_plane", _keyhole_plane if inserted else Vector3.ZERO)
		_set_sprite_basis(_key_ink, _key.transform)
		_key_ink.set_shader_parameter("head_ground_y", ground_y)
		_key_ink.set_shader_parameter("portal_opacity", opacity)
	for material in [_head_ink, _bandana_ink, _tongue_ink]:
		material.set_shader_parameter("head_ground_y", ground_y)
		material.set_shader_parameter("door_front_weight", smoothstep(0.27, 0.78, doorway_stretch))
	_dye.set_shader_parameter("head_ground_y", ground_y)
	if _has_depth_scenery or _vortex_visuals.raised:
		_body_ink.set_shader_parameter("head_ground_y", ground_y)
	if _session.upright_portals:
		_update_upright_pose(station, ground, threshold, side_intake)
	if in_current or exiting:
		_tongue.hide()
	_paint.set_shader_parameter("body_paint_length", pose.paint_length)
	_draw_shadow(head_ground, forward, contact, minf(opacity, reassembly), pivot)


func _turn_key_offset(forward: Vector2) -> Vector2:
	var progress := _session.door_use_progress()
	var reach := RunPose.door_reach_weight(_session)
	var hop_progress := smoothstep(RunPose.DOOR_HOP_START, Session.DOOR_HOP_CONTACT, progress)
	var pullback := smoothstep(0.0, 0.22, progress) * (1.0 - hop_progress)
	var hop := sin(PI * hop_progress)
	var shake_weight := smoothstep(0.46, 0.55, progress) * (1.0 - smoothstep(0.79, 0.94, progress))
	var shake := sin(TAU * 4.0 * (progress - 0.49)) * shake_weight
	var release := smoothstep(Session.DOOR_HOP_CONTACT, 0.56, progress) * (1.0 - smoothstep(0.82, 1.0, progress))
	return forward * (9.0 * reach - 11.0 * pullback - 5.0 * release + 1.5 * shake) \
		+ Vector2.UP * (4.0 * hop) + forward.orthogonal() * (3.0 * shake)


func _update_upright_pose(station: float, ground: Vector2, threshold: float, side_intake: float) -> void:
	var entering := is_finite(threshold)
	var entering_from_side := side_intake >= 0.0
	var mouth := Vector2.ZERO
	if entering and not entering_from_side:
		mouth = (Vector2(ground.x, threshold) - _head.position) / _head.scale
	# Keep the live head and cloth below the same depth limit as the body.
	var clip := 0.0
	if entering and (not entering_from_side or side_intake > 0.0):
		clip = maxf(0.0, (threshold - PortalPose.UPRIGHT_MOUTH_DEPTH - _head.position.y) / _head.scale.y)
	var behind := not (entering or entering_from_side) and _body._behind_portal(station, ground)
	for material in [_head_ink, _dye]:
		material.set_shader_parameter("portal_clip_top", clip)
		material.set_shader_parameter("portal_mouth", mouth)
		material.set_shader_parameter("behind_portal", behind)
	_tongue_ink.set_shader_parameter("portal_cover_group", behind)
	var fade := Vector4.ZERO
	if _session.crossing_pending(true):
		var blue := Session.cell_center(_session.blue_pool)
		var amber := Session.cell_center(_session.amber_pool)
		fade = Vector4(blue.x, amber.x, blue.y, PortalPose.UPRIGHT_MOUTH_DEPTH)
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
	_key_lift_time = minf(_key_lift_time + delta, KEY_LIFT_SECONDS)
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


func lift_key() -> void:
	_bite_time = EAT_END_SECONDS
	_tongue.reset()
	_key_lift_time = 0.0


func is_biting() -> bool:
	return _bite_time < BITE_END_SECONDS


func is_eating() -> bool:
	return _bite_time < EAT_END_SECONDS


func reset_face() -> void:
	_bite_time = EAT_END_SECONDS
	_key_lift_time = KEY_LIFT_SECONDS
	_ready_time = 0.0
	_blink.reset()
	_tongue.reset()
	_head.texture = _head_base_texture


func _ready_tail_offset() -> float:
	# A small follow-through after the head starts to shake.
	var progress := clampf(inverse_lerp(1.01, 1.77, _ready_time), 0.0, 1.0)
	return 8.0 * sin(TAU * progress) * sin(PI * progress) * _idle_motion


static func _ready_head_shake(time: float) -> float:
	var progress := clampf(inverse_lerp(0.98, 1.50, time), 0.0, 1.0)
	return sin(2.0 * TAU * progress) * (1.0 - progress)


func _forage_glance(ground: Vector2, forward: Vector2) -> Vector2:
	if _session.phase != Session.Phase.RUNNING or _session.has_key or _session.key_approach() > 0.0 \
			or is_eating() or _session.forage_approach() > 0.0:
		return Vector2.ZERO
	var cell := _session.nearest_forage_cell(ground)
	if cell == Session.NO_FRUIT:
		return Vector2.ZERO
	var target := (Session.cell_center(cell) - ground) / Session.CELL_SIZE
	# Fruit along the travel line already sits in Charlie's forward gaze.
	var side := smoothstep(0.25, 0.75, absf(forward.cross(target)))
	var proximity := 1.0 - smoothstep(0.9, GLANCE_REACH_TILES, target.length())
	return target.normalized() * side * proximity


func _render_living_head(origin: Vector2, glance := Vector2i.ZERO) -> void:
	_head.position = origin
	var waiting := _session.phase == Session.Phase.READY
	var approach := _session.forage_approach()
	var key_approach := _session.key_approach()
	var mask := _head_base_texture
	if _session.has_key:
		mask = _bite_texture(BiteArt.CLOSED)
		_head.texture = _blink.texture_for(_facing, mask)
		_tongue.reset()
	elif key_approach >= BITE_OPENING_PROGRESS:
		mask = _bite_texture(BiteArt.OPENING)
		_head.texture = _blink.texture_for(_facing, mask)
		_tongue.reset()
	elif is_eating() or approach >= BITE_OPENING_PROGRESS:
		var cel := BiteArt.OPENING
		if approach >= BITE_OPEN_PROGRESS:
			cel = BiteArt.OPEN
		elif is_biting():
			var open_seconds := BITE_OPEN_SECONDS if _session.upcoming_turn() == Vector2i.ZERO else TURN_BITE_OPEN_SECONDS
			cel = BiteArt.OPEN if _bite_time < open_seconds else BiteArt.CLOSED
		elif approach < BITE_OPENING_PROGRESS:
			cel = BiteArt.CHEW if _bite_time < CHEW_RELAX_SECONDS else BiteArt.CHEW_RELAXED
		mask = _bite_texture(cel)
		_head.texture = mask
		if _tongue.visible:
			_tongue.reset()
	elif waiting and _ready_time >= 0.72 and _ready_time < 1.28:
		_head.texture = _blink.texture_with_lids(_facing, mask, Blink.Lid.HALF)
	else:
		_head.texture = _blink.texture_for(_facing, mask, glance)
	if waiting:
		# Lean forward, then give two small shakes. The neck stays on its rail.
		var lean := smoothstep(0.60, 0.82, _ready_time) * (1.0 - smoothstep(0.92, 1.08, _ready_time))
		var shake := _ready_head_shake(_ready_time)
		_head.position += (Vector2(2.0 * lean - shake, -lean + 3.0 * shake) * _idle_motion).round()
	else:
		# Follow the committed food approach, then hold low at the chomp
		# and lift back to the rail while the jaw closes.
		var recovery := 1.0 - smoothstep(BITE_DIVE_HOLD_SECONDS, BITE_END_SECONDS, _bite_time)
		var dive := maxf(smoothstep(0.80, 1.0, maxf(approach, key_approach)), recovery)
		if _session.has_key:
			dive = maxf(dive, 1.0 - smoothstep(0.0, KEY_LIFT_SECONDS, _key_lift_time))
		_head.position.y += roundf(BITE_DIVE_PIXELS * dive)
	_bandana_ink.set_shader_parameter("head_mask", mask)


func _bite_texture(cel: int) -> Texture2D:
	if _profile.is_empty():
		return BiteArt.FRAMES[_facing][cel]
	return _load_texture(BiteArt.path_for(_facing, cel, _profile))


func _load_texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D
	return _textures[path]


func _sync_head_layers(idle_weight := 1.0) -> void:
	_update_head_shader_placement()
	_bandana.transform = _head.transform
	_bandana_ink.set_shader_parameter("head_origin", _head.position)
	var inverse := _head.transform.affine_inverse()
	_bandana_ink.set_shader_parameter("head_inverse_basis",
		Vector4(inverse.x.x, inverse.x.y, inverse.y.x, inverse.y.y))
	_tongue.align_to(_head.position, _facing)
	# The loose tip swings back a beat after the head. The shader keeps the wrap seated.
	var follow_through := Vector2(3.0, -4.0) * _ready_head_shake(_ready_time - 0.06) * _idle_motion
	_dye.set_shader_parameter("cloth_flutter", _body.wobble.bandana_flutter() + follow_through * idle_weight)


func _update_head_shader_placement() -> void:
	for material in [_head_ink, _dye]:
		_set_sprite_basis(material, _head.transform)


static func _set_sprite_basis(material: ShaderMaterial, pose: Transform2D) -> void:
	material.set_shader_parameter("portal_sprite_origin", pose.origin)
	material.set_shader_parameter("portal_sprite_basis", Vector4(pose.x.x, pose.x.y, pose.y.x, pose.y.y))

func _draw_shadow(ground: Vector2, forward: Vector2, contact: Rect2, opacity: float, head_pivot: Vector2) -> void:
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
	# Encode the raised head in black. The nearer body is painted over it
	# in white so an overlap uses one contact band at the combined opacity.
	_body_shadow.mesh = _body.make_shadow_mesh(body_shadow, pose.indices)
	_head_shadow.polygon = footprint
	var contact_weight := 1.0 if contact.has_area() else 0.0
	_head_shadow.color = Color(contact_weight, contact_weight, contact_weight, opacity)
	_head_shadow_ink.set_shader_parameter(&"vortex_shadow_offset", head_pivot - center)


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
