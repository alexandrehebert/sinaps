#!/usr/bin/env python3
"""Trim the registered profile sprites at the underside of each jaw."""

from shutil import copyfile

from PIL import Image, ImageChops, ImageDraw

from register_layered_heads import OUTPUT as SOURCE


OUTPUT = SOURCE.with_name("sluice-layered-heads-v2")
JAW_EDGES = {
    "left": [(26, 77), (35, 77), (45, 75), (57, 74), (65, 71),
             (73, 68), (84, 64), (95, 64)],
    "right": [(55, 59), (68, 65), (76, 70), (84, 72), (93, 73),
              (105, 74), (112, 77), (123, 76)],
}


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    jaws = {f"{direction}-skin.png": edge for direction, edge in JAW_EDGES.items()}
    for path in sorted(SOURCE.glob("*.png")):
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
        skin.save(OUTPUT / path.name)


if __name__ == "__main__":
    main()
