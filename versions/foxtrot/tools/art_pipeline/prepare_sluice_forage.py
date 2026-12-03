"""Register the original ImageGen forage sheets to Foxtrot's native board pixels."""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source"
OUTPUT = ROOT / "game/sluice/art/sluice-forage-v1.png"
CEL_SIZE = 48
# Gutters measured on the untouched source sheets. Each row can have its own
# column cuts because wing tips extend beyond the nominal grid.
FORAGE_ROWS = (
    ((90, 444), (0, 330, 634, 935, 1254)),
    ((444, 821), (0, 322, 631, 925, 1254)),
    ((821, 1220), (0, 319, 632, 928, 1254)),
)
INSECT_ROWS = (
    ((82, 395), (0, 311, 636, 916, 1254)),
    ((395, 792), (0, 293, 602, 961, 1254)),
    ((792, 1180), (0, 296, 616, 947, 1254)),
)
# Body landmarks in source pixels, independent of the moving legs and wings.
INSECT_LANDMARKS = (
    ((156, 253), (474, 252), (787, 251), (1090, 252)),
    ((167, 641), (479, 637), (785, 636), (1111, 635)),
    ((154, 1024), (468, 1024), (785, 1024), (1095, 1024)),
)


def extract(sheet, region):
    cel = sheet.crop(region)
    alpha = cel.getchannel("A").point(lambda value: 255 if value >= 128 else 0)
    bounds = alpha.getbbox()
    if not bounds or 0 in bounds[:2] or bounds[2] == cel.width or bounds[3] == cel.height:
        raise ValueError(f"Empty or clipped forage cel in {region}")
    cel.putalpha(alpha)
    return cel.crop(bounds), (region[0] + bounds[0], region[1] + bounds[1])


def rounded_size(cel, scale):
    return tuple(round(length * scale) for length in cel.size)


def register(cel, origin, landmark):
    result = Image.new("RGBA", (CEL_SIZE, CEL_SIZE))
    if landmark is None:
        size = rounded_size(cel, 39 / max(cel.size))
        offset = ((CEL_SIZE - size[0]) // 2, 41 - size[1])
    else:
        # One scale for each frame so a wing extension never shrinks the body.
        scale = 0.132
        size = rounded_size(cel, scale)
        offset = tuple(
            target - round((point - start) * scale)
            for target, point, start in zip((23, 27), landmark, origin)
        )
    if any(start < 1 or start + length >= CEL_SIZE for start, length in zip(offset, size)):
        raise ValueError(f"Forage cel exceeds its registered frame: {origin}")
    ImageDraw.Draw(result).ellipse((10, 32, 37, 41), fill=(75, 38, 25, 105))
    result.alpha_composite(cel.resize(size, Image.Resampling.NEAREST), offset)
    return result


def main():
    atlas = Image.new("RGBA", (4 * CEL_SIZE, 6 * CEL_SIZE))
    for first_row, filename, rows in (
        (0, "sluice-forage-v1.png", FORAGE_ROWS),
        (3, "sluice-forage-insects-v1.png", INSECT_ROWS),
    ):
        with Image.open(SOURCE / filename) as source:
            sheet = source.convert("RGBA")
        for row, ((top, bottom), cuts) in enumerate(rows):
            for column, (left, right) in enumerate(zip(cuts, cuts[1:])):
                cel, origin = extract(sheet, (left, top, right, bottom))
                landmark = INSECT_LANDMARKS[row][column] if first_row else None
                atlas.paste(register(cel, origin, landmark),
                            (column * CEL_SIZE, (first_row + row) * CEL_SIZE))
    atlas.save(OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
