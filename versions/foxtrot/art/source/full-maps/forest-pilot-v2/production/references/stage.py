"""Install the style and continuous-motion fixture in a disposable project."""

import argparse
from pathlib import Path
import runpy
from shutil import copyfile


HERE = Path(__file__).resolve().parent


def stage(project):
    runpy.run_path(str(HERE.parents[1] / "viewport" / "stage.py"))["stage"](project)
    work = project / "review" / "references"
    work.mkdir(exist_ok=True)
    for name in ("capture.gd", "capture.tscn"):
        copyfile(HERE / f"{name}.in", work / name)
    config = project / "project.godot"
    contents = config.read_text()
    config.write_text(contents.replace(
        'run/main_scene="res://review/capture.tscn"',
        'run/main_scene="res://review/references/capture.tscn"',
        1,
    ))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    stage(parser.parse_args().project)
