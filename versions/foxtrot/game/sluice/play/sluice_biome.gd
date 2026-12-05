extends Resource

enum VortexArt { GALAXY, SNOW, SAND, VOLCANIC }

@export var floor_texture: Texture2D
@export var surround_texture: Texture2D
@export var exit_frame: Texture2D
@export var exit_shadow: Texture2D
@export var exit_glow: Texture2D
@export var keyed_shutter: Texture2D
@export var keyless_shutter: Texture2D
@export var locked_door: Texture2D
@export var keyless_door: Texture2D
@export var open_door: Texture2D
@export var vortex_art := VortexArt.GALAXY
@export var floor_light := Color("#ffde8a")
@export var edge_shadow := Color("#855c3d")
@export var edge_light := Color("#ba8754")
