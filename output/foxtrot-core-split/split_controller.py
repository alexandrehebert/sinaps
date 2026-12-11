from pathlib import Path
import re

root = Path("versions/foxtrot/game/sluice/play")
path = root / "sluice_game.gd"
source = path.read_text()

names = [
    "_ready_diagnostic_shell", "_setup_shared_board", "_setup_shared_controls",
    "_advance_exit_aperture", "_advance_floor_apertures",
    "_on_viewport_size_changed", "_layout_view", "_position_board",
    "_refresh_objective", "_draw_objective_arrow", "_layout_result",
    "_layout_joystick", "_draw_joystick_hint", "_refresh_joystick_hint",
    "_animate_joystick_hint", "_set_joystick_hint_offset", "_reset_joystick_hint",
    "_notification", "_process", "_sample_frame_budget", "_physics_process",
    "step", "_unhandled_key_input", "_open_levels", "_open_next_level",
    "_on_pointer_started", "_steer", "_refresh_status", "_show_result",
]


def extract_function(text, name):
    pattern = rf"(?ms)^func {re.escape(name)}\([^\n]*\).*?(?=^(?:static )?func |\Z)"
    matches = list(re.finditer(pattern, text))
    if len(matches) != 1:
        raise ValueError(f"{name}: found {len(matches)} definitions")
    match = matches[0]
    return match.group(), text[:match.start()] + text[match.end():]


methods = {}
for name in names:
    methods[name], source = extract_function(source, name)

methods["_advance_floor_apertures"] = methods["_advance_floor_apertures"].replace(
    "var amber_seals := vortex_surface_override == null and biome != null and biome.vortex_amber_seals",
    "var amber_seals := _amber_seals()",
)
methods["_layout_view"] = methods["_layout_view"].replace(
    '\tif _loss_fade != null:\n\t\t_loss_fade.layout(view_size, mask_bounds, _board.position)',
    '\t_layout_world(view_size, mask_bounds)',
)
start = methods["_position_board"].index("\tif session.has_floor_vortices and not diagnostic_shell:")
methods["_position_board"] = methods["_position_board"][:start] + "\t_layout_world_board(view_size)\n\n\n"
methods["step"] = methods["step"].replace("LossFade.FADE_SECONDS", "RESULT_FADE_SECONDS")
for name in ["begin_frame", "exiting", "won", "begin_playing", "after_advance",
             "after_apertures", "loss", "finish_playing", "refresh_forage"]:
    methods["step"] = methods["step"].replace("_world_art_updates." + name, "_presentation_" + name)

methods["_refresh_status"] = methods["_refresh_status"].replace(
    '_show_result("Game Over", GAME_OVER_TITLE, GAME_OVER_TITLE_FR, reason)',
    '_show_result("Game Over", false, reason)',
).replace(
    '_show_result("You Win", YOU_WIN_TITLE, YOU_WIN_TITLE_FR, goal)',
    '_show_result("You Win", true, goal)',
)
methods["_show_result"] = methods["_show_result"].replace(
    "artwork: Texture2D, french_artwork: Texture2D, reason: String",
    "won: bool, reason: String",
).replace(
    "\t_result_art.texture = french_artwork if french else artwork",
    '\tvar basename := "you-win-title" if won else "game-over-title"\n'
    '\tvar suffix := "-fr" if french else ""\n'
    '\t_result_art.texture = load("res://game/sluice/art/%s%s.png" % [basename, suffix])',
)

shared_lines = [
    'signal debug_return_requested', 'signal next_level_requested(index: int)',
    'const Bandanas :=', 'const SceneFlow :=', 'const StartupStyle :=', 'const Steering :=',
    'const Session :=', 'const ForestLevels :=', 'const RunPose :=', 'const VortexDeformation :=',
    'const FrameBudget :=', 'const TouchJoystick :=', 'const Minimap :=',
    'const ENTRANCE_SECONDS :=', 'const COMPACT_VIEW_SIZE :=', 'const CAMPAIGN_VIEW_SIZE :=',
    'const CAMERA_EDGE_PADDING :=', 'const HUD_MARGIN :=', 'const JOYSTICK_GAP :=',
    'const JOYSTICK_CAPTION_GAP :=', 'const JOYSTICK_MAX_SCALE :=',
    'const JOYSTICK_HINT_TRAVEL :=', 'const JOYSTICK_HINT_PRESS_SECONDS :=',
    'const JOYSTICK_HINT_RETURN_SECONDS :=', 'const PORTAL_EXIT_NEAR_DISTANCE :=',
    'const PORTAL_EXIT_APERTURE_SECONDS :=',
    '@export var large_map :=', '@export var upright_portals :=',
    '@export var compact_portal_playtest :=', '@export var bidirectional_vortices :=',
    '@export var extra_board_padding :=', '@export var map_rows :=', '@export var fruit_growth:',
    '@export var single_map_fruit :=', '@export var forest_level :=', '@export var diagnostic_shell :=',
    'var vortex_level :=', 'var session :=', 'var _vortex_visuals :=', 'var _forage_time :=',
    'var _has_hint_space :=', 'var _held_steering_keys:', 'var _joystick_hint_offset :=',
    'var _joystick_hint_target :=', 'var _joystick_hint_tween:', 'var _exit_aperture :=',
    'var _floor_apertures :=', 'var _objective_angle :=', 'var _displayed_fps :=',
    'var _next_level_index :=', 'var _last_board_layout :=', 'var _frame_budget:',
    'var _snake_pose_pending :=', 'var _world_art_enabled :=', 'var supplied_session:',
    '@onready var _board:', '@onready var _floor:', '@onready var _mobile_web :=',
    '@onready var _low_power :=', '@onready var _levels:', '@onready var _objective:',
    '@onready var _score:', '@onready var _fps:', '@onready var _minimap:',
    '@onready var _status:', '@onready var _run_result:', '@onready var _result_art:',
    '@onready var _result_heading:', '@onready var _result_reason:', '@onready var _restart_hint:',
    '@onready var _next_level:', '@onready var _joystick_hint:', '@onready var _joystick_caption:',
    '@onready var _joystick:', '@onready var _victory_shade:',
]
common = []
lines = source.splitlines(keepends=True)
remaining = []
found = {prefix: 0 for prefix in shared_lines}
for line in lines:
    matching = [prefix for prefix in shared_lines if line.startswith(prefix)]
    if matching:
        prefix = matching[0]
        found[prefix] += 1
        common.append(line)
    else:
        remaining.append(line)
if any(value != 1 for value in found.values()):
    raise ValueError(f"Unmatched shared declarations: {found}")
source = "".join(remaining)
controls = 'const CONTROLS := {\n\t"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN,\n}\n'
if source.count(controls) != 1:
    raise ValueError("Controls declaration missing")
source = source.replace(controls, "")
source = source.replace("extends Node2D", 'extends "res://game/sluice/play/sluice_game_core.gd"', 1)

old_init = '''\tForestLevels.configure(self, forest_level)
\t# The standard Sluice layouts use the upright arches.
\tvortex_level = get_meta(&"vortex_level", false)
\tvar intro: Session.IntroLevel = get_meta(&"intro_level", Session.IntroLevel.NONE)
\tupright_portals = map_rows.is_empty() and intro == Session.IntroLevel.NONE and not vortex_level \\
\t\tand (upright_portals or (not large_map and not compact_portal_playtest))
\tsession = supplied_session if supplied_session != null else Session.new(large_map, upright_portals, vortex_level,
\t\t\tget_meta(&"sluice_level", false), bidirectional_vortices, intro,
\t\t\tget_meta(&"expanded_court", false),
\t\t\tbiome.forage_habitat if biome != null else Session.Forage.Habitat.FOREST, map_rows, fruit_growth,
\t\t\tsingle_map_fruit)
\tif diagnostic_shell:
\t\t_world_art_enabled = false
\t\t_ready_diagnostic_shell(intro)
\t\treturn
'''
if source.count(old_init) != 1:
    raise ValueError("Initialization block missing")
source = source.replace(old_init, '\tvar intro := _initialize_session(biome.forage_habitat if biome != null else Session.Forage.Habitat.FOREST)\n')

old_restart, source = extract_function(source, "_restart")
start = old_restart.index("\t_refresh_exit_cues(0.0)")
end = old_restart.index("\t_reset_joystick_hint()")
pre = old_restart[start:end]
start = old_restart.index("\t_loss_fade.hide()")
end = old_restart.index("\t_forage_time = 0.0")
post = old_restart[start:end]
restart = "func _restart_world() -> void:\n" + pre + post + "\n\n"

core = '''extends Node2D
## Shared session, controls, camera and HUD; no current-world artwork.

''' + "".join(common) + controls + '''
const RESULT_FADE_SECONDS := 0.42


func _ready() -> void:
\tvar intro := _initialize_session(Session.Forage.Habitat.FOREST)
\t_world_art_enabled = false
\t_ready_diagnostic_shell(intro)


func _initialize_session(habitat: int) -> Session.IntroLevel:
\tForestLevels.configure(self, forest_level)
\tvortex_level = get_meta(&"vortex_level", false)
\tvar intro: Session.IntroLevel = get_meta(&"intro_level", Session.IntroLevel.NONE)
\tupright_portals = map_rows.is_empty() and intro == Session.IntroLevel.NONE and not vortex_level \\
\t\tand (upright_portals or (not large_map and not compact_portal_playtest))
\tsession = supplied_session if supplied_session != null else Session.new(large_map, upright_portals, vortex_level,
\t\tget_meta(&"sluice_level", false), bidirectional_vortices, intro, get_meta(&"expanded_court", false),
\t\thabitat, map_rows, fruit_growth, single_map_fruit)
\treturn intro


func _set_floor_apertures(apertures: Vector2) -> void:
\t_floor_apertures = apertures
\t_vortex_visuals.entry_aperture = apertures.x
\t_vortex_visuals.exit_aperture = apertures.y


func _set_exit_aperture(aperture: float) -> void:
\t_exit_aperture = aperture
\t_vortex_visuals.exit_aperture = aperture


func _restart_world() -> void:
\t_exit_aperture = 1.0
\t_floor_apertures = Vector2.ONE
\tif _vortex_visuals.painted_surface:
\t\t_set_floor_apertures(Vector2.ZERO)
\tif vortex_level:
\t\t_position_board()


func _restart() -> void:
\tsession.reset()
\t_vortex_visuals.entry_aperture = 1.0
\t_vortex_visuals.exit_aperture = 1.0
\t_restart_world()
\t_reset_joystick_hint()
\t_forage_time = 0.0
\t_update_snake_pose()
\t_presentation_refresh_forage()
\t_refresh_status()


func set_world_art_enabled(enabled: bool) -> void:
\t_world_art_enabled = enabled


func _update_snake_pose(_defer_pose := false) -> void:
\t_snake_pose_pending = false
\t_minimap.queue_redraw()


func _forage_frame() -> Vector2i:
\treturn Vector2i.ZERO


func _amber_seals() -> bool:
\treturn false


func _layout_world(_view_size: Vector2, _mask_bounds: Rect2) -> void:
\tpass


func _layout_world_board(_view_size: Vector2) -> void:
\tpass


func _presentation_begin_frame(_delta: float, _phase: Session.Phase, _playing: bool) -> void:
\tpass


func _presentation_exiting(_delta: float) -> void:
\tpass


func _presentation_won(_delta: float, _defer_pose: bool) -> void:
\tpass


func _presentation_begin_playing(_delta: float) -> void:
\tpass


func _presentation_after_advance(_delta: float, _had_key: bool, _was_door_open: bool, _was_door_opening: bool) -> void:
\tpass


func _presentation_after_apertures(_previous_tail: float) -> void:
\tpass


func _presentation_loss() -> void:
\tpass


func _presentation_finish_playing(_delta: float) -> void:
\tpass


func _presentation_refresh_forage() -> void:
\tpass


'''
core += "".join(methods[name] for name in names)
hooks = '''
func _amber_seals() -> bool:
\treturn vortex_surface_override == null and biome != null and biome.vortex_amber_seals


func _layout_world(view_size: Vector2, mask_bounds: Rect2) -> void:
\t_loss_fade.layout(view_size, mask_bounds, _board.position)


func _layout_world_board(view_size: Vector2) -> void:
\tif session.has_floor_vortices:
\t\t_layout_vortex_warp(view_size)
\tvar uv_origin := _board.position / view_size
\tvar uv_size := _board.size / view_size
\t_floor_material.set_shader_parameter(&"board_uv_rect", Vector4(uv_origin.x, uv_origin.y, uv_size.x, uv_size.y))


'''
args = {
    "begin_frame": ("delta: float, phase: Session.Phase, playing: bool", "delta, phase, playing"),
    "exiting": ("delta: float", "delta"),
    "won": ("delta: float, defer_pose: bool", "delta, defer_pose"),
    "begin_playing": ("delta: float", "delta"),
    "after_advance": ("delta: float, had_key: bool, was_door_open: bool, was_door_opening: bool",
                      "delta, had_key, was_door_open, was_door_opening"),
    "after_apertures": ("previous_tail: float", "previous_tail"),
    "loss": ("", ""),
    "finish_playing": ("delta: float", "delta"),
    "refresh_forage": ("", ""),
}
for name, (decl, call) in args.items():
    hooks += f"func _presentation_{name}({decl}) -> void:\n\t_world_art_updates.{name}({call})\n\n\n"
source += "\n\n" + restart + hooks
path.write_text(source)
(root / "sluice_game_core.gd").write_text(core)
