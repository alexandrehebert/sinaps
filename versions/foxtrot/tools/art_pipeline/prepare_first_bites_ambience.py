"""Compose the First Bites wind, canopy shade and mist source artwork."""

from math import exp, sin, tau
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/first-bites-forest-v1"
OUTPUT = ROOT / "game/sluice/art/biomes"
BOARD_ORIGIN = (401, 245)


def native(image):
    return image.resize((image.width * 2, image.height * 2), Image.Resampling.NEAREST)


def shade():
    mask = Image.new("L", (432, 280))
    draw = ImageDraw.Draw(mask)
    masses = [(18, 12, 90, 63), (51, 36, 147, 99), (98, 74, 224, 141),
              (167, 114, 269, 164), (236, 133, 337, 188), (288, 163, 385, 220),
              (328, 190, 415, 246), (155, 156, 212, 194), (57, 98, 133, 138),
              (56, 166, 143, 205), (112, 191, 194, 232), (189, 214, 267, 257)]
    for x0, y0, x1, y1 in masses:
        draw.ellipse((x0, y0, x1, y1), fill=58)
    for x, y, r in [(112, 78, 12), (138, 105, 9), (176, 125, 13), (218, 139, 10),
                    (247, 151, 8), (283, 175, 12), (333, 192, 10), (349, 210, 7),
                    (95, 182, 10), (130, 200, 13), (165, 220, 6), (218, 235, 11)]:
        draw.ellipse((x-r, y-r//2, x+r, y+r//2), fill=0)
    mask = mask.filter(ImageFilter.GaussianBlur(4)).point(lambda a: round(a / 5) * 5)
    texture = Image.new("RGBA", mask.size, (23, 26, 31))
    texture.putalpha(mask)
    return native(texture)


def mist():
    image = Image.new("RGBA", (220, 49))
    for y in range(image.height):
        for x in range(image.width):
            u = x / (image.width - 1)
            envelope = sin(tau * u / 2) ** 1.3
            center = 26 + 5 * sin(u * 9) - 2 * sin(u * 20)
            broad = exp(-((y - center) / 8.0) ** 2) * (0.65 + 0.35 * sin(u * 12 + 0.8) ** 2)
            strand = exp(-((y - center + 8 + 2 * sin(u * 15)) / 3.5) ** 2)
            wisps = 0.86 + 0.14 * sin(u * 31 - y * 0.41)
            alpha = envelope * (0.79 * broad + 0.25 * strand) * wisps
            image.putpixel((x, y), (171, 187, 170, round(61 * alpha / 3) * 3))
    return native(image)

def place(painting, image, x, y, opacity=1.0):
    if opacity != 1.0:
        image = image.copy()
        image.putalpha(image.getchannel("A").point(lambda alpha: round(alpha * opacity)))
    painting.alpha_composite(image, (BOARD_ORIGIN[0] + x, BOARD_ORIGIN[1] + y))


def pose_ferns(painting):
    # Match the floor shader's three board-space masks and rooted fronds.
    original = painting.copy()
    patches = [
        (347, 245, 57, 45, 5),
        (184, 750, 63, 48, 4),
        (1090, 778, 62, 40, 4),
    ]
    for center_x, center_y, width, height, bend in patches:
        for y in range(center_y - height, center_y + height, 2):
            for x in range(center_x - width, center_x + width, 2):
                dx = (x - center_x) / width
                dy = (y - center_y) / height
                weight = min(1.0, max(0.0, (1.0 - dx * dx - dy * dy) * 2.5))
                weight *= min(1.0, max(0.0, 0.45 - dy) * 1.6)
                shift = round(weight * bend * 0.5) * 2
                painting.paste(original.crop((x - shift, y, x - shift + 2, y + 2)), (x, y))


def main():
    canopy = shade()
    fog = mist()
    with Image.open(SOURCE / "forest-retouch.png") as source:
        painting = native(source.convert("RGBA").resize((680, 454), Image.Resampling.NEAREST))
    pose_ferns(painting)
    place(painting, fog, -215, 28, 0.68)
    place(painting, fog, 290, 422, 0.62)
    place(painting, canopy, -162, -90)
    place(painting, fog, -173, 294, 0.75)
    painting.save(SOURCE / "forest-ambience.png", optimize=True)

    # Register the effect layers after composing the map.
    canopy.save(OUTPUT / "forest-canopy-shade.png", optimize=True)
    fog.save(OUTPUT / "forest-ground-fog.png", optimize=True)


if __name__ == "__main__":
    main()
