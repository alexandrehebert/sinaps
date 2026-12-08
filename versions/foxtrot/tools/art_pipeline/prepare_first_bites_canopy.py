"""Compose the expanded First Bites canopy breeze and register its moving leaf layers."""

import argparse
from collections import deque

from PIL import Image, ImageDraw

from prepare_first_bites_breeze import CEL, FRAME_COUNT, PLANTS, leaf_cel, lift_leaves
from prepare_first_bites_ambience import OUTPUT, ROOT, native, place, shade

FULL_MAPS = ROOT / "art/source/full-maps"
UNDERSTORY = PLANTS + (
    ((116, 280), (68, 44), (29, 23, 104, 73)),
    ((1058, 330), (74, 37), (38, 12, 105, 57)),
    ((218, 680), (46, 62), (17, 14, 74, 76)),
    ((1030, 652), (70, 42), (33, 12, 100, 64)),
    ((880, 770), (65, 36), (24, 13, 100, 57)),
    ((244, 70), (55, 31), (8, 6, 92, 67)),
)
CROWN_CEL = (174, 62)
CROWNS = (((296, 0), (185, 111)), ((720, 0), (148, 109)))
CROWN_FRAMES = 11


def lift_crown(ground, origin):
    x0, y0 = (coordinate // 2 for coordinate in origin)
    patch = ground.crop((x0, y0, x0 + CROWN_CEL[0], y0 + CROWN_CEL[1]))
    needles = Image.new("RGBA", patch.size)
    backing = Image.new("RGBA", patch.size)
    pixels = {}
    queue = deque()
    for y in range(patch.height):
        for x in range(patch.width):
            red, green, blue, alpha = patch.getpixel((x, y))
            if 6 <= x < patch.width - 6 and y < patch.height - 5 and green >= red - 11 and green > blue + 16:
                needles.putpixel((x, y), (red, green, blue, alpha))
            else:
                pixels[x, y] = (red, green, blue, alpha)
                queue.append((x, y))
    # Spread the adjacent branch and shade colors under the lifted foliage.
    while queue:
        x, y = queue.popleft()
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < patch.width and 0 <= ny < patch.height and (nx, ny) not in pixels:
                pixels[nx, ny] = pixels[x, y]
                backing.putpixel((nx, ny), pixels[x, y])
                queue.append((nx, ny))
    return needles, backing


def cutout_strip(layers, cel_size, frames, reach, travel):
    atlas = Image.new("RGBA", (cel_size[0] * frames, cel_size[1] * len(layers)))
    for row, (leaves, soil, root) in enumerate(layers):
        for frame in range(frames):
            lean = frame / (frames - 1) * 2.0 - 1.0
            atlas.paste(leaf_cel(leaves, soil, root, lean, reach, travel), (frame * cel_size[0], row * cel_size[1]))
    return native(atlas)


def loose_leaf(frame):
    leaf = Image.new("RGBA", (11, 8))
    ink = ImageDraw.Draw(leaf)
    if frame == 1:
        ink.line([(1, 5), (9, 2)], fill="#735b30", width=2)
        ink.line([(3, 4), (8, 2)], fill="#a09556")
    else:
        ink.polygon([(1, 5), (3, 2), (6, 1), (9, 2), (7, 5), (5, 6)], fill="#59502e")
        ink.polygon([(2, 4), (4, 2), (7, 2), (8, 3), (6, 5), (3, 5)],
                    fill="#9a8b48" if frame == 0 else "#746936")
        ink.line([(1, 6), (6, 3)], fill="#baa463")
    return leaf


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    with Image.open(OUTPUT / "forest-expanded-ground.png") as registered:
        ground = registered.convert("RGBA").resize((680, 454), Image.Resampling.NEAREST)
    understory = [(*lift_leaves(ground, *plant), plant[1]) for plant in UNDERSTORY]
    crowns = [(*lift_crown(ground, origin), root) for origin, root in CROWNS]
    foliage = shade()
    with Image.open(OUTPUT / "forest-fog-bank.png") as bank:
        fog = bank.convert("RGBA")

    for gate in ("closed", "open"):
        with Image.open(FULL_MAPS / f"first-bites-expanded/{gate}.webp") as baseline:
            painting = baseline.convert("RGBA")
        for index, ((origin, _), (leaves, soil, root)) in enumerate(zip(CROWNS, crowns)):
            painting.alpha_composite(native(leaf_cel(leaves, soil, root, (0.78, 0.68)[index], 2.6, 3.5)), origin)
        for index, ((origin, _, _), (leaves, soil, root)) in enumerate(zip(UNDERSTORY, understory)):
            lean = (0.8, 0.45, 0.62, 0.52)[index % 4]
            painting.alpha_composite(native(leaf_cel(leaves, soil, root, lean, 1.0, 1.65)), origin)
        place(painting, foliage, -162, -90)
        place(painting, fog, -379, -64, 0.75)
        place(painting, fog.transpose(Image.Transpose.FLIP_LEFT_RIGHT), 174, 84, 0.75)
        place(painting, fog, 3, 366, 0.8)
        for index, (x, y) in enumerate(((275, 338), (547, 237), (1127, 473), (472, 760), (880, 686))):
            painting.alpha_composite(native(loose_leaf(index % 3)), (x, y))
        painting.save(FULL_MAPS / f"forest-canopy-wind-{gate}.png", optimize=True)
    if args.compose_only:
        return
    cutout_strip(understory, CEL, FRAME_COUNT, 1.0, 1.65).save(OUTPUT / "forest-understory-sway.png", optimize=True)
    cutout_strip(crowns, CROWN_CEL, CROWN_FRAMES, 2.6, 3.5).save(OUTPUT / "forest-crown-sway.png", optimize=True)
    strip = Image.new("RGBA", (33, 8))
    for frame in range(3):
        strip.paste(loose_leaf(frame), (frame * 11, 0))
    native(strip).save(OUTPUT / "forest-airborne-leaf.png", optimize=True)


if __name__ == "__main__":
    main()
