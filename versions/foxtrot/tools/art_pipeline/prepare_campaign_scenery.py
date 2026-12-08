"""Bake the authored terrain and reusable scenery for Foxtrot's later campaign levels."""

import argparse

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

from map_registration import cover_painting, place_painting
from prepare_sluice_terrain import OUTPUT, PIXEL_SCALE, ROOT, validate

SOURCE = ROOT / "art/source/campaign-scenery-v1"
GROUND_SIZES = {"desert": (1360, 908), "snow": (1344, 896), "volcanic": (2688, 896)}
GROUND_COLORS = 48
PROP_REGIONS = ((0, 0, 136, 92), (136, 0, 72, 54))
ATLAS_SIZE = (208, 92)
LAVA_CROP = (580, 0, 764, 448)
LAVA_LIQUID = ROOT / "art/source/full-maps/volcanic-lava-liquid-v3.png"

# Trace raised forms and their contact shadows from the existing 496 px exterior tiles.
PROP_OUTLINES = {
    "desert": (
        [(126, 323), (132, 310), (148, 304), (176, 302), (188, 308), (196, 324),
         (209, 324), (218, 331), (217, 343), (205, 349), (188, 345), (178, 341),
         (145, 343), (129, 336)],
        [(25, 88), (35, 80), (27, 72), (55, 75), (62, 61), (75, 58), (80, 72),
         (92, 60), (98, 68), (90, 81), (105, 80), (110, 88), (93, 97),
         (112, 103), (105, 111), (54, 116), (37, 112)],
    ),
    "snow": (
        [(269, 215), (287, 199), (293, 178), (307, 147), (315, 133), (338, 120),
         (353, 116), (374, 115), (393, 125), (405, 145), (416, 173),
         (427, 195), (425, 214), (414, 220), (401, 229), (338, 229), (311, 220)],
        [(274, 291), (286, 280), (301, 273), (315, 269), (327, 277), (329, 286),
         (320, 291), (301, 295), (281, 301), (275, 298)],
    ),
    "volcanic": (
        [(254, 270), (264, 259), (277, 254), (294, 256), (305, 262), (310, 274),
         (307, 288), (320, 289), (326, 299), (325, 307), (315, 316),
         (299, 319), (288, 310), (276, 307), (263, 299), (255, 288)],
        [(259, 57), (267, 49), (278, 44), (293, 45), (301, 52), (303, 63),
         (311, 65), (310, 74), (301, 80), (282, 79), (265, 75)],
    ),
}


def logical_size(size):
    return tuple(dimension // PIXEL_SCALE for dimension in size)


def sample_snow(painting, size):
    # Center the canyon on the two-column gap using the same scale on both axes.
    scale = 641 / (714.5 * PIXEL_SCALE)
    offset = (0, (size[1] - painting.height * scale) / 2)
    return place_painting(painting, size, scale, offset)


def sample_volcanic(painting, size):
    mid = painting.height // 2
    width, height = panel_size = (size[0] // 2, size[1])
    west = cover_painting(painting.crop((0, 0, painting.width, mid)), panel_size)
    east = cover_painting(painting.crop((0, mid, painting.width, painting.height)), panel_size)
    # Feather only the center of the lava current. Both banks stay outside the join.
    for step in range(24):
        west_column = west.crop((width - step - 1, 0, width - step, height))
        east_column = east.crop((step, 0, step + 1, height))
        weight = 0.5 * (1.0 - step / 24)
        west.paste(Image.blend(west_column, east_column, weight), (width - step - 1, 0))
        east.paste(Image.blend(east_column, west_column, weight), (step, 0))
    panorama = Image.new("RGB", size)
    panorama.paste(west, (0, 0))
    panorama.paste(east, (width, 0))
    return panorama


def render_ground(biome, painting):
    size = GROUND_SIZES[biome]
    target = logical_size(size)
    if biome == "snow":
        ground = sample_snow(painting, target)
    elif biome == "volcanic":
        ground = sample_volcanic(painting, target)
    else:
        ground = cover_painting(painting, target)
        ground = ImageEnhance.Color(ground).enhance(0.82)
        ground = ImageEnhance.Brightness(ground).enhance(0.94)
    indexed = ground.quantize(colors=GROUND_COLORS, dither=Image.Dither.NONE)
    return indexed.resize(size, Image.Resampling.NEAREST)


def bake_ground(biome, painting):
    render_ground(biome, painting).save(OUTPUT / f"{biome}-campaign-ground.png", optimize=True)


def bake_scenery(biome, exterior):
    atlas = Image.new("RGBA", ATLAS_SIZE)
    for outline, (x, y, width, height) in zip(PROP_OUTLINES[biome], PROP_REGIONS):
        alpha = Image.new("L", exterior.size)
        ImageDraw.Draw(alpha).polygon(outline, fill=255)
        sprite = exterior.copy()
        sprite.putalpha(alpha)
        sprite = sprite.crop(alpha.getbbox())
        width_px, height_px = logical_size((width, height))
        sprite = ImageOps.contain(sprite, (width_px - 2, height_px - 2), Image.Resampling.NEAREST)
        canvas = Image.new("RGBA", (width_px, height_px))
        canvas.paste(sprite, ((width_px - sprite.width) // 2, (height_px - sprite.height) // 2))
        atlas.paste(canvas.resize((width, height), Image.Resampling.NEAREST), (x, y))
    atlas.save(OUTPUT / f"{biome}-campaign-props.png", optimize=True)


def volcanic_lava_coverage():
    size = GROUND_SIZES["volcanic"]
    with Image.open(LAVA_LIQUID) as coverage:
        if coverage.mode != "L" or coverage.size != logical_size(size):
            raise ValueError("Lava coverage must match the volcanic painting's 2 × 2 pixel grid.")
        return coverage.resize(size, Image.Resampling.NEAREST)


def check():
    for biome, size in GROUND_SIZES.items():
        ground_path = OUTPUT / f"{biome}-campaign-ground.png"
        with Image.open(ground_path) as ground:
            validate(ground.convert("RGB"), size, GROUND_COLORS, ground_path.name)
        with Image.open(OUTPUT / f"{biome}-campaign-props.png") as atlas:
            if atlas.mode != "RGBA" or atlas.size != ATLAS_SIZE:
                raise ValueError(f"{biome} scenery needs the registered RGBA atlas dimensions.")
            sampled = atlas.resize(logical_size(ATLAS_SIZE), Image.Resampling.NEAREST)
            if ImageChops.difference(atlas, sampled.resize(ATLAS_SIZE, Image.Resampling.NEAREST)).getbbox(alpha_only=False):
                raise ValueError(f"{biome} scenery must use aligned 2 × 2 native pixels.")
            alpha = atlas.getchannel("A")
            if {value for _, value in alpha.getcolors()} != {0, 255}:
                raise ValueError(f"{biome} scenery requires hard transparency.")
            for x, y, width, height in PROP_REGIONS:
                if alpha.crop((x, y, x + width, y + height)).getbbox() is None:
                    raise ValueError(f"{biome} scenery atlas contains an empty prop region.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Validate existing runtime textures.")
    args = parser.parse_args()
    if not args.check:
        for biome in GROUND_SIZES:
            with Image.open(SOURCE / f"{biome}.png") as painting:
                bake_ground(biome, painting.convert("RGB"))
            with Image.open(OUTPUT / f"{biome}-terrain-exterior.png") as exterior:
                bake_scenery(biome, exterior.convert("RGBA"))
    check()
    print("Verified the authored terrain and scenery for The Key, Portal Crossing, and Vortex Riff.")


if __name__ == "__main__":
    main()
