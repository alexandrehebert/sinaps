"""Build the same-scale design board and grid evidence from the Web capture."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent
PLATES = runpy.run_path(str(ROOT.parents[2] / "forest-pilot-v1/review-v2/build-plates.py"))
NAMES = ("Willow", "Flint", "Limestone", "Bramble", "Lichen")


def build(frames):
    layout = json.loads((frames / "first_bites.json").read_text())
    rig = json.loads((frames / "rig.json").read_text())
    if rig["pitch"] != 62 or rig["occupied_head_first"] != [[6, 6], [5, 6], [4, 6], [4, 7]]:
        raise ValueError("Unexpected held route in the exported pose")
    head_x, head_y = rig["head_cell_center"]
    if rig["posed_socket"] != [head_x - rig["pitch"] / 2, head_y]:
        raise ValueError("Held cel's posed socket missed its stock half-step trailing position")
    output = ROOT / "rig-review"
    output.mkdir(exist_ok=True)
    read = PLATES["read"]
    names = [(name, name.lower()) for name in NAMES]
    portraits = [(title, read(frames, file).crop((510, 580, 762, 755))) for title, file in names]
    PLATES["captioned"]([portraits[:3], portraits[3:]]).save(
        output / "five-bandana-fits.webp", lossless=True, method=4,
    )
    grid = Image.new("RGBA", tuple(layout["viewport"]))
    draw = ImageDraw.Draw(grid)
    x, y = map(int, layout["origin"])
    pitch = int(layout["pitch"])
    columns, rows = len(layout["walkable"][0]), len(layout["walkable"])
    line = (207, 244, 233, 121)
    for column, row in reversed(rig["occupied_head_first"]):
        left, top = x + column * pitch, y + row * pitch
        draw.rectangle((left, top, left + pitch, top + pitch), fill=(123, 182, 151, 46))
        center = (left + pitch // 2, top + pitch // 2)
        draw.ellipse((center[0] - 3, center[1] - 3, center[0] + 3, center[1] + 3), fill="#fff4d1")
    for col in range(columns + 1):
        left = x + col * pitch
        draw.line((left, y, left, y + rows * pitch), fill=line)
    for row in range(rows + 1):
        top = y + row * pitch
        draw.line((x, top, x + columns * pitch, top), fill=line)

    candidate = read(frames, "willow").convert("RGBA")
    candidate.alpha_composite(grid)
    baseline = read(frames, "baseline").convert("RGBA")
    baseline.alpha_composite(grid)
    rig_x, rig_y = rig["posed_socket"]
    for image in (candidate, baseline):
        marker = ImageDraw.Draw(image)
        marker.ellipse((rig_x - 6, rig_y - 6, rig_x + 6, rig_y + 6), outline="#ffe7a8", width=2)
    area = (490, 568, 795, 799)
    PLATES["captioned"]([[
        ("Willow / legal cells and head socket", candidate.crop(area).convert("RGB")),
        ("Current rig / same cells and socket", baseline.crop(area).convert("RGB")),
    ]]).save(output / "route-and-socket.webp", lossless=True, method=4)
    for _, file in names:
        read(frames, file).save(output / f"{file}-full-map.webp", lossless=True, method=4)
    (output / "rig.json").write_text(json.dumps(rig, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    build(parser.parse_args().frames)
