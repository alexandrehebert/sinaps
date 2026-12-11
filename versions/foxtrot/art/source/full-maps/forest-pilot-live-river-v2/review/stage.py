"""Register the two actor-free paintings in a disposable Foxtrot copy."""

import argparse
import json
from pathlib import Path
from shutil import copyfile

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent
FOXTROT = ROOT.parents[3]


def register(name, spec):
    scale = spec["scale"]
    x, y = spec["translation"]
    width, height = spec["canvas"]
    with Image.open(ROOT / f"{name}-cleanup.png") as source:
        covered_width = x + scale * source.width
        covered_height = y + scale * source.height
        if scale <= 0 or x > 0 or y > 0 or covered_width < width or covered_height < height:
            raise ValueError(f"{name}: registered painting leaves part of the canvas uncovered")
        inverse = (1 / scale, 0, -x / scale, 0, 1 / scale, -y / scale)
        return source.convert("RGB").transform(
            (width, height), Image.Transform.AFFINE, inverse, Image.Resampling.NEAREST,
        )


def stage(project):
    project = project.resolve()
    if project == FOXTROT or FOXTROT in project.parents:
        raise ValueError("Use a disposable working copy for the capture project.")
    review = project / "review"
    review.mkdir(exist_ok=True)
    maps = json.loads((ROOT / "registration.json").read_text())
    for name, spec in maps.items():
        register(name, spec).save(review / f"{name.replace('-', '_')}_terrain.png")
    templates = ROOT.parent / "forest-pilot-v2" / "review"
    for name in ("capture.gd", "capture.tscn"):
        copyfile(templates / (name + ".in"), review / name)
    config = project / "project.godot"
    lines = config.read_text().splitlines()
    config.write_text("\n".join(
        f'{line.split("=", 1)[0]}="res://review/capture.tscn"'
        if line.startswith("run/main_scene") else line for line in lines
    ) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    stage(parser.parse_args().project)
