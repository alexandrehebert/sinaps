"""Register the full-tile forage redraw to the native Sluice pixel grid."""

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_sluice_forage import ROOT, SOURCE, rounded_size

OUTPUT = ROOT / "game/sluice/art/sluice-forage-v2.png"
SHADOW_OUTPUT = OUTPUT.with_name("sluice-forage-v2-shadows.png")
CEL_SIZE = 96
CELL_CENTER = CEL_SIZE // 2
INK = (43, 36, 27, 255)

# One opaque seed on each connected drawing. Two adjacent silhouettes can
# overlap horizontally in the source sheet, so a straight cut can lose a leaf.
FOOD_SEEDS = (
    ((209, 125), (483, 137), (759, 129), (1117, 131)),
    ((139, 488), (497, 477), (715, 500), (1157, 476)),
    ((144, 902), (388, 845), (791, 861), (1076, 894)),
)
INSECT_SEEDS = (
    ((137, 149), (451, 149), (762, 149), (1115, 112)),
    ((160, 518), (460, 512), (760, 507), (1183, 451)),
    ((186, 893), (501, 893), (808, 893), (1142, 928)),
)
# Width and height limits in native pixels. Broad clusters can reach across
# the grout; individual cherries and food stems remain proportionate.
FOOD_LIMITS = (
    ((58, 58), (65, 62), (58, 57), (59, 58)),
    ((63, 60), (62, 61), (58, 58), (61, 60)),
    ((57, 55), (65, 64), (56, 58), (64, 59)),
)
# Centers of the main food forms in source pixels. Leaves and stems do not
# participate in the measurement. For clusters, use the center of the group.
FOOD_CENTERS = (
    ((158, 316), (477, 303), (785, 320), (1093, 278)),
    ((159, 627), (463, 697), (781, 652), (1080, 662)),
    ((154, 1047), (449, 1078), (780, 1025), (1087, 1037)),
)
# Upward adjustments in native pixels for foods that read low at body center.
FOOD_LIFTS = (
    (0, 3, 0, 5),
    (17, 0, 2, 2),
    (2, 0, 3, 4),
)
# The same point on the carapace or thorax stays centered through all four poses.
INSECT_CENTERS = (
    ((157, 237), (468, 238), (782, 238), (1093, 238)),
    ((181, 631), (491, 631), (788, 632), (1117, 656)),
    ((165, 1031), (480, 1027), (796, 1027), (1104, 1045)),
)
INSECT_SCALES = (0.204, 0.194, 0.208)
# The cricket's contact line follows its feet through the four poses.
# The game adds a further four pixels in the direction of the light.
INSECT_SHADOW_OFFSETS = ((22, 22, 22, 22), (17, 17, 17, 17), (11, 12, 12, 8))


# Hand-painted contours on the 48 × 48 shadow grid, from edge to contact.
# The footprint is registered before the game's four-pixel down-screen offset.
FIRST_BITES_CASTS = {
    0: (  # Apple
        ((10, 29), (14, 26), (20, 25), (32, 25), (36, 27), (38, 30), (39, 33), (37, 36),
         (33, 38), (28, 39), (23, 38), (18, 39), (13, 37), (10, 35), (9, 32)),
        ((12, 29), (18, 26), (31, 26), (36, 29), (37, 32), (35, 35), (31, 37), (26, 37),
         (23, 36), (18, 37), (14, 35), (11, 33)),
        ((13, 30), (20, 27), (31, 27), (35, 30), (35, 32), (32, 34), (28, 35), (23, 34),
         (19, 35), (14, 33)),
    ),
    1: (  # Grapes
        ((9, 25), (16, 23), (24, 24), (31, 24), (37, 26), (39, 29), (39, 32), (37, 34),
         (34, 35), (31, 34), (30, 37), (27, 39), (22, 39), (19, 37), (18, 35), (16, 36), (12, 36), (9, 34), (7, 30)),
        ((10, 26), (17, 24), (30, 25), (36, 27), (37, 31), (35, 33), (32, 33), (30, 32),
         (29, 36), (26, 37), (23, 37), (20, 35), (19, 33), (16, 34), (13, 34), (10, 32)),
        ((12, 27), (21, 25), (35, 27), (36, 30), (34, 32), (30, 31), (28, 34), (26, 35),
         (23, 35), (21, 33), (19, 31), (16, 32), (13, 32), (11, 30)),
    ),
    2: (  # Pear
        ((12, 25), (21, 23), (29, 24), (33, 26), (33, 28), (36, 29), (36, 32), (34, 34),
         (30, 36), (24, 37), (19, 36), (17, 35), (13, 35), (10, 33), (9, 30)),
        ((13, 26), (25, 24), (32, 26), (32, 29), (34, 31), (32, 33), (28, 35), (22, 35),
         (19, 33), (14, 33), (11, 31)),
        ((15, 26), (28, 25), (31, 27), (31, 30), (29, 32), (24, 33), (19, 32), (17, 31),
         (14, 31)),
    ),
}
SHADOW_BANDS = (36, 77, 117)
SHADOW_SIZE = CEL_SIZE // 2


def cut_connected_cel(sheet, alpha, seed):
    if alpha.getpixel(seed) != 255:
        raise ValueError(f"Missing opaque source at {seed}")
    marked = alpha.copy()
    ImageDraw.floodfill(marked, seed, 128)
    selected = marked.point(lambda value: 255 if value == 128 else 0)
    if selected.histogram()[-1] < 20_000:
        raise ValueError(f"Incomplete connected drawing at {seed}")
    bounds = selected.getbbox()
    cel = sheet.crop(bounds)
    cel.putalpha(selected.crop(bounds))
    return cel, bounds[:2]


def native_cel(original, size):
    cel = original.resize(size, Image.Resampling.NEAREST)
    alpha = cel.getchannel("A")
    edge = ImageChops.subtract(alpha, alpha.filter(ImageFilter.MinFilter(3)))
    cel.paste(INK, mask=edge)
    return cel


def register(cel, offset):
    if any(start < 1 or start + length >= CEL_SIZE for start, length in zip(offset, cel.size)):
        raise ValueError(f"Registered silhouette would touch the atlas gutter: {offset}, {cel.size}")
    frame = Image.new("RGBA", (CEL_SIZE, CEL_SIZE))
    frame.alpha_composite(cel, offset)
    return frame


def centered_offset(origin, center, scale):
    return tuple(CELL_CENTER - round((point - start) * scale)
                 for point, start in zip(center, origin))


def shadow_cel(alpha):
    mask = Image.new("RGBA", (CEL_SIZE, CEL_SIZE), "white")
    mask.putalpha(alpha.resize(mask.size, Image.Resampling.NEAREST))
    return mask


def food_shadow(frame, item):
    logical = Image.new("L", (SHADOW_SIZE, SHADOW_SIZE))
    if item in FIRST_BITES_CASTS:
        draw = ImageDraw.Draw(logical)
        for contour, opacity in zip(FIRST_BITES_CASTS[item], SHADOW_BANDS):
            draw.polygon(contour, fill=opacity)
    else:
        # Compress the lower silhouette. Separate lobes, the cut face, and
        # the edges of wide fruit follow the actual sprite's footprint.
        alpha = frame.getchannel("A")
        left, top, right, base = alpha.getbbox()
        lower_body = alpha.crop((left, max(top, base - 28), right, base))
        for depth, shift, opacity in zip((9, 7, 5), (0, -1, -2), SHADOW_BANDS):
            band = lower_body.resize(((right - left + 1) // 2, depth), Image.Resampling.NEAREST)
            band = band.point(lambda value: opacity if value >= 128 else 0)
            layer = Image.new("L", logical.size)
            layer.paste(band, (left // 2, base // 2 - 3 + shift))
            logical = ImageChops.lighter(logical, layer)
    return shadow_cel(logical)


def food_frame(cel, origin, center, limits, lift, item):
    scale = min(limit / length for limit, length in zip(limits, cel.size))
    size = rounded_size(cel, scale)
    x, y = centered_offset(origin, center, scale)
    frame = register(native_cel(cel, size), (x, y - lift))
    return frame, food_shadow(frame, item)


def insect_frame(cel, origin, center, scale, shadow_offset):
    size = rounded_size(cel, scale)
    offset = centered_offset(origin, center, scale)
    base = (CELL_CENTER + shadow_offset) // 2
    logical = Image.new("L", (SHADOW_SIZE, SHADOW_SIZE))
    draw = ImageDraw.Draw(logical)
    for (half_width, top, bottom), opacity in zip(((10, -2, 2), (9, -2, 1), (7, -2, 0)), SHADOW_BANDS):
        center_x = SHADOW_SIZE // 2
        draw.ellipse((center_x - half_width, base + top, center_x + half_width, base + bottom), fill=opacity)
    return register(native_cel(cel, size), offset), shadow_cel(logical)


def main():
    atlas = Image.new("RGBA", (4 * CEL_SIZE, 6 * CEL_SIZE))
    shadows = Image.new("RGBA", atlas.size)
    for first_row, filename, seeds in (
        (0, "sluice-forage-v2.png", FOOD_SEEDS),
        (3, "sluice-forage-insects-v2.png", INSECT_SEEDS),
    ):
        with Image.open(SOURCE / filename) as source:
            sheet = source.convert("RGBA")
        alpha = sheet.getchannel("A").point(lambda value: 255 if value >= 128 else 0)
        for row, row_seeds in enumerate(seeds):
            for column, seed in enumerate(row_seeds):
                cel, origin = cut_connected_cel(sheet, alpha, seed)
                if first_row:
                    frame, shadow = insect_frame(cel, origin, INSECT_CENTERS[row][column],
                                                 INSECT_SCALES[row], INSECT_SHADOW_OFFSETS[row][column])
                else:
                    frame, shadow = food_frame(cel, origin, FOOD_CENTERS[row][column],
                                               FOOD_LIMITS[row][column], FOOD_LIFTS[row][column],
                                               row * 4 + column)
                position = (column * CEL_SIZE, (first_row + row) * CEL_SIZE)
                atlas.paste(frame, position)
                shadows.paste(shadow, position)
    atlas.save(OUTPUT, optimize=True)
    shadows.save(SHADOW_OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
