#!/usr/bin/env python3
"""Trim the registered head sprites at the underside of each jaw."""

from argparse import ArgumentParser
from shutil import copyfile

from PIL import Image, ImageChops, ImageDraw

from register_layered_heads import OUTPUT as SOURCE, ROOT
from retouch_sluice_muzzle import IDLE_NOSTRILS, accent_nostrils, retouch_cream


OUTPUT = ROOT / "game/sluice/art/heads"
JAW_EDGES = {
    "left": [(26, 77), (35, 77), (45, 75), (57, 74), (65, 71),
             (73, 68), (84, 64), (95, 64)],
    "right": [(55, 59), (68, 65), (76, 70), (84, 72), (93, 73),
              (105, 74), (112, 77), (123, 76)],
    "down": [(14, 76), (22, 88), (29, 92), (36, 95), (44, 97), (60, 97),
             (67, 96), (74, 94), (83, 90), (90, 81)],
    "down-right": [(76, 66), (83, 70), (90, 73), (96, 74), (104, 76),
                   (114, 77), (122, 79), (128, 78)],
    "down-left": [(21, 79), (32, 79), (42, 78), (48, 77), (55, 75),
                  (62, 72), (68, 69), (75, 65)],
    "up": [(19, 54), (26, 59), (34, 62), (44, 64), (54, 64),
           (63, 61), (70, 57)],
    "up-left": [(20, 54), (30, 58), (40, 61), (51, 62), (61, 60), (70, 55)],
    "up-right": [(5, 49), (9, 55), (14, 58), (19, 60), (25, 62),
                 (34, 64), (43, 65), (55, 64), (64, 61), (72, 56)],
}


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--facing", choices=JAW_EDGES, action="append",
                        help="Trim only this head facing. Repeat for multiple facings.")
    args = parser.parse_args()
    OUTPUT.mkdir(parents=True, exist_ok=True)
    jaws = {f"{direction}-skin.png": edge for direction, edge in JAW_EDGES.items()}
    inputs = ([SOURCE / f"{facing}-skin.png" for facing in args.facing]
              if args.facing else sorted(SOURCE.glob("*.png")))
    for path in inputs:
        if path.name not in jaws:
            copyfile(path, OUTPUT / path.name)
            continue
        with Image.open(path) as original:
            skin = original.convert("RGBA")
        edge = jaws[path.name]
        cut = Image.new("L", skin.size)
        ImageDraw.Draw(cut).polygon([*edge, (edge[-1][0], skin.height - 1),
                                     (edge[0][0], skin.height - 1)], fill=255)
        skin.putalpha(ImageChops.subtract(skin.getchannel("A"), cut))
        facing = path.stem.removesuffix("-skin")
        retouch_cream(skin, facing)
        accent_nostrils(skin, IDLE_NOSTRILS.get(facing, ()))
        skin.save(OUTPUT / path.name)


if __name__ == "__main__":
    main()
