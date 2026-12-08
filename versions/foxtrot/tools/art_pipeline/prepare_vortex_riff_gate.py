"""Register the Vortex Riff paving to the already fitted exit."""

import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_playable_boundary_paint import MAPS, RUNTIME

SOURCE = MAPS / "vortex-riff-gate-v2"
BASELINE = RUNTIME / "volcanic-painted-edge-ground.png"
CLEAN_BASALT = RUNTIME / "volcanic-campaign-ground.png"
GROUND = RUNTIME / "volcanic-registered-gate-ground.png"
LAVA_MASK = RUNTIME / "volcanic-lava-mask.png"
POPULATED = SOURCE / "populated-map-clean-apron.webp"
# The original paving measures about 1.24× its painted size on the wide map.
# The doorway opening is fitted at 62 px from 83 source px.
APRON_SCALE = (62 / 83) / (1344 / 1086)
SILL = (2305, 355)
# Bound the retouch to the gate's paving. The river and route anchors stay outside.
APRON = (2138, 338, 2472, 484)
# The earlier terrain plate has plain basalt here, just clear of the lava seams.
BASALT_SAMPLE_Y_OFFSET = 62
PAVING = (
    ((2243, 345), (2281, 350), (2221, 461), (2148, 464), (2155, 445)),
    ((2329, 350), (2365, 346), (2459, 445), (2466, 466), (2389, 463)),
    ((2304, 344), (2347, 384), (2305, 423), (2262, 385)),
)


def rebuild():
    baseline = Image.open(BASELINE).convert("RGBA")
    populated = Image.open(MAPS / "vortex-riff-arrows-v1/populated-map.webp").convert("RGBA")
    left, top, right, bottom = APRON
    center_x, center_y = SILL
    logical_size = ((right - left) // 2, (bottom - top) // 2)
    floor = baseline.convert("RGB")
    alpha = Image.new("L", floor.size)
    brush = ImageDraw.Draw(alpha)
    for shape in PAVING:
        brush.polygon(shape, fill=255)
    alpha = alpha.filter(ImageFilter.GaussianBlur(3.0))
    source = floor.convert("RGBA")
    source.putalpha(alpha)
    inverse_scale = 1 / APRON_SCALE
    paving = source.transform(logical_size, Image.Transform.AFFINE,
                              (2 * inverse_scale, 0, center_x + (left - center_x) * inverse_scale,
                               0, 2 * inverse_scale, center_y + (top - center_y) * inverse_scale),
                              Image.Resampling.NEAREST)

    # Borrow nearby plain basalt to fill the old footprint around the resized paving.
    with Image.open(CLEAN_BASALT) as terrain:
        clean = terrain.crop((left, top + BASALT_SAMPLE_Y_OFFSET,
                              right, bottom + BASALT_SAMPLE_Y_OFFSET)).resize(
            logical_size, Image.Resampling.NEAREST).convert("RGBA")
    clean.putalpha(alpha.crop(APRON).resize(logical_size, Image.Resampling.BOX))
    patch = Image.alpha_composite(clean, paving).resize((right - left, bottom - top), Image.Resampling.NEAREST)
    populated.alpha_composite(patch, (left, top))
    carvings = Image.open(MAPS / "vortex-riff-arrows-v1/carvings.png").convert("RGBA")
    populated.alpha_composite(carvings.crop(APRON), (left, top))
    # Restore the gate above its paving at the same socket as the live scene.
    for name, offset in (("exit", (-93, -120)), ("locked", (-68, -94))):
        gate = Image.open(RUNTIME / f"volcanic-{name}.png").convert("RGBA")
        populated.alpha_composite(gate, (center_x + offset[0], center_y - 8 + offset[1]))
    ground = floor.convert("RGBA")
    ground.alpha_composite(patch, (left, top))
    mask = baseline.getchannel("A").resize((ground.width // 2, ground.height // 2), Image.Resampling.NEAREST)
    return populated.convert("RGB"), ground.convert("RGB"), mask


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify the registered art.")
    args = parser.parse_args()
    art = rebuild()
    if not args.check:
        populated, ground, mask = art
        populated.save(POPULATED, lossless=True)
        ground.save(GROUND, optimize=True)
        mask.save(LAVA_MASK, optimize=True)
    check(art)


def check(art=None):
    populated, ground, mask = rebuild() if art is None else art
    for image, path in ((populated, POPULATED), (ground, GROUND), (mask, LAVA_MASK)):
        with Image.open(path) as stored:
            if ImageChops.difference(image, stored).getbbox(alpha_only=False):
                raise ValueError(f"{path.name} must match the registered gate apron.")


if __name__ == "__main__":
    main()
