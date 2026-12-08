"""Register the painted exit and portal sprites to the Sluice court."""

import argparse
from collections import Counter
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/biome-mechanisms-v1"
HOUSING_SOURCE = ROOT / "art/source/biome-upright-housings-v1"
OUTPUT = ROOT / "game/sluice/art/biomes"
FRAMES = ROOT / ".godot/biome-mechanisms"
BIOMES = ("urban", "sea", "tropical", "temple")
CAMPAIGN_BIOMES = ("forest", "desert", "snow", "volcanic")
HOUSING_SIZE = (128, 144)
HOUSING_COLORS = 24


def isolated_sprites(atlas):
    width, height = atlas.size
    alpha = atlas.getchannel("A").point(lambda value: 255 if value >= 170 else 0)
    coverage = alpha.resize((width, 1), Image.Resampling.BOX)
    dividers = [0]
    for fraction in (1, 2):
        guide = width * fraction // 3
        span = width // 18
        divider = min(range(guide - span, guide + span),
                      key=lambda x: (coverage.getpixel((x, 0)), abs(x - guide)))
        dividers.append(divider)
    dividers.append(width)
    for left, right in zip(dividers, dividers[1:]):
        panel = atlas.crop((left, 0, right, height))
        panel.putalpha(alpha.crop((left, 0, right, height)))
        bounds = panel.getbbox()
        if bounds is None:
            raise ValueError(f"No sprite found between atlas columns {left} and {right}")
        yield panel.crop(bounds)


def crisp_sprite(paint, size, palette):
    tile = paint.resize(size, Image.Resampling.NEAREST)
    # Use a palette on the opaque paint and remove RGB from transparent pixels.
    rgb = tile.quantize(colors=palette, dither=Image.Dither.NONE).convert("RGB")
    alpha = tile.getchannel("A")
    output = Image.new("RGBA", size)
    output.paste(rgb, mask=alpha)
    output.putalpha(alpha)
    return output


def paint_housing(source):
    alpha = source.getchannel("A").point(lambda value: 255 if value >= 170 else 0)
    bounds = alpha.getbbox()
    if bounds is None:
        raise ValueError("The housing has no opaque paint")
    sprite = source.crop(bounds).resize(HOUSING_SIZE, Image.Resampling.BOX)
    alpha = sprite.getchannel("A").point(lambda value: 255 if value >= 170 else 0)
    sprite.putalpha(alpha)
    paint = crisp_sprite(sprite, HOUSING_SIZE, HOUSING_COLORS)
    merged = paint.copy()
    width, height = HOUSING_SIZE
    for y in range(1, height - 1):
        for x in range(1, width - 1):
            color = paint.getpixel((x, y))
            if color[3] == 0:
                continue
            neighbors = Counter(paint.getpixel((x + dx, y + dy))
                                for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dx or dy)
            majority, count = neighbors.most_common(1)[0]
            # Join isolated flecks on the solid paint while preserving the contour.
            if color not in neighbors and count >= 4 and all(pixel[3] for pixel in neighbors):
                merged.putpixel((x, y), majority)
    return merged


def register_exit(paint):
    width, height = paint.size
    center = width // 2
    alpha = paint.getchannel("A")
    middle = height * 2 // 3
    left = next(x for x in range(center, -1, -1) if alpha.getpixel((x, middle)))
    right = next(x for x in range(center, width) if alpha.getpixel((x, middle)))
    crown = max(y for y in range(middle) if alpha.getpixel((center, y)))
    if right - left < width // 6 or not height // 5 < crown < middle:
        raise ValueError("The exit sprite must have an open central arch")
    # Line up the source opening with the registered 62 px shutter and threshold.
    width_on_board = min(174, round(57 * width / (right - left)))
    center_on_board = round((left + right) * width_on_board / (2 * width))
    x = max(3, min(183 - width_on_board, 93 - center_on_board))
    top = crisp_sprite(paint.crop((0, 0, width, crown + 1)), (width_on_board, 47), 24)
    legs = crisp_sprite(paint.crop((0, crown + 1, width, height)), (width_on_board, 76), 24)
    frame = Image.new("RGBA", (186, 142))
    frame.paste(top, (x, 7))
    frame.paste(legs, (x, 54))
    return frame


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--upright-housings", action="store_true",
                        help="Bake all eight upright housings.")
    if parser.parse_args().upright_housings:
        for name in CAMPAIGN_BIOMES:
            with Image.open(HOUSING_SOURCE / f"{name}.png") as source:
                paint_housing(source.convert("RGBA")).save(
                    OUTPUT / f"{name}-portal-housing.png", optimize=True)
        for name in BIOMES:
            with Image.open(SOURCE / f"{name}.png") as sheet:
                _, housing, _ = isolated_sprites(sheet.convert("RGBA"))
            paint_housing(housing).save(OUTPUT / f"{name}-portal-housing.png", optimize=True)
        print(f"Registered upright housings for {len(CAMPAIGN_BIOMES) + len(BIOMES)} biomes.")
        return

    FRAMES.mkdir(parents=True, exist_ok=True)
    for name in BIOMES:
        with Image.open(SOURCE / f"{name}.png") as sheet:
            door, housing, rim = isolated_sprites(sheet.convert("RGBA"))
        register_exit(door).save(FRAMES / f"{name}-frame.png", optimize=True)
        paint_housing(housing).save(OUTPUT / f"{name}-portal-housing.png", optimize=True)
        crisp_sprite(rim, (102, 62), 24).save(OUTPUT / f"{name}-vortex-rim.png", optimize=True)
    print(f"Registered exit frames and portal sprites for {len(BIOMES)} biomes.")


if __name__ == "__main__":
    main()
