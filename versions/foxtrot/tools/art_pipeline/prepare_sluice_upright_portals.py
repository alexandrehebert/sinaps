"""Register the original portal paint with a continuous, legless base."""

from math import sqrt
from pathlib import Path

from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[2] / "game/sluice/art/portals"
ENERGY_SIZE = (108, 168)
CRACK_SIZE = (129, 48)
ENERGY_FRAMES = ("blue.png", "orange.png", "amber-close/closed.png", "amber-close/embers.png",
                 "amber-close/ribbon.png", "amber-close/parting.png")
CRACK_FRAME = "floor-cracks-v2.png"
BASELINE = 152  # Matches the sprite offset and the shared closure pivot.
BASE_JOIN = 125  # Both original arches still have a continuous opening here.
RIM_LIGHTS = {"blue.png": (166, 241, 255), "orange.png": (255, 220, 117)}


def aperture_span(paint, y):
    """Find the continuous opening in a source row, excluding stray sparks."""
    alpha = paint.getchannel("A")
    center = paint.width // 2
    left = next(x + 1 for x in range(center, -1, -1) if alpha.getpixel((x, y)) < 128)
    right = next(x for x in range(center, paint.width) if alpha.getpixel((x, y)) < 128)
    return left, right


def reshape_base(frame):
    with Image.open(ART / frame) as source:
        original = source.convert("RGBA").resize(ENERGY_SIZE, Image.Resampling.BICUBIC)
    paint = original.copy()
    paint.paste((0, 0, 0, 0), (0, BASE_JOIN, paint.width, paint.height))
    left, right = aperture_span(original, BASE_JOIN)
    start_center = (left + right) / 2
    half_width = (right - left) / 2
    height = BASELINE - BASE_JOIN
    for y in range(BASE_JOIN, BASELINE):
        t = (y - BASE_JOIN + 0.5) / height
        source_y = BASE_JOIN + round(5 * t)
        source_l, source_r = aperture_span(original, source_y)
        # Retain the original rim and current colors as the opening narrows.
        radius = half_width * sqrt(1 - t * t)
        center = start_center + (paint.width / 2 - start_center) * t
        target_l, target_r = round(center - radius), round(center + radius)
        strip = original.crop((source_l - 1, source_y, source_r + 1, source_y + 1))
        strip = strip.resize((target_r - target_l + 2, 1), Image.Resampling.BICUBIC)
        paint.paste(strip, (target_l - 1, y))
        for x in range(target_l, target_r):
            r, g, b, alpha = paint.getpixel((x, y))
            u = (x + 0.5 - center) / half_width
            thickness = (1 - u * u - t * t) * height / 2
            highlight = 0.48 * max(0, t - 0.35) * max(0, 1 - abs(thickness - 1.25) / 2.0)
            color = tuple(round(value + (rim - value) * highlight)
                          for value, rim in zip((r, g, b), RIM_LIGHTS[frame]))
            paint.putpixel((x, y), (*color, alpha))
    return paint


def narrow_amber(amber, width, height):
    paint = Image.new("RGBA", ENERGY_SIZE)
    crop = amber.getbbox()
    source = amber.crop((crop[0], crop[1], crop[2], BASELINE))
    scaled = source.resize((width, height), Image.Resampling.LANCZOS)
    paint.paste(scaled, ((paint.width - width) // 2, BASELINE - height))
    return paint


def paint_closed():
    sprite = Image.new("RGBA", ENERGY_SIZE)
    draw = ImageDraw.Draw(sprite)
    center = ENERGY_SIZE[0] // 2
    draw.line((center - 14, BASELINE - 2, center + 13, BASELINE - 2), fill="#ae5134")
    draw.line((center - 7, BASELINE - 3, center + 6, BASELINE - 3), fill="#ffdf7d")
    draw.point((center - 4, BASELINE - 5), fill="#f69a39")
    return sprite


def main():
    output = ART / "native"
    (output / "amber-close").mkdir(parents=True, exist_ok=True)
    blue, amber = (reshape_base(frame) for frame in ENERGY_FRAMES[:2])
    energy = (blue, amber, paint_closed(), narrow_amber(amber, 26, 42),
              narrow_amber(amber, 52, 88), narrow_amber(amber, 75, 122))
    for frame, sprite in zip(ENERGY_FRAMES, energy, strict=True):
        sprite.save(output / frame, optimize=True)
    with Image.open(ART / CRACK_FRAME) as source:
        source.convert("RGBA").resize(CRACK_SIZE, Image.Resampling.BICUBIC).save(
            output / CRACK_FRAME, optimize=True)
    print("Registered the original portal paint with a legless base.")


if __name__ == "__main__":
    main()
