"""Assemble the rendered feasibility comparisons at native pixel pitch."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent
PLATES = runpy.run_path(str(ROOT.parents[1] / "forest-pilot-v1" / "review-v2" / "build-plates.py"))
MAPS = (("first_bites", "First Bites"), ("portal_crossing", "Portal Crossing"))


def read_layout(frames, frame):
    return json.loads((frames / f"{frame}.json").read_text())


def asset(directory, name):
    with Image.open(directory / f"{name}.png") as source:
        return source.convert("RGBA")


def on_paper(image):
    paper = Image.new("RGBA", image.size, "#574e44")
    return Image.alpha_composite(paper, image).convert("RGB")


def save_plate(output, name, rows):
    PLATES["captioned"](rows).save(output / f"{name}.webp", lossless=True, method=4)


def board_crop(image, layout, rect):
    x, y = map(int, layout["origin"])
    return image.crop(tuple(value + (x, y)[index % 2] for index, value in enumerate(rect)))


def prepare(frames, layers, output):
    output.mkdir(parents=True, exist_ok=True)
    clean, marked, depth, motion = [], [], [], []
    sizes = [[], []]
    measurements = {}
    for key, title in MAPS:
        base = key + "_populated"
        image = PLATES["read"](frames, base)
        layout = read_layout(frames, base)
        previous = json.loads((ROOT.parent / "review" / f"{key}-registration.json").read_text())
        for field in ("origin", "viewport", "pitch", "walkable", "door", "key", "blue", "amber", "food", "head"):
            if layout[field] != previous[field]:
                raise ValueError(f"{key} changed its baseline {field}")
        clean.append((title, image))
        grid = PLATES["annotate"](image, layout)
        foot_x, foot_y = (int(a) + int(b) for a, b in zip(layout["origin"], layout["foot"]))
        draw = ImageDraw.Draw(grid)
        draw.ellipse((foot_x - 5, foot_y - 5, foot_x + 5, foot_y + 5), outline="#fff2bb", width=2)
        draw.line((foot_x - 22, foot_y, foot_x - 7, foot_y), fill="#fff2bb", width=2)
        draw.text((foot_x - 25, foot_y), "Fern root", anchor="rm", fill="#fff2bb", font=PLATES["font"](15))
        marked.append((title, grid))
        depth.append([
            (label, PLATES["read"](frames, key + "_" + pose))
            for label, pose in [(title.split()[0] + " / Whole rear", "whole_rear"),
                                ("Whole front", "whole_front"), ("Existing mask", "existing_clip"),
                                ("Scenery-only clip", "sections")]
        ])
        checkpoints = []
        for index, phase in enumerate(("Near reach enters", "Near reach lengthens", "Both reaches visible")):
            frame = key + "_motion_" + str(index)
            moving = PLATES["read"](frames, frame)
            moving_layout = read_layout(frames, frame)
            area = (-115, layout["foot"][1] - 120, 257, layout["foot"][1] + 85)
            checkpoints.append((title + " / " + phase, board_crop(moving, moving_layout, area)))
        motion.append(checkpoints)
        sizes[0].append((title + " / 1440 × 900", PLATES["read"](frames, key + "_wide")))
        sizes[1].append((title + " / 980 × 1100", PLATES["read"](frames, key + "_tall")))
        measurements[key] = read_layout(frames, key + "_depth")
        measurements[key]["motion_stations"] = [
            read_layout(frames, key + "_motion_" + str(index))["station"] for index in range(3)
        ]

    river = []
    for label, checkpoint in (("Intake", "intake"), ("Emergence", "emergence"), ("Tail clear", "tail_clear")):
        frame = "portal_crossing_" + checkpoint
        image = PLATES["read"](frames, frame)
        river.append((label, board_crop(image, read_layout(frames, frame), (190, 30, 770, 339))))
    terrain_info = json.loads((layers / "production-layout.json").read_text())
    channel_bounds = terrain_info["maps"]["portal_crossing"]["riverbank_bounds"]
    left, top, right, _ = channel_bounds
    river_area = (left - 12, 435, right + 24, 705)
    soil = asset(layers, "portal-crossing-soil").crop(river_area)
    channel_layer = Image.new("RGBA", asset(layers, "portal_crossing").size)
    channel_layer.paste(asset(layers, "portal-crossing-riverbank"), (left, top))
    channel = channel_layer.crop(river_area)
    combined = Image.alpha_composite(soil, channel).convert("RGB")
    fern_preview = [
        (name, on_paper(asset(layers, layer)))
        for name, layer in [("Contact", "fern-contact"), ("Back fronds", "fern-back"),
                            ("Foreground fronds", "fern-front"), ("Cover alpha", "fern-cover")]
    ]
    ownership = [fern_preview, [("Soil ownership", on_paper(soil)),
                               ("River and banks", on_paper(channel)), ("Recomposed at 1×", combined)]]

    for name, rows in (
        ("map-pair", [clean]), ("registered-pair", [marked]),
        ("depth-ab", depth), ("moving-pair", motion), ("wide-and-tall", sizes),
        ("portal-bank-motion", [river]), ("source-layers", ownership),
    ):
        save_plate(output, name, rows)
    (output / "layer-measurements.json").write_text(json.dumps({
        "layouts": terrain_info, "rendered": measurements,
    }, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("layers", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    prepare(args.frames, args.layers, args.output)
