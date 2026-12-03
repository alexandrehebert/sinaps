"""Register a repeating body strip from the Foxtrot full-turn painting."""

import argparse
from pathlib import Path

from PIL import Image


FOXTROT = Path(__file__).resolve().parents[2]
SOURCE = FOXTROT / "art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png"
OUTPUT = FOXTROT / "archive/art/runtime/sluice-b-body-artwork-v19.png"
NATIVE_WIDTH = 40
NEAREST = Image.Resampling.NEAREST

# The straight east-facing flank in row one, column one. The horizontal
# cut falls between marks and includes two entire gold diamonds.
LEFT, RIGHT = 162, 252
ROWS = (
    (224, 247, 11),  # Green and gold flank paint.
    (247, 254, 3),   # Cream scutes and their lower shading.
    (254, 258, 1),   # Lower ink edge sampled by the body shader.
)


def extract_body_strip(source: Image.Image) -> Image.Image:
    if source.width < RIGHT or source.height < ROWS[-1][1]:
        raise ValueError("The source is too small for the registered body crop.")

    strip = Image.new("RGB", (NATIVE_WIDTH, sum(height for _, _, height in ROWS)))
    y = 0
    for top, bottom, height in ROWS:
        paint = source.crop((LEFT, top, RIGHT, bottom)).convert("RGB")
        strip.paste(paint.resize((NATIVE_WIDTH, height), NEAREST), (0, y))
        y += height

    # The material repeats between the two green edges. Use the exact
    # source colors from the first column at both sides of the seam.
    strip.paste(strip.crop((0, 0, 1, strip.height)), (strip.width - 1, 0))

    # Godot's route uses logical coordinates at twice the paint pitch.
    return strip.resize((strip.width * 2, strip.height * 2), NEAREST).convert("RGBA")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    with Image.open(SOURCE) as source:
        strip = extract_body_strip(source)
    strip.save(args.output)


if __name__ == "__main__":
    main()
