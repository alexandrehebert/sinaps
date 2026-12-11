"""Install the viewport experiment into a disposable copy of Foxtrot."""

import argparse
from pathlib import Path
from shutil import copyfile


SOURCE = Path(__file__).resolve().parent
ACTIVE_PROJECT = SOURCE.parents[4]


def replace_once(text, before, after):
    if text.count(before) != 1:
        raise ValueError(f"Expected one Foxtrot source anchor: {before!r}")
    return text.replace(before, after)


def stage(project):
    if project.resolve() == ACTIVE_PROJECT or ACTIVE_PROJECT in project.resolve().parents:
        raise ValueError("Stage the viewport experiment in a disposable project outside Foxtrot.")
    review = project / "review"
    script = project / "game" / "sluice" / "play" / "sluice_game.gd"
    source = replace_once(
        script.read_text(),
        "var offset := centered\n\tif vortex_level:",
        'var offset := centered\n\tif has_meta(&"viewport_review"):\n'
        '\t\toffset = preload("res://review/camera.gd").offset(_board.size, view_size, session.camera_focus())\n'
        '\telif vortex_level:',
    )
    source = replace_once(
        source,
        "\t\tif vortex_level:\n\t\t\t_position_board()\n\t\t\t_refresh_objective()",
        '\t\tif vortex_level or has_meta(&"viewport_review"):\n'
        "\t\t\t_position_board()\n\t\t\t_refresh_objective()",
    )
    source = replace_once(
        source,
        "\tif last_phase == Session.Phase.EXITING:\n\t\tsession.advance(delta)",
        '\tif last_phase == Session.Phase.EXITING:\n\t\tsession.advance(delta)\n'
        '\t\tif has_meta(&"viewport_review"):\n\t\t\t_position_board()',
    )
    source = replace_once(
        source,
        "\t_minimap.fit(minimap_max)",
        '\tif has_meta(&"viewport_review") and view_size.y <= 500.0:\n'
        "\t\tminimap_max.y = minf(minimap_max.y, 54.0)\n"
        "\t_minimap.fit(minimap_max)",
    )
    source = replace_once(
        source,
        "\t_levels.position = Vector2((view_size.x - _levels.size.x) * 0.5, HUD_MARGIN * 0.5).round()\n",
        "\t_levels.position = Vector2((view_size.x - _levels.size.x) * 0.5, HUD_MARGIN * 0.5).round()\n"
        '\tif has_meta(&"viewport_review") and view_size.x <= 480.0:\n'
        "\t\t_levels.position = Vector2(HUD_MARGIN, $Version.position.y + $Version.size.y + 6.0)\n",
    )
    source = replace_once(
        source,
        "\t_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS",
        "\t_has_hint_space = available_radius >= TouchJoystick.HINT_RADIUS\n"
        '\tif has_meta(&"viewport_review") and (view_size.x <= 480.0 or view_size.y <= 500.0):\n'
        "\t\t_has_hint_space = false",
    )
    source = replace_once(
        source,
        '\t\t_status.text = "%s   ·   %s" % [tr(_status.text), tr(objective)]',
        '\t\tvar two_lines := has_meta(&"viewport_review") and _floor.size.x <= 480.0\n'
        '\t\tvar separator := "\\n" if two_lines else "   ·   "\n'
        "\t\t_status.text = tr(_status.text) + separator + tr(objective)\n"
        '\tif has_meta(&"viewport_review"):\n'
        "\t\t_status.reset_size()\n"
        "\t\t_status.position.y = _floor.size.y - HUD_MARGIN - _status.size.y",
    )
    review.mkdir(exist_ok=True)
    for template in ("camera.gd", "capture.gd", "capture.tscn"):
        copyfile(SOURCE / f"{template}.in", review / template)
    script.write_text(source)
    config = project / "project.godot"
    lines = config.read_text().splitlines()
    lines = [
        'run/main_scene="res://review/capture.tscn"' if line.startswith("run/main_scene=") else line
        for line in lines
    ]
    config.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    stage(parser.parse_args().project)
