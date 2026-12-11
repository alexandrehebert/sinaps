"""Create an isolated Web player or evidence capture from a paired Autumn bake."""
import argparse
import json
from pathlib import Path
from shutil import copyfile, copytree
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[3]
PILOT = ROOT.parent / "forest-pilot-v3"
VIEWPORT = ROOT.parent / "forest-pilot-v2/viewport"


def replace(text, before, after):
    if text.count(before) != 1:
        raise ValueError(f"Review fixture needs updating at {before!r}")
    return text.replace(before, after)


def stage(kit, destination, capture):
    if destination.exists() or destination.is_relative_to(PROJECT):
        raise ValueError("Use a new scratch directory outside Foxtrot")
    manifest = json.loads((kit / "kit.json").read_text())
    if set(manifest["maps"]) != {"first_bites", "portal_crossing"}:
        raise ValueError("Both levels are required")
    for name, info in manifest["maps"].items():
        live = json.loads((PILOT / "references" / (name.replace("_", "-") + "-layout.json")).read_text())
        expected = [live["origin"][0] + (live["door"][0] + 0.5) * live["pitch"], live["origin"][1]]
        if info["origin"] != live["origin"] or info["sill"] != expected:
            raise ValueError(f"Gate misalignment on {name}")
        layers = [item[0] for item in info["layers"]]
        if info.get("canvas") != live["viewport"] or not any("-crown-" in key for key in layers):
            raise ValueError(f"Rebuild {name} with the live foliage compiler")
        if layers.count("earth") != 1 or layers.count("housing") != 1 or any(
                key not in manifest["assets"] for key in layers):
            raise ValueError(f"Invalid scenery list for {name}")
    with TemporaryDirectory(dir=destination.parent) as scratch:
        project = Path(scratch) / "project"
        for folder in ("game", "debug", "tests", "localization"):
            copytree(PROJECT / folder, project / folder)
        review = project / "review"
        review.mkdir()
        for name in manifest["assets"]:
            copyfile(kit / (name + ".png"), review / (name + ".png"))
        (review / "catalog.gd").write_text(
            "extends RefCounted\nconst ASSETS := " + json.dumps(manifest["assets"]) +
            "\nconst MAPS := " + json.dumps(manifest["maps"]) + "\n")
        for source in ("gate.gd", "forest.gd", "wind.gdshader"):
            copyfile(ROOT / (source + ".in"), review / source)
        shader = project / "game/sluice/play/sluice_floor.gdshader"
        clouds = (ROOT / "clouds.gdshaderinc.in").read_text()
        code = replace(shader.read_text(), "vec4 painted_ground(", clouds + "\nvec4 painted_ground(")
        shader.write_text(replace(code, "vec3 paint = ground_paint.rgb;",
                                  "vec3 paint = autumn_clouds(ground_paint.rgb, ground);"))
        copyfile(VIEWPORT / "camera.gd.in", review / "camera.gd")
        core = project / "game/sluice/play/sluice_game_core.gd"
        code = replace(core.read_text(), "var offset := centered\n\tif vortex_level:",
                       'var offset := centered\n\tif has_meta(&"viewport_review"):\n'
                       '\t\toffset = preload("res://review/camera.gd").offset(_board.size, view_size, RunPose.camera_focus(session))\n'
                       '\telif vortex_level:')
        code = replace(code, "if vortex_level:\n\t\t\t_position_board()",
                       'if vortex_level or has_meta(&"viewport_review"):\n\t\t\t_position_board()')
        code = replace(code, "\t_status.position = Vector2(HUD_MARGIN, view_size.y",
                       '\tif has_meta(&"viewport_review") and session.key_cell.x >= 0:\n'
                       '\t\t_minimap.position.x = HUD_MARGIN\n'
                       '\t_status.position = Vector2(HUD_MARGIN, view_size.y')
        code = replace(code, "_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS",
                       '_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS\n'
                       '\tif has_meta(&"viewport_review") and view_size.y > view_size.x:\n'
                       '\t\t_has_hint_space = false')
        core.write_text(code)
        if capture:
            copyfile(ROOT / "capture.gd.in", review / "start.gd")
            copyfile(ROOT / "guide.gd.in", review / "guide.gd")
        else:
            menu = (PILOT / "review/start.gd").read_text()
            start = menu.index("\t\tvar material :=")
            end = menu.index("\t_navigation = CanvasLayer.new()", start)
            menu = (menu[:start] + '\t\tpreload("res://review/forest.gd").new().install(_game, level)\n'
                    + menu[end:])
            # Only the menu exists in this export.
            menu = menu[:menu.index("const ORIGINS")] + menu[menu.index("var _game:"):]
            menu = menu[:menu.index("\tvar mode :=")] + menu[menu.index("\tvar background :="):]
            menu = replace(menu, "Vector2(12, 96)", "Vector2(12, 40)")
            menu = replace(menu, "_game._levels.hide()", '_game._levels.hide()\n'
                           '\t_game.get_node("Version").hide()\n'
                           '\t_game.next_level_requested.connect(_back)')
            (review / "start.gd").write_text(menu.replace("Forest v3", "Autumn Sanctuary"))
        copyfile(PILOT / "review/start.tscn", review / "start.tscn")
        copyfile(ROOT.parent / "forest-live-style-v2/prototype-export.cfg", project / "export_presets.cfg")
        config = (PROJECT / "project.godot").read_text().splitlines()
        lines = ['run/main_scene="res://review/start.tscn"' if line.startswith("run/main_scene=") else line
                 for line in config if not line.startswith("run/main_scene.")]
        (project / "project.godot").write_text("\n".join(lines) + "\n")
        project.rename(destination)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kit", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--capture", action="store_true")
    args = parser.parse_args()
    stage(args.kit, args.destination.resolve(), args.capture)
