"""Author First Bites leaf sway and low fog against the full forest composition."""

import argparse
from math import exp, hypot, pi, sin

from PIL import Image, ImageDraw, ImageFilter

from prepare_biome_map_doors import FOREST_CLOSED_MAP, FULL_MAPS
from prepare_first_bites_ambience import OUTPUT, native, place, shade

CEL = (54, 44)
FRAME_COUNT = 13
# Native crop origin, fixed stem socket inside the crop, and the leaf silhouette bounds.
PLANTS = (
    ((136, 384), (54, 43), (13, 15, 90, 61)),
    ((1092, 438), (51, 30), (29, 10, 80, 54)),
    ((160, 792), (51, 48), (23, 18, 90, 73)),
    ((1140, 670), (55, 43), (11, 15, 85, 65)),
)


def lift_leaves(ground, origin, root, limits):
    box = tuple(coordinate // 2 for coordinate in origin)
    patch = ground.crop((*box, box[0] + CEL[0], box[1] + CEL[1]))
    leaves = Image.new("RGBA", CEL)
    soil = Image.new("RGBA", CEL)
    mask = Image.new("L", CEL)
    left, top, right, bottom = (coordinate // 2 for coordinate in limits)
    for y in range(top, bottom + 1):
        for x in range(left, right + 1):
            red, green, blue = patch.getpixel((x, y))[:3]
            if green >= red - 10 and green >= 66 and green >= blue + 23:
                mask.putpixel((x, y), 255)

    # Keep only the chosen plant, including leaves attached across diagonal pixels.
    search = mask.filter(ImageFilter.MaxFilter(3))
    start = min(
        ((x, y) for y in range(top, bottom + 1) for x in range(left, right + 1)
         if mask.getpixel((x, y))),
        key=lambda pixel: hypot(pixel[0] - root[0] / 2, pixel[1] - root[1] / 2),
    )
    ImageDraw.floodfill(search, start, 128)
    for y in range(CEL[1]):
        for x in range(CEL[0]):
            if mask.getpixel((x, y)) and search.getpixel((x, y)) == 128:
                leaves.putpixel((x, y), patch.getpixel((x, y)))

    # Keep the ground contact shadow. Fill the revealed paint from nearby soil,
    # excluding green pixels from other plants and moss.
    samples = [(x, y, patch.getpixel((x, y)))
               for y in range(CEL[1]) for x in range(CEL[0])
               if not mask.getpixel((x, y)) and patch.getpixel((x, y))[0] > patch.getpixel((x, y))[1] + 10]
    for y in range(top, bottom + 1):
        for x in range(left, right + 1):
            if leaves.getpixel((x, y))[3]:
                _, _, color = min(samples, key=lambda point: (point[0] - x) ** 2 + (point[1] - y) ** 2)
                soil.putpixel((x, y), color)
    return leaves, soil


def leaf_cel(leaves, soil, root, phase, reach_scale=1.0, travel_scale=1.0):
    root_x, root_y = (coordinate / 2 for coordinate in root)
    bent = soil.copy()
    for y in range(leaves.height):
        for x in range(leaves.width):
            dx, dy = x - root_x, y - root_y
            # The petioles fan around the socket. Outer lobes flex more and
            # the two sides lift and settle at slightly different rates.
            tip = min(1.0, hypot(dx, dy) / (19.0 * reach_scale)) ** 1.5
            reach = max(-1.0, min(1.0, dx / (17.0 * reach_scale)))
            source = (
                round(x - phase * tip * (1.65 - 0.45 * reach) * travel_scale),
                round(y + phase * tip * (1.30 * reach - 0.25) * travel_scale),
            )
            if 0 <= source[0] < leaves.width and 0 <= source[1] < leaves.height:
                color = leaves.getpixel(source)
                if color[3]:
                    bent.putpixel((x, y), color)
    return bent


def fog_layer(width, height, peak, folded):
    layer = Image.new("RGBA", (width, height))
    for x in range(width):
        u = x / (width - 1)
        envelope = sin(pi * u) ** 1.35
        center = height * (0.58 + 0.075 * sin(u * 11.0) - 0.036 * sin(u * 22.0))
        for y in range(height):
            depth = exp(-((y - center) / (height * 0.19)) ** 2)
            fold = exp(-((y - center + height * (0.13 + 0.052 * sin(u * 16.0))) / (height * 0.09)) ** 2)
            bank = (0.78 + 0.22 * sin(u * 15.0 + y * 0.11)) * (0.84 + 0.16 * sin(u * 32.0 - y * 0.13))
            alpha = peak * envelope * (depth * bank + fold * folded)
            layer.putpixel((x, y), (168, 190, 184, round(min(peak, alpha) / 2) * 2))
    return native(layer)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true", help="Save the full-map design before publishing sprites.")
    arguments = parser.parse_args()

    with Image.open(FOREST_CLOSED_MAP) as closed:
        composition = closed.convert("RGBA")
    with Image.open(FULL_MAPS / "forest.png") as open_map:
        open_composition = open_map.convert("RGBA")
    ground = open_composition.resize((680, 454), Image.Resampling.NEAREST)
    plants = [lift_leaves(ground, *plant) for plant in PLANTS]
    bank = fog_layer(330, 96, 79, 0.30)
    ribbon = fog_layer(276, 53, 88, 0.37)
    canopy = shade()
    for painting in (composition, open_composition):
        for index, ((origin, root, _), (leaves, soil)) in enumerate(zip(PLANTS, plants)):
            posed = native(leaf_cel(leaves, soil, root, (0.8, 0.46, 0.72, -0.5)[index]))
            painting.alpha_composite(posed, origin)
        place(painting, canopy, -162, -90)
        place(painting, bank, -379, -64, 0.83)
        place(painting, bank.transpose(Image.Transpose.FLIP_LEFT_RIGHT), 174, 84, 0.80)
        place(painting, bank, 3, 366, 0.85)
        place(painting, ribbon, -230, 286, 0.91)
    composition.save(FULL_MAPS / "forest-soft-wind-recessed-closed.png", optimize=True)
    open_composition.save(FULL_MAPS / "forest-soft-wind-open.png", optimize=True)
    if arguments.compose_only:
        return

    atlas = Image.new("RGBA", (CEL[0] * FRAME_COUNT, CEL[1] * len(PLANTS)))
    for row, ((_, root, _), (leaves, soil)) in enumerate(zip(PLANTS, plants)):
        for frame in range(FRAME_COUNT):
            phase = frame / (FRAME_COUNT - 1) * 2.0 - 1.0
            atlas.paste(leaf_cel(leaves, soil, root, phase), (frame * CEL[0], row * CEL[1]))
    native(atlas).save(OUTPUT / "forest-leaf-sway.png", optimize=True)
    bank.save(OUTPUT / "forest-fog-bank.png", optimize=True)
    ribbon.save(OUTPUT / "forest-fog-ribbon.png", optimize=True)


if __name__ == "__main__":
    main()
