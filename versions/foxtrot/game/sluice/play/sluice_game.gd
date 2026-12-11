extends "res://game/sluice/play/sluice_game_core.gd"
## The player keeps this board, session, and snake until they leave Game.


const Art := preload("res://game/sluice/presentation/sluice_art.gd")
const GroundShadow := preload("res://game/sluice/presentation/sluice_ground_shadow.gd")
const PortalPose := preload("res://game/sluice/presentation/sluice_portal_pose.gd")
const WorldArtUpdates := preload("res://game/sluice/presentation/sluice_world_art_updates.gd")
const Biome := preload("res://game/sluice/play/sluice_biome.gd")
const PlayableBoundary := preload("res://game/sluice/play/sluice_playable_boundary.gd")
const Snake := preload("res://game/sluice/play/session_snake.gd")
const PickupEffects := preload("res://game/sluice/play/sluice_pickup_effects.gd")
const ForageReactions := preload("res://game/sluice/play/sluice_forage_reactions.gd")
const PortalPools := preload("res://game/sluice/play/sluice_portal_pools.gd")
const GlacierPortals := preload("res://game/sluice/play/sluice_glacier_portals.gd")
const UPRIGHT_ART := "res://game/sluice/play/sluice_portal_pair.tscn"
const MotionEffects := preload("res://game/sluice/play/sluice_motion_effects.gd")
const Ambience := preload("res://game/sluice/play/sluice_ambience.gd")
const MapAmbience := preload("res://game/sluice/play/sluice_map_ambience.gd")
const LossFade := preload("res://game/sluice/play/sluice_loss_fade.gd")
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
const INSECT_POSES := [
	[0, 0, 1, 0, 2, 0, 3, 0], # Scarab alternates steps with a brief wing-case lift.
	[0, 1, 2, 3, 2, 1],       # Moth opens and settles its wings.
	[0, 1, 0, 2, 0, 3, 3],    # Cricket holds its crouch before standing.
]
const INSECT_POSE_SECONDS := 0.16
const INSECT_REST_FRAMES := 6
const WARP_REACH := 1.20
const BLACK_HOLE_WARP_REACH := 1.90
const CAMPAIGN_BLACK_HOLE_WARP_REACH := 1.50
# The outer warp tapers before its samples travel 0.24 cells beyond its reach.
const WARP_COPY_PADDING := ceilf(0.24 * Session.CELL_SIZE) + 1.0

## Scene-owned native terrain. Its presence selects the repeating floor path.
@export var repeatable_floor: Texture2D
@export var biome: Biome
@export var vortex_surface_override: Texture2D
@export var exit_floor_arrow := true
## Board-space clearance around exit scenery that extends over the boundary.
@export var exit_guide_clearance := Rect2()

var _pressure_plate_sprites: Array[Sprite2D] = []
var _placed_food: Dictionary[int, Sprite2D] = {}
var _placed_food_shadows: Dictionary[int, Sprite2D] = {}
var _mist_time := 0.0
var _exit_arrow_time := 0.0
var _exit_light_elapsed := -1.0
var _exit_sill_material: ShaderMaterial
var _vortex_warp_reach := WARP_REACH
var _split_amber_warp := false
var _upright_art: Node2D
var _glacier_portals: GlacierPortals
var _playable_boundary: PlayableBoundary
var _world_art_updates: WorldArtUpdates

@onready var snake: Snake = get_node_or_null("Board/Snake")
@onready var _portals: PortalPools = get_node_or_null("Board/Portals")
@onready var _court_exit: Node2D = get_node_or_null("Board/CourtExit")
@onready var _painted_exit: Sprite2D = get_node_or_null("Board/PaintedExit")
@onready var _door_opening: Sprite2D = get_node_or_null("Board/CourtExit/Door/Opening")
@onready var _door_glow: DoorGlow = get_node_or_null("Board/CourtExit/Door/Glow")
@onready var _inserted_key: Sprite2D = get_node_or_null("Board/CourtExit/Door/Keyhole/InsertedKey")
@onready var _door_dust: DoorDust = get_node_or_null("Board/CourtExit/Door/Dust")
@onready var _floor_material: ShaderMaterial = _floor.material
@onready var _vortex_warp: ColorRect = get_node_or_null("VortexWarp/Distort")
@onready var _vortex_material: ShaderMaterial = _vortex_warp.material if _vortex_warp != null else null
@onready var _vortex_copy: BackBufferCopy = get_node_or_null("VortexWarp/BoardCopy")
@onready var _floor_warp_layer: Node2D = get_node_or_null("VortexFloorWarp")
@onready var _floor_warp: ColorRect = get_node_or_null("VortexFloorWarp/Distort")
@onready var _floor_warp_copy: BackBufferCopy = get_node_or_null("VortexFloorWarp/FloorCopy")
@onready var _floor_warp_material: ShaderMaterial = _floor_warp.material if _floor_warp != null else null
@onready var _ambience: Ambience = get_node_or_null("Board/Ambience")
@onready var _forest_scenery := get_node_or_null("Board/ForestScenery") as Node2D
@onready var _map_ambience: MapAmbience = get_node_or_null("Board/MapAmbience")
@onready var _pickup_effects: PickupEffects = get_node_or_null("Board/PickupClip/PickupEffects")
@onready var _motion_effects: MotionEffects = get_node_or_null("Board/MotionEffects")
@onready var _forage: Sprite2D = get_node_or_null("Board/ForageOutline/Forage")
@onready var _depth_scenery := get_node_or_null("Board/DepthScenery") as Sprite2D
@onready var _forage_shadow: Sprite2D = get_node_or_null("Board/ForageShadow")
@onready var _forage_flecks: Sprite2D = get_node_or_null("Board/ForageFlecks")
@onready var _forage_reactions: ForageReactions = get_node_or_null("Board/ForageReactionClip/ForageReactions")
@onready var _loss_fade: LossFade = get_node_or_null("LossFade")


func _ready() -> void:
	_world_art_updates = WorldArtUpdates.new(self)
	var intro := _initialize_session(biome.forage_habitat if biome != null else Session.Forage.Habitat.FOREST)
	_floor_material.set_shader_parameter(&"ambient_motion", not _low_power)
	if session.chasm != Vector2i.ZERO:
		_floor_material.set_shader_parameter(&"chasm", Vector2(session.chasm))
		_floor_material.set_shader_parameter(&"chasm_within_board", intro == Session.IntroLevel.PORTAL)
	var bandana_index := _setup_shared_board(intro)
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
	_setup_shared_controls()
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
	# The maximized Debug launcher opens the level directly. Keep embedded
	# comparisons, greyboxes and exported players independent of Debug art.
	if get_parent() == get_tree().root and SceneFlow.supports_debug() \
			and scene_file_path in [SceneFlow.PLAYER_SCENE, SceneFlow.KEY_LEVEL, SceneFlow.PORTAL_LEVEL, SceneFlow.VORTEX_RIFF]:
		var autumn := load("res://debug/sluice/autumn/forest.gd") as Script
		var map_id := scene_file_path.get_file().get_basename().trim_prefix("sluice_")
		autumn.new().install(self, map_id)
		print("Autumn Sanctuary ready: ", map_id, " / ", _map_ambience.get_child_count(), " scenery nodes")
	if DisplayServer.get_name() != "headless" and "--performance" in OS.get_cmdline_user_args():
		_frame_budget = FrameBudget.new()
		RenderingServer.frame_post_draw.connect(_sample_frame_budget)


func _style_biome_floor() -> void:
	if biome.boundary_tint.a > 0.0:
		_playable_boundary.self_modulate = biome.boundary_tint
	else:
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


func _set_floor_apertures(apertures: Vector2) -> void:
	if _floor_apertures == apertures and _vortex_visuals.entry_aperture == apertures.x \
			and _vortex_visuals.exit_aperture == apertures.y:
		return
	_floor_apertures = apertures
	_vortex_visuals.entry_aperture = apertures.x
	_vortex_visuals.exit_aperture = apertures.y
	if diagnostic_shell:
		return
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
	if diagnostic_shell:
		_vortex_visuals.exit_aperture = aperture
		return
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


func _update_snake_pose(defer_pose := false) -> void:
	if not _world_art_enabled:
		_snake_pose_pending = false
		_minimap.queue_redraw()
		return
	_snake_pose_pending = defer_pose
	if not defer_pose:
		snake.render_pose()
		_minimap.queue_redraw()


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
	for item: int in session.placed_forage_types():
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




func _restart_world() -> void:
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
	_loss_fade.hide()
	_pickup_effects.reset()
	_forage_reactions.reset()
	_motion_effects.reset()
	snake.reset_face()


func _amber_seals() -> bool:
	return vortex_surface_override == null and biome != null and biome.vortex_amber_seals


func _layout_world(view_size: Vector2, mask_bounds: Rect2) -> void:
	_loss_fade.layout(view_size, mask_bounds, _board.position)


func _layout_world_board(view_size: Vector2) -> void:
	if session.has_floor_vortices:
		_layout_vortex_warp(view_size)
	var uv_origin := _board.position / view_size
	var uv_size := _board.size / view_size
	_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))


func _presentation_begin_frame(delta: float, phase: Session.Phase, playing: bool) -> void:
	_world_art_updates.begin_frame(delta, phase, playing)


func _presentation_exiting(delta: float) -> void:
	_world_art_updates.exiting(delta)


func _presentation_won(delta: float, defer_pose: bool) -> void:
	_world_art_updates.won(delta, defer_pose)


func _presentation_begin_playing(delta: float) -> void:
	_world_art_updates.begin_playing(delta)


func _presentation_after_advance(delta: float, had_key: bool, was_door_open: bool, was_door_opening: bool) -> void:
	_world_art_updates.after_advance(delta, had_key, was_door_open, was_door_opening)


func _presentation_after_apertures(previous_tail: float) -> void:
	_world_art_updates.after_apertures(previous_tail)


func _presentation_loss() -> void:
	_world_art_updates.loss()


func _presentation_finish_playing(delta: float) -> void:
	_world_art_updates.finish_playing(delta)


func _presentation_refresh_forage() -> void:
	_world_art_updates.refresh_forage()
