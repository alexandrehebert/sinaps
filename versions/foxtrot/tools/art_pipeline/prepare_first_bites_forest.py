"""Bake the authored First Bites floor and its reusable scenery sprites."""

import argparse

from PIL import Image, ImageChops, ImageDraw

from prepare_sluice_terrain import OUTPUT, PIXEL_SCALE, ROOT, validate

SOURCE = ROOT / "art/source/first-bites-forest-v1"
GROUND = OUTPUT / "forest-first-bites.png"
SCENERY = OUTPUT / "forest-clearing-props.png"
GROUND_SIZE = (1360, 908)
GROUND_COLORS = 40
SCENERY_SIZE = (252, 76)

# Source crops and silhouette cuts, followed by the native atlas rectangles.
PROPS = (
    (
        (367, 382, 532, 481),
        [(13, 61), (16, 47), (38, 25), (56, 15), (76, 8), (105, 8),
         (117, 15), (129, 27), (134, 45), (128, 53), (147, 56), (157, 65),
         (159, 79), (149, 88), (130, 91), (109, 87), (103, 76), (69, 79),
         (37, 75), (22, 71)],
        (0, 0, 124, 76),
    ),
    (
        (930, 408, 1030, 476),
        [(18, 33), (27, 22), (39, 14), (65, 12), (75, 16), (83, 24),
         (89, 39), (82, 47), (69, 52), (42, 52), (22, 47), (17, 42)],
        (124, 0, 64, 46),
    ),
    (
        (380, 674, 478, 746),
        [(11, 40), (20, 32), (33, 28), (41, 31), (42, 22), (52, 13),
         (60, 14), (61, 29), (74, 30), (86, 39), (89, 53), (77, 52),
         (63, 48), (61, 59), (49, 66), (40, 61), (32, 48), (21, 49)],
        (188, 0, 64, 46),
    ),
)


def bake_scenery(original):
    atlas = Image.new("RGBA", SCENERY_SIZE)
    for crop, outline, (x, y, width, height) in PROPS:
        sprite = original.crop(crop)
        alpha = Image.new("L", sprite.size)
        ImageDraw.Draw(alpha).polygon(outline, fill=255)
        logical_size = (width // PIXEL_SCALE, height // PIXEL_SCALE)
        sprite = sprite.resize(logical_size, Image.Resampling.NEAREST)
        sprite = sprite.quantize(colors=20, dither=Image.Dither.NONE).convert("RGBA")
        sprite.putalpha(alpha.resize(logical_size, Image.Resampling.NEAREST))
        atlas.paste(sprite.resize((width, height), Image.Resampling.NEAREST), (x, y))
    return atlas


def check():
    with Image.open(GROUND) as ground:
        validate(ground.convert("RGB"), GROUND_SIZE, GROUND_COLORS, GROUND.name)
    with Image.open(SCENERY) as atlas:
        if atlas.mode != "RGBA" or atlas.size != SCENERY_SIZE:
            raise ValueError("The forest scenery atlas must match its registered RGBA canvas.")
        logical = atlas.resize((SCENERY_SIZE[0] // 2, SCENERY_SIZE[1] // 2), Image.Resampling.NEAREST)
        restored = logical.resize(SCENERY_SIZE, Image.Resampling.NEAREST)
        if ImageChops.difference(atlas, restored).getbbox(alpha_only=False):
            raise ValueError("The forest scenery atlas must use aligned 2 × 2 native pixels.")
        alpha = atlas.getchannel("A")
        if {value for _, value in alpha.getcolors()} != {0, 255}:
            raise ValueError("The forest scenery atlas requires fully opaque or transparent pixels.")
        for _, _, (x, y, width, height) in PROPS:
            if alpha.crop((x, y, x + width, y + height)).getbbox() is None:
                raise ValueError("Each forest scenery region must contain a sprite.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Validate the existing runtime textures.")
    args = parser.parse_args()
    if not args.check:
        with Image.open(SOURCE / "forest-retouch.png") as painting:
            logical_size = tuple(span // PIXEL_SCALE for span in GROUND_SIZE)
            ground = painting.convert("RGB").resize(logical_size, Image.Resampling.NEAREST)
            ground = ground.quantize(colors=GROUND_COLORS, dither=Image.Dither.NONE)
            ground.resize(GROUND_SIZE, Image.Resampling.NEAREST).save(GROUND, optimize=True)
        with Image.open(SOURCE / "forest.png") as original:
            bake_scenery(original.convert("RGB")).save(SCENERY, optimize=True)
    check()
    print("Verified the First Bites ground painting and forest scenery atlas.")


if __name__ == "__main__":
    main()
