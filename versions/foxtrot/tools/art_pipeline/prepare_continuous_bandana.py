#!/usr/bin/env python3
"""Register a shared scarf silhouette, folds and knot through the sixteen head yaws."""

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

from prepare_right_down_head_poses import HEADS


OUTPUT = HEADS / "bandana"

# Pixels relative to the existing head registration. Each triangle keeps its
# painted folds while its two shoulders and point project around the neck.
# Knot values give the visible fraction on the left (negative) or right.
POSES = {
    # Facing:                  left right   tip x/y    knot
    "right":                   (-29, 22,   (-10, 32), -0.85),
    "right-down-early":        (-29, 25,   (-5, 31),  -0.95),
    "down-right":              (-22, 32,   (0, 32),   -1.0),
    "right-down-late":         (-29, 34,   (0, 34),   -1.0),
    "down":                    (-32, 32,   (0, 35),   -0.90),
    "left-down-late":          (-33, 30,   (0, 34),   -0.65),
    "down-left":               (-30, 28,   (0, 33),   -0.35),
    "left-down-early":         (-26, 28,   (4, 32),    0.0),
    "left":                    (-24, 30,   (5, 32),    0.65),
    "left-up-early":           (-31, 32,   (3, 35),    0.85),
    "up-left":                 (-34, 26,   (1, 39),    0.95),
    "left-up-late":            (-32, 33,   (0, 43),    1.0),
    "up":                      (-32, 33,   (0, 46),    0.90),
    "right-up-late":            (-32, 33,   (0, 43),    0.65),
    "up-right":                (-31, 32,   (-3, 39),   0.35),
    "right-up-early":          (-31, 30,   (-7, 35),   0.0),
}
SOCKETS = dict(zip(POSES, [(90, 81), (92, 86), (97, 86), (90, 90),
    (54, 100), (69, 90), (47, 86), (67, 86), (54, 83), (90, 90), (52, 58),
    (90, 90), (44, 51), (90, 90), (36, 59), (90, 90)]))
PAINT = (225, 145, 57)


def column(image, x):
    return image.crop((x, 0, x + 1, image.height)).getbbox()


def collar_crest(skin, left, right):
    # The cloth paint starts at the last skin row. Its outline is masked
    # by the head at runtime and still draws over the body at the shoulder.
    return [(x, column(skin, x)[3] - 1) for x in range(left, right + 1)]


def drape_outline(crest, tip):
    left, top_left = crest[0]
    right, top_right = crest[-1]
    x, y = tip
    middle = crest[len(crest) // 2][1]
    fold_row = round(middle + 0.43 * (y - middle))
    return [*crest, (right - 2, max(top_right + 10, middle + 3)),
            (round(right * 0.68 + x * 0.32), fold_row),
            (x + 1, y), (x - 1, y),
            (round(left * 0.68 + x * 0.32), fold_row),
            (left + 2, max(top_left + 10, middle + 3))]


def projected_knot(fabric, crest, fraction, source):
    """Project the original painted tie behind the wrap at the visible shoulder."""
    mask = Image.new("L", fabric.size)
    shades = Image.new("L", fabric.size)
    if not fraction:
        return mask, shades

    left = fraction < 0
    shoulder = crest[0 if left else -1][1]
    middle = crest[len(crest) // 2][1]
    y = round(0.7 * shoulder + 0.3 * middle) + 6
    row = fabric.crop((0, y, fabric.width, y + 1)).getbbox()
    x = row[0] + 2 if left else row[2] - 3
    scale = abs(fraction)
    size = (round(source[0].width * scale), round(source[0].height * (0.65 + scale * 0.35)))
    at = (x - size[0] if left else x - 1, y - size[1] // 2)
    for destination, original in zip((mask, shades), source):
        part = original.resize(size, Image.Resampling.NEAREST)
        destination.paste(part if left else ImageOps.mirror(part), at)
    return mask, shades


def fabric_sample(source, columns, u, v):
    """Map the original Down scarf's paint onto the shared triangle."""
    x = min(80, max(24, round(52 + u * 28)))
    shades = []
    for sample in range(x - 2, x + 3):
        top, bottom = columns[sample]
        y = round(top + v * (bottom - top))
        shades.append(source.getpixel((sample, y))[0])
    return round(sum(shades) / len(shades))


def register_pose(name, source, source_columns, knot_source):
    skin = Image.open(HEADS / f"{name}-skin.png").convert("RGBA").getchannel("A")
    socket_x, socket_y = SOCKETS[name]
    dl, dr, (tx, ty), visible_knot = POSES[name]
    left, right = socket_x + dl, socket_x + dr
    tip = (socket_x + tx, socket_y + ty)
    crest = collar_crest(skin, left, right)

    fabric = Image.new("L", skin.size)
    ImageDraw.Draw(fabric).polygon(drape_outline(crest, tip), fill=255)
    knot, knot_shades = projected_knot(fabric, crest, visible_knot, knot_source)
    # The tie can tuck past the shoulder, but its expanded rim should
    # only touch the head edge rather than cross over the cheek.
    knot = ImageChops.subtract(knot, skin.filter(ImageFilter.MaxFilter(3)))
    alpha = ImageChops.lighter(fabric, knot)
    cloth = Image.new("RGBA", skin.size)
    dye = Image.new("RGBA", skin.size)
    paint_px, dye_px = cloth.load(), dye.load()
    solid, fabric_px, knot_px = alpha.load(), fabric.load(), knot_shades.load()
    x0, y0, x1, y1 = alpha.getbbox()
    for x in range(x0, x1):
        span = column(fabric, x)
        u = (x - tip[0]) / (tip[0] - left if x < tip[0] else right - tip[0])
        for y in range(y0, y1):
            if not solid[x, y]:
                continue
            is_fabric = fabric_px[x, y] == 255
            if is_fabric:
                v = (y - span[1]) / max(1, span[3] - span[1] - 1)
                shade = fabric_sample(source, source_columns, u, v)
            else:
                shade = knot_px[x, y] or 112
            color = tuple(min(255, round(value * shade / 128)) for value in PAINT)
            paint_px[x, y] = (*color, 255)
            dye_px[x, y] = (shade, 0, 0, 255)
    return cloth, dye, tip


def main():
    # This paint remains a source asset; new registered layers are separate.
    source = Image.open(HEADS / "down-dye.png").convert("RGBA")
    alpha = source.getchannel("A")
    source_columns = {}
    for x in range(21, 85):
        points = [y for y in range(86, alpha.height) if alpha.getpixel((x, y)) > 127]
        source_columns[x] = (points[0], points[-1])

    down_cloth = Image.open(HEADS / "down-cloth.png").convert("RGBA")
    tie = (3, 77, 20, 94)
    knot_source = (down_cloth.getchannel("A").crop(tie), source.getchannel("R").crop(tie))
    OUTPUT.mkdir(exist_ok=True)
    for name in POSES:
        cloth, dye, tip = register_pose(name, source, source_columns, knot_source)
        cloth.save(OUTPUT / f"{name}-cloth.png")
        dye.save(OUTPUT / f"{name}-dye.png")
        print(f'"{name}": Vector2{tip},')


if __name__ == "__main__":
    main()
