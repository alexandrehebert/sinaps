"""Join the authored perimeter to the registered actor-free Forest paintings."""

import argparse
from pathlib import Path
import runpy

from PIL import Image


REVIEW = Path(__file__).resolve().parent
CANVAS = (1600, 1200)
FEATHER = 72


def bake(output):
    runpy.run_path(str(REVIEW.parent / "review" / "register-terrain.py"))["register"](output)
    for scene, map_name in (("first", "first_bites"), ("portal", "portal_crossing")):
        source_path = REVIEW / f"{map_name.replace('_', '-')}-expanded-source.png"
        with Image.open(source_path) as source:
            scale = CANVAS[0] / source.width
            assert source.height * scale == CANVAS[1], "Outpaint must retain the 4:3 framing."
            painted = source.convert("RGB").transform(
                CANVAS, Image.Transform.AFFINE, (1 / scale, 0, 0, 0, 1 / scale, 0),
                Image.Resampling.NEAREST,
            )
        with Image.open(output / f"{map_name}_terrain.png") as terrain:
            offset = ((CANVAS[0] - terrain.width) // 2, (CANVAS[1] - terrain.height) // 2)
            # The transition is confined to the surrounding woodland and river ends.
            # The playable ground, gate, and all gameplay anchors stay in the original center.
            inset_x = [min(x, terrain.width - 1 - x, FEATHER) for x in range(terrain.width)]
            inset_y = [min(y, terrain.height - 1 - y, FEATHER) for y in range(terrain.height)]
            mask = Image.new("L", terrain.size)
            mask.putdata([255 * min(x, y) // FEATHER for y in inset_y for x in inset_x])
            painted.paste(terrain, offset, mask)
        painted.save(output / f"{scene}_wide.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    bake(parser.parse_args().output)
