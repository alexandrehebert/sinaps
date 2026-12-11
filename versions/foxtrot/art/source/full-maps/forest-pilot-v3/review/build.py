"""Build unscaled visual evidence from the three v3 Web captures."""

import argparse
import json
from pathlib import Path
import runpy


ROOT = Path(__file__).resolve().parent.parent
EARLIER = ROOT.parent / "forest-pilot-v2"
PLATES = runpy.run_path(str(ROOT.parent / "forest-pilot-v1" / "review-v2" / "build-plates.py"))


def save(output, name, rows):
    PLATES["captioned"](rows).save(output / f"{name}.webp", lossless=True, method=4)


def build(work, output):
    native, viewport, depth = (work / name for name in ("native", "viewport", "depth"))
    output.mkdir(parents=True, exist_ok=True)
    read = PLATES["read"]
    for key, _ in PLATES["MAPS"]:
        original = ROOT / "references" / (key.replace("_", "-") + "-layout.json")
        if json.loads(original.read_text()) != json.loads((native / f"{key}.json").read_text()):
            raise ValueError(f"{key}: layout differs from live baseline")
    PLATES["build"](native, output)

    details = []
    for key, label, region in (
        ("first_bites", "Charlie and scarf", (265, 675, 482, 832)),
        ("first_bites", "Crabapple and contact", (648, 351, 838, 471)),
        ("portal_crossing", "Key and ground", (898, 435, 1077, 512)),
        ("portal_crossing", "Blue vortex and bank", (455, 390, 661, 562)),
    ):
        details.append([
            (label, read(native, f"{key}_clean").crop(region)),
            ("Same live actor", read(native, f"{key}_spawn_current").crop(region)),
        ])
    save(output, "charlie-materials-at-1x", details)

    viewport_helper = runpy.run_path(str(EARLIER / "viewport" / "build-review.py"))
    full_frame = viewport_helper["full_frame"]
    frames = {path.stem: json.loads(path.read_text()) for path in viewport.glob("*.json")}
    for name, rows in {
        "wide": [[("First Bites", "first_east_wide"), ("Portal Crossing", "portal_emergence_wide")]],
        "portrait-camera": [
            [(title + " · current fit", f"{key}_fit_phone"),
             ("V3 follow · west", f"{key}_west_phone"),
             ("V3 follow · east", f"{key}_east_phone")]
            for key, title in (("first", "First Bites"), ("portal", "Portal Crossing"))
        ],
        "portrait-portal": [[("Intake", "portal_intake_phone"),
                             ("Transit", "portal_transit_phone"),
                             ("Emergence", "portal_emergence_phone")],
                            [("Resized · 650 × 900", "portal_emergence_tall"),
                             ("Tail clear · east", "portal_east_phone")]],
    }.items():
        save(output, name, [[(label, full_frame(viewport, frame, frames[frame])) for label, frame in row] for row in rows])
    (output / "camera-checkpoints.json").write_text(json.dumps(frames, indent=2) + "\n")

    production = work / "staged" / "review" / "production"
    evidence = runpy.run_path(str(EARLIER / "production" / "build-review.py"))
    evidence["prepare"](depth, production, output / "depth")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("work", type=Path)
    args = parser.parse_args()
    build(args.work, ROOT / "plates")
