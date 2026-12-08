"""Design the sand ribbon passing over Charlie and bake its foreground texture."""

import argparse
from math import exp, hypot, pi, sin
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, ROOT, SOURCE, at_native_scale

BOARD_ORIGIN = (274, 190)
FRAME_ORIGIN = (-170, 138)


def foreground_ribbon():
    layer = Image.new("RGBA", (530, 178))
    for x in range(layer.width):
        u = x / (layer.width - 1)
        edge = sin(pi * u) ** 0.88
        for y in range(layer.height):
            v = y / (layer.height - 1)
            height = 0.71 - 0.29 * u + 0.053 * sin(u * 18)
            body = exp(-((v - height) / 0.145) ** 2)
            streamer = exp(-((v - height + 0.105 + 0.049 * sin(u * 23.0)) / 0.047) ** 2)
            apron = exp(-((v - height + 0.19) / 0.19) ** 2)
            shear = 0.78 + 0.14 * sin(u * 66 + v * 141) + 0.08 * sin(u * 139 - v * 58)
            density = edge * sin(pi * v) ** 1.35 * (0.72 * body + 0.32 * streamer + 0.27 * apron) * shear
            layer.putpixel((x, y), (244, 200, 143, round(density * 207 / 3) * 3))
    return at_native_scale(layer)


def smooth(low, high, value):
    progress = min(1.0, max(0.0, (value - low) / (high - low)))
    return progress * progress * (3.0 - 2.0 * progress)


def show_crossing(painting, ribbon):
    position = tuple(a + b for a, b in zip(BOARD_ORIGIN, FRAME_ORIGIN))
    veil = ribbon.copy()
    for y in range(veil.height):
        for x in range(veil.width):
            px, py = x + FRAME_ORIGIN[0], y + FRAME_ORIGIN[1]
            head = 0.48 + 0.52 * smooth(12.0, 51.0, hypot(px - 186, py - 315))
            key = 0.12 + 0.88 * smooth(23.0, 65.0, hypot(px - 341, py - 341))
            red, green, blue, alpha = veil.getpixel((x, y))
            veil.putpixel((x, y), (red, green, blue, round(alpha * min(head, key) * 0.96)))
    painting.alpha_composite(veil, position)
    rng = Random(32)
    grains = Image.new("RGBA", painting.size)
    pen = ImageDraw.Draw(grains)
    for _ in range(64):
        x = rng.randint(130, 875)
        y = round(rng.gauss(553 - x * 0.075, 24.0))
        if hypot(x - 614, y - 531) > 45:
            pen.line((x, y, x + rng.randint(2, 8), y - 1), fill=(255, 226, 175, rng.randrange(31, 120)))
    painting.alpha_composite(grains)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    with Image.open(ROOT / "art/review/the-key-ambience-v3/effects-off-on.png") as baseline:
        painting = baseline.crop((0, 58, 1106, 934)).convert("RGBA")
    ribbon = foreground_ribbon()
    show_crossing(painting, ribbon)
    painting.save(SOURCE / "desert-storm-over-charlie.webp", lossless=True)
    if not args.compose_only:
        ribbon.save(OUTPUT / "desert-storm-crossing-veil.png", optimize=True)


if __name__ == "__main__":
    main()
