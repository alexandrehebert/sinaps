"""Build the 1× review plates from the disposable Godot Web capture."""

import argparse
import json
import runpy
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
PLATES = ROOT.parent / "forest-pilot-v1" / "review-v2" / "build-plates.py"


def build(frames):
    output = ROOT / "review"
    plates = runpy.run_path(str(PLATES))
    for key, _ in plates["MAPS"]:
        live = ROOT / "references" / (key.replace("_", "-") + "-layout.json")
        actual = frames / (key + ".json")
        if json.loads(actual.read_text()) != json.loads(live.read_text()):
            raise ValueError(f"{key}: capture layout differs from the live reference")

    plates["build"](frames, output)
    read = plates["read"]
    captioned = plates["captioned"]

    area = (564, 218, 814, 744)
    river = captioned([[
        ("Current game water", read(frames, "portal_crossing_spawn_current").crop(area)),
        ("New painting", read(frames, "portal_crossing_spawn_proposal").crop(area)),
    ]])
    river.save(output / "river-at-1x.webp", lossless=True, method=4)

    for size, label in (("1320_760", "wide"), ("980_1100", "tall")):
        row = [(title, read(frames, f"{key}_{size}")) for key, title in plates["MAPS"]]
        captioned([row]).save(output / f"{label}-viewport.webp", lossless=True, method=4)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    build(parser.parse_args().frames)
