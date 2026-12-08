"""Design volcanic smoke, vent glow and ember plumes over the full Vortex Riff route."""

import argparse
from math import exp, pi, sin
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, SOURCE, at_native_scale

ORIGIN = (162, 465)
VENTS = ((254, 407), (748, 108), (1108, 347), (1122, 180), (1098, -53),
         (1318, 390), (1814, 370), (2113, -48))


def smoke():
    layer = Image.new("RGBA", (188, 119))
    for y in range(layer.height):
        h = 1.0 - y / (layer.height - 1)
        center = 55 + 86 * h ** 1.5 + 9 * sin(h * 14.0)
        breadth = 8.0 + 32.0 * h
        for x in range(layer.width):
            u = x / (layer.width - 1)
            axis = (x - center) / breadth
            body = exp(-(axis ** 2))
            eddy = exp(-((axis - 0.7 * sin(h * 14.0)) / 0.66) ** 2)
            waves = 0.71 + 0.17 * sin(h * 39 + axis * 4.0) + 0.12 * sin(h * 61 - axis * 8.0)
            density = sin(pi * h) ** 1.12 * sin(pi * u) ** 0.45 * (0.63 * body + 0.41 * eddy) * waves
            heat = exp(-(h / 0.39) ** 2)
            rgb = (round(38 + 103 * heat), round(31 + 44 * heat), round(43 + 13 * heat))
            layer.putpixel((x, y), (*rgb, round(density * 149 / 3) * 3))
    return at_native_scale(layer)


def vent_light():
    layer = Image.new("RGBA", (107, 59))
    for y in range(layer.height):
        for x in range(layer.width):
            dx, dy = (x - 53) / 27, (y - 29 - 0.27 * (x - 53)) / 13
            core = exp(-(dx * dx + dy * dy))
            broad = exp(-(dx * dx + dy * dy) * 0.46)
            bounds = sin(pi * x / 106) * sin(pi * y / 58)
            layer.putpixel((x, y), (255, 114, 44, round((58 * core + 17 * broad) * bounds / 3) * 3))
    return at_native_scale(layer)


def place(painting, layer, x, y, alpha):
    stencil = layer.copy()
    stencil.putalpha(layer.getchannel("A").point(lambda a: round(a * alpha)))
    painting.alpha_composite(stencil, (ORIGIN[0] + x, ORIGIN[1] + y))


def show_embers(painting):
    rng = Random(514)
    layer = Image.new("RGBA", painting.size)
    pen = ImageDraw.Draw(layer)
    for index, (x, y) in enumerate(VENTS):
        for _ in range(38 if index in (2, 3, 4) else 19):
            lift = rng.random()
            px = round(ORIGIN[0] + x + 68 * lift + rng.gauss(0, 22 * lift + 5))
            py = round(ORIGIN[1] + y - 174 * lift)
            opacity = round(rng.uniform(76, 229) * sin(pi * lift))
            pen.line((px, py, px - rng.randrange(0, 3), py + rng.randrange(2, 7)),
                     fill=(255, rng.randrange(94, 201), 68, opacity), width=rng.choice((1, 2, 2)))
    painting.alpha_composite(layer)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    ash, glow = smoke(), vent_light()
    with Image.open(SOURCE / "biome-vortexes/vortex-riff.webp") as base:
        painting = base.convert("RGBA")
    for index, (x, y) in enumerate(VENTS):
        if index not in (2, 3, 4):
            place(painting, glow, x - 107, y - 59, 0.72)
        place(painting, ash, x - 104, y - 208, 0.94 if index in (2, 3, 4) else 0.67)
    show_embers(painting)
    painting.save(SOURCE / "vortex-riff-embers-and-smoke.webp", lossless=True)
    if args.compose_only:
        return
    ash.save(OUTPUT / "volcanic-vent-smoke.png", optimize=True)
    glow.save(OUTPUT / "volcanic-vent-glow.png", optimize=True)


if __name__ == "__main__":
    main()
