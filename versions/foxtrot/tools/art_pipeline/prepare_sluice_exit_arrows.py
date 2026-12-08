"""Paint the exit cues on the full-map grid and extract their runtime layers."""

import numpy as np
from PIL import Image, ImageDraw

from prepare_playable_boundary_paint import MAPS, RUNTIME

SOURCE = MAPS / "exit-arrows-v4"
SIZE = (48, 48)

# Paint contours at half resolution. Transparent chips show the original ground.
PAINT = {
    "forest": [
        ("#c2a063", [(3, 13), (11, 5), (12, 5), (20, 13), (17, 14), (13, 11),
                     (13, 19), (10, 19), (10, 11), (6, 14)]),
        ("#e4be7d", [(5, 12), (11, 6), (13, 7), (11, 7), (7, 12)]),
        ("#aa814e", [(17, 12), (19, 13), (17, 13), (13, 10), (13, 16), (12, 17), (12, 10)]),
        ("#00000000", [(10, 17), (11, 17), (10, 18)]),
    ],
    "desert": [
        ("#8c6244", [(2, 13), (10, 5), (13, 5), (21, 13), (16, 14),
                     (15, 18), (8, 18), (8, 14)]),
        ("#e9bc81", [(4, 13), (11, 6), (13, 6), (19, 13), (14, 11), (14, 17), (9, 17), (9, 11)]),
        ("#c89661", [(14, 8), (19, 13), (14, 11), (14, 17), (13, 17), (13, 8)]),
    ],
    "snow": [
        ("#507da2", [(3, 13), (12, 4), (20, 12), (17, 14), (14, 12), (12, 19),
                     (9, 18), (10, 12), (6, 14)]),
        ("#a2d6eb", [(5, 12), (12, 5), (18, 12), (13, 10), (12, 17), (10, 17), (11, 10)]),
        ("#d3edf5", [(6, 11), (12, 5), (12, 7), (9, 10)]),
    ],
    "volcanic": [
        ("#9c503f", [(3, 13), (8, 8), (10, 8), (12, 5), (20, 13), (16, 14),
                     (13, 11), (13, 18), (10, 18), (10, 11), (6, 14)]),
        ("#de8955", [(5, 12), (8, 9), (11, 8), (12, 6), (17, 11), (13, 9),
                     (12, 11), (12, 17), (11, 17), (11, 10)]),
        ("#00000000", [(12, 13), (13, 13), (13, 14)]),
    ],
    "urban": [
        ("#dfc387", [(4, 12), (11, 5), (12, 5), (19, 12), (17, 14), (13, 10),
                     (13, 18), (10, 18), (10, 10), (6, 14)]),
        ("#aa8b62", [(14, 8), (18, 12), (17, 13), (12, 9), (12, 18), (11, 18), (11, 8)]),
        ("#00000000", [(5, 12), (6, 12), (5, 13)]),
    ],
    "sea": [
        ("#c3c7ae", [(3, 13), (10, 6), (13, 6), (20, 13), (17, 14), (13, 11),
                     (13, 18), (10, 18), (10, 11), (6, 14)]),
        ("#e1dfbf", [(5, 12), (10, 7), (13, 7), (10, 8), (7, 11)]),
        ("#00000000", [(9, 15), (13, 15), (12, 16)]),
    ],
    "tropical": [
        ("#8fa756", [(2, 13), (9, 7), (12, 5), (15, 7), (21, 13), (17, 14),
                     (13, 11), (13, 18), (10, 19), (10, 11), (6, 14)]),
        ("#c4c678", [(5, 12), (9, 8), (12, 6), (13, 7), (10, 9), (8, 12)]),
        ("#64814a", [(13, 8), (17, 11), (19, 13), (16, 12), (12, 9), (12, 17), (11, 18), (11, 9)]),
    ],
    "temple": [
        ("#687c54", [(3, 13), (11, 5), (12, 5), (20, 13), (17, 14), (14, 11),
                     (14, 17), (11, 19), (9, 17), (9, 11), (6, 14)]),
        ("#94bb87", [(5, 13), (11, 6), (12, 6), (18, 13), (12, 10), (12, 17),
                     (11, 18), (10, 17), (10, 10)]),
        ("#c4cb8d", [(6, 12), (11, 6), (12, 6), (12, 7), (9, 10)]),
    ],
}


def paint_in_map(base, biome, center, name):
    # The preview shows a representative visible point of the northward sweep.
    left, top = (value - size // 2 for value, size in zip(center, SIZE))
    bounds = (left, top, left + SIZE[0], top + SIZE[1])
    layer = Image.new("RGBA", (base.width // 2, base.height // 2))
    brush = ImageDraw.Draw(layer)
    for color, points in PAINT[biome]:
        brush.polygon([(left // 2 + x, top // 2 + y) for x, y in points], fill=color)
    layer = layer.resize(base.size, Image.Resampling.NEAREST)
    mask = layer.crop(bounds)
    display = (left, top + 4, left + SIZE[0], top + 4 + SIZE[1])
    ground = np.asarray(base.crop(display).convert("RGB"), dtype=np.float32) / 255.0
    coverage = np.asarray(mask.getchannel("A"), dtype=np.float32) / 255.0
    padded = np.pad(coverage, ((2, 2), (0, 0)))
    relief = (padded[:-4] - padded[4:]) * 0.16
    headroom = 1.0 / np.maximum(ground.max(axis=2), 0.001) - 1.0
    light = np.minimum(0.36 + relief, np.maximum(0.0, headroom))
    floor_color = ground * (1.0 + coverage * light)[:, :, None]
    preview = Image.fromarray(np.uint8(np.clip(floor_color, 0, 1) * 255 + 0.5))
    base.paste(preview, display[:2])
    base.convert("RGB").save(SOURCE / f"{name}.webp", lossless=True)
    return mask


def main():
    campaign = {}
    first_bites = Image.open(MAPS / "first-bites-moss-altars-v1/registered.webp").convert("RGBA")
    open_door = Image.open(MAPS / "first-bites-expanded/larger-stones-open.webp").convert("RGBA")
    doorway = (616, 144, 744, 246)
    first_bites.paste(open_door.crop(doorway), doorway[:2])
    campaign["forest"] = paint_in_map(first_bites, "forest", (680, 276), "first-bites")
    threefold = Image.open(MAPS / "biome-campaign/threefold-gate-v7/sluice_threefold_gate-open.webp").convert("RGBA")
    campaign["temple"] = paint_in_map(threefold, "temple", (832, 296), "threefold-gate")

    court = {}
    for biome in PAINT:
        base = Image.open(MAPS / f"painted-boundaries/{biome}-court.webp").convert("RGBA")
        court[biome] = paint_in_map(base, biome, (768, 328), f"{biome}-court")

    for biome in PAINT:
        sprite = campaign.get(biome, court[biome])
        sprite.save(RUNTIME / f"{biome}-exit-arrow.png", optimize=True)


if __name__ == "__main__":
    main()
