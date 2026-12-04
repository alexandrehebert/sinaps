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
INSECT_SHADOW_OFFSETS = (22, 17, 17)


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


def register(cel, offset, shadow):
    if any(start < 1 or start + length >= CEL_SIZE for start, length in zip(offset, cel.size)):
        raise ValueError(f"Registered silhouette would touch the atlas gutter: {offset}, {cel.size}")
    frame = Image.new("RGBA", (CEL_SIZE, CEL_SIZE))
    frame.alpha_composite(cel, offset)
    mask = Image.new("RGBA", frame.size)
    ImageDraw.Draw(mask).ellipse(shadow, fill="white")
    return frame, mask


def centered_offset(origin, center, scale):
    return tuple(CELL_CENTER - round((point - start) * scale)
                 for point, start in zip(center, origin))


def food_frame(cel, origin, center, limits, lift):
    scale = min(limit / length for limit, length in zip(limits, cel.size))
    size = rounded_size(cel, scale)
    x, y = centered_offset(origin, center, scale)
    offset = (x, y - lift)
    half_shadow = round(size[0] * 0.37)
    base = offset[1] + size[1]
    shadow = (CELL_CENTER - half_shadow, base - 6, CELL_CENTER + half_shadow, base + 3)
    return register(native_cel(cel, size), offset, shadow)


def insect_frame(cel, origin, center, scale, shadow_offset):
    size = rounded_size(cel, scale)
    offset = centered_offset(origin, center, scale)
    base = CELL_CENTER + shadow_offset
    shadow = (CELL_CENTER - 20, base - 4, CELL_CENTER + 20, base + 5)
    return register(native_cel(cel, size), offset, shadow)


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
                                                 INSECT_SCALES[row], INSECT_SHADOW_OFFSETS[row])
                else:
                    frame, shadow = food_frame(cel, origin, FOOD_CENTERS[row][column],
                                               FOOD_LIMITS[row][column], FOOD_LIFTS[row][column])
                position = (column * CEL_SIZE, (first_row + row) * CEL_SIZE)
                atlas.paste(frame, position)
                shadows.paste(shadow, position)
    atlas.save(OUTPUT, optimize=True)
    shadows.save(SHADOW_OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
