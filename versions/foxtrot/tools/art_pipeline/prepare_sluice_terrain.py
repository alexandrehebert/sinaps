"""Bake and validate Foxtrot biome terrain at its registered pixel pitch."""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageEnhance

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "game/sluice/art/biomes"
TERRAIN_SETS = {
    "biome-terrain-v2": {
        "forest": (94, 68, 0.90),
        "desert": (135, 104, 0.82),
        "snow": (151, 113, 0.87),
        "volcanic": (91, 66, 0.89),
    },
    "biome-terrain-expansion-v1": {
        "urban": (113, 84, 0.82),
        "sea": (130, 89, 0.88),
        "tropical": (111, 76, 0.88),
        "temple": (143, 99, 0.81),
    },
}
PIXEL_SCALE = 2
GROUND_SIZE = (496, 496)
RIM_SIZE = (248, 24)
GROUND_COLORS = 24
RIM_COLORS = 16


def wrap_horizontal(image, overlap):
    width, height = image.size
    period = width - overlap
    tile = image.crop((0, 0, period, height))
    tail = image.crop((period, 0, width, height))
    head = image.crop((0, 0, overlap, height))
    tile.paste(Image.composite(head, tail, seam_mask(head, tail)), (0, 0))
    return ImageChops.offset(tile, -overlap // 2, 0)


def seam_mask(head, tail):
    # Follow matching colors through the overlap to preserve hard painted shapes.
    width, height = head.size
    difference = ImageChops.difference(head, tail)
    if head.mode == "RGBa":
        red, green, blue, alpha = difference.split()
        difference = ImageChops.lighter(Image.merge("RGB", (red, green, blue)).convert("L"), alpha)
    else:
        difference = difference.convert("L")
    prior_costs = [0.0] * width
    parents = []
    for y in range(height):
        row = [min(range(max(0, x - 1), min(width, x + 2)), key=prior_costs.__getitem__)
               for x in range(width)]
        prior_costs = [prior_costs[parent] + difference.getpixel((x, y)) + abs(x - width // 2) * 0.4
                       for x, parent in enumerate(row)]
        parents.append(row)
    cut = min(range(width), key=prior_costs.__getitem__)
    mask = Image.new("L", (width, height))
    for y in range(height - 1, -1, -1):
        mask.paste(255, (cut, y, width, y + 1))
        cut = parents[y][cut]
    return mask


def render_ground(panel, target_light, saturation):
    size = GROUND_SIZE[0] // PIXEL_SCALE
    overlap = 24
    tile = panel.convert("RGB").resize((size + overlap, size + overlap), Image.Resampling.LANCZOS)
    tile = wrap_horizontal(tile, overlap).transpose(Image.Transpose.TRANSPOSE)
    tile = wrap_horizontal(tile, overlap).transpose(Image.Transpose.TRANSPOSE)
    tile = ImageEnhance.Color(tile).enhance(saturation)
    light = tile.convert("L").histogram()
    average = sum(value * count for value, count in enumerate(light)) / (size * size)
    lift = round(target_light - average)
    tile = tile.point(lambda value: value + lift)
    tile = tile.quantize(colors=GROUND_COLORS, dither=Image.Dither.NONE).convert("RGB")
    return tile.resize(GROUND_SIZE, Image.Resampling.NEAREST)


def render_rim(strip):
    width, height = (span // PIXEL_SCALE for span in RIM_SIZE)
    overlap = 12
    rim = strip.convert("RGBa").resize((width + overlap, height - 2), Image.Resampling.LANCZOS)
    rim = wrap_horizontal(rim, overlap).convert("RGBA")
    alpha = rim.getchannel("A").point(lambda value: 255 if value >= 140 else 0)
    colors = rim.quantize(colors=RIM_COLORS, dither=Image.Dither.NONE).convert("RGB")
    colors.putalpha(alpha)
    tile = Image.new("RGBA", (width, height))
    tile.paste(colors, (0, 1), alpha)
    return tile.resize(RIM_SIZE, Image.Resampling.NEAREST)


def validate(tile, size, palette_limit, name):
    expected_mode = "RGBA" if size == RIM_SIZE else "RGB"
    if tile.mode != expected_mode or tile.size != size:
        raise ValueError(f"{name} must be {expected_mode} at {size[0]} × {size[1]}")
    logical_size = tuple(span // PIXEL_SCALE for span in size)
    logical = tile.resize(logical_size, Image.Resampling.NEAREST)
    if any(channel != (0, 0) for channel in ImageChops.difference(
            tile, logical.resize(size, Image.Resampling.NEAREST)).getextrema()):
        raise ValueError(f"{name} must use the aligned 2 × 2 terrain pixel grid")
    colors = logical.getcolors(palette_limit + (expected_mode == "RGBA"))
    if colors is None:
        raise ValueError(f"{name} exceeds its {palette_limit}-color palette")
    if expected_mode == "RGBA":
        alpha = {pixel[3] for _, pixel in colors}
        if alpha != {0, 255}:
            raise ValueError(f"{name} must contain both solid and transparent pixels only")


def output_tile(name, layer, tile, size, palette_limit):
    name = f"{name}-terrain-{layer}.png"
    validate(tile, size, palette_limit, name)
    tile.save(OUTPUT / name, optimize=True)


def bake(source, target_light):
    for name, (floor_light, exterior_light, saturation) in target_light.items():
        with Image.open(source / f"{name}.png") as atlas:
            width, height = atlas.size
            split = width // 2
            for layer, crop, light in (
                ("floor", (0, 0, split, height), floor_light),
                ("exterior", (split, 0, width, height), exterior_light),
            ):
                left, top, right, bottom = crop
                # Trim the atlas divider and outer framing pixels before wrapping.
                panel = atlas.crop((left + 3, top + 3, right - 3, bottom - 3))
                tile = render_ground(panel, light, saturation)
                output_tile(name, layer, tile, GROUND_SIZE, GROUND_COLORS)

    with Image.open(source / "rims.png") as atlas:
        width, _ = atlas.size
        spans = find_rim_rows(atlas, len(target_light))
        for name, (top, bottom) in zip(target_light, spans):
            strip = atlas.crop((round(width * 0.02), top, round(width * 0.98), bottom))
            output_tile(name, "rim", render_rim(strip), RIM_SIZE, RIM_COLORS)


def find_rim_rows(atlas, count):
    width, height = atlas.size
    alpha = atlas.getchannel("A").point(lambda value: 255 if value >= 140 else 0)
    occupied = alpha.resize((1, height), Image.Resampling.BOX)
    spans = []
    top = None
    for y in range(height):
        if occupied.getpixel((0, y)) >= 6:
            if top is None:
                top = y
        elif top is not None:
            if y - top >= width // 26:
                spans.append((max(0, top - 3), min(height, y + 3)))
            top = None
    if len(spans) != count:
        raise ValueError(f"Expected {count} isolated opaque strips, found {spans}")
    return spans


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Validate the checked-in PNGs")
    args = parser.parse_args()
    if not args.check:
        for directory, target_light in TERRAIN_SETS.items():
            bake(ROOT / "art/source" / directory, target_light)
    biomes = [name for terrain_set in TERRAIN_SETS.values() for name in terrain_set]
    for name in biomes:
        for layer, size, colors in (
            ("floor", GROUND_SIZE, GROUND_COLORS),
            ("exterior", GROUND_SIZE, GROUND_COLORS),
            ("rim", RIM_SIZE, RIM_COLORS),
        ):
            file = OUTPUT / f"{name}-terrain-{layer}.png"
            with Image.open(file) as tile:
                validate(tile, size, colors, file.name)
    print(f"Verified {len(biomes) * 3} Foxtrot terrain textures.")


if __name__ == "__main__":
    main()
