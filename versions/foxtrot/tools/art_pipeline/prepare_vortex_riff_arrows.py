"""Pack the carvings from Vortex Riff's registered full-map artwork."""

import argparse

from PIL import Image, ImageChops

from prepare_sluice_terrain import OUTPUT, PIXEL_SCALE, ROOT

SOURCE = ROOT / "art/source/full-maps/vortex-riff-arrows-v1/carvings.png"
ATLAS = OUTPUT.parent / "vortex-riff-carvings.png"
MAP_SIZE = (2688, 896)
FRAME = (50, 44)
# Centers in the full composition, in the same order as the scene's arrow regions.
CENTERS = ((693, 448), (879, 448), (1747, 448), (1933, 448),
           (2119, 572), (2305, 572), (2305, 448))


def pack():
    width, height = FRAME
    atlas = Image.new("RGBA", (width * len(CENTERS), height))
    with Image.open(SOURCE) as map_layer:
        if map_layer.mode != "RGBA" or map_layer.size != MAP_SIZE:
            raise ValueError("Vortex Riff's carving layer must use the registered full-map canvas.")
        for index, (x, y) in enumerate(CENTERS):
            left, top = x - width // 2, y - height // 2
            frame = map_layer.crop((left, top, left + width, top + height))
            if not frame.getbbox():
                raise ValueError(f"The carving at {(x, y)} is missing.")
            atlas.paste(frame, (index * width, 0))
    return atlas


def check():
    expected = pack()
    with Image.open(ATLAS) as atlas:
        if atlas.mode != "RGBA" or atlas.size != expected.size \
                or ImageChops.difference(atlas, expected).getbbox(alpha_only=False):
            raise ValueError("The arrow atlas must match the full-map carvings.")
        if {alpha for _, alpha in atlas.getchannel("A").getcolors()} != {0, 255}:
            raise ValueError("The arrow atlas must have hard transparency.")
        logical = tuple(size // PIXEL_SCALE for size in atlas.size)
        sampled = atlas.resize(logical, Image.Resampling.NEAREST)
        native = sampled.resize(atlas.size, Image.Resampling.NEAREST)
        if ImageChops.difference(atlas, native).getbbox(alpha_only=False):
            raise ValueError("The arrow atlas must use the terrain's 2 × 2 pixel grid.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify the existing atlas.")
    if not parser.parse_args().check:
        pack().save(ATLAS, optimize=True)
    check()
