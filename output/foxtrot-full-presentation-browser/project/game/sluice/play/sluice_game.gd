extends Node2D
## The player keeps this board, session, and snake until they leave Game.

signal debug_return_requested
signal next_level_requested(index: int)

const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const Bandanas := preload("res://game/startup/bandana/bandana_choice.gd")
const SceneFlow := preload("res://game/sluice/sluice_scene_flow.gd")
const StartupStyle := preload("res://game/startup/bandana/startup_style.gd")
const Steering := preload("res://game/sluice/sluice_turn_input.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const RunPose := preload("res://game/sluice/presentation/sluice_run_pose.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const VortexDeformation := preload("res://game/sluice/presentation/sluice_vortex_deformation.gd")
const Biome := preload("res://game/sluice/play/sluice_biome.gd")
const PlayableBoundary := preload("res://game/sluice/play/sluice_playable_boundary.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const PickupEffects := preload("res://game/sluice/play/sluice_pickup_effects.gd")
const ForageReactions := preload("res://game/sluice/play/sluice_forage_reactions.gd")
const FrameBudget := preload("res://game/sluice/play/sluice_frame_budget.gd")
const PortalPools := preload("res://game/sluice/play/sluice_portal_pools.gd")
const GlacierPortals := preload("res://game/sluice/play/sluice_glacier_portals.gd")
const UPRIGHT_ART := "res://game/sluice/play/sluice_portal_pair.tscn"
const MotionEffects := preload("res://game/sluice/play/sluice_motion_effects.gd")
const Ambience := preload("res://game/sluice/play/sluice_ambience.gd")
const MapAmbience := preload("res://game/sluice/play/sluice_map_ambience.gd")
const LossFade := preload("res://game/sluice/play/sluice_loss_fade.gd")
const TouchJoystick := preload("res://game/sluice/play/touch_joystick.gd")
const Minimap := preload("res://game/sluice/play/sluice_minimap.gd")
const LOCKED_DOOR_COVER := preload("res://game/sluice/art/key-exit-v2/door-locked.png")
const OPEN_DOOR_COVER := preload("res://game/sluice/art/key-exit-v2/door-open-cover.png")
const DoorDust := preload("res://game/sluice/play/sluice_door_dust.gd")
const DoorGlow := preload("res://game/sluice/play/sluice_door_glow.gd")
const DEFAULT_EXIT_ARROW := preload("res://game/sluice/art/biomes/forest-exit-arrow.png")
const EXIT_ARROW_PERIOD := 1.6
const EXIT_LIGHT_FADE_SECONDS := 0.55
const DOOR_PAVING := preload("res://game/sluice/art/key-exit-v2/door-paving.png")
const KEYLESS_CLOSED := preload("res://game/sluice/art/key-exit-v2/door-keyless-closed.png")
const KEYLESS_OPENING := preload("res://game/sluice/art/key-exit-v2/door-keyless-opening.png")
const GAME_OVER_TITLE := preload("res://game/sluice/art/game-over-title.png")
const GAME_OVER_TITLE_FR := preload("res://game/sluice/art/game-over-title-fr.png")
const YOU_WIN_TITLE := preload("res://game/sluice/art/you-win-title.png")
const YOU_WIN_TITLE_FR := preload("res://game/sluice/art/you-win-title-fr.png")
const FORAGE := preload("res://game/sluice/art/forage/sluice-forage-idle.png")
const FORAGE_SHADOWS := preload("res://game/sluice/art/forage/sluice-forage-shadows.png")
const FORAGE_ENTRANCES := preload("res://game/sluice/art/forage/sluice-forage-entrances.png")
const ENTRANCE_SHADOWS := preload("res://game/sluice/art/forage/sluice-forage-entrance-shadows.png")
const FORAGE_CEL := Vector2i(96, 96)
const MOREL_DRAW_LIFT := 16.0
# Each insect has a full row of idle poses before the extra food cels.
const EXTRA_FOOD_IDLE_OFFSET := 3 * 3
const ENTRANCE_FRAMES := 8
const ENTRANCE_SECONDS := 0.24
const INSECT_POSES := [
	[0, 0, 1, 0, 2, 0, 3, 0], # Scarab alternates steps with a brief wing-case lift.
	[0, 1, 2, 3, 2, 1],       # Moth opens and settles its wings.
	[0, 1, 0, 2, 0, 3, 3],    # Cricket holds its crouch before standing.
]
const INSECT_POSE_SECONDS := 0.16
const INSECT_REST_FRAMES := 6
const COMPACT_VIEW_SIZE := Vector2i(528, 568)
# Fit Portal Crossing's width and the introductory boards' height at one scale.
const CAMPAIGN_VIEW_SIZE := Vector2i(1106, 876)
const CAMERA_EDGE_PADDING := 96.0
const HUD_MARGIN := 16.0
const JOYSTICK_GAP := 10.0
const JOYSTICK_CAPTION_GAP := 7.0
const JOYSTICK_MAX_SCALE := 2.5
const JOYSTICK_HINT_TRAVEL := TouchJoystick.TRAVEL * 0.72
const JOYSTICK_HINT_PRESS_SECONDS := 0.065
const JOYSTICK_HINT_RETURN_SECONDS := 0.155
const PORTAL_EXIT_NEAR_DISTANCE := Session.CELL_SIZE * 1.45
const PORTAL_EXIT_APERTURE_SECONDS := 0.32
const WARP_REACH := 1.20
const BLACK_HOLE_WARP_REACH := 1.90
const CAMPAIGN_BLACK_HOLE_WARP_REACH := 1.50
# The outer warp tapers before its samples travel 0.24 cells beyond its reach.
const WARP_COPY_PADDING := ceilf(0.24 * Session.CELL_SIZE) + 1.0
const CONTROLS := {
	"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,
}

@export var large_map := false
@export var upright_portals := false
@export var compact_portal_playtest := false
## Allow the amber floor vortex to send Charlie back to the blue vortex.
@export var bidirectional_vortices := false
@export var extra_board_padding := Vector2i(72, 88)
## Scene-owned native terrain. Its presence selects the repeating floor path.
@export var repeatable_floor: Texture2D
@export var biome: Biome
@export var vortex_surface_override: Texture2D
@export var exit_floor_arrow := true
## Board-space clearance around exit scenery that extends over the boundary.
@export var exit_guide_clearance := Rect2()
@export var map_rows := PackedStringArray()
@export var fruit_growth: int = 1
@export var single_map_fruit := false

var vortex_level := false
var session := Session.new()
var _vortex_visuals := VortexDeformation.State.new()
var _pressure_plate_sprites: Array[Sprite2D] = []
var _forage_time := 0.0
var _placed_food: Dictionary[int, Sprite2D] = {}
var _placed_food_shadows: Dictionary[int, Sprite2D] = {}
var _mist_time := 0.0
var _exit_arrow_time := 0.0
var _exit_light_elapsed := -1.0
var _exit_sill_material: ShaderMaterial
var _has_hint_space := false
var _held_steering_keys: Dictionary[Key, Vector2i] = {}
var _joystick_hint_offset := Vector2.ZERO
var _joystick_hint_target := Vector2.ZERO
var _joystick_hint_tween: Tween
var _exit_aperture := 1.0
var _floor_apertures := Vector2.ONE
var _vortex_warp_reach := WARP_REACH
var _split_amber_warp := false
var _upright_art: Node2D
var _glacier_portals: GlacierPortals
var _objective_angle := 0.0
var _displayed_fps := -1
var _next_level_index := -1
var _playable_boundary: PlayableBoundary
var _last_board_layout := Rect2()
var _frame_budget: FrameBudget
var _snake_pose_pending := false
var _world_art_enabled := true

@onready var snake: Snake = $Board/Snake
@onready var _board: Control = $Board
@onready var _portals: PortalPools = $Board/Portals
@onready var _court_exit: Node2D = get_node_or_null("Board/CourtExit")
@onready var _painted_exit: Sprite2D = get_node_or_null("Board/PaintedExit")
@onready var _door_opening: Sprite2D = get_node_or_null("Board/CourtExit/Door/Opening")
@onready var _door_glow: DoorGlow = get_node_or_null("Board/CourtExit/Door/Glow")
@onready var _inserted_key: Sprite2D = get_node_or_null("Board/CourtExit/Door/Keyhole/InsertedKey")
@onready var _door_dust: DoorDust = get_node_or_null("Board/CourtExit/Door/Dust")
@onready var _floor: TextureRect = $Floor
@onready var _floor_material: ShaderMaterial = _floor.material
@onready var _vortex_warp: ColorRect = $VortexWarp/Distort
@onready var _vortex_material: ShaderMaterial = _vortex_warp.material
@onready var _vortex_copy: BackBufferCopy = $VortexWarp/BoardCopy
@onready var _floor_warp_layer: Node2D = $VortexFloorWarp
@onready var _floor_warp: ColorRect = $VortexFloorWarp/Distort
@onready var _floor_warp_copy: BackBufferCopy = $VortexFloorWarp/FloorCopy
@onready var _floor_warp_material: ShaderMaterial = _floor_warp.material
@onready var _mobile_web := OS.has_feature("foxtrot_mobile_web")
@onready var _low_power := _mobile_web or "--low-power" in OS.get_cmdline_user_args()
@onready var _ambience: Ambience = $Board/Ambience
@onready var _forest_scenery := get_node_or_null("Board/ForestScenery") as Node2D
@onready var _map_ambience: MapAmbience = get_node_or_null("Board/MapAmbience")
@onready var _pickup_effects: PickupEffects = $Board/PickupClip/PickupEffects
@onready var _motion_effects: MotionEffects = $Board/MotionEffects
@onready var _forage: Sprite2D = $Board/ForageOutline/Forage
@onready var _depth_scenery := get_node_or_null("Board/DepthScenery") as Sprite2D
@onready var _forage_shadow: Sprite2D = $Board/ForageShadow
@onready var _forage_flecks: Sprite2D = $Board/ForageFlecks
@onready var _forage_reactions: ForageReactions = $Board/ForageReactionClip/ForageReactions
@onready var _levels: Button = $Levels
@onready var _objective: Label = $Objective
@onready var _score: Label = $Score
@onready var _fps: Label = $FrameRate
@onready var _minimap: Minimap = $Minimap
@onready var _status: Label = $Status
@onready var _run_result: VBoxContainer = $RunResult
@onready var _result_art: TextureRect = $RunResult/HeadingArt
@onready var _result_heading: Label = $RunResult/HeadingText
@onready var _result_reason: Label = $RunResult/Reason
@onready var _restart_hint: Label = $RunResult/RestartHint
@onready var _next_level: Button = $RunResult/NextLevel
@onready var _joystick_hint: Node2D = $JoystickHint
@onready var _joystick_caption: Label = $JoystickHint/Caption
@onready var _joystick: TouchJoystick = $TouchJoystick
@onready var _loss_fade: LossFade = $LossFade
@onready var _victory_shade: ColorRect = $VictoryShade


func _ready() -> void:
	# The standard Sluice layouts use the upright arches.
	vortex_level = get_meta(&"vortex_level", false)
	var intro: Session.IntroLevel = get_meta(&"intro_level", Session.IntroLevel.NONE)
	upright_portals = map_rows.is_empty() and intro == Session.IntroLevel.NONE and not vortex_level \
		and (upright_portals or (not large_map and not compact_portal_playtest))
	session = Session.new(large_map, upright_portals, vortex_level,
		get_meta(&"sluice_level", false), bidirectional_vortices, intro,
		get_meta(&"expanded_court", false),
		biome.forage_habitat if biome != null else Session.Forage.Habitat.FOREST, map_rows, fruit_growth,
		single_map_fruit)
	_floor_material.set_shader_parameter(&"ambient_motion", not _low_power)
	if session.chasm != Vector2i.ZERO:
		_floor_material.set_shader_parameter(&"chasm", Vector2(session.chasm))
		_floor_material.set_shader_parameter(&"chasm_within_board", intro == Session.IntroLevel.PORTAL)
	if vortex_level:
		$Title.text = "sinaps · Vortex Riff"
	elif compact_portal_playtest:
		$Title.text = "sinaps · Floor portal playtest"
	elif large_map:
		$Title.text = "sinaps · Upright portals" if upright_portals else "sinaps · Large map"
	var window := get_window()
	if get_viewport() == window:
		if intro != Session.IntroLevel.NONE or vortex_level:
			window.content_scale_size = CAMPAIGN_VIEW_SIZE
		else:
			var extra_tiles := session.board_size - Session.BOARD_SIZE
			window.content_scale_size = COMPACT_VIEW_SIZE + Vector2i(Vector2(extra_tiles) * Session.CELL_SIZE) \
				+ 2 * extra_board_padding
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	_board.size = Vector2(session.board_size) * Session.CELL_SIZE
	var bandana_index := Bandanas.current_index(get_tree())
	_minimap.setup(session, Bandanas.BODY_COLORS[bandana_index], Bandanas.COLORS[bandana_index])
	_board.clip_contents = extra_board_padding == Vector2i.ZERO
	_playable_boundary = PlayableBoundary.new()
	_playable_boundary.name = "PlayableBoundary"
	_board.add_child(_playable_boundary)
	_board.move_child(_playable_boundary, _ambience.get_index())
	_playable_boundary.setup(session, exit_guide_clearance)
	_playable_boundary.set_palette(Color("#b0a06f"), Color("#514737"))
	_minimap.set_palette(Color("#b0a06f"), Color("#514737"))
	if _painted_exit != null:
		# Charlie approaches the painted shutter from the foreground.
		_painted_exit.z_index = snake.z_index
		_board.move_child(_painted_exit, snake.get_index())
	_floor.texture = repeatable_floor if repeatable_floor != null else Art.BOARD
	_floor_material.set_shader_parameter(&"use_repeatable_floor", repeatable_floor != null)
	if biome != null:
		_style_biome_floor()
	elif session.door_cell != Session.NO_FRUIT:
		_floor_material.set_shader_parameter(&"exit_arrow_mask", DEFAULT_EXIT_ARROW)
	_floor_material.set_shader_parameter(&"board_cells", Vector2(session.board_size))
	if session.door_cell != Session.NO_FRUIT:
		_floor_material.set_shader_parameter(&"exit_light_center", session.door_ground() + Vector2(0, 16))
	if session.sluice_level:
		_floor_material.set_shader_parameter(&"stepped_arena", true)
		_floor_material.set_shader_parameter(&"arena_spans", PackedVector2Array(session.arena_spans))
		var fog_random := RandomNumberGenerator.new()
		fog_random.randomize()
		_floor_material.set_shader_parameter(&"courtyard_fog_seed", fog_random.randf_range(0.0, 128.0))
	if upright_portals:
		var blue := Vector2(session.blue_pool) + Vector2(0.5, 0.5)
		var amber := Vector2(session.amber_pool) + Vector2(0.5, 0.5)
		_floor_material.set_shader_parameter(&"upright_centers", Vector4(blue.x, blue.y, amber.x, amber.y))
		_floor_material.set_shader_parameter(&"upright_refraction", true)
	_portals.visible = session.has_floor_vortices
	if session.has_floor_vortices:
		_portals.blue.position = Session.cell_center(session.blue_vortex)
		_portals.amber.position = Session.cell_center(session.amber_vortex)
		# Draw the board's raised effects before the warp, along with the rest of the world.
		_floor.z_index = -3
		_board.z_index = -2
		$VortexWarp.show()
		_portals.bind_warp(_vortex_material, _floor_warp_material, Session.CELL_SIZE)
	if _court_exit != null:
		if _floor_material.get_shader_parameter(&"floor_detail_texture") == null:
			_floor_material.set_shader_parameter(&"floor_detail_texture", DOOR_PAVING)
		_floor_material.set_shader_parameter(&"door_paving_origin", Vector2(session.door_cell) - Vector2.RIGHT)
		var key := _court_exit.get_node("Key") as Sprite2D
		key.transform = _stretch_prop(Session.cell_center(session.key_cell)) * key.transform
		if intro == Session.IntroLevel.FORAGE:
			_court_exit.get_node("Door/Locked").texture = KEYLESS_CLOSED
			_door_opening.texture = KEYLESS_OPENING
		var door := _court_exit.get_node("Door") as Node2D
		if biome != null:
			_style_biome_exit(door)
		if vortex_level:
			_exit_sill_material = ShaderMaterial.new()
			_exit_sill_material.shader = preload("res://game/sluice/play/sluice_exit_sill.gdshader")
			_exit_sill_material.set_shader_parameter(&"door_ground", session.door_ground())
			_exit_sill_material.set_shader_parameter(&"exit_light_center",
				_floor_material.get_shader_parameter(&"exit_light_center"))
			for layer in ["Monument", "Locked", "Opening", "Open"]:
				(door.get_node(layer) as Sprite2D).material = _exit_sill_material
		if _painted_exit != null:
			door.get_node("Monument").hide()
			var keyhole := door.get_node("Keyhole") as Marker2D
			keyhole.position = _painted_exit.get_meta(&"keyhole_offset", keyhole.position)
			door.get_node("Glow/LockWarning").position = keyhole.position
			_inserted_key.z_index = _painted_exit.z_index + 1
			if _painted_exit.get_meta(&"integrated_gate", false):
				# The surrounding arch and its material are already part of the map painting.
				door.get_node("Glow/Crown").hide()
				door.get_node("Glow/Lamps").hide()
		door.transform = _stretch_prop(session.door_ground()) * door.transform
	_ambience.session = session
	_ambience.vortex_visuals = _vortex_visuals
	if _map_ambience != null:
		_map_ambience.restart(session.point_at(session.head_station()))
	_motion_effects.session = session
	_motion_effects.vortex_visuals = _vortex_visuals
	_pickup_effects.setup(_score, session)
	_pickup_effects.vortex_visuals = _vortex_visuals
	_forage_reactions.session = session
	_forage_reactions.vortex_visuals = _vortex_visuals
	session.forage_collected.connect(_on_forage_collected)
	session.forage_disturbed.connect(_on_forage_disturbed)
	_levels.visible = get_viewport() == window and not large_map and not compact_portal_playtest
	_levels.pressed.connect(_open_levels)
	if _levels.visible:
		_next_level_index = SceneFlow.next_level_index(scene_file_path)
	if _mobile_web:
		_result_reason.add_theme_font_size_override(&"font_size", 25)
		_restart_hint.add_theme_font_size_override(&"font_size", 21)
		for label in [_result_reason, _restart_hint]:
			label.add_theme_constant_override(&"outline_size", 3)
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_next_level.add_theme_font_size_override(&"font_size", 24)
		_next_level.custom_minimum_size = Vector2(200, 54)
	if _next_level_index >= 0:
		StartupStyle.style_action(_next_level)
		_next_level.pressed.connect(_open_next_level)
	_objective.draw.connect(_draw_objective_arrow)
	_joystick.menu_buttons = [_levels, _next_level]
	_joystick.placeholder = _joystick_hint
	_joystick_hint.draw.connect(_draw_joystick_hint)
	_joystick.visibility_changed.connect(_refresh_joystick_hint)
	_joystick.pointer_started.connect(_on_pointer_started)
	_joystick.direction_changed.connect(_steer)
	snake.setup(session, bandana_index, _low_power, _vortex_visuals)
	if _court_exit != null:
		if session.key_cell != Session.NO_FRUIT:
			_inserted_key.offset.x = -floorf(_inserted_key.texture.get_width() * 0.5)
	_refresh_court_exit()
	if upright_portals:
		var upright_scene := load(UPRIGHT_ART) as PackedScene
		_upright_art = upright_scene.instantiate()
		_board.add_child(_upright_art)
		_board.move_child(_upright_art, _portals.get_index())
		_upright_art.place(Session.cell_center(session.blue_pool), Session.cell_center(session.amber_pool))
		_floor_material.set_shader_parameter(&"portal_cracks", _upright_art.FLOOR_CRACKS)
		snake.set_upright_cover(_upright_art.blue, _upright_art.amber)
	if biome != null:
		_style_biome_portals()
	if _court_exit != null:
		_refresh_exit_masks()
	_setup_forage_clip()
	if _vortex_visuals.painted_surface or _vortex_visuals.raised:
		_set_floor_apertures(Vector2.ZERO)
	snake.render_pose()
	get_viewport().size_changed.connect(_on_viewport_size_changed, CONNECT_DEFERRED)
	_run_result.resized.connect(_layout_result)
	_layout_view()
	_forage_flecks.texture = FORAGE_ENTRANCES
	_forage_shadow.self_modulate = GroundShadow.TINT
	if session.uses_placed_food():
		_setup_placed_food()
	_refresh_forage()
	var plates := _board.get_node_or_null("PressurePlates")
	if plates != null:
		_pressure_plate_sprites.assign(plates.get_children())
		_refresh_pressure_plates()
	if DisplayServer.get_name() != "headless" and "--performance" in OS.get_cmdline_user_args():
		_frame_budget = FrameBudget.new()
		RenderingServer.frame_post_draw.connect(_sample_frame_budget)


func _style_biome_floor() -> void:
	_playable_boundary.set_palette(biome.edge_light, biome.edge_shadow)
	_minimap.set_palette(biome.edge_light, biome.edge_shadow)
	_floor.texture = repeatable_floor if repeatable_floor != null else biome.floor_texture
	var painted: bool = _floor_material.get_shader_parameter(&"use_ground_painting") == true
	if repeatable_floor == null and painted:
		_floor_material.set_shader_parameter(&"biome_edge_texture", biome.surround_texture)
	elif repeatable_floor == null:
		_floor_material.set_shader_parameter(&"ground_painting", biome.surround_texture)
		var rim: Texture2D = biome.rim_texture
		if rim == null and not biome.resource_path.is_empty():
			# Some exported resource conversions omit the rim property. Resolve its packed sibling.
			var rim_path: String = biome.resource_path.get_basename() + "-terrain-rim.png"
			if ResourceLoader.exists(rim_path):
				rim = load(rim_path) as Texture2D
		_floor_material.set_shader_parameter(&"biome_edge_texture", rim)
		_floor_material.set_shader_parameter(&"has_biome_rim", rim != null)
	_floor_material.set_shader_parameter(&"has_biome_surround", true)
	_floor_material.set_shader_parameter(&"floor_light", biome.floor_light)
	_floor_material.set_shader_parameter(&"edge_shadow", biome.edge_shadow)
	_floor_material.set_shader_parameter(&"edge_light", biome.edge_light)
	if session.door_cell != Session.NO_FRUIT:
		var arrow := biome.exit_arrow if biome.exit_arrow != null else DEFAULT_EXIT_ARROW
		_floor_material.set_shader_parameter(&"exit_arrow_mask", arrow)


func _style_biome_portals() -> void:
	if session.has_floor_vortices:
		var glacier: bool = biome.glacier_floor_portals and get_meta(&"expanded_court", false)
		_style_glacier_portals(glacier)
		var surface := vortex_surface_override if vortex_surface_override != null else biome.vortex_surface
		if glacier:
			surface = null
		_vortex_visuals.painted_surface = surface != null
		_portals.use_art(biome.vortex_art)
		_portals.use_rim(biome.vortex_rim if surface == null and not glacier else null)
		var black_hole := surface != null and biome.vortex_black_hole
		var split_amber_warp := black_hole and biome.vortex_amber_seals
		_portals.use_surface(surface, _floor_material, black_hole, split_amber_warp)
		if glacier:
			_portals.blue.hide()
			_portals.amber.hide()
		var crown_lensing := black_hole and biome.vortex_crown_lensing
		_floor_material.set_shader_parameter(&"vortex_crown_lensing", crown_lensing)
		_floor_material.set_shader_parameter(&"vortex_ground_shade", biome.vortex_ground_shade if black_hole else 0.0)
		_vortex_material.set_shader_parameter(&"vortex_crown_lensing", crown_lensing)
		_floor_warp_material.set_shader_parameter(&"vortex_crown_lensing", crown_lensing)
		_floor_material.set_shader_parameter(&"vortex_surface_curls",
			not black_hole and (vortex_surface_override != null or biome.vortex_surface_curls))
		var reach := BLACK_HOLE_WARP_REACH if black_hole else WARP_REACH
		if black_hole and vortex_surface_override != null:
			# Keep the wider idle lens within the campaign's narrow shelves.
			reach = CAMPAIGN_BLACK_HOLE_WARP_REACH
		_vortex_material.set_shader_parameter(&"vortex_reach", reach)
		_floor_warp_material.set_shader_parameter(&"vortex_reach", reach)
		_vortex_warp_reach = reach
		_split_amber_warp = split_amber_warp
		if _last_board_layout.has_area():
			_layout_vortex_warp(_floor.size)


func _style_glacier_portals(active: bool) -> void:
	_vortex_visuals.raised = active
	if active and _glacier_portals == null:
		_glacier_portals = GlacierPortals.new()
		_glacier_portals.name = "GlacierPortals"
		_portals.add_child(_glacier_portals)
		_glacier_portals.place(_portals.blue.position, _portals.amber.position)
		_glacier_portals.update_apertures(_floor_apertures)
	elif not active and _glacier_portals != null:
		_glacier_portals.hide()
		_glacier_portals.queue_free()
		_glacier_portals = null
	snake.set_vortex_shadow_enabled(not active)
	var forage_shadow := _forage_shadow.material as ShaderMaterial
	if forage_shadow != null:
		forage_shadow.set_shader_parameter(&"vortex_shadow_cell_size", 0.0 if active else Session.CELL_SIZE)


func _refresh_exit_masks() -> void:
	# The monument keeps its own silhouette while the shutter changes.
	var frame := _court_exit.get_node("Door/Monument") as Sprite2D
	var key := _court_exit.get_node("Key") as Sprite2D
	var portal_frames: Array[Sprite2D] = []
	if _glacier_portals != null:
		portal_frames = _glacier_portals.frames
	snake.set_fixed_prop_masks(key.texture, frame.texture, _depth_scenery, portal_frames)
	var keyhole := _court_exit.get_node("Door/Keyhole") as Marker2D
	snake.set_keyhole(_board.get_global_transform().affine_inverse() * keyhole.get_global_transform())
	_set_prop_cover("door_frame", frame, session.door_ground().y)


func _style_biome_exit(door: Node2D) -> void:
	var frame := door.get_node("Monument") as Sprite2D
	frame.texture = biome.exit_frame
	frame.offset = biome.exit_frame_offset
	(door.get_node("Keyhole") as Marker2D).position = biome.exit_keyhole_offset
	(door.get_node("Glow/LockWarning") as Sprite2D).position = biome.exit_keyhole_offset
	var crest := door.get_node("Glow/Crown") as Sprite2D
	crest.offset = biome.exit_frame_offset
	_door_glow.use_biome_crest(biome.exit_glow, biome.exit_key_warning, biome.exit_open_effect_strength)
	_door_dust.modulate.a = biome.exit_open_effect_strength
	var keyless := session.key_cell == Session.NO_FRUIT
	_door_opening.texture = biome.keyless_shutter if keyless else biome.keyed_shutter
	var locked_sprite := door.get_node("Locked") as Sprite2D
	var open_sprite := door.get_node("Open") as Sprite2D
	locked_sprite.texture = biome.keyless_door if keyless else biome.locked_door
	open_sprite.texture = biome.open_door


func _refresh_court_exit(delta := 0.0) -> void:
	if _court_exit != null:
		var key: Sprite2D = _court_exit.get_node("Key")
		var locked: Sprite2D = _court_exit.get_node("Door/Locked")
		var open: Sprite2D = _court_exit.get_node("Door/Open")
		var opening := session.is_door_opening()
		var use_biome_shutter := _painted_exit == null
		_door_opening.visible = use_biome_shutter and opening
		key.visible = session.has_ground_key()
		locked.visible = use_biome_shutter and not (session.door_open or opening)
		open.visible = use_biome_shutter and session.door_open
		_set_prop_cover("key", key, Session.cell_center(session.key_cell).y)
		# Use the registered cover even while the shutter is lifting.
		var closed_cover := KEYLESS_CLOSED if session.intro_level == Session.IntroLevel.FORAGE else LOCKED_DOOR_COVER
		if not session.pressure_plates.is_empty():
			closed_cover = locked.texture
		var cover := OPEN_DOOR_COVER if session.door_open else closed_cover
		var door := _door_opening if opening else (open if session.door_open else locked)
		_set_prop_cover("door", door, session.door_ground().y, cover)
		_animate_court_exit(delta)


func _animate_court_exit(delta: float) -> void:
	var insertion := session.door_use_progress()
	_inserted_key.visible = insertion >= Session.DOOR_HOP_CONTACT and insertion < 0.99
	if _inserted_key.visible:
		var feed := smoothstep(0.82, 0.99, insertion)
		var frames := _inserted_key.vframes
		_inserted_key.frame = mini(floori(feed * frames), frames - 1)
	var lift := session.door_opening_progress()
	_door_dust.sample_lift(lift)
	_door_glow.sample(lift, session.door_exit_progress(), RunPose.locked_door_approach(session),
		session.has_key or session.is_door_opening(), _mist_time, delta)
	if _door_opening.visible:
		var frame_count := _door_opening.hframes * _door_opening.vframes
		# The keyless door starts with the first opening cel.
		var first := 4 if session.key_cell == Session.NO_FRUIT else 0
		_door_opening.frame = mini(first + floori(lift * (frame_count - first)), frame_count - 1)


func _refresh_exit_cues(delta: float) -> void:
	if session.door_cell == Session.NO_FRUIT:
		return
	var key_releases_exit := session.key_cell != Session.NO_FRUIT \
		and (session.has_key or session.is_door_opening())
	var exit_ready := (session.door_open or key_releases_exit) \
		and session.phase in [Session.Phase.RUNNING, Session.Phase.PAUSED, Session.Phase.EXITING]
	if not exit_ready:
		_exit_light_elapsed = -1.0
	elif _exit_light_elapsed < 0.0:
		_exit_light_elapsed = 0.0
	elif session.phase != Session.Phase.PAUSED:
		_exit_light_elapsed = minf(_exit_light_elapsed + delta, EXIT_LIGHT_FADE_SECONDS)
	var light_strength := smoothstep(0.0, EXIT_LIGHT_FADE_SECONDS, _exit_light_elapsed)
	_floor_material.set_shader_parameter(&"exit_light_strength", light_strength)
	if _exit_sill_material != null:
		_exit_sill_material.set_shader_parameter(&"exit_light_strength", light_strength)
	var show_arrow := exit_ready and exit_floor_arrow
	_floor_material.set_shader_parameter(&"show_exit_arrow", show_arrow)
	if not show_arrow:
		_exit_arrow_time = 0.0
		return
	var progress := _exit_arrow_time / EXIT_ARROW_PERIOD
	var approach := Session.cell_center(session.door_cell + Vector2i.DOWN)
	var travel := 0.5 - 0.5 * cos(TAU * progress)
	var offset := roundf(lerpf(8.0, -4.0, travel) * 0.5) * 2.0
	_floor_material.set_shader_parameter(&"exit_arrow_center", approach + Vector2.DOWN * offset)
	if session.phase != Session.Phase.PAUSED:
		_exit_arrow_time = fposmod(_exit_arrow_time + delta, EXIT_ARROW_PERIOD)


func _refresh_painted_exit() -> void:
	if _painted_exit != null:
		_painted_exit.frame = roundi(session.door_opening_progress() * (_painted_exit.hframes - 1))


func _set_prop_cover(prop: String, sprite: Sprite2D, ground_y: float, cover: Texture2D = null) -> void:
	var bounds := Rect2()
	var sampling := Transform2D.IDENTITY
	if sprite.visible:
		var relative := _board.get_global_transform().affine_inverse() * sprite.get_global_transform()
		var rect := sprite.get_rect()
		bounds = relative * rect
		var uv := Transform2D(Vector2.RIGHT / rect.size.x, Vector2.DOWN / rect.size.y,
			-rect.position / rect.size)
		sampling = uv * relative.affine_inverse()
	snake.set_prop_cover(prop, sprite, bounds, ground_y, cover, sampling)
	if prop == "forage" and _upright_art != null:
		var behind: bool = sprite.visible and ground_y < _upright_art.blue.position.y
		var arch_index := _upright_art.get_index()
		var forage_index := sprite.get_parent().get_index()
		var flecks_index := _forage_flecks.get_index()
		if behind and arch_index < flecks_index:
			_board.move_child(_upright_art, flecks_index)
		elif not behind and arch_index > forage_index:
			_board.move_child(_upright_art, forage_index)
		_upright_art.set_forage_cover(sprite, Rect2() if behind else bounds, sampling)


func _advance_exit_aperture(delta: float) -> void:
	if not session.has_portals or (not upright_portals
			and (session.bidirectional_vortices or _vortex_visuals.painted_surface)):
		return
	var target := 1.0
	if not session.crossing_pending(upright_portals):
		var exit_cell := session.amber_pool if upright_portals else session.amber_vortex
		var center := Session.cell_center(exit_cell)
		var tail := session.tail_station()
		var head := session.head_station()
		var samples := maxi(1, ceili((head - tail) / (Session.CELL_SIZE * 0.25)))
		# Keep the exit closed until the entire trailing body has passed.
		for index in range(samples + 1):
			var station := lerpf(tail, head, float(index) / samples)
			if session.point_at(station).distance_to(center) <= PORTAL_EXIT_NEAR_DISTANCE:
				target = 0.0
				break
	_set_exit_aperture(move_toward(_exit_aperture, target, delta / PORTAL_EXIT_APERTURE_SECONDS))


func _advance_floor_apertures(delta: float) -> void:
	if not _vortex_visuals.painted_surface and not _vortex_visuals.raised:
		return
	var amber_seals := vortex_surface_override == null and biome != null and biome.vortex_amber_seals
	_set_floor_apertures(VortexDeformation.sample_apertures(session, _floor_apertures, delta, amber_seals))


func _set_floor_apertures(apertures: Vector2) -> void:
	if _floor_apertures == apertures and _vortex_visuals.entry_aperture == apertures.x \
			and _vortex_visuals.exit_aperture == apertures.y:
		return
	_floor_apertures = apertures
	_vortex_visuals.entry_aperture = apertures.x
	_vortex_visuals.exit_aperture = apertures.y
	_portals.set_entry_aperture(apertures.x)
	_portals.set_exit_aperture(apertures.y)
	if _glacier_portals != null:
		_glacier_portals.update_apertures(apertures)
	_refresh_floor_warp_visibility()
	snake.set_vortex_shadow_aperture(apertures.y, apertures.x)
	_forage_shadow.material.set_shader_parameter(&"vortex_shadow_entry_aperture", apertures.x)
	_forage_shadow.material.set_shader_parameter(&"vortex_shadow_exit_aperture", apertures.y)


func _set_exit_aperture(aperture: float) -> void:
	if _exit_aperture == aperture:
		return
	_exit_aperture = aperture
	if _upright_art == null:
		_vortex_visuals.exit_aperture = aperture
		_portals.set_exit_aperture(aperture)
		snake.set_vortex_shadow_aperture(aperture)
		_forage_shadow.material.set_shader_parameter(&"vortex_shadow_exit_aperture", aperture)
		return
	_upright_art.set_amber_aperture(aperture)
	_floor_material.set_shader_parameter(&"refraction_exit_aperture", aperture)
	snake.update_upright_exit_cover(_upright_art.amber, _upright_art.amber_has_depth(),
		_upright_art.amber_next, _upright_art.amber_blend)


func _on_viewport_size_changed() -> void:
	if is_inside_tree():
		_layout_view()


func _layout_view() -> void:
	var view_size := get_viewport_rect().size
	var gutter := (view_size - _board.size) * 0.5
	_floor.size = view_size
	_position_board()
	var mask_bounds := Rect2(Vector2.ZERO, view_size) if vortex_level else _board.get_rect()
	_loss_fade.layout(view_size, mask_bounds, _board.position)
	_victory_shade.size = view_size

	$Title.position = Vector2(HUD_MARGIN, HUD_MARGIN)
	$Version.position = $Title.position + Vector2(0.0, $Title.size.y)
	_levels.position = Vector2((view_size.x - _levels.size.x) * 0.5, HUD_MARGIN * 0.5).round()
	_score.position = Vector2(view_size.x - HUD_MARGIN - _score.size.x, HUD_MARGIN + 1.0)
	_fps.position = Vector2(view_size.x - HUD_MARGIN - _fps.size.x, _score.position.y + _score.size.y + 2.0)
	var portrait := view_size.y > view_size.x
	var minimap_max := Vector2(332.0, 144.0) if portrait else Vector2(204.0, 92.0)
	minimap_max.x = minf(view_size.x * (0.32 if portrait else 0.24), minimap_max.x)
	_minimap.fit(minimap_max)
	var fps_height := _fps.get_theme_font(&"font").get_height(_fps.get_theme_font_size(&"font_size"))
	_minimap.position = Vector2(view_size.x - HUD_MARGIN - _minimap.size.x, _fps.position.y + fps_height + 7.0)
	_status.position = Vector2(HUD_MARGIN, view_size.y - HUD_MARGIN - _status.get_minimum_size().y)
	_objective.position = _status.position + Vector2(23.0, -27.0)
	if not session.pressure_plates.is_empty():
		_objective.position = $Version.position + Vector2(0.0, $Version.size.y + 8.0)
	_layout_result()

	_layout_joystick(view_size, gutter)
	_joystick.release()
	_refresh_status()


func _position_board() -> void:
	var view_size := _floor.size
	var centered := (view_size - _board.size) * 0.5
	var offset := centered
	if vortex_level:
		# Keep the corridor vertically centered whenever its full height fits.
		var travel := (Vector2(CAMERA_EDGE_PADDING, 0.0) - centered).max(Vector2.ZERO)
		offset = (view_size * 0.5 - RunPose.camera_focus(session)).clamp(centered - travel, centered + travel)
	var board_layout := Rect2(offset.floor(), view_size)
	if _last_board_layout == board_layout:
		return
	_last_board_layout = board_layout
	_board.position = board_layout.position
	_minimap.set_camera_rect(Rect2(-_board.position, view_size))
	if session.has_floor_vortices:
		_layout_vortex_warp(view_size)
	var uv_origin := _board.position / view_size
	var uv_size := _board.size / view_size
	_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))


func _layout_vortex_warp(view_size: Vector2) -> void:
	if _glacier_portals != null:
		_vortex_warp.hide()
		_vortex_copy.hide()
		_floor_warp_layer.hide()
		return
	var view := Rect2(Vector2.ZERO, view_size)
	var draw_rect := Rect2()
	var copy_rect := Rect2()
	var draw_radius := ceilf(_vortex_warp_reach * Session.CELL_SIZE)
	if _split_amber_warp:
		var amber_center := _board.position + Session.cell_center(session.amber_vortex)
		var amber_bounds := Rect2(amber_center, Vector2.ZERO).grow(draw_radius)
		var amber_draw := amber_bounds.intersection(view)
		_floor_warp.position = amber_draw.position
		_floor_warp.size = amber_draw.size
		_floor_warp_copy.rect = amber_bounds.grow(WARP_COPY_PADDING).intersection(view)
		_floor_warp_material.set_shader_parameter(&"board_origin", _board.position)
		_floor_warp_material.set_shader_parameter(&"warp_rect",
			Vector4(amber_draw.position.x, amber_draw.position.y, amber_draw.size.x, amber_draw.size.y))
	_refresh_floor_warp_visibility()
	for vortex: Vector2i in [session.blue_vortex, session.amber_vortex]:
		var center := _board.position + Session.cell_center(vortex)
		var bounds := Rect2(center, Vector2.ZERO).grow(draw_radius)
		var visible_bounds := bounds.intersection(view)
		if not visible_bounds.has_area():
			continue
		var sample_bounds := bounds.grow(WARP_COPY_PADDING).intersection(view)
		draw_rect = draw_rect.merge(visible_bounds) if draw_rect.has_area() else visible_bounds
		copy_rect = copy_rect.merge(sample_bounds) if copy_rect.has_area() else sample_bounds
	_vortex_copy.visible = draw_rect.has_area()
	_vortex_warp.visible = _vortex_copy.visible
	_vortex_material.set_shader_parameter(&"board_origin", _board.position)
	if not _vortex_warp.visible:
		return
	_vortex_copy.rect = copy_rect
	_vortex_warp.position = draw_rect.position
	_vortex_warp.size = draw_rect.size
	_vortex_material.set_shader_parameter(&"warp_rect",
		Vector4(draw_rect.position.x, draw_rect.position.y, draw_rect.size.x, draw_rect.size.y))


func _refresh_floor_warp_visibility() -> void:
	_floor_warp_layer.visible = (_world_art_enabled and _split_amber_warp and _floor_apertures.y < 1.0
		and _floor_warp.get_rect().has_area())


func set_world_art_enabled(enabled: bool) -> void:
	if _world_art_enabled == enabled:
		return
	_world_art_enabled = enabled
	if enabled:
		_sync_world_art()
	else:
		_snake_pose_pending = false
		_loss_fade.hide()
	_floor.visible = enabled
	_board.visible = enabled
	$VortexWarp.visible = enabled and session.has_floor_vortices
	_refresh_floor_warp_visibility()


func _sync_world_art() -> void:
	_pickup_effects.reset()
	_forage_reactions.reset()
	_motion_effects.reset()
	snake.reset_face()
	if session.uses_placed_food():
		_layout_placed_food()
	_refresh_pressure_plates()
	_refresh_painted_exit()
	_refresh_court_exit()
	_refresh_exit_cues(0.0)
	_refresh_forage()
	if _map_ambience != null:
		_map_ambience.advance(0.0, session.point_at(session.head_station()))
	if _upright_art != null:
		_upright_art.animate(PortalPose.contacts(session, true), PortalPose.upright_crossing_pulse(session),
			PortalPose.upright_reflection_progress(session))
	if _glacier_portals != null:
		_glacier_portals.animate(0.0, PortalPose.contacts(session), PortalPose.approach_field(session),
			session.portal_outflow_is_blue())
	elif session.has_floor_vortices:
		_portals.animate(0.0, PortalPose.contacts(session), PortalPose.approach_field(session),
			session.portal_outflow_is_blue())
	_update_snake_pose()
	if session.phase == Session.Phase.LOST:
		_loss_fade.begin(snake.loss_focus_path(), _board.position)


func _refresh_objective() -> void:
	var pressure_puzzle := not session.pressure_plates.is_empty()
	_objective.visible = (vortex_level or pressure_puzzle) \
		and session.phase in [Session.Phase.READY, Session.Phase.RUNNING, Session.Phase.PAUSED]
	if not _objective.visible:
		return
	if pressure_puzzle:
		if session.door_open or session.is_door_opening():
			_objective.text = "Enter the exit"
		elif session.score >= session.map_forage_count():
			_objective.text = "Hold all three plates at once"
		else:
			_objective.text = "Eat to grow, then hold all three plates"
		return
	var head := session.point_at(session.head_station())
	var target := session.blue_pool
	var instruction := "Enter the blue vortex"
	if head.x >= Session.CHASM_END * Session.CELL_SIZE:
		if session.has_key or session.door_open or session.is_door_opening():
			target = session.door_cell
			instruction = "Bring the key to the door" if session.has_key else "Enter the exit"
		else:
			target = session.key_cell
			instruction = "Find the key"
	var direction := Session.cell_center(target) - head
	_objective_angle = snappedf(direction.angle(), TAU / 8.0)
	_objective.text = instruction
	_objective.queue_redraw()


func _draw_objective_arrow() -> void:
	if not vortex_level:
		return
	var center := Vector2(-13.0, _objective.size.y * 0.5)
	var arrow := PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(1, -5),
		Vector2(7, 0), Vector2(1, 5)])
	for index in arrow.size():
		arrow[index] = center + arrow[index].rotated(_objective_angle)
	_objective.draw_polyline(arrow, _objective.get_theme_color(&"font_outline_color"), 5.0, true)
	_objective.draw_polyline(arrow, _objective.get_theme_color(&"font_color"), 2.0, true)


func _layout_result() -> void:
	_run_result.position = (get_viewport_rect().get_center() - _run_result.size * 0.5).round()


func _layout_joystick(view_size: Vector2, gutter: Vector2) -> void:
	var caption_space := JOYSTICK_CAPTION_GAP + _joystick_caption.get_minimum_size().y
	var radius_on_right := minf(gutter.x * 0.5, view_size.y * 0.5 - caption_space) - JOYSTICK_GAP
	var radius_below := (gutter.y - caption_space) * 0.5 - JOYSTICK_GAP
	var available_radius := maxf(radius_on_right, radius_below)
	if radius_on_right > radius_below:
		_joystick_hint.position = Vector2(view_size.x - gutter.x * 0.5, view_size.y * 0.5).round()
	else:
		_joystick_hint.position = Vector2(view_size.x * 0.5, view_size.y - (gutter.y + caption_space) * 0.5).round()
	_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS
	var stick_scale := clampf(available_radius / TouchJoystick.HINT_RADIUS, 1.0, JOYSTICK_MAX_SCALE)
	_joystick.scale = Vector2.ONE * stick_scale
	_joystick_caption.position.y = ceilf(TouchJoystick.HINT_RADIUS * stick_scale) + JOYSTICK_CAPTION_GAP
	_joystick_hint.queue_redraw()


func _draw_joystick_hint() -> void:
	var stick_scale := _joystick.scale.x
	var radius := TouchJoystick.BASE_RADIUS * stick_scale
	var grip_radius := TouchJoystick.GRIP_RADIUS * stick_scale
	_joystick_hint.draw_circle(Vector2.ZERO, TouchJoystick.HINT_RADIUS * stick_scale,
		Color(0.09, 0.06, 0.05, 0.43), true, -1.0, true)
	_joystick_hint.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64,
		Color(0.88, 0.71, 0.43, 0.55), 2.0 * stick_scale, true)
	_joystick_hint.draw_circle(_joystick_hint_offset * stick_scale, grip_radius,
		Color(0.88, 0.71, 0.43, 0.36), true, -1.0, true)


func _refresh_joystick_hint() -> void:
	var can_steer := session.phase in [Session.Phase.READY, Session.Phase.RUNNING]
	_joystick_hint.visible = _has_hint_space and can_steer and not _joystick.visible
	_joystick_caption.visible = session.phase == Session.Phase.READY
	if _joystick_hint.visible:
		var direction := Vector2i.ZERO
		if not _held_steering_keys.is_empty():
			direction = _held_steering_keys.values().back()
		_animate_joystick_hint(Vector2(direction) * JOYSTICK_HINT_TRAVEL)
	elif _joystick_hint_tween:
		_reset_joystick_hint()


func _animate_joystick_hint(target: Vector2) -> void:
	if target == _joystick_hint_target:
		return
	var previous_target := _joystick_hint_target
	_joystick_hint_target = target
	var finish_tap := target.is_zero_approx() and _joystick_hint_tween and _joystick_hint_tween.is_running()
	if _joystick_hint_tween:
		_joystick_hint_tween.kill()
	_joystick_hint_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var start := _joystick_hint_offset
	if finish_tap:
		# Finish the outward motion so a quick tap still registers visually.
		_joystick_hint_tween.tween_method(_set_joystick_hint_offset, start, previous_target,
			JOYSTICK_HINT_PRESS_SECONDS)
		start = previous_target
	var duration := JOYSTICK_HINT_RETURN_SECONDS if target.is_zero_approx() else JOYSTICK_HINT_PRESS_SECONDS
	_joystick_hint_tween.tween_method(_set_joystick_hint_offset, start, target, duration)


func _set_joystick_hint_offset(offset: Vector2) -> void:
	_joystick_hint_offset = offset
	_joystick_hint.queue_redraw()


func _reset_joystick_hint() -> void:
	if _joystick_hint_tween:
		_joystick_hint_tween.kill()
		_joystick_hint_tween = null
	_joystick_hint_target = Vector2.ZERO
	_set_joystick_hint_offset(Vector2.ZERO)


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_held_steering_keys.clear()
		_reset_joystick_hint()
		if _frame_budget != null:
			_frame_budget.reset()
	elif what == NOTIFICATION_TRANSLATION_CHANGED and _run_result.visible:
		_refresh_status()


func _process(_delta: float) -> void:
	if _snake_pose_pending:
		_update_snake_pose()
	var fps := roundi(Engine.get_frames_per_second())
	if fps != _displayed_fps:
		_displayed_fps = fps
		_fps.text = tr("%d FPS") % fps


func _sample_frame_budget() -> void:
	if not get_window().has_focus():
		_frame_budget.reset()
		return
	var moving := session.phase == Session.Phase.RUNNING or session.phase == Session.Phase.EXITING
	var result := _frame_budget.sample(Time.get_ticks_usec(), moving)
	if result.is_empty():
		return
	result["scene"] = scene_file_path.get_file().get_basename()
	result["viewport"] = str(Vector2i(get_viewport_rect().size))
	result["mobile_web"] = _mobile_web
	result["low_power"] = _low_power
	var report := JSON.stringify(result)
	print("Foxtrot frame budget: ", report)
	if OS.has_feature("web"):
		JavaScriptBridge.get_interface("window").foxtrotFrameBudget = report


func _physics_process(delta: float) -> void:
	step(delta, true)


func _update_snake_pose(defer_pose := false) -> void:
	if not _world_art_enabled:
		_snake_pose_pending = false
		_minimap.queue_redraw()
		return
	_snake_pose_pending = defer_pose
	if not defer_pose:
		snake.render_pose()
		_minimap.queue_redraw()


func step(delta: float, defer_pose := false) -> void:
	var last_phase := session.phase
	var playing := last_phase == Session.Phase.READY or last_phase == Session.Phase.RUNNING
	if _world_art_enabled and ((playing and (not _low_power or vortex_level)) \
			or (vortex_level and last_phase == Session.Phase.EXITING)):
		_mist_time += delta
		_floor_material.set_shader_parameter(&"mist_time", _mist_time)
		if _forest_scenery != null and not _low_power:
			(_forest_scenery.material as ShaderMaterial).set_shader_parameter(&"wind_time", _mist_time)
	if _world_art_enabled and last_phase != Session.Phase.PAUSED:
		_pickup_effects.advance(delta)
		_forage_reactions.advance(delta)
		_motion_effects.advance(delta)
	if _world_art_enabled and last_phase == Session.Phase.LOST:
		_loss_fade.advance(delta)
		if _court_exit != null:
			_animate_court_exit(delta)
	if last_phase == Session.Phase.EXITING:
		session.advance(delta)
		_advance_floor_apertures(delta)
		if _world_art_enabled:
			_refresh_exit_cues(delta)
			_refresh_pressure_plates()
		if _world_art_enabled and _map_ambience != null:
			_map_ambience.advance(delta, session.point_at(session.head_station()))
		if _world_art_enabled and _court_exit != null:
			_animate_court_exit(delta)
		_update_snake_pose(defer_pose)
		if session.phase == Session.Phase.WON:
			_refresh_status()
		return
	if last_phase == Session.Phase.WON:
		_victory_shade.modulate.a = move_toward(_victory_shade.modulate.a, 1.0, delta / LossFade.FADE_SECONDS)
		if _world_art_enabled and snake.is_eating():
			snake.advance_face(delta)
			_update_snake_pose(defer_pose)
	if not playing:
		# Finish an interrupted transition. Pausing a floor crossing holds its currents.
		var finish_transition := upright_portals or last_phase != Session.Phase.PAUSED
		if finish_transition and _exit_aperture > 0.0 and _exit_aperture < 1.0:
			_advance_exit_aperture(delta)
		if last_phase != Session.Phase.PAUSED and _floor_apertures != Vector2.ZERO:
			_advance_floor_apertures(delta)
		return
	if _world_art_enabled and not _low_power and _ambience.visible:
		_ambience.advance(delta)
	if _world_art_enabled:
		snake.advance_face(delta)

	var had_key := session.has_key
	var was_door_open := session.door_open
	var was_door_opening := session.is_door_opening()
	var last_score := session.score
	var last_fruit := session.fruit
	var last_head := session.cells[0]
	var last_forage_index := session.forage_index()
	var last_forage_type := session.forage_type
	var last_frame := _forage_frame()
	var had_entrance := _forage_time < ENTRANCE_SECONDS
	_forage_time += delta
	if last_phase == Session.Phase.RUNNING:
		var previous_tail := session.tail_station()
		session.advance(delta)
		if _world_art_enabled:
			_refresh_exit_cues(delta)
			_refresh_pressure_plates()
			_refresh_painted_exit()
		if _world_art_enabled and not had_key and session.has_key:
			snake.lift_key()
		if _world_art_enabled and (had_key != session.has_key or was_door_open != session.door_open \
				or was_door_opening != session.is_door_opening()):
			_refresh_court_exit(delta)
		elif _world_art_enabled and _court_exit != null:
			_animate_court_exit(delta)
		if vortex_level:
			_position_board()
			_refresh_objective()
		_advance_exit_aperture(delta)
		_advance_floor_apertures(delta)
		if _world_art_enabled:
			_motion_effects.track_tail(previous_tail)
		if _world_art_enabled and session.phase in [Session.Phase.LOST, Session.Phase.EXITING]:
			snake.reset_face()
		if session.phase != Session.Phase.RUNNING:
			_joystick.release()
		# A loss needs the final pose immediately to build its focus mask.
		_update_snake_pose(defer_pose and session.phase != Session.Phase.LOST)
		if _world_art_enabled and session.phase == Session.Phase.LOST:
			_loss_fade.begin(snake.loss_focus_path(), _board.position)
			_motion_effects.impact(session.collision_point(), session.collision_direction(),
				session.collision != Session.Collision.TAIL)
	if _world_art_enabled and _map_ambience != null:
		_map_ambience.advance(delta, session.point_at(session.head_station()))
	if _world_art_enabled and _upright_art != null:
		_upright_art.animate(PortalPose.contacts(session, true), PortalPose.upright_crossing_pulse(session),
			PortalPose.upright_reflection_progress(session))
	if _world_art_enabled and _glacier_portals != null:
		_glacier_portals.animate(delta, PortalPose.contacts(session), PortalPose.approach_field(session),
			session.portal_outflow_is_blue())
	elif _world_art_enabled and session.has_floor_vortices:
		_portals.animate(delta, PortalPose.contacts(session), PortalPose.approach_field(session),
			session.portal_outflow_is_blue())
	var forage_changed := last_forage_index != session.forage_index() or last_fruit != session.fruit \
		or last_forage_type != session.forage_type
	if forage_changed:
		_forage_time = 0.0
	if last_score != session.score or last_phase != session.phase or had_key != session.has_key \
			or was_door_open != session.door_open or was_door_opening != session.is_door_opening() \
			or (session.intro_level == Session.IntroLevel.PORTAL
				and last_head.x < session.chasm.x and session.cells[0].x >= session.chasm.y):
		_refresh_status()
	if _world_art_enabled and (had_entrance or last_frame != _forage_frame() or forage_changed):
		_refresh_forage()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if not event.pressed:
		if _held_steering_keys.erase(event.physical_keycode):
			_refresh_joystick_hint()
			get_viewport().set_input_as_handled()
		return
	if event.physical_keycode == KEY_ESCAPE:
		if get_viewport() != get_window():
			debug_return_requested.emit()
		elif _levels.visible:
			_open_levels()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	match event.physical_keycode:
		KEY_R:
			_joystick.release()
			_restart()
		KEY_SPACE:
			session.toggle_pause()
			_joystick.release()
			_refresh_status()
		KEY_F1:
			get_viewport().set_input_as_handled()
			if get_viewport() == get_window():
				SceneFlow.return_to_debug(get_tree())
			else:
				debug_return_requested.emit()
			return
		_:
			for direction_name in Steering.STEERING_ACTIONS:
				if event.is_action_pressed(Steering.STEERING_ACTIONS[direction_name]):
					var direction: Vector2i = CONTROLS[direction_name]
					_held_steering_keys[event.physical_keycode] = direction
					_steer(direction)
					get_viewport().set_input_as_handled()
					return
			return
	get_viewport().set_input_as_handled()


func _open_levels() -> void:
	get_tree().change_scene_to_file.call_deferred(SceneFlow.LEVEL_SELECT)


func _open_next_level() -> void:
	if next_level_requested.get_connections().is_empty():
		SceneFlow.open_level(get_tree(), _next_level_index)
	else:
		next_level_requested.emit(_next_level_index)


func _on_pointer_started() -> void:
	if session.phase in [Session.Phase.LOST, Session.Phase.WON]:
		_restart()


func _restart() -> void:
	session.reset()
	_vortex_visuals.entry_aperture = 1.0
	_vortex_visuals.exit_aperture = 1.0
	_refresh_exit_cues(0.0)
	_refresh_pressure_plates()
	_refresh_painted_exit()
	if session.uses_placed_food():
		_layout_placed_food()
	if _map_ambience != null:
		_map_ambience.restart(session.point_at(session.head_station()))
	if vortex_level:
		_mist_time = 0.0
		_floor_material.set_shader_parameter(&"mist_time", _mist_time)
		_position_board()
	_set_exit_aperture(1.0)
	if _vortex_visuals.painted_surface or _vortex_visuals.raised:
		_set_floor_apertures(Vector2.ZERO)
	if _glacier_portals != null:
		_glacier_portals.reset_flow()
	if _upright_art != null:
		_upright_art.animate(Vector2.ZERO)
	if session.has_floor_vortices:
		_portals.reset_flow()
	if _door_glow != null:
		_door_glow.reset_approach()
	_refresh_court_exit()
	_reset_joystick_hint()
	_loss_fade.hide()
	_pickup_effects.reset()
	_forage_reactions.reset()
	_motion_effects.reset()
	snake.reset_face()
	_forage_time = 0.0
	_update_snake_pose()
	_refresh_forage()
	_refresh_status()


func _steer(direction: Vector2i) -> void:
	var previous_phase := session.phase
	if session.steer(direction) or session.phase != previous_phase:
		_update_snake_pose()
	_refresh_status()


func _on_forage_collected(cell: Vector2i, direction: Vector2i, item: int) -> void:
	if not _world_art_enabled:
		return
	snake.start_bite()
	_pickup_effects.play(_forage_draw_center(cell, item), Vector2(direction), item)


func _on_forage_disturbed(cell: Vector2i, direction: Vector2i, item: int) -> void:
	if not _world_art_enabled:
		return
	_forage_reactions.play(cell, _forage_draw_center(cell, item), direction, item)


func _setup_forage_clip() -> void:
	if not session.has_floor_vortices:
		return
	var blue := Session.cell_center(session.blue_vortex)
	var amber := Session.cell_center(session.amber_vortex)
	var centers := Vector4(blue.x, blue.y, amber.x, amber.y)
	var outline := _forage.get_parent() as CanvasGroup
	var ink := (outline.material as ShaderMaterial).duplicate() as ShaderMaterial
	outline.material = ink
	ink.set_shader_parameter("clip_forage_portals", true)
	ink.set_shader_parameter("forage_portal_centers", centers)
	ink.set_shader_parameter("forage_portal_half_cell", Session.CELL_SIZE * 0.5)
	for sprite: Sprite2D in [_forage, _forage_shadow, _forage_flecks]:
		var material := ShaderMaterial.new()
		material.shader = preload("res://game/sluice/play/sluice_forage_clip.gdshader")
		material.set_shader_parameter("forage_portal_centers", centers)
		material.set_shader_parameter("forage_portal_half_cell", Session.CELL_SIZE * 0.5)
		sprite.material = material
	_forage_shadow.material.set_shader_parameter(&"vortex_shadow_cell_size",
		0.0 if _glacier_portals != null else Session.CELL_SIZE)


func _stretch_prop(at: Vector2) -> Transform2D:
	var stretch := VortexDeformation.stretch(session, _vortex_visuals, at)
	stretch.origin = at
	return stretch


func _refresh_forage() -> void:
	if session.uses_placed_food():
		_refresh_placed_food()
		return
	_forage.visible = session.allows_forage(session.fruit)
	_forage_shadow.visible = _forage.visible
	_forage_flecks.visible = _forage.visible and _forage_time < ENTRANCE_SECONDS
	var cell_center := Session.cell_center(session.fruit)
	var center := _forage_draw_center(session.fruit, session.forage_type).round()
	_sort_door_and_forage(_forage.visible and center.y < session.door_ground().y)
	if _depth_scenery != null:
		_sort_scenery_and_forage(center.y)
	if not _forage.visible:
		_set_prop_cover("forage", _forage, 0.0)
		return
	_forage.transform = _stretch_prop(cell_center.round())
	_forage.position = center
	if _forage_flecks.visible:
		var item := session.forage_type
		var frame := mini(floori(_forage_time * ENTRANCE_FRAMES / ENTRANCE_SECONDS), ENTRANCE_FRAMES - 1)
		_forage.texture = FORAGE_ENTRANCES
		_forage_shadow.texture = ENTRANCE_SHADOWS
		_forage.region_rect = Rect2(Vector2i(frame, item) * FORAGE_CEL, FORAGE_CEL)
		_forage_flecks.transform = _forage.transform
		_forage_flecks.region_rect = Rect2(Vector2i(ENTRANCE_FRAMES + frame, item) * FORAGE_CEL, FORAGE_CEL)
	else:
		_forage.texture = FORAGE
		_forage_shadow.texture = FORAGE_SHADOWS
		_forage.region_rect = Rect2(_forage_frame() * FORAGE_CEL, FORAGE_CEL)
	_forage_shadow.transform = _forage.transform
	_forage_shadow.position = center + GroundShadow.DIRECTION * GroundShadow.PROP_DROP
	_forage_shadow.region_rect = _forage.region_rect
	if session.has_floor_vortices:
		for sprite: Sprite2D in [_forage, _forage_shadow, _forage_flecks]:
			var pose := sprite.transform
			var material := sprite.material as ShaderMaterial
			material.set_shader_parameter("sprite_origin", pose.origin)
			material.set_shader_parameter("sprite_basis", Vector4(pose.x.x, pose.x.y, pose.y.x, pose.y.y))
	_set_prop_cover("forage", _forage, _forage.position.y)


func _sort_scenery_and_forage(ground_y: float) -> void:
	# The lintel stays below Charlie's mesh, whose sections test depth separately.
	var scenery_index := _depth_scenery.get_index()
	var shadow_index := _forage_shadow.get_index()
	var flecks_index := _forage_flecks.get_index()
	var behind := ground_y < float(_depth_scenery.get_meta(&"ground_y"))
	var target := flecks_index + int(scenery_index > flecks_index) if behind \
		else shadow_index - int(scenery_index < shadow_index)
	if scenery_index != target:
		_board.move_child(_depth_scenery, target)


func _sort_door_and_forage(forage_behind_door: bool) -> void:
	if _court_exit == null:
		return
	var door_index := _court_exit.get_index()
	var forage_index := _forage.get_parent().get_index()
	var flecks_index := _forage_flecks.get_index()
	if forage_behind_door and door_index < flecks_index:
		_board.move_child(_court_exit, flecks_index)
	elif not forage_behind_door and door_index > forage_index:
		_board.move_child(_court_exit, forage_index)


func _setup_placed_food() -> void:
	_forage.hide()
	_forage_shadow.hide()
	_forage_flecks.hide()
	for item: int in session.placed_forage.values():
		var sprite := _forage.duplicate() as Sprite2D
		sprite.texture = FORAGE
		sprite.region_rect = Rect2(_food_cel(item) * FORAGE_CEL, FORAGE_CEL)
		_forage.add_sibling(sprite)
		_placed_food[item] = sprite
		var shadow := _forage_shadow.duplicate() as Sprite2D
		shadow.texture = FORAGE_SHADOWS
		shadow.region_rect = sprite.region_rect
		_forage_shadow.add_sibling(shadow)
		_placed_food_shadows[item] = shadow
	_layout_placed_food()
	_floor_material.set_shader_parameter(&"show_forage_stones", session.intro_level == Session.IntroLevel.FORAGE)


func _layout_placed_food() -> void:
	for cell: Vector2i in session.placed_forage:
		var item := session.placed_forage[cell]
		var center := _forage_draw_center(cell, item)
		_placed_food[item].position = center
		_placed_food_shadows[item].position = center + GroundShadow.DIRECTION * GroundShadow.PROP_DROP
	if session.intro_level == Session.IntroLevel.FORAGE:
		var stones := PackedVector3Array()
		for cell: Vector2i in session.forage_altars:
			var tile := Session.cell_center(cell) / Session.CELL_SIZE
			stones.append(Vector3(tile.x, tile.y, session.forage_altars[cell]))
		_floor_material.set_shader_parameter(&"forage_stones", stones)


func _forage_draw_center(cell: Vector2i, item: int) -> Vector2:
	var center := Session.cell_center(cell)
	if session.forage_altars.has(cell):
		center.y -= RunPose.FORAGE_ALTAR_RISE
	if item == Session.Forage.Item.MOREL:
		center.y -= MOREL_DRAW_LIFT
	return center


func _refresh_placed_food() -> void:
	var placements := PackedVector3Array()
	for item: int in _placed_food:
		_placed_food[item].hide()
		_placed_food_shadows[item].hide()
	for cell: Vector2i in session.placed_forage:
		var item := session.placed_forage[cell]
		var sprite := _placed_food[item]
		sprite.show()
		_placed_food_shadows[item].show()
		placements.append(Vector3(sprite.position.x, sprite.position.y, item))
	snake.set_placed_forage_cover(FORAGE, Vector2(FORAGE_CEL), placements)


static func _food_cel(item: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(item % 4, item / 4)


static func forage_idle_cel(item: int) -> Vector2i:
	if Session.Forage.is_insect(item):
		return Vector2i(INSECT_POSES[item - Session.INSECT_FIRST][0], 3 + item - Session.INSECT_FIRST)
	return _food_cel(item if item < Session.INSECT_FIRST else item + EXTRA_FOOD_IDLE_OFFSET)


func _forage_frame() -> Vector2i:
	var item := session.forage_type
	if not Session.Forage.is_insect(item):
		return forage_idle_cel(item)
	var poses: Array = INSECT_POSES[item - Session.INSECT_FIRST]
	var idle_time := maxf(0.0, _forage_time - ENTRANCE_SECONDS)
	var frame := floori(idle_time / INSECT_POSE_SECONDS) % (poses.size() + INSECT_REST_FRAMES)
	var pose: int = poses[frame] if frame < poses.size() else poses[0]
	return Vector2i(pose, 3 + item - Session.INSECT_FIRST)


func _refresh_pressure_plates() -> void:
	for index in _pressure_plate_sprites.size():
		_pressure_plate_sprites[index].frame = int(session.is_pressure_plate_pressed(session.pressure_plates[index]))


func _refresh_status() -> void:
	_score.text = tr("Score  %d") % session.score
	_refresh_joystick_hint()
	_refresh_objective()
	var won := session.phase == Session.Phase.WON
	if _victory_shade.visible != won:
		_victory_shade.modulate.a = 0.0
		_victory_shade.visible = won
	var finished := won or session.phase == Session.Phase.LOST
	_run_result.visible = finished
	_minimap.visible = not finished and session.phase != Session.Phase.EXITING
	_status.visible = not finished
	var show_next := won and _next_level_index >= 0
	if _next_level.visible != show_next:
		_next_level.visible = show_next
		if show_next:
			_next_level.grab_focus()
	match session.phase:
		Session.Phase.READY:
			_status.text = "Arrows / WASD to start" if _has_hint_space else "Drag or use Arrows / WASD to start"
		Session.Phase.RUNNING:
			_status.text = "Space Pause   ·   R Restart"
		Session.Phase.PAUSED:
			_status.text = "Paused   ·   Space Resume   ·   R Restart"
		Session.Phase.LOST:
			var reason := "Hit your tail"
			match session.collision:
				Session.Collision.WALL:
					reason = "Hit the wall"
				Session.Collision.LOCKED_EXIT:
					reason = "Eat three pieces of food to open the exit" if session.is_forage_objective() \
						else "Find the key to open the exit"
					if not session.pressure_plates.is_empty():
						reason = "Hold all three plates at once to open the exit"
				Session.Collision.EXIT_FRAME:
					reason = "Hit the door frame"
			_show_result("Game Over", GAME_OVER_TITLE, GAME_OVER_TITLE_FR, reason)
		Session.Phase.EXITING:
			_status.text = ""
		Session.Phase.WON:
			var goal := "Reached the exit" if session.door_cell != Session.NO_FRUIT else "Board filled"
			_show_result("You Win", YOU_WIN_TITLE, YOU_WIN_TITLE_FR, goal)
	if not vortex_level and session.door_cell != Session.NO_FRUIT \
			and session.pressure_plates.is_empty() \
			and session.phase in [Session.Phase.READY, Session.Phase.RUNNING]:
		var objective := "Collect the key and reach the exit"
		if session.door_open or session.is_door_opening():
			objective = "Enter the exit"
		elif session.has_key:
			objective = "Bring the key to the door"
		elif session.is_forage_objective():
			objective = tr("Food eaten %d/3") % session.score
		elif session.intro_level == Session.IntroLevel.PORTAL and session.cells[0].x < session.chasm.x:
			objective = "Take the portal to the key"
		_status.text = "%s   ·   %s" % [tr(_status.text), tr(objective)]


func _show_result(title: String, artwork: Texture2D, french_artwork: Texture2D, reason: String) -> void:
	var localized_title := tr(title)
	var french := TranslationServer.get_locale().get_slice("_", 0) == "fr"
	_result_art.texture = french_artwork if french else artwork
	_result_art.accessibility_name = localized_title
	_result_art.visible = french or localized_title == title
	_result_heading.text = title
	_result_heading.visible = not _result_art.visible
	_result_reason.text = reason
