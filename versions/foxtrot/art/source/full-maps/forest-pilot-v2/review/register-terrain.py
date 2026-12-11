"""Register the cleanup art to the review cameras using one scale per map."""

import argparse
from pathlib import Path

from PIL import Image


ART = Path(__file__).resolve().parent.parent
MAPS = (
    ("first-bites", (1360, 1078), 0.971, (-3, -6)),
    ("portal-crossing", (1440, 954), 0.936, (0, 0)),
)


def register(output):
    output.mkdir(parents=True, exist_ok=True)
    for name, size, scale, (x, y) in MAPS:
        with Image.open(ART / f"{name}-cleanup.png") as source:
            transform = (1 / scale, 0, -x / scale, 0, 1 / scale, -y / scale)
            terrain = source.convert("RGB").transform(
                size, Image.Transform.AFFINE, transform, Image.Resampling.NEAREST
            )
            terrain.save(output / f"{name.replace('-', '_')}_terrain.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    register(parser.parse_args().output)
