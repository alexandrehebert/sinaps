"""Assemble full-screen rendered evidence and save the measured camera positions."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import Image


THIS = Path(__file__).resolve().parent
SHARED = THIS.parents[1] / "forest-pilot-v1" / "review-v2" / "build-plates.py"
PLATES = runpy.run_path(str(SHARED))
REVIEW = {
    "phone-pair": [[
        ("First Bites / 360 × 800", "first_west_phone"),
        ("Portal Crossing / 360 × 800", "portal_west_phone"),
    ]],
    "wide-pair": [[
        ("First Bites / 1440 × 900", "first_east_wide"),
        ("Portal Crossing / 1440 × 900", "portal_emergence_wide"),
    ]],
    "size-and-camera": [
        [(title + " / Current fitting", f"{key}_fit_phone"),
         ("Follow / Current art", f"{key}_current_phone")]
        for key, title in (
            ("first", "First Bites"), ("portal", "Portal Crossing"), ("riff", "Vortex Riff")
        )
    ],
    "map-limits": [
        [("First Bites / West", "first_west_limit"), ("First Bites / East", "first_east_phone"),
         ("Portal Crossing / West", "portal_west_limit"), ("Portal Crossing / East", "portal_east_phone")],
        [("First Bites / South 640 × 360", "first_south_short"),
         ("First Bites / North 640 × 360", "first_north_short"),
         ("Portal Crossing / South 640 × 360", "portal_south_short")],
    ],
    "portal-motion": [
        [(title + " / Intake", f"{key}_intake_phone"),
         ("Transit", f"{key}_transit_phone"), ("Emergence", f"{key}_emergence_phone")]
        for key, title in (("portal", "Portal Crossing"), ("riff", "Vortex Riff"))
    ],
    "tall-and-exits": [
        [("Portal / 650 × 1100", "portal_emergence_tall"),
         ("First Bites / Gate", "first_gate_phone"), ("Portal / Exit", "portal_exit_phone"),
         ("Vortex Riff / Exit", "riff_exit_phone")],
        [("First Bites / Result", "first_win_phone"), ("Portal / Result", "portal_win_phone"),
         ("Vortex Riff / Result", "riff_win_phone")],
    ],
}


def full_frame(frames, name, info):
    image = PLATES["read"](frames, name)
    assert image.size == tuple(info["size"]), name
    width, height = info["output"]
    if not width:
        return image
    # Reproduce the shipped expand fit at the requested screen size with one scale.
    # A frame captured at the expanded logical size differs by half a pixel at most.
    shrink = image.width / width
    dy = (image.height - height * shrink) * 0.5
    return image.transform(
        (width, height), Image.Transform.AFFINE, (shrink, 0, 0, 0, shrink, dy),
        Image.Resampling.NEAREST,
    )


def build(frames, output):
    metadata = {path.stem: json.loads(path.read_text()) for path in sorted(frames.glob("*.json"))}
    output.mkdir(parents=True, exist_ok=True)
    for name, rows in REVIEW.items():
        images = [
            [(label, full_frame(frames, frame_name, metadata[frame_name])) for label, frame_name in row]
            for row in rows
        ]
        PLATES["captioned"](images).save(output / f"{name}.webp", lossless=True, method=4)
    (output / "frames.json").write_text(json.dumps(metadata, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    build(args.frames, args.output)
