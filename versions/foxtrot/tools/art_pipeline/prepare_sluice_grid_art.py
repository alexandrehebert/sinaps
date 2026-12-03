#!/usr/bin/env python3
"""Cut the fixed-grid east–south–west artwork while retaining its board coordinates."""

import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw
from register_full_snake_art import FOXTROT, SIZE, matte_for

ART = FOXTROT / "art/source/sluice-b-full-snake-turns-v23"
APPROVED = FOXTROT / "art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png"
BOARD = 495
BOARD_PAD = 17

# Raw-image positions are in the 495px board raster. Single-panel sources
# are reduced to that exact tile pitch before the painted silhouette is cut.
POSES = {
    "straight-east": (APPROVED, 0, (58, 97, 407, 274), (0, 0),
        (91, 109), (309, 222), (311, 232),
        [(292,157),(412,157),(411,267),(337,268),(316,239),(307,211),(291,205)]),
    "east-to-south-02": (ART / "east-south.png", 1, (59,111,406,266), (4,2),
        (86,125), (304,223), (300,231),
        [(284,155),(406,155),(406,267),(329,267),(310,240),(300,217),(283,207)]),
    "east-to-south-03": (ART / "east-south.png", 2, (58,126,415,269), (1,2),
        (91,144), (312,224), (314,231),
        [(297,163),(414,163),(414,269),(342,268),(322,243),(313,219),(294,205)]),
    "east-to-south-04": (ART / "east-south-late.png", None, (83,191,384,307), (2,5),
        (90,200), (321,221), (347,259),
        [(300,251),(315,240),(327,227),(337,220),(355,219),(383,231),(383,307),(301,307)]),
    "straight-south": (APPROVED, 2, (61,189,405,400), (0,0),
        (83,224), (349,286), (347,337),
        [(291,300),(308,300),(323,290),(337,283),(360,284),(378,292),(396,314),(396,401),(292,401)]),
    "south-to-west-02": (ART / "south-west.png", 1, (151,200,394,426), (0,-1),
        (177,227), (345,324), (347,386),
        [(298,345),(312,333),(326,324),(348,322),(367,329),(383,345),(385,431),(293,431)]),
    "south-to-west-03": (ART / "south-west.png", 2, (151,200,382,433), (0,-1),
        (177,226), (347,350), (340,391),
        [(269,365),(288,350),(301,342),(327,337),(343,341),(350,353),(356,366),
         (369,362),(374,374),(362,384),(354,410),(329,432),(279,432),(269,405)]),
    "south-to-west-04": (ART / "south-west-late.png", None, (221,196,367,431), (3,4),
        (233,222), (336,387), (322,398),
        [(244,349),(267,342),(300,339),(309,350),(323,363),(332,359),(338,367),
         (335,380),(326,390),(323,403),(313,426),(244,430)]),
    "straight-west": (APPROVED, 5, (64,102,384,384), (0,0),
        (332,108), (173,335), (161,340),
        [(77,300),(94,281),(118,270),(144,271),(159,281),(171,294),(183,295),
         (193,305),(190,317),(183,323),(171,350),(158,375),(128,371),(78,339)]),
}
SCARF_MATTES = {
    "south-to-west-02": [(307,362),(321,369),(352,370),(369,357),(379,355),(382,365),
                         (373,372),(367,390),(337,413),(322,399),(311,379)],
    "south-to-west-03": [(303,390),(335,388),(356,376),(360,365),(369,365),(371,376),
                         (362,384),(355,400),(329,425),(312,410)],
}

ROUTE = (
    ("east-to-south", "straight-east", "straight-south"),
    ("south-to-west", "straight-south", "straight-west"),
)


def offset(point, shift):
    return tuple(value + delta for value, delta in zip(point, shift))


def isolate(source, box, scarf=()):
    painting = source.crop(box).convert("RGBA")
    seeds = Image.new("L", painting.size)
    # The olive ink and cream paint are distinguishable from copper grout.
    # Hand traced cloth boundaries preserve the one place the amber paint
    # can touch similarly colored tiles or the painted purple-brown shadow.
    seeds.putdata([255 if r < 50 or (r - g < 20 and g < 180 and b < 150)
                   or (r > 166 and r - g < 57 and b > 91 and g > 120) else 0
                   for r, g, b, _ in painting.getdata()])
    if scarf:
        points = [offset(point, (-box[0], -box[1])) for point in scarf]
        ImageDraw.Draw(seeds).polygon(points, fill=255)
    painting.putalpha(seeds)
    silhouette = matte_for(painting)
    ImageDraw.floodfill(silhouette, (0, 0), 127)
    painting.putalpha(silhouette.point([255] * 127 + [0] + [255] * 128))
    return painting


def panel(file, cell):
    image = Image.open(file)
    if cell is None:
        return image.resize((BOARD, BOARD), Image.Resampling.NEAREST)
    x, y = 9 + 512 * (cell % 3), 9 + 512 * (cell // 3)
    return image.crop((x, y, x + BOARD, y + BOARD))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mattes", type=Path)
    parser.add_argument("full", type=Path)
    args = parser.parse_args()
    args.mattes.mkdir(parents=True, exist_ok=True)
    args.full.mkdir(parents=True, exist_ok=True)
    annotations = {}
    gallery = {}
    for key, (file, cell, box, shift, tail, collar, socket, mask) in POSES.items():
        art = isolate(panel(file, cell), box, SCARF_MATTES.get(key, ()))
        tile = Image.new("RGBA", (BOARD, BOARD))
        tile.alpha_composite(art, offset(box[:2], shift))
        tile.save(args.mattes / f"{key}.png")
        annotations[key] = {"sheet": key, "board_locked": True, "tail": offset(tail, shift),
            "collar": offset(collar, shift), "socket": offset(socket, shift),
            "head_mask": [offset(point, shift) for point in mask]}
        full = Image.new("RGBA", (SIZE, SIZE))
        full.alpha_composite(tile, (BOARD_PAD, BOARD_PAD))
        gallery[key] = full
    for turn, start, finish in ROUTE:
        for index, key in enumerate([start, *(f"{turn}-{pose:02d}" for pose in (2, 3, 4)), finish], 1):
            gallery[key].save(args.full / f"{turn}-{index:02d}.png")
    (args.mattes / "route-registration.json").write_text(json.dumps(annotations, indent=2) + "\n")


if __name__ == "__main__":
    main()
