extends Resource

const Forage := preload("res://game/sluice/play/sluice_forage_catalog.gd")

enum VortexArt { GALAXY, SNOW, SAND, VOLCANIC }

@export var forage_habitat := Forage.Habitat.FOREST
@export var floor_texture: Texture2D
@export var surround_texture: Texture2D
@export var rim_texture: Texture2D
@export var court_edge_paint: Texture2D
@export var court_ground_texture: Texture2D
@export var court_ground_origin := Vector2.ZERO
@export var court_ground_backdrop := Color.BLACK
@export var exit_frame: Texture2D
@export var exit_frame_offset := Vector2(-93, -120)
@export var exit_keyhole_offset := Vector2(0, -28)
@export var exit_glow: Texture2D
@export var exit_arrow: Texture2D
@export_range(0.0, 1.0, 0.01) var exit_open_effect_strength := 1.0
@export var exit_key_warning: Texture2D
@export var keyed_shutter: Texture2D
@export var keyless_shutter: Texture2D
@export var locked_door: Texture2D
@export var keyless_door: Texture2D
@export var open_door: Texture2D
@export var vortex_rim: Texture2D
@export var vortex_surface: Texture2D
@export var vortex_surface_curls := true
@export var vortex_black_hole := false
@export var vortex_crown_lensing := false
@export_range(0.0, 1.0, 0.01) var vortex_ground_shade := 0.0
@export var vortex_amber_seals := false
@export var glacier_floor_portals := false
@export var vortex_art := VortexArt.GALAXY
@export var floor_light := Color("#ffde8a")
@export var edge_shadow := Color("#855c3d")
@export var edge_light := Color("#ba8754")
@export var boundary_tint := Color.TRANSPARENT
