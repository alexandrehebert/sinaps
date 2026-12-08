"""Design The Key's sand squalls and moving scrub in the full map, then bake their layers."""

import argparse
from math import cos, exp, pi, sin, tau
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, SOURCE, at_native_scale, cloud_shadow, place

SCRUB_COUNT = 9
DEVIL_COUNT = 12
SCRUB_POSITIONS = ((-45, 104), (415, -41), (602, 375), (99, 546))


def scrub_layers():
    with Image.open(OUTPUT / "desert-campaign-props.png") as atlas:
        original = atlas.crop((136, 0, 208, 54)).resize((36, 27), Image.Resampling.NEAREST).convert("RGBA")
    blades = Image.new("L", original.size)
    ink = ImageDraw.Draw(blades)
    for branch in (
        [(14, 17), (13, 12), (9, 7), (9, 5), (12, 6), (18, 12), (19, 19)],
        [(17, 18), (17, 10), (20, 4), (22, 3), (22, 6), (20, 12), (21, 19)],
        [(19, 19), (23, 10), (26, 6), (28, 6), (27, 10), (23, 18)],
        [(22, 18), (27, 11), (31, 9), (32, 11), (29, 14), (25, 19)],
        [(14, 18), (9, 16), (4, 15), (3, 12), (8, 12), (13, 14), (16, 18)],
    ):
        ink.polygon(branch, fill=255)
    particles = Image.new("RGBA", original.size)
    still = original.copy()
    # Fill under the lifted blade tips with the adjacent sandstone paint.
    soil = (140, 81, 50, 255)
    for x in range(original.width):
        for y in range(3, 20):
            if blades.getpixel((x, y)) and original.getpixel((x, y))[3]:
                particles.putpixel((x, y), original.getpixel((x, y)))
                still.putpixel((x, y), soil)
    return still, particles


def scrub_cel(still, blades, strength):
    cel = still.copy()
    for y in range(2, 20):
        flex = ((20 - y) / 17) ** 1.5
        shift = round(strength * 4.4 * flex)
        for x in range(blades.width - shift):
            pixel = blades.getpixel((x, y))
            if pixel[3]:
                cel.putpixel((x + shift, y), pixel)
    return cel


def squall():
    image = Image.new("RGBA", (181, 60))
    for x in range(image.width):
        u = x / (image.width - 1)
        envelope = sin(pi * u) ** 1.22
        for y in range(image.height):
            base = 41 - 16 * u + 2.8 * sin(7 * u)
            low = exp(-((y - base) / (5.2 + 2.4 * sin(pi * u))) ** 2)
            crest = base - (5 + 18 * sin(pi * u) ** 2) * (0.65 + 0.35 * sin(12 * u + 1.0))
            rise = exp(-((y - crest) / 7.0) ** 2)
            curl = exp(-((y - base + 7 * sin(11 * u + 0.6)) / 2.4) ** 2)
            strata = 0.76 + 0.24 * sin(39 * u - 0.42 * y)
            density = envelope * (0.83 * low + 0.39 * rise + 0.31 * curl) * strata
            image.putpixel((x, y), (229, 174, 105, round(min(111, density * 116) / 3) * 3))
    return image


def dust_devil(spin):
    image = Image.new("RGBA", (58, 54))
    for y in range(5, 51):
        climb = (48 - y) / 43
        width = 4.7 + 8.7 * max(0.0, climb) + 6 * exp(-((y - 46) / 6.5) ** 2)
        axis = 26 + 7 * max(0.0, climb)
        for x in range(image.width):
            halo = exp(-((x - axis) / (width * 1.24)) ** 2)
            fade = min(1.0, (y-5) / 11, (51-y) / 5)
            core = halo * fade * (25 + 18 * exp(-((y - 42) / 13) ** 2))
            image.putpixel((x, y), (223, 170, 106, round(core / 2) * 2))

    rng = Random(43)
    draw = ImageDraw.Draw(image)
    for _ in range(76):
        altitude = rng.random()
        angle = rng.uniform(0.0, tau) + spin + altitude * 12
        radius = (4 + altitude * 11 + 6 * exp(-(altitude / 0.18) ** 2)) * rng.uniform(0.45, 1.35)
        x = round(25 + altitude * 8 + sin(angle) * radius)
        y = round(47 - altitude * 39 + 0.27 * radius * cos(angle))
        alpha = round((0.68 + 0.32 * cos(angle)) * rng.uniform(60, 149) * (1.0 - 0.56 * altitude))
        draw.line((x, y, x + int(rng.random() > 0.65), y), fill=(238, 190, 124, alpha))
    return image


def grit_preview(painting, x, y):
    rng = Random(77)
    layer = Image.new("RGBA", (362, 120))
    draw = ImageDraw.Draw(layer)
    for _ in range(28):
        offset = rng.randint(12, 343)
        height = round(rng.gauss(67 - offset * 0.09, 12))
        draw.line((offset, height, offset + rng.randint(1, 5), height),
                  fill=(247, 208, 150, rng.randint(38, 129)), width=2)
    place(painting, layer, x, y, 0.74)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()

    still, blades = scrub_layers()
    storm = at_native_scale(squall())
    with Image.open(SOURCE / "painted-boundaries/desert.webp") as baseline:
        composition = baseline.convert("RGBA")
    for index, (x, y) in enumerate(SCRUB_POSITIONS):
        scrub = at_native_scale(scrub_cel(still, blades, (0.7, 0.22, 0.82, 0.45)[index]))
        place(composition, scrub, x - 36, y - 27, 0.96)
    place(composition, cloud_shadow(), -294, 6, 0.90)
    place(composition, storm, -266, 180, 0.93)
    place(composition, storm, 589, 294, 0.86)
    place(composition, storm, -20, 504, 0.75)
    grit_preview(composition, -266, 180)
    grit_preview(composition, 589, 294)
    place(composition, at_native_scale(dust_devil(0.8)), 456, 486, 0.9)
    composition.save(SOURCE / "desert-squalls.png", optimize=True)
    if args.compose_only:
        return

    scrub_strip = Image.new("RGBA", (still.width * SCRUB_COUNT, still.height))
    for frame in range(SCRUB_COUNT):
        scrub_strip.paste(scrub_cel(still, blades, frame / (SCRUB_COUNT - 1)), (frame * still.width, 0))
    vortex_strip = Image.new("RGBA", (58 * DEVIL_COUNT, 54))
    for frame in range(DEVIL_COUNT):
        vortex_strip.paste(dust_devil(tau * frame / DEVIL_COUNT), (frame * 58, 0))
    at_native_scale(scrub_strip).save(OUTPUT / "desert-scrub-sway.png", optimize=True)
    at_native_scale(vortex_strip).save(OUTPUT / "desert-dust-devil.png", optimize=True)
    storm.save(OUTPUT / "desert-sand-squall.png", optimize=True)


if __name__ == "__main__":
    main()
