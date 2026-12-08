"""Compose The Key with cloud shadow and sand gusts, then register the effect layers."""

from math import exp, pi, sin
from pathlib import Path
from random import Random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/full-maps"
OUTPUT = ROOT / "game/sluice/art/biomes"
BOARD_ORIGIN = (401, 230)


def at_native_scale(image):
    return image.resize((image.width * 2, image.height * 2), Image.Resampling.NEAREST)


def cloud_shadow():
    mask = Image.new("L", (470, 250))
    draw = ImageDraw.Draw(mask)
    draw.polygon([(103, 172), (107, 123), (179, 88), (249, 62), (315, 77),
                  (362, 99), (349, 140), (282, 180), (174, 196)], fill=61)
    for bounds in [(38, 118, 186, 209), (108, 92, 258, 181),
                   (188, 48, 338, 152), (268, 57, 425, 152), (225, 117, 379, 183)]:
        draw.ellipse(bounds, fill=61)

    trailing_lobe = Image.new("L", mask.size)
    ImageDraw.Draw(trailing_lobe).ellipse((313, 107, 446, 194), fill=33)
    mask = ImageChops.lighter(mask, trailing_lobe)
    mask = mask.filter(ImageFilter.GaussianBlur(12)).point(lambda alpha: round(alpha / 3) * 3)
    shadow = Image.new("RGBA", mask.size, (53, 40, 49))
    shadow.putalpha(mask)
    return at_native_scale(shadow)


def sand_trail():
    trail = Image.new("RGBA", (119, 40), (235, 184, 118, 0))
    for x in range(trail.width):
        progress = x / (trail.width - 1)
        envelope = sin(pi * progress) ** 1.35
        center = 28 - 19 * progress + 3 * sin(2 * pi * progress)
        for y in range(trail.height):
            drift = 0.7 * exp(-((y - center) / 4.1) ** 2)
            curl = 0.5 * exp(-((y - center + 5 * sin(pi * progress)) / 1.5) ** 2)
            alpha = round(58 * envelope * (drift + curl) / 3) * 3
            trail.putpixel((x, y), (235, 184, 118, alpha))

    rng = Random(182)
    draw = ImageDraw.Draw(trail)
    for _ in range(40):
        x = rng.randrange(15, 109)
        progress = x / (trail.width - 1)
        y = round(28 - 19 * progress + 3 * sin(2 * pi * progress) + rng.gauss(-1, 4))
        alpha = round(rng.uniform(41, 115) * sin(pi * progress))
        draw.line((x, y, x + rng.choice((0, 0, 1, 2)), y), fill=(248, 204, 140, alpha))
    return at_native_scale(trail)


def place(painting, image, x, y, opacity):
    image = image.copy()
    image.putalpha(image.getchannel("A").point(lambda alpha: round(alpha * opacity)))
    painting.alpha_composite(image, (BOARD_ORIGIN[0] + x, BOARD_ORIGIN[1] + y))


def main():
    shadow = cloud_shadow()
    sand = sand_trail()
    with Image.open(SOURCE / "desert.png") as registered_map:
        painting = registered_map.convert("RGBA")

    place(painting, shadow, -294, 6, 0.94)
    place(painting, sand, -302, 254, 0.82)
    place(painting, sand, 603, 235, 0.69)
    place(painting, sand, 108, 526, 0.79)
    painting.save(SOURCE / "desert-wind.png", optimize=True)

    shadow.save(OUTPUT / "desert-cloud-shadow.png", optimize=True)
    sand.save(OUTPUT / "desert-sand-gust.png", optimize=True)


if __name__ == "__main__":
    main()
