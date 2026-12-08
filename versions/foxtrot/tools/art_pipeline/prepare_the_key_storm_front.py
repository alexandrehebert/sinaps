"""Design The Key's larger sandstorm in the full map, then register its dust layers."""

import argparse
from math import exp, pi, sin
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, SOURCE, at_native_scale, cloud_shadow, place
from prepare_the_key_squalls import dust_devil, squall


def dust_front(width, height, foreground=False):
    image = Image.new("RGBA", (width, height))
    tint = (243, 196, 135) if foreground else (222, 173, 114)
    peak = 142 if foreground else 157
    for x in range(width):
        u = x / (width - 1)
        edge = sin(pi * u) ** 0.88
        for y in range(height):
            v = y / (height - 1)
            skirt = sin(pi * v) ** 1.45
            center = 0.75 - 0.51 * u + 0.054 * sin(u * 13.0)
            sheet = exp(-((v - center) / 0.18) ** 2)
            curl = exp(-((v - center + 0.115 + 0.049 * sin(u * 29.0)) / 0.050) ** 2)
            bank = exp(-((v - center + 0.18) / 0.22) ** 2)
            streak = 0.83 + 0.11 * sin(u * 96.0 - v * 85.0) + 0.06 * sin(u * 29.0 + v * 38.0)
            alpha = edge * skirt * (0.56 * sheet + 0.27 * curl + 0.47 * bank) * streak
            image.putpixel((x, y), (*tint, round(peak * alpha / 3) * 3))
    return at_native_scale(image)


def art_grit(painting):
    rng = Random(297)
    grit = Image.new("RGBA", (910, 484))
    pen = ImageDraw.Draw(grit)
    for _ in range(133):
        x = rng.randrange(40, 850)
        y = round(rng.gauss(347.0 - x * 0.23, 44.0))
        pen.line((x, y, x + rng.randrange(2, 12), y - 1),
                 fill=(255, 218, 159, rng.randrange(28, 91)), width=rng.choice((1, 1, 2)))
    place(painting, grit, -172, -30, 0.91)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    back = dust_front(610, 246)
    front = dust_front(530, 186, foreground=True)

    with Image.open(SOURCE / "painted-boundaries/desert.webp") as baseline:
        painting = baseline.convert("RGBA")
    place(painting, cloud_shadow(), -294, 6, 0.73)
    place(painting, back, -381, -135, 0.90)
    place(painting, back, -212, 137, 0.75)
    place(painting, at_native_scale(squall()), -205, 417, 0.84)
    place(painting, at_native_scale(dust_devil(0.8)), 478, 484, 0.81)
    place(painting, front, -225, 82, 0.81)
    art_grit(painting)
    painting.save(SOURCE / "desert-storm-front.png", optimize=True)
    if args.compose_only:
        return
    back.save(OUTPUT / "desert-storm-bank.png", optimize=True)
    front.save(OUTPUT / "desert-storm-veil.png", optimize=True)


if __name__ == "__main__":
    main()
