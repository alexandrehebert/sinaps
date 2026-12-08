"""Register painted vortex-and-floor images to the Foxtrot gameplay grid."""

import math
from pathlib import Path

from PIL import Image, ImageStat

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/biome-vortex-surfaces-v1"
OUTPUT = ROOT / "game/sluice/art/biomes"
BIOMES = ("forest", "desert", "snow", "volcanic", "urban", "sea", "tropical", "temple")
LOGICAL_SIZE = 82


def background_channels(paint):
    corner = LOGICAL_SIZE // 6
    far = LOGICAL_SIZE - corner
    corners = [(0, 0), (far, 0), (0, far), (far, far)]
    samples = [ImageStat.Stat(paint.crop((x, y, x + corner, y + corner))).mean
               for x, y in corners]
    return [sum(channel) / len(samples) for channel in zip(*samples)]


def make_coverage():
    values = []
    for y in range(LOGICAL_SIZE):
        for x in range(LOGICAL_SIZE):
            across = (x + 0.5) / LOGICAL_SIZE - 0.5
            down = ((y + 0.5) / LOGICAL_SIZE - 0.5) / 0.91
            angle = math.atan2(down, across)
            radius = math.hypot(across, down)
            edge = 0.46 + 0.019 * math.sin(angle * 5) + 0.012 * math.cos(angle * 9)
            weight = min(1, max(0, (edge - radius) / (edge - 0.28)))
            weight = weight * weight * (3 - 2 * weight)
            values.append(round(round(weight * 12) * 255 / 12))
    coverage = Image.new("L", (LOGICAL_SIZE, LOGICAL_SIZE))
    coverage.putdata(values)
    return coverage


def main():
    coverage = make_coverage()
    for name in BIOMES:
        with Image.open(SOURCE / f"{name}.png") as original:
            paint = original.convert("RGB").resize((LOGICAL_SIZE, LOGICAL_SIZE), Image.Resampling.LANCZOS)
        with Image.open(OUTPUT / f"{name}-terrain-floor.png") as floor:
            target = ImageStat.Stat(floor.convert("RGB")).mean
        shifts = [round(min(22, max(-22, (expected - actual) * 0.72)))
                  for expected, actual in zip(target, background_channels(paint))]
        paint = Image.merge("RGB", tuple(channel.point(lambda value: value + shift)
                                         for channel, shift in zip(paint.split(), shifts)))
        paint = paint.quantize(colors=32, dither=Image.Dither.NONE).convert("RGBA")
        paint.putalpha(coverage)
        native = paint.resize((LOGICAL_SIZE * 2, LOGICAL_SIZE * 2), Image.Resampling.NEAREST)
        native.save(OUTPUT / f"{name}-vortex-surface.png", optimize=True)
    print(f"Registered {len(BIOMES)} painted vortex surfaces.")


if __name__ == "__main__":
    main()
