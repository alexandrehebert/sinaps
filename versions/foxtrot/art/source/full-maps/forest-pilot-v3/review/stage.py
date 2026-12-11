"""Build a two-map review player in a new, disposable Foxtrot copy."""

import argparse
import json
from pathlib import Path
import re
import runpy
from shutil import copyfile, copytree
from tempfile import TemporaryDirectory

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent
FOXTROT = ROOT.parents[3]
PREVIOUS = ROOT.parent / "forest-pilot-v2"
MAPS = {"first_bites": "first", "portal_crossing": "portal"}


def register(cleanup, spec):
    width, height = spec["canvas"]
    scale = spec["scale"]
    x, y = spec["translation"]
    with Image.open(cleanup) as source:
        if x > 0 or y > 0 or x + scale * source.width < width or y + scale * source.height < height:
            raise ValueError(f"{cleanup.name}: registration would expose the clear color")
        return source.convert("RGB").transform(
            (width, height), Image.Transform.AFFINE,
            (1 / scale, 0, -x / scale, 0, 1 / scale, -y / scale),
            Image.Resampling.NEAREST,
        )


def replace_once(text, before, after):
    if text.count(before) != 1:
        raise ValueError(f"Expected one disposable-project source anchor: {before}")
    return text.replace(before, after)


def configure_viewport(review):
    capture = review / "capture.gd"
    code = capture.read_text()
    for old, new in (
        ("Vector2i(1440, 900)", "Vector2i(1320, 760)"),
        ("Vector2i(650, 1100)", "Vector2i(650, 900)"),
        ('Vector2(-397, -321), "portal": Vector2(-335, -383)', 'Vector2(-277, -260), "portal": Vector2(-255, -260)'),
    ):
        code = replace_once(code, old, new)
    capture.write_text(code)


def configure_project(project):
    config = project / "project.godot"
    code = config.read_text()
    code = replace_once(code, 'run/main_scene="res://review/capture.tscn"', 'run/main_scene="res://review/start.tscn"')
    code = replace_once(code, 'run/main_scene.foxtrot_player="res://game/startup/bandana/bandana_landing.tscn"', '')
    code = code.replace("SINAPS Foxtrot", "SINAPS Foxtrot Forest v3 Review")
    config.write_text(code)

    source = re.split(r"(?m)^\[preset\.\d+\]\n", (FOXTROT / "export_presets.cfg").read_text())
    web = next(section for section in source if '\nname="Foxtrot Web"\n' in section)
    options = web.index("[preset.")
    head, settings = web[:options], web[options:]
    settings = "[preset.0.options]" + settings.split(".options]", 1)[1]
    lines = []
    for line in head.splitlines():
        key = line.partition("=")[0]
        line = {
            "export_filter": 'export_filter="all_resources"',
            "include_filter": 'include_filter="review/production/production-layout.json"',
            "exclude_filter": 'exclude_filter=""',
            "export_path": 'export_path=""',
        }.get(key, line)
        lines.append(line)
    settings = re.sub(r'(?m)^html/custom_html_shell=".*"$', 'html/custom_html_shell=""', settings)
    (project / "export_presets.cfg").write_text("[preset.0]\n" + "\n".join(lines) + "\n" + settings)


def stage(destination):
    destination = destination.resolve()
    if destination == FOXTROT or FOXTROT in destination.parents or destination.exists():
        raise ValueError("Choose a new disposable project directory outside the Foxtrot source tree")
    layout = json.loads((ROOT / "registration.json").read_text())
    if set(layout) != set(MAPS):
        raise ValueError("Stage both shared-art consumers together")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=destination.parent) as scratch:
        project = Path(scratch) / "project"
        project.mkdir()
        for name in ("game", "debug", "localization", "tests"):
            copytree(FOXTROT / name, project / name)
        copyfile(FOXTROT / "project.godot", project / "project.godot")
        runpy.run_path(str(PREVIOUS / "viewport" / "stage.py"))["stage"](project)
        review = project / "review"
        configure_viewport(review)
        for name, short in MAPS.items():
            image = register(ROOT / (name.replace("_", "-") + "-cleanup.png"), layout[name])
            image.save(review / f"{name}_terrain.png")
            copyfile(review / f"{name}_terrain.png", review / f"{short}_wide.png")
        for name in ("capture.gd", "capture.tscn"):
            code = (PREVIOUS / "review" / (name + ".in")).read_text().replace(
                "res://review/capture.gd", "res://review/native.gd",
            )
            (review / name.replace("capture", "native")).write_text(code)
        for name in ("start.gd", "start.tscn"):
            copyfile(ROOT / "review" / name, review / name)
        runner = (PREVIOUS / "viewport" / "capture-web.mjs").read_text()
        runner = replace_once(runner, "'/index.html'}", "'/index.html?review=' + encodeURIComponent(process.env.FOXTROT_CAPTURE_MODE ?? '')}")
        (project / "capture-web.mjs").write_text(runner)
        runpy.run_path(str(ROOT / "review" / "layers.py"))["stage"](review)
        configure_project(project)
        project.rename(destination)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    stage(parser.parse_args().destination)
