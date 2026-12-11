"""Save the populated maps, native comparisons, and grid overlays."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import ImageDraw

HERE = Path(__file__).resolve().parent
PLATES = runpy.run_path(str(HERE.parent / "forest-pilot-v1" / "review-v2" / "build-plates.py"))
MAPS = (
    ("first_bites", "First Bites"), ("the_key", "The Key"),
    ("portal_crossing", "Portal Crossing"), ("vortex_riff", "Vortex Riff"),
    ("threefold_gate", "Threefold Gate"),
)
DETAILS = (
    ("first_bites", "First Bites", (212, 330, 825, 858)),
    ("the_key", "The Key", (251, 326, 862, 829)),
    ("vortex_riff", "Vortex Riff", (886, 210, 1734, 853)),
    ("threefold_gate", "Threefold Gate", (358, 235, 971, 770)),
)


def save(image, filename):
    image.save(filename, lossless=True, method=4)


def proof(frames, output):
    output.mkdir(exist_ok=True, parents=True)
    read = PLATES["read"]
    states = {}
    for key, title in MAPS:
        current = read(frames, key + "_current")
        state = json.loads((frames / (key + ".json")).read_text())
        states[key] = state
        if current.size != tuple(state["viewport"]) or state["pitch"] != 62:
            raise ValueError(f"{title} lost the native capture pitch")
        artist = current if key == "portal_crossing" else read(frames, key + "_concept")
        guide = current if key == "portal_crossing" else read(frames, key + "_boundary")
        save(artist, output / f"{key}-populated.webp")
        marked = PLATES["annotate"](guide, state)
        draw = ImageDraw.Draw(marked)
        for index, (column, row) in enumerate(state["plates"], 1):
            x = int(state["origin"][0]) + column * 62 + 31
            y = int(state["origin"][1]) + row * 62 + 31
            draw.ellipse((x-8, y-8, x+8, y+8), fill="#172622", outline="#ffe1a0", width=2)
            draw.text((x, y), str(index), anchor="mm", fill="#ffe1a0", font=PLATES["font"](12))
        save(marked, output / f"{key}-registered.webp")
    (output / "registrations.json").write_text(json.dumps(states, indent=2) + "\n")

    comparison = []
    overview = []
    for name, title, region in DETAILS:
        reference = read(frames, name + "_current").crop(region)
        candidate = read(frames, name + "_boundary").crop(region)
        comparison.append([(title + " / Current", reference), ("Prototype v2", candidate)])
        overview.append((title, read(frames, name + "_concept").crop(region)))
    save(PLATES["captioned"](comparison), output / "current-and-v2-at-1x.webp")
    save(PLATES["captioned"]([overview[:2], overview[2:]]), output / "four-maps-at-1x.webp")
    riff = [
        ("Vortex Riff / Intake", read(frames, "vortex_riff_intake")),
        ("Vortex Riff / Emergence", read(frames, "vortex_riff_emergence")),
    ]
    save(PLATES["captioned"]([riff]), output / "riff-transit-at-1x.webp")
    save(PLATES["captioned"]([
        [("First Bites / 650 × 1100", read(frames, "first_bites_650x1100")),
         ("Vortex Riff / 650 × 1100", read(frames, "vortex_riff_650x1100"))],
        [("First Bites / 1440 × 900", read(frames, "first_bites_1440x900")),
         ("Vortex Riff / 1440 × 900", read(frames, "vortex_riff_1440x900"))],
    ]), output / "viewport-checks.webp")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    proof(args.frames, args.output)
