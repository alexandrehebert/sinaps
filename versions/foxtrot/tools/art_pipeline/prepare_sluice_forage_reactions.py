"""Build floor crushes, pixel breakups and insect escapes from the registered forage art."""

from math import sin, pi
from random import Random

from PIL import Image, ImageDraw

from prepare_sluice_forage_entrances import FORAGE, CEL_SIZE, cel, empty, pose

OUTPUT = FORAGE.with_name("sluice-forage-reactions.png")
FRAMES = 8
PIXEL_FRAMES = 8
PIXEL_SIZE = 3

# Split points follow each silhouette. The colors are rind, pulp and highlights.
FOODS = (
    (47, "#811f20", "#d74a2f", "#ffd78a"),  # Crabapple
    (48, "#332046", "#674681", "#bb91c2"),  # Berries
    (42, "#aa4b17", "#f49d28", "#ffe4a0"),  # Pear
    (48, "#602044", "#b63e57", "#ffc58d"),  # Fig
    (44, "#795233", "#b98653", "#ffe5b4"),  # Mushroom
    (47, "#771a2b", "#c33446", "#ffb48d"),  # Cherries
    (49, "#22584d", "#459b78", "#f3ca64"),  # Prickly fruit
    (50, "#642e4e", "#c2836b", "#ffe3ba"),  # Mangosteen
    (46, "#693618", "#aa622f", "#f0bb77"),  # Chestnut
    (43, "#811d3e", "#dc4d6d", "#ffe2b3"),  # Root
    (47, "#884415", "#ce7c28", "#ffcd79"),  # Pastry
    (48, "#3f471f", "#a79b5f", "#f5deae"),  # Rice wrap
)


def crushed(body, item, frame, *, colors=None, dry=None):
    split, rind, pulp, highlight = FOODS[item] if colors is None else colors
    if dry is None:
        dry = item in (4, 8, 10, 11)
    ground = min(70, body.getbbox()[3] - 1)
    height = (.78, .47, .28, .21, .18, .16, .14, .13)[frame]
    spread = (0, 3, 7, 10, 11, 12, 12, 12)[frame]
    if frame == 0:
        return pose(body, (48, ground), scale=(1.05, height))

    sprite = empty()
    draw = ImageDraw.Draw(sprite)
    # Paint separated puddle lobes or crumb clusters below the torn silhouette.
    width = 12 + 2 * spread
    if dry:
        for x, y, size in ((-width, 0, 4), (-12, 6, 3), (9, 4, 4), (width - 3, -2, 5)):
            draw.polygon(((48 + x, ground + y), (48 + x + size, ground + y - 3),
                          (48 + x + size + 3, ground + y + 1), (48 + x + 2, ground + y + 2)),
                         fill=rind)
            draw.line((49 + x, ground + y, 48 + x + size, ground + y - 1), fill=highlight)
    else:
        draw.polygon(((48 - width, ground + 2), (29, ground - 3), (44, ground - 6),
                      (64, ground - 5), (48 + width, ground), (71, ground + 4),
                      (53, ground + 7), (35, ground + 6)), fill=rind)
        draw.polygon(((27, ground + 1), (43, ground - 3), (62, ground - 2),
                      (68, ground + 1), (52, ground + 4), (37, ground + 3)), fill=pulp)

    for side in (-1, 1):
        piece = empty()
        for y in range(CEL_SIZE):
            seam = split + (0, -2, 1, 3, 0, -3)[y // 5 % 6]
            left, right = (0, seam) if side < 0 else (seam, CEL_SIZE)
            piece.paste(body.crop((left, y, right, y + 1)), (left, y))
        sprite.alpha_composite(pose(piece, (split, ground), shift=(side * spread, 0),
                                    scale=(1.05, height), angle=side * (2 + spread // 3)))

    for dx, dy, size in ((-20, 0, 3), (-12, 5, 2), (16, 1, 3), (24, 4, 2), (7, 8, 2)):
        x = 48 + dx + round(dx * spread / 29)
        y = ground + dy - round(12 * sin(pi * frame / 7))
        draw.rectangle((x, y, x + size, y + 1), fill=rind)
        draw.point((x + 1, y), fill=highlight)
    return sprite


def crumb_pixels(remains, item):
    """Sample opaque colors from the splat on a native-pixel grid."""
    rng = Random(item)
    pixels = []
    for y in range(0, CEL_SIZE, PIXEL_SIZE):
        for x in range(0, CEL_SIZE, PIXEL_SIZE):
            tile = remains.crop((x, y, x + PIXEL_SIZE, y + PIXEL_SIZE))
            colors = sorted(color[:3] for color in tile.getdata() if color[3])
            if colors:
                drift = rng.randint(2, 12) * (-1 if x < CEL_SIZE // 2 else 1)
                pixels.append((x, y, colors[len(colors) // 2], drift,
                               rng.randint(5, 15), rng.random()))
    rng.shuffle(pixels)
    return pixels


def pixel_out(pixels, frame):
    sprite = empty()
    draw = ImageDraw.Draw(sprite)
    progress = (frame + 1) / PIXEL_FRAMES
    count = max(2, round(len(pixels) * (1 - progress) ** 1.4))
    for x, y, color, drift, drop, stagger in pixels[:count]:
        size = PIXEL_SIZE - int(progress >= .25 + .25 * stagger) - int(progress >= .62 + .25 * stagger)
        x = min(CEL_SIZE - size, max(0, x + round(drift * progress)))
        y = min(CEL_SIZE - size, y + round(drop * progress))
        draw.rectangle((x, y, x + size - 1, y + size - 1), fill=color)
    return sprite


ESCAPES = (
    # Pose, lift and pitch. The scarab opens its shell, the moth flutters, and the cricket bounds.
    ((0, 0, 0), (3, -3, -4), (3, -11, 4), (1, -18, 8),
     (3, -23, -6), (2, -27, 6), (3, -30, 8), (1, -32, -5)),
    ((0, 0, 0), (2, -3, -3), (3, -10, 4), (1, -18, 7),
     (3, -26, -7), (2, -32, 6), (3, -36, 12), (1, -39, -8)),
    ((3, 1, 0), (3, 2, 0), (2, -12, 7), (1, -19, 4),
     (2, -15, -8), (3, -4, -6), (2, -10, 6), (1, -17, 3)),
)


def escape(atlas, item, frame):
    row = item - 9
    column, lift, pitch = ESCAPES[item - len(FOODS)][frame]
    body = pose(cel(atlas, column, row), angle=pitch)
    # Keep the highest wing tips inside the cel.
    lift = max(lift, 2 - body.getbbox()[1])
    sprite = pose(body, shift=(0, lift))
    if frame in (0, 1):
        draw = ImageDraw.Draw(sprite)
        for mark in (((32, 23), (29, 14)), ((45, 18), (44, 9)), ((58, 22), (61, 15))):
            draw.line(mark, fill="#392c27", width=4)
            draw.line(mark, fill="#ffdd94", width=2)
    return sprite


def main():
    with Image.open(FORAGE) as source:
        atlas = source.convert("RGBA")
    sheet = Image.new("RGBA", (CEL_SIZE * (FRAMES + PIXEL_FRAMES),
                               CEL_SIZE * (len(FOODS) + len(ESCAPES))))
    for item in range(len(FOODS) + len(ESCAPES)):
        y = item * CEL_SIZE
        if item < len(FOODS):
            body = cel(atlas, item % 4, item // 4)
            for frame in range(FRAMES):
                sheet.paste(crushed(body, item, frame), (frame * CEL_SIZE, y))
            pixels = crumb_pixels(crushed(body, item, FRAMES - 1), item)
            for frame in range(PIXEL_FRAMES):
                sheet.paste(pixel_out(pixels, frame), ((FRAMES + frame) * CEL_SIZE, y))
        else:
            for frame in range(FRAMES):
                sheet.paste(escape(atlas, item, frame), (frame * CEL_SIZE, y))
    sheet.save(OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
