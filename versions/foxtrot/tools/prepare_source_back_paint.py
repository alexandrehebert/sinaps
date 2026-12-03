#!/usr/bin/env python3
"""Extract the preferred body and cream paint from the two source views."""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/review/sluice-source-left-up-art-v1/source"
OUTPUT = ROOT / "art/runtime/sluice-source-milestone-v1"
WIDTH, LENGTH = 32, 368
VISIBLE_NECK_ROW = 350
TAIL_ROW = 1130
SOURCE_PIXELS_PER_TEXEL = 2.8


def prepare_back():
    source = Image.open(SOURCE / "up-imagegen.png").convert("RGBA")
    paint = Image.new("RGB", (LENGTH, WIDTH))
    for station in range(LENGTH):
        row = round(TAIL_ROW - station * SOURCE_PIXELS_PER_TEXEL)
        # Continue the paint underneath the cloth without sampling the
        # cloth or creating a second stroke at the join.
        row = VISIBLE_NECK_ROW + abs(row - VISIBLE_NECK_ROW)
        interior = [
            source.getpixel((x, row))[:3]
            for x in range(585, 669)
            if source.getpixel((x, row))[3] >= 210 and source.getpixel((x, row))[1] > 48
        ]
        for cross in range(WIDTH):
            paint.putpixel((station, cross), interior[int((cross + 0.5) * len(interior) / WIDTH)])
    paint.save(OUTPUT / "source-back-paint.png")


def prepare_cream():
    source = Image.open(SOURCE / "up-left-imagegen.png").convert("RGBA")
    # Sample the five visible paint bands between the olive and ink.
    # Begin inside the level donor flank and read toward the neck.
    cream = Image.new("RGBA", (LENGTH, 5))
    for station in range(20, LENGTH):
        x = round(1790 - (station - 20) * 3.8)
        # Reflect the final hidden section back into clean straight paint.
        x = 510 + abs(x - 510)
        for row, source_y in enumerate((519, 523, 527, 531, 535)):
            color = source.getpixel((x, source_y))
            assert color[3] >= 210 and color[0] > color[2], (x, source_y)
            cream.putpixel((station, row), (*color[:3], 255))
    cream.save(OUTPUT / "source-cream-paint.png")


if __name__ == "__main__":
    prepare_back()
    prepare_cream()
