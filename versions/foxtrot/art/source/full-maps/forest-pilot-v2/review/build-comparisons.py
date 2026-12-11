"""Build the paired review plates without resampling the captured frames."""

import argparse
import json
from pathlib import Path
import runpy


REVIEW = Path(__file__).resolve().parent
PREVIOUS_REVIEW = REVIEW.parents[1] / "forest-pilot-v1" / "review-v2"
PLATES = runpy.run_path(str(PREVIOUS_REVIEW / "build-plates.py"))
DETAILS = (
    ("first_bites", "First Bites west", (228, 293, 463, 563)),
    ("first_bites", "First Bites south", (433, 724, 963, 855)),
    ("portal_crossing", "Portal Crossing banks", (510, 281, 872, 694)),
)
INK_DETAILS = (
    ("first_bites", "Charlie and bandana", (275, 687, 468, 832)),
    ("first_bites", "Crabapple", (677, 363, 832, 467)),
    ("portal_crossing", "Floor key", (895, 445, 1045, 518)),
)


def save_plate(output, name, rows):
    PLATES["captioned"](rows).save(output / f"{name}.webp", lossless=True, method=4)


def annotated(frames, key):
    layout = json.loads((frames / f"{key}.json").read_text())
    frame = PLATES["read"](frames, key + "_spawn_proposal")
    return PLATES["annotate"](frame, layout)


def build(previous_frames, revised_frames, output):
    PLATES["build"](revised_frames, output)
    clearance = []
    for key, title, rectangle in DETAILS:
        previous = annotated(previous_frames, key)
        revised = annotated(revised_frames, key)
        clearance.append([
            (title + " / Previous", previous.crop(rectangle)),
            ("Revised", revised.crop(rectangle)),
        ])
    save_plate(output, "clearance-comparison-at-1x", clearance)

    ink = []
    for key, title, rectangle in INK_DETAILS:
        ink.append([
            (title, PLATES["read"](revised_frames, key + "_spawn_current").crop(rectangle)),
            ("Same actor on revision", PLATES["read"](revised_frames, key + "_clean").crop(rectangle)),
        ])
    save_plate(output, "outline-details-at-1x", ink)

    framing = []
    for size in ("1320_760", "980_1100"):
        framing.append([
            (title + " / " + size.replace("_", " × "), PLATES["read"](revised_frames, f"{key}_{size}"))
            for key, title in PLATES["MAPS"]
        ])
    save_plate(output, "wide-and-tall-at-1x", framing)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("previous_frames", type=Path)
    parser.add_argument("revised_frames", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    build(args.previous_frames, args.revised_frames, args.output)
