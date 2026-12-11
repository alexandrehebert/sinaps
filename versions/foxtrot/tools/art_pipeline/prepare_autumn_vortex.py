"""Keep the Forest portal ink and lit folds on a transparent autumn atlas."""
from pathlib import Path

from PIL import Image


def extract_spiral_marks(paint):
    # The source has an indexed painting palette stored as RGBA. Its soil
    # swatches are shared by the open and sealed frames.
    paint = paint.convert("RGBA")
    split = paint.height // 2
    for mouth in range(2):
        row = paint.crop((0, mouth * split, paint.width, (mouth + 1) * split))
        alpha = []
        for red, green, blue, coverage in row.getdata():
            throat = max(red, green, blue) < 24
            blue_fold = blue > red and blue > green
            amber_fold = red >= 130 and red - blue > 70
            keep = throat or (blue_fold if mouth == 0 else amber_fold)
            alpha.append(coverage if keep else 0)
        row.putalpha(Image.frombytes("L", row.size, bytes(alpha)))
        paint.paste(row, (0, mouth * split))
    return paint


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[2]
    source = root / "game/sluice/art/biomes/forest-portal-seal-vortex-paint.png"
    target = root / "debug/sluice/autumn/maple/sprites/vortex-marks.png"
    with Image.open(source) as atlas:
        extract_spiral_marks(atlas).save(target, optimize=True)
