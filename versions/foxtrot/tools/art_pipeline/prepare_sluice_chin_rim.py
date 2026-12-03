"""Remove baked exterior chin ink from the Sluice B held head atlases."""

from pathlib import Path

from PIL import Image


RUNTIME = Path(__file__).resolve().parents[2] / "archive/art/runtime"
CEL_WIDTH = 144


def is_cream(pixel):
    red, green, blue, alpha = pixel
    return (alpha >= 128 and red >= 115 and red >= green >= blue
            and green >= 0.84 * red and blue >= 0.58 * red)


def luma(pixel):
    red, green, blue, _ = pixel
    return (299 * red + 587 * green + 114 * blue) / 1000


def clean_chin(cel):
    source = cel.load()
    result = cel.copy()
    pixels = result.load()
    for x in range(cel.width):
        # The registered lower jaw falls in these rows in both turn strips.
        for y in range(58, 79):
            edge = source[x, y]
            if edge[3] < 128 or source[x, y + 1][3] >= 128 or luma(edge) >= 105:
                continue
            for row in range(y - 1, max(53, y - 7), -1):
                donor = source[x, row]
                if is_cream(donor):
                    shade = tuple(round(channel * 0.87) for channel in donor[:3])
                    for dark_row in range(row + 1, y + 1):
                        old = source[x, dark_row]
                        if luma(old) < 100:
                            pixels[x, dark_row] = (*shade, old[3])
                    break
                red, green, blue, alpha = donor
                # Stop at the gap, saffron wrap, or green skin.
                if alpha < 128 or (luma(donor) >= 70 and blue < 0.45 * red) or green > 1.08 * red:
                    break
    return result


def main():
    for direction in ("east", "west"):
        source = RUNTIME / f"sluice-b-factory-{direction}-crown-v6.png"
        with Image.open(source) as atlas:
            result = atlas.convert("RGBA")
        for left in range(0, result.width, CEL_WIDTH):
            cel = result.crop((left, 0, left + CEL_WIDTH, result.height))
            result.paste(clean_chin(cel), (left, 0))
        result.save(RUNTIME / f"sluice-b-factory-{direction}-chin-v7.png")


if __name__ == "__main__":
    main()
