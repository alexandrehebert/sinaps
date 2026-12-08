"""Join opaque Forest paintings to their board-aligned exterior floor."""

from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ART = Path(__file__).resolve().parents[2] / "game/sluice/art/biomes"
# Origins match the scene mappings. Fringe widths leave the playable floor
# and the registered props inside the untouched portion of each painting.
MAPS = {
    "forest-painted-portal-crossing-ground": ((-39, -205), (35, 60, 73, 75)),
    "forest-painted-vortex-riff-ground": ((-265, -255), (105, 129, 86, 107)),
    "forest-painted-threefold-gate-ground": ((-77, -146), (70, 95, 74, 100)),
}


def clean_join(paint, exterior, limit):
    """Find a connected cut through the darker gaps along one edge."""
    strip = paint[:, :limit]
    mismatch = np.abs(strip - exterior[:, :limit]).mean(axis=2)
    gradient = np.abs(np.diff(strip, axis=1, prepend=strip[:, :1])).mean(axis=2)
    cost = mismatch + 0.25 * gradient + 0.02 * np.arange(limit)
    cost[:, :8] = np.inf
    column = np.arange(limit)
    distance = cost[0].copy()
    parents = np.zeros(cost.shape, dtype=np.int8)
    for row in range(1, len(cost)):
        options = np.array([np.r_[np.inf, distance[:-1]] + 1.6,
                            distance, np.r_[distance[1:], np.inf] + 1.6])
        best = np.argmin(options, axis=0)
        distance = cost[row] + options[best, column]
        parents[row] = best - 1
    seam = np.empty(len(cost), dtype=np.int32)
    seam[-1] = distance.argmin()
    for row in range(len(cost) - 1, 0, -1):
        seam[row - 1] = seam[row] + parents[row, seam[row]]
    return seam


def join_painting(painting, tile, origin, limits):
    width, height = painting.size
    y, x = np.ogrid[:height, :width]
    floor = np.asarray(tile)[(y + origin[1]) % tile.height, (x + origin[0]) % tile.width]
    floor = Image.fromarray(np.uint8(floor * 0.63))
    paint = np.asarray(painting.convert("RGB"), dtype=np.float32)
    exterior = np.asarray(floor.filter(ImageFilter.BoxBlur(5)), dtype=np.float32)
    left = clean_join(paint, exterior, limits[0])[:, None]
    right = clean_join(paint[:, ::-1], exterior[:, ::-1], limits[1])[:, None]
    top = clean_join(paint.swapaxes(0, 1), exterior.swapaxes(0, 1), limits[2])[None, :]
    bottom = clean_join(paint[::-1].swapaxes(0, 1), exterior[::-1].swapaxes(0, 1), limits[3])[None, :]
    mask = Image.fromarray(np.uint8((x >= left) & (x < width - right)
                                   & (y >= top) & (y < height - bottom)) * 255)
    return Image.composite(painting, floor, mask)


def main():
    with Image.open(ART / "forest-terrain-floor.png") as tile:
        for name, (origin, limits) in MAPS.items():
            with Image.open(ART / f"{name}.png") as painting:
                joined = join_painting(painting, tile, origin, limits)
            joined.save(ART / f"{name}-joined.png", optimize=True)


if __name__ == "__main__":
    main()
