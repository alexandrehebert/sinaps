"""Compose a passing fog bank and a foreground snow squall at gameplay scale."""

import argparse
from math import exp, hypot, pi, sin
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, ROOT, SOURCE, at_native_scale


def forest_fog():
    layer = Image.new("RGBA", (458, 128))
    for x in range(layer.width):
        u = x / (layer.width - 1)
        for y in range(layer.height):
            v = y / (layer.height - 1)
            center = 0.53 + 0.085 * sin(9.5 * u) + 0.04 * sin(25.0 * u)
            body = exp(-((v - center) / 0.17) ** 2)
            upper = exp(-((v - center + 0.17 + 0.045 * sin(21.5 * u)) / 0.10) ** 2)
            trail = exp(-((v - center - 0.12 + 0.04 * sin(15.0 * u)) / 0.075) ** 2)
            breakup = 0.77 + 0.14 * sin(u * 22.0 + v * 14.0) + 0.09 * sin(u * 46.0 - v * 32.0)
            density = sin(pi * u) ** 0.92 * sin(pi * v) * (0.76 * body + 0.48 * upper + 0.22 * trail) * breakup
            layer.putpixel((x, y), (179, 201, 190, round(density * 191 / 3) * 3))
    return at_native_scale(layer)


def snow_squall():
    layer = Image.new("RGBA", (472, 124))
    for x in range(layer.width):
        u = x / (layer.width - 1)
        for y in range(layer.height):
            v = y / (layer.height - 1)
            center = 0.75 - 0.40 * u + 0.062 * sin(u * 14.0)
            billow = exp(-((v - center) / 0.16) ** 2)
            blowout = exp(-((v - center + 0.12 + 0.053 * sin(u * 17.0)) / 0.085) ** 2)
            jet = exp(-((v - center - 0.08 + 0.033 * sin(u * 32.0)) / 0.045) ** 2)
            wind = 0.76 + 0.16 * sin(u * 47.0 + v * 113.0) + 0.08 * sin(u * 139.0 - v * 51.0)
            density = sin(pi * u) ** 0.82 * sin(pi * v) ** 1.25 * (0.74 * billow + 0.48 * blowout + 0.26 * jet) * wind
            layer.putpixel((x, y), (215, 235, 251, round(density * 186 / 3) * 3))
    return at_native_scale(layer)


def show_layer(source, destination, layer, origin, face):
    with Image.open(source) as original:
        result = original.convert("RGBA")
    overlay = layer.copy()
    alpha = overlay.getchannel("A")
    for y in range(alpha.height):
        for x in range(alpha.width):
            distance = hypot(x + origin[0] - face[0], y + origin[1] - face[1])
            v = min(1.0, max(0.0, (distance - 12.0) / 47.0))
            alpha.putpixel((x, y), round(alpha.getpixel((x, y)) * (0.48 + 0.52 * v * v * (3.0 - 2.0 * v))))
    overlay.putalpha(alpha)
    result.alpha_composite(overlay, origin)
    if destination.name.startswith("portal"):
        rng = Random(619)
        particles = Image.new("RGBA", result.size)
        ink = ImageDraw.Draw(particles)
        for _ in range(51):
            x = rng.randrange(67, 1000)
            y = round(rng.gauss(547 - 0.14 * x, 42))
            if hypot(x - face[0], y - face[1]) > 31:
                ink.line((x, y, x + rng.randrange(2, 11), y - rng.randrange(1, 3)),
                         fill=(231, 246, 255, rng.randrange(53, 177)))
        result.alpha_composite(particles)
    result.save(destination, lossless=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    forest, snow = forest_fog(), snow_squall()
    review = ROOT / "art/review"
    show_layer(review / "first-bites-ambience-v3/in-game.png", SOURCE / "forest-fog-over-charlie.webp",
               forest, (43, 336), (470, 473))
    show_layer(review / "portal-crossing-ambience-v1/portal-crossing.png", SOURCE / "portal-snow-over-charlie.webp",
               snow, (-28, 318), (282, 412))
    if not args.compose_only:
        forest.save(OUTPUT / "forest-crossing-fog.png", optimize=True)
        snow.save(OUTPUT / "snow-crossing-squall.png", optimize=True)


if __name__ == "__main__":
    main()
